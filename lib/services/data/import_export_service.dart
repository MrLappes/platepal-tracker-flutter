import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../storage/dish_service.dart';
import '../storage/database_service.dart';
import '../storage/meal_plan_service.dart';
import '../storage/user_profile_service.dart';
import '../habits/streak_service.dart';
import '../habits/water_service.dart';
import '../../models/dish.dart';
import '../../models/water_entry.dart';
import '../../models/user_profile.dart';
import 'backup_archive.dart';
import 'csv_export.dart';
import 'import_merge.dart';

enum DataType {
  userProfiles,
  dishes,
  mealLogs,
  ingredients,
  fitnessGoals,
  waterLogs,
  restDays,

  /// Weekly meal plans (`meal_plan_items`).
  mealPlans,
  allData,
}

/// `zip` is a full backup: the JSON export plus the dish photos it uses.
/// `csv` is a ZIP of spreadsheet files, one per entity (see csv_export.dart).
enum ExportFormat { json, csv, zip }

enum DuplicateHandling { skip, overwrite, merge }

// Top-level so compute() can run them on a background isolate.
Object? _decodeJson(String source) => json.decode(source);
String _encodeJson(Object? data) => json.encode(data);
String _encodeJsonPretty(Object? data) =>
    const JsonEncoder.withIndent('  ').convert(data);
List<int> _encodeArchive(
  (Map<String, dynamic>, Map<String, List<int>>) input,
) => encodeBackupArchive(input.$1, input.$2);

/// Thrown when some sections of an "all data" export could not be read.
class _SectionExportException implements Exception {
  const _SectionExportException(this.sections);

  final List<String> sections;

  @override
  String toString() => 'Could not read ${sections.join(', ')}';
}

class ImportExportService {
  ImportExportService({DishService? dishService, WaterService? waterService})
    : _dishService = dishService ?? DishService(),
      _waterService = waterService ?? WaterService();

  final DishService _dishService;
  final WaterService _waterService;
  final UserProfileService _userProfileService = UserProfileService();

  // Upper bounds for imported meal-log fields.
  static const double _maxServingSize = 50;
  static const int _maxIdLength = 128;
  static const int _maxDateLength = 64;
  static const int _maxDishNameLength = 200;
  static const int _maxNotesLength = 1000;

  /// Import files above this size are rejected before reading.
  static const int maxImportBytes = 50 * 1024 * 1024;

  /// Full backups carry photos, so they may be larger.
  static const int maxArchiveImportBytes = 500 * 1024 * 1024;

  static bool _isArchive(String path) => path.toLowerCase().endsWith('.zip');

  static int maxImportBytesFor(String path) =>
      _isArchive(path) ? maxArchiveImportBytes : maxImportBytes;

  static const int _yieldInterval = 1000;

  static const int _backupsToKeep = 5;
  static final RegExp _backupName = RegExp(r'^platepal_backup_(\d+)\.json$');

  /// Top-level keys the importer reads, incl. legacy ones.
  static const List<String> _knownSections = [
    'userProfiles',
    'dishes',
    'mealLogs',
    'ingredients',
    // Old files list supplements; they were never stored, so they are ignored.
    'supplements',
    'fitnessGoals',
    'waterLogs',
    'restDays',
    'mealPlans',
    'dishLogs',
    'dish_logs',
    'user_profile',
  ];

  /// What "all data" imports. fitnessGoals is left out: profiles carry their
  /// goals, and the goals importer appends a row per item.
  static const List<DataType> _allDataTypes = [
    DataType.userProfiles,
    DataType.dishes,
    DataType.ingredients,
    DataType.mealLogs,
    DataType.waterLogs,
    DataType.restDays,
    DataType.mealPlans,
  ];

  Future<ImportExportResult> exportData({
    required List<DataType> dataTypes,
    required ExportFormat format,
  }) async {
    try {
      final exportData = <String, dynamic>{};
      int itemsProcessed = 0;

      for (final type in dataTypes) {
        try {
          final data = await _exportDataType(type);
          if (type == DataType.allData) {
            if (data is Map<String, dynamic>) {
              exportData.addAll(data);
              // Calculate total items from all data types
              for (final entry in data.entries) {
                if (entry.value is List) {
                  itemsProcessed += (entry.value as List).length;
                }
              }
            }
          } else {
            exportData[type.name] = data;
            if (data is List) {
              itemsProcessed += data.length;
            }
          }
        } catch (e) {
          debugPrint('Error exporting ${type.name}: ${_logError(e)}');
          final failed =
              e is _SectionExportException ? e.sections : [type.name];
          return ImportExportResult(
            success: false,
            message: 'Failed to export ${failed.join(', ')}: $e',
            errorCode: ImportExportErrorCode.exportSectionFailed,
            itemsProcessed: 0,
            duplicatesFound: 0,
            errors: ['Export error for ${failed.join(', ')}: $e'],
            failedSections: failed,
          );
        }
      }

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename =
          format == ExportFormat.csv
              ? 'platepal_export_${timestamp}_csv.zip'
              : 'platepal_export_$timestamp.${format.name}';
      final file = File('${directory.path}/$filename');

      if (format == ExportFormat.json) {
        await file.writeAsString(await compute(_encodeJsonPretty, exportData));
      } else if (format == ExportFormat.zip) {
        final images = <String, List<int>>{};
        final imagesDir = await _canonicalDishImagesPath();
        if (imagesDir != null) {
          for (final path in localDishImagePaths(exportData)) {
            final bytes = await _readOwnDishImage(path, imagesDir);
            if (bytes != null) images[path] = bytes;
          }
        }
        await file.writeAsBytes(
          await compute(_encodeArchive, (exportData, images)),
        );
      } else {
        final includesProfiles =
            dataTypes.contains(DataType.userProfiles) ||
            dataTypes.contains(DataType.allData);
        final files = buildCsvFiles(
          exportData,
          metricsHistory: includesProfiles ? await _getMetricsHistory() : [],
        );
        await file.writeAsBytes(encodeCsvArchive(files));
      }

      debugPrint('Export successful: ${file.path} ($itemsProcessed items)');
      return ImportExportResult(
        success: true,
        message: 'Data exported successfully to ${file.path}',
        filePath: file.path,
        itemsProcessed: itemsProcessed,
        duplicatesFound: 0,
        errors: [],
      );
    } catch (e) {
      debugPrint('Export failed: ${_logError(e)}');
      return ImportExportResult(
        success: false,
        message: 'Export failed: $e',
        errorCode: ImportExportErrorCode.exportFailed,
        itemsProcessed: 0,
        duplicatesFound: 0,
        errors: [e.toString()],
      );
    }
  }

  Future<ImportExportResult> importData({
    required String filePath,
    required List<DataType> dataTypes,
    required DuplicateHandling duplicateHandling,
    Map<String, dynamic>? jsonData,
    Function(int current, int total, String currentType)? onProgress,
  }) async {
    ImportExportErrorCode? errorCode;
    final restoredImages = <String>[];
    try {
      Map<String, dynamic> importData;
      final detailedResults = ImportDetailedResults();

      if (jsonData != null) {
        importData = jsonData;
      } else {
        final file = File(filePath);
        if (!await file.exists()) {
          errorCode = ImportExportErrorCode.importFileMissing;
          throw Exception('File not found');
        }
        final size = await file.length();
        final maxBytes = maxImportBytesFor(filePath);
        if (size > maxBytes) {
          errorCode = ImportExportErrorCode.importFileTooLarge;
          throw Exception(
            'File is too large (${size ~/ (1024 * 1024)} MB, '
            'max ${maxBytes ~/ (1024 * 1024)} MB)',
          );
        }

        if (_isArchive(filePath)) {
          detailedResults.setFileInfo(
            FileInfo(
              fileName: p.basename(file.path),
              fileSize: size,
              totalLines: 0,
            ),
          );
          try {
            importData = await _extractBackupArchive(file, restoredImages);
          } on FormatException catch (e) {
            errorCode = ImportExportErrorCode.importInvalidArchive;
            throw Exception('Invalid backup archive: ${e.message}');
          }
        } else {
          final content = await file.readAsString();
          detailedResults.setFileInfo(
            FileInfo(
              fileName: file.path.split('/').last,
              fileSize: content.length,
              totalLines: content.split('\n').length,
            ),
          );

          if (filePath.endsWith('.json')) {
            final Object? decoded;
            try {
              decoded = await compute(_decodeJson, content);
            } catch (e) {
              errorCode = ImportExportErrorCode.importInvalidJson;
              detailedResults.parsingErrors.add(
                ParsingError(
                  line: _findJsonErrorLine(content, e.toString()),
                  column: 0,
                  error: 'JSON parsing failed: ${e.toString()}',
                  context: _getContextLines(
                    content,
                    _findJsonErrorLine(content, e.toString()),
                  ),
                ),
              );
              throw Exception('JSON parsing failed: $e');
            }
            if (decoded is! Map<String, dynamic>) {
              errorCode = ImportExportErrorCode.importInvalidJson;
              throw Exception('The file must contain a JSON object');
            }
            importData = decoded;
          } else if (filePath.endsWith('.csv')) {
            final csvResult = _convertFromCSVWithErrors(content);
            importData = csvResult.data;
            detailedResults.parsingErrors.addAll(csvResult.errors);
            detailedResults.omittedErrors += csvResult.omittedErrors;
          } else {
            errorCode = ImportExportErrorCode.importUnsupportedFormat;
            throw Exception('Unsupported file format');
          }
        }
      }

      // Transform data for backward compatibility
      importData = _transformBackwardCompatibility(importData);

      // Shape and size problems fail the import before anything is written.
      final validationResult = await _validateImportData(importData);
      detailedResults.validationErrors.addAll(
        [...validationResult.errors, ...validationResult.warnings].map(
          (error) => ValidationError(field: 'general', error: error, value: ''),
        ),
      );
      if (!validationResult.isValid) {
        return ImportExportResult(
          success: false,
          message: 'Import failed: ${validationResult.errors.join('; ')}',
          errorCode: ImportExportErrorCode.importInvalidData,
          itemsProcessed: 0,
          duplicatesFound: 0,
          errors: validationResult.errors,
          detailedResults: detailedResults,
        );
      }

      int totalProcessed = 0;
      int totalDuplicates = 0;
      final errors = <String>[];
      final failedSections = <String>[];

      // Sort data types by dependency order to ensure dishes are imported before meal logs
      final sortedDataTypes = _sortDataTypesByDependency(
        dataTypes.contains(DataType.allData) ? _allDataTypes : dataTypes,
      );

      // Calculate total items for progress tracking
      int totalItems = 0;
      int currentProgress = 0;
      for (final type in sortedDataTypes) {
        final items = _getItemsForDataType(type, importData);
        totalItems += items.length;
      }

      for (final type in sortedDataTypes) {
        final result = await _importDataTypeDetailed(
          type,
          importData,
          duplicateHandling,
          detailedResults,
        );
        totalProcessed += result.itemsProcessed;
        totalDuplicates += result.duplicatesFound;
        errors.addAll(result.errors);
        if (result.errors.isNotEmpty && result.itemsProcessed == 0) {
          failedSections.add(type.name);
        }

        currentProgress += result.itemsProcessed;
        onProgress?.call(currentProgress, totalItems, type.name);
      }

      final skipped = detailedResults.summary.values.fold<int>(
        0,
        (sum, s) => sum + max(0, s.total - s.processed - s.duplicates),
      );
      return ImportExportResult(
        success: errors.isEmpty && detailedResults.parsingErrors.isEmpty,
        message:
            skipped == 0
                ? 'Import completed. Processed $totalProcessed items.'
                : 'Import completed. Imported $totalProcessed items, '
                    'skipped $skipped.',
        errorCode:
            errors.isEmpty && detailedResults.parsingErrors.isEmpty
                ? null
                : ImportExportErrorCode.importFailed,
        itemsProcessed: totalProcessed,
        duplicatesFound: totalDuplicates,
        errors: errors,
        detailedResults: detailedResults,
        itemsSkipped: skipped,
        failedSections: failedSections,
      );
    } catch (e) {
      return ImportExportResult(
        success: false,
        message: 'Import failed: $e',
        errorCode: errorCode ?? ImportExportErrorCode.importFailed,
        filePath:
            errorCode == ImportExportErrorCode.importFileTooLarge
                ? filePath
                : null,
        itemsProcessed: 0,
        duplicatesFound: 0,
        errors: [e.toString()],
        detailedResults: ImportDetailedResults(),
      );
    } finally {
      await _deleteUnusedImages(restoredImages);
    }
  }

  Future<String> _dishImagesPath() async => p.join(
    (await getApplicationDocumentsDirectory()).path,
    dishImagesDirName,
  );

  /// The dish photo folder with symlinks resolved; null if it does not exist.
  Future<String?> _canonicalDishImagesPath() async {
    final directory = Directory(await _dishImagesPath());
    if (!await directory.exists()) return null;
    return directory.resolveSymbolicLinks();
  }

  /// Bytes of a dish photo for a full backup. Only image files that really
  /// live in the app's photo folder are read, never other app files.
  Future<List<int>?> _readOwnDishImage(String path, String imagesDir) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final canonical = File(await file.resolveSymbolicLinks());
      if (!isDishImageInDirectory(canonical.path, imagesDir) ||
          await canonical.length() > maxBackupImageBytes) {
        return null;
      }
      return await canonical.readAsBytes();
    } on FileSystemException catch (e) {
      debugPrint('Skipping a dish photo: ${e.runtimeType}');
      return null;
    }
  }

  /// Deletes photos restored from a backup that no dish ended up using,
  /// e.g. because their dish was skipped as a duplicate.
  Future<void> _deleteUnusedImages(List<String> paths) async {
    if (paths.isEmpty) return;
    try {
      final db = await DatabaseService.instance.database;
      final rows = await db.query(
        'dishes',
        columns: ['image_url'],
        where: 'image_url IS NOT NULL',
      );
      final used = {for (final row in rows) row['image_url']};
      for (final path in paths) {
        if (used.contains(path)) continue;
        try {
          await File(path).delete();
        } on FileSystemException catch (e) {
          debugPrint('Could not delete an unused photo: ${e.runtimeType}');
        }
      }
    } catch (e) {
      debugPrint('Cleaning up restored photos failed: ${e.runtimeType}');
    }
  }

  /// Reads a full backup and copies its dish photos into app storage,
  /// pointing the imported dishes at the copies. Copied paths are added to
  /// [restored].
  Future<Map<String, dynamic>> _extractBackupArchive(
    File file,
    List<String> restored,
  ) async {
    final input = InputFileStream(file.path);
    try {
      final archive = ZipDecoder().decodeStream(input);
      if (archive.find(backupArchiveDataFile) == null &&
          isCsvArchive(archive)) {
        return readCsvArchive(archive);
      }
      final contents = readBackupArchive(archive);
      final wanted = archivedDishImagePaths(contents.data);
      final copies = <String, String>{};
      if (wanted.isNotEmpty) {
        final directory = Directory(await _dishImagesPath());
        await directory.create(recursive: true);
        for (final name in wanted) {
          final entry = contents.images[name];
          final bytes = entry == null ? null : readBackupImage(entry);
          if (bytes == null) continue;
          final destination = p.join(
            directory.path,
            '${const Uuid().v4()}${p.extension(name)}',
          );
          await File(destination).writeAsBytes(bytes);
          copies[name] = destination;
          restored.add(destination);
        }
      }
      return rewriteDishImagePaths(
        contents.data,
        (url) => wanted.contains(url) ? copies[url] : url,
      );
    } finally {
      await input.close();
    }
  }

  /// Simple import from file method for backward compatibility
  Future<ImportResult> importFromFile(String filePath) async {
    try {
      final result = await importData(
        filePath: filePath,
        dataTypes: [DataType.dishes, DataType.mealLogs, DataType.userProfiles],
        duplicateHandling: DuplicateHandling.overwrite,
      );

      return ImportResult(
        success: result.success,
        itemsProcessed: result.itemsProcessed,
        duplicatesFound: result.duplicatesFound,
        errors: result.errors,
        itemsSkipped: result.itemsSkipped,
        errorCode: result.errorCode,
      );
    } catch (e) {
      return ImportResult(
        success: false,
        itemsProcessed: 0,
        duplicatesFound: 0,
        errors: [e.toString()],
        errorCode: ImportExportErrorCode.importFailed,
      );
    }
  }

  /// Imports `mealLogs` into the `dish_logs` ledger.
  ///
  /// Every entry is validated before anything is written; invalid ones are
  /// skipped and reported, the rest are written in a single transaction.
  /// Entries are matched on (dish, instant, meal type,
  /// serving size): files from older versions list each import-created log
  /// twice (a `meal_logs` and a `dish_logs` entry), and logs already in the
  /// ledger are never inserted again, whatever [DuplicateHandling] is chosen.
  /// Imported logs are restored as-is and are not written to Health Connect.
  Future<ImportExportResult> _processMealLogs(
    Map<String, dynamic> data,
    ImportDetailedResults detailedResults,
  ) async {
    const typeName = 'mealLogs';
    final raw = data[typeName];
    final entries = raw is List ? raw : const <dynamic>[];
    if (raw == null) debugPrint('⚠️ No mealLogs found in import data');

    final errors = <String>[];
    int errorCount = 0;
    int processed = 0;
    int duplicates = 0;
    int skipped = 0;

    final groups = <String, List<(int, _ImportedLog)>>{};
    for (int i = 0; i < entries.length; i++) {
      await _yieldPeriodically(i);
      try {
        final log = _parseImportedLog(entries[i]);
        groups.putIfAbsent(log.key, () => []).add((i, log));
      } on FormatException catch (e) {
        skipped++;
        final value = entries[i].toString();
        detailedResults.addValidationError(
          typeName,
          ValidationError(
            field: typeName,
            error: e.message,
            value: value.length > 200 ? '${value.substring(0, 200)}…' : value,
            itemIndex: i,
          ),
        );
      }
    }

    final existing = await _existingLogCounts();
    final toInsert = <(int, String, _ImportedLog, String?, _Nutrients)>[];
    var visited = 0;
    for (final entry in groups.entries) {
      final group = entry.value;
      // A logical log appears at most once per source, so the busiest
      // source tells how many distinct logs share this key.
      final perSource = <String, int>{};
      for (final (_, log) in group) {
        perSource[log.source] = (perSource[log.source] ?? 0) + 1;
      }
      final logical = perSource.values.reduce(max);
      final toWrite = max(0, logical - (existing[entry.key] ?? 0));
      final candidates = [
        ...group.where((e) => e.$2.snapshot != null),
        ...group.where((e) => e.$2.snapshot == null),
      ];

      for (int n = 0; n < candidates.length; n++) {
        await _yieldPeriodically(visited++);
        final (index, log) = candidates[n];
        final identifier = '${log.dishId} @ ${log.loggedAt.toIso8601String()}';
        if (n >= toWrite) {
          duplicates++;
          detailedResults.duplicates.add(
            DuplicateItem(
              type: typeName,
              index: index,
              identifier: identifier,
              action: DuplicateHandling.skip.name,
            ),
          );
          continue;
        }
        try {
          final (dishName, snapshot) = await _resolveImportedLog(log);
          toInsert.add((index, identifier, log, dishName, snapshot));
        } catch (e) {
          errorCount++;
          detailedResults.addProcessingError(
            ProcessingError(
              type: typeName,
              index: index,
              error: e.toString(),
              item: identifier,
            ),
          );
          if (errors.length < ImportDetailedResults.maxErrorsPerSection) {
            errors.add('Error processing meal log item at index $index: $e');
          }
          debugPrint('❌ $typeName item $index failed: ${_logError(e)}');
        }
      }
    }

    // All or nothing: a failed write must not leave half an import behind.
    if (toInsert.isNotEmpty) {
      try {
        final db = await DatabaseService.instance.database;
        await db.transaction((txn) async {
          for (final (_, _, log, dishName, snapshot) in toInsert) {
            await _dishService.insertDishLogSnapshot(
              dishId: log.dishId,
              dishName: dishName,
              loggedAt: log.loggedAt,
              mealType: log.mealType,
              servingSize: log.servingSize,
              calories: snapshot.calories,
              protein: snapshot.protein,
              carbs: snapshot.carbs,
              fat: snapshot.fat,
              fiber: snapshot.fiber,
              notes: log.notes,
              executor: txn,
            );
          }
        });
        for (final (index, identifier, _, _, _) in toInsert) {
          processed++;
          detailedResults.processedItems.add(
            ProcessedItem(
              type: typeName,
              index: index,
              identifier: identifier,
              action: 'created',
            ),
          );
        }
      } catch (e) {
        final errorMsg =
            'No meal logs imported, writing ${toInsert.length} failed: $e';
        errorCount++;
        errors.add(errorMsg);
        detailedResults.addProcessingError(
          ProcessingError(
            type: typeName,
            index: toInsert.first.$1,
            error: e.toString(),
            item: '${toInsert.length} meal logs',
          ),
        );
        debugPrint(
          '❌ Writing ${toInsert.length} $typeName failed: ${_logError(e)}',
        );
      }
    }

    detailedResults.summary[typeName] = TypeSummary(
      total: entries.length,
      processed: processed,
      duplicates: duplicates,
      skipped: skipped,
      errors: errorCount,
    );

    return ImportExportResult(
      success: errorCount == 0,
      message: 'Processed $processed meal logs',
      itemsProcessed: processed,
      duplicatesFound: duplicates,
      errors: errors,
    );
  }

  /// Water entries: each needs an amount within [WaterEntry.minAmountMl] to
  /// [WaterEntry.maxAmountMl] ml and a time; an id is made up when missing.
  /// Existing ids are skipped, or replaced with [DuplicateHandling.overwrite].
  /// Imported entries are not written to Health Connect.
  Future<ImportExportResult> _processWaterLogs(
    Map<String, dynamic> data,
    DuplicateHandling duplicateHandling,
    ImportDetailedResults detailedResults,
  ) async {
    const typeName = 'waterLogs';
    final raw = data[typeName];
    final items = raw is List ? raw : const <dynamic>[];
    final entries = <WaterEntry>[];
    var invalid = 0;
    for (var i = 0; i < items.length; i++) {
      final entry = _parseWaterEntry(items[i]);
      if (entry == null) {
        invalid++;
        detailedResults.addValidationError(
          typeName,
          ValidationError(
            field: 'amountMl',
            error: 'Water entry needs an amount of 1-5000 ml and a time',
            value: items[i].toString(),
            itemIndex: i,
          ),
        );
        continue;
      }
      entries.add(entry);
    }

    final errors = <String>[];
    var saved = 0;
    var duplicates = 0;
    try {
      (saved, duplicates) = await _waterService.importEntries(
        entries,
        overwrite: duplicateHandling != DuplicateHandling.skip,
      );
    } catch (e) {
      errors.add('No water entries imported: $e');
      detailedResults.addProcessingError(
        ProcessingError(
          type: typeName,
          index: 0,
          error: e.toString(),
          item: '${entries.length} water entries',
        ),
      );
    }
    detailedResults.summary[typeName] = TypeSummary(
      total: items.length,
      processed: saved,
      duplicates: duplicates,
      skipped: invalid,
      errors: errors.length,
    );
    return ImportExportResult(
      success: errors.isEmpty,
      message: 'Processed $saved water entries',
      itemsProcessed: saved,
      duplicatesFound: duplicates,
      errors: errors,
    );
  }

  static final _uuidGenerator = const Uuid();

  WaterEntry? _parseWaterEntry(dynamic item) {
    if (item is! Map) return null;
    final amount = item['amountMl'];
    if (amount is! num || !WaterEntry.isValidAmount(amount)) return null;
    final at = item['loggedAt'];
    if (at is! String || at.length > _maxDateLength) return null;
    final loggedAt = DateTime.tryParse(at);
    if (loggedAt == null) return null;
    final rawId = item['id'];
    final id =
        rawId is String && rawId.isNotEmpty && rawId.length <= _maxIdLength
            ? rawId
            : _uuidGenerator.v4();
    final updated = item['updatedAt'];
    final updatedAt =
        updated is String && updated.length <= _maxDateLength
            ? DateTime.tryParse(updated)
            : null;
    return WaterEntry(
      id: id,
      amountMl: amount.round(),
      loggedAt: loggedAt.toLocal(),
      updatedAt: (updatedAt ?? loggedAt).toLocal(),
    );
  }

  /// Rest days as `yyyy-MM-dd` strings; invalid ones are skipped.
  Future<ImportExportResult> _processRestDays(
    Map<String, dynamic> data,
    ImportDetailedResults detailedResults,
  ) async {
    const typeName = 'restDays';
    final raw = data[typeName];
    final items = raw is List ? raw : const <dynamic>[];
    final streaks = StreakService();
    var saved = 0;
    var invalid = 0;
    final errors = <String>[];
    for (var i = 0; i < items.length; i++) {
      final value = items[i];
      final day =
          value is String && value.length <= _maxDateLength
              ? DateTime.tryParse(value)
              : null;
      if (day == null) {
        invalid++;
        detailedResults.addValidationError(
          typeName,
          ValidationError(
            field: 'day',
            error: 'Rest day must be a date',
            value: value.toString(),
            itemIndex: i,
          ),
        );
        continue;
      }
      try {
        await streaks.setRestDay(day, true);
        saved++;
      } catch (e) {
        if (errors.length < ImportDetailedResults.maxErrorsPerSection) {
          errors.add('Error processing restDays item at index $i: $e');
        }
      }
    }
    detailedResults.summary[typeName] = TypeSummary(
      total: items.length,
      processed: saved,
      duplicates: 0,
      skipped: invalid,
      errors: errors.length,
    );
    return ImportExportResult(
      success: errors.isEmpty,
      message: 'Processed $saved rest days',
      itemsProcessed: saved,
      duplicatesFound: 0,
      errors: errors,
    );
  }

  /// Lets the UI isolate draw a frame during long import loops.
  static Future<void> _yieldPeriodically(int i) async {
    if (i % _yieldInterval == _yieldInterval - 1) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  static String _logKey(
    String dishId,
    DateTime loggedAt,
    String mealType,
    double servingSize,
  ) =>
      '$dishId|${loggedAt.toUtc().microsecondsSinceEpoch}|$mealType|'
      '$servingSize';

  /// Number of ledger rows per [_logKey].
  Future<Map<String, int>> _existingLogCounts() async {
    final rows = await _getAllDishLogs();
    final counts = <String, int>{};
    var n = 0;
    for (final row in rows) {
      await _yieldPeriodically(n++);
      final loggedAt = DateTime.tryParse(row['logged_at'] as String? ?? '');
      if (loggedAt == null) continue;
      final key = _logKey(
        row['dish_id'] as String,
        loggedAt,
        row['meal_type'] as String,
        (row['serving_size'] as num).toDouble(),
      );
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  /// Name and nutrition snapshot for one validated log. Uses the file's
  /// snapshot when present so the historical values survive; otherwise
  /// snapshots the current dish.
  Future<(String?, _Nutrients)> _resolveImportedLog(_ImportedLog log) async {
    var snapshot = log.snapshot;
    var dishName = log.dishName;
    if (snapshot == null || dishName == null) {
      final dish = await _dishService.getDishById(log.dishId);
      if (dish == null && snapshot == null) {
        throw Exception('Dish not found for meal log: ${log.dishId}');
      }
      dishName ??= dish?.name;
      if (snapshot == null) {
        final n = dish!.nutritionPerServing;
        final s = log.servingSize;
        snapshot = (
          calories: n.calories * s,
          protein: n.protein * s,
          carbs: n.carbs * s,
          fat: n.fat * s,
          fiber: n.fiber * s,
        );
      }
    }
    return (dishName, snapshot);
  }

  /// Parses and validates one imported meal log; throws [FormatException].
  _ImportedLog _parseImportedLog(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Meal log must be a JSON object');
    }

    final dishId = _boundedString(
      data['dishId'] ?? data['dish_id'],
      'dishId',
      _maxIdLength,
    );
    if (dishId == null) {
      throw const FormatException('Dish ID is required for meal log');
    }

    final servingRaw = data['servingSize'] ?? data['serving_size'];
    final servingSize = servingRaw == null ? 1.0 : _safeParseDouble(servingRaw);
    if (servingSize == null ||
        !servingSize.isFinite ||
        servingSize <= 0 ||
        servingSize > _maxServingSize) {
      throw FormatException(
        'servingSize must be a number in (0, $_maxServingSize]: $servingRaw',
      );
    }

    final dateString = _boundedString(
      data['loggedAt'] ?? data['logged_at'] ?? data['date'],
      'loggedAt',
      _maxDateLength,
    );
    if (dateString == null) {
      throw const FormatException('loggedAt is required for meal log');
    }
    // A bare date (YYYY-MM-DD) from old exports is logged at noon UTC.
    final loggedAt = DateTime.tryParse(
      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateString)
          ? '${dateString}T12:00:00.000Z'
          : dateString,
    );
    if (loggedAt == null) {
      throw FormatException('loggedAt is not a valid date: $dateString');
    }
    // Keeps stored ISO strings in the fixed-width form that sorts correctly.
    final year = loggedAt.toLocal().year;
    if (year < 1900 || year > 9999) {
      throw FormatException('loggedAt is out of range: $dateString');
    }

    final calories = _nonNegative(data, 'calories');
    final protein = _nonNegative(data, 'protein');
    final carbs = _nonNegative(data, 'carbs');
    final fat = _nonNegative(data, 'fat');
    final fiber = _nonNegative(data, 'fiber');

    return _ImportedLog(
      source: data['source']?.toString() ?? '',
      dishId: dishId,
      dishName: _boundedString(
        data['dishName'] ?? data['dish_name'],
        'dishName',
        _maxDishNameLength,
      ),
      loggedAt: loggedAt,
      mealType: _parseMealType(data['mealType'] ?? data['meal_type']),
      servingSize: servingSize,
      snapshot:
          calories == null
              ? null
              : (
                calories: calories,
                protein: protein ?? 0.0,
                carbs: carbs ?? 0.0,
                fat: fat ?? 0.0,
                fiber: fiber ?? 0.0,
              ),
      notes: _boundedString(data['notes'], 'notes', _maxNotesLength),
    );
  }

  /// Trimmed string or null when absent/blank; throws if not a string or
  /// longer than [maxLength].
  String? _boundedString(dynamic value, String field, int maxLength) {
    if (value == null) return null;
    if (value is! String) {
      throw FormatException('$field must be a string');
    }
    final trimmed = value.trim();
    if (trimmed.length > maxLength) {
      throw FormatException('$field exceeds $maxLength characters');
    }
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Finite, non-negative number or null when absent; throws otherwise.
  double? _nonNegative(Map<String, dynamic> data, String field) {
    final raw = data[field];
    if (raw == null) return null;
    final value = _safeParseDouble(raw);
    if (value == null || !value.isFinite || value < 0) {
      throw FormatException('$field must be a finite number >= 0: $raw');
    }
    return value;
  }

  /// Parses meal type and returns a valid value or defaults to "lunch"
  String _parseMealType(dynamic value) {
    if (value == null) return 'lunch';
    final type = value.toString().toLowerCase();
    const validTypes = ['breakfast', 'lunch', 'dinner', 'snack'];
    if (validTypes.contains(type)) {
      return type;
    }
    return 'lunch';
  }

  Future<dynamic> _exportDataType(DataType type) async {
    try {
      switch (type) {
        case DataType.userProfiles:
          try {
            final userProfiles = await _getAllUserProfiles();
            return userProfiles;
          } catch (e) {
            throw Exception('Failed to retrieve user profiles: $e');
          }
        case DataType.mealLogs:
          try {
            // One entry per ledger row; same keys as the old `dish_logs`
            // entries (plus dishName/notes) so older versions can import it.
            final dishLogs = await _getAllDishLogs();
            return dishLogs
                .map(
                  (log) => {
                    'id': log['id'],
                    'dishId': log['dish_id'],
                    'dishName': log['dish_name'],
                    'servingSize': log['serving_size'],
                    'mealType': log['meal_type'],
                    'loggedAt': log['logged_at'],
                    'calories': log['calories'],
                    'protein': log['protein'],
                    'carbs': log['carbs'],
                    'fat': log['fat'],
                    'fiber': log['fiber'],
                    'notes': log['notes'],
                    'source': 'dish_logs',
                  },
                )
                .toList();
          } catch (e) {
            throw Exception('Failed to retrieve meal logs: $e');
          }
        case DataType.dishes:
          try {
            final dishes = await _dishService.getAllDishes();
            return dishes.map((dish) => dish.toJson()).toList();
          } catch (e) {
            throw Exception('Failed to retrieve dishes: $e');
          }
        case DataType.ingredients:
          try {
            final ingredients = await _getAllIngredients();
            return ingredients;
          } catch (e) {
            throw Exception('Failed to retrieve ingredients: $e');
          }
        case DataType.fitnessGoals:
          try {
            final fitnessGoals = await _getAllFitnessGoals();
            return fitnessGoals;
          } catch (e) {
            throw Exception('Failed to retrieve fitness goals: $e');
          }
        case DataType.waterLogs:
          try {
            final entries = await _waterService.allEntries();
            return entries.map((e) => e.toJson()).toList();
          } catch (e) {
            throw Exception('Failed to retrieve water logs: $e');
          }
        case DataType.restDays:
          try {
            final days = await StreakService().restDays();
            return (days.toList()..sort()).map(StreakService.dayKey).toList();
          } catch (e) {
            throw Exception('Failed to retrieve rest days: $e');
          }
        case DataType.mealPlans:
          try {
            final items = await MealPlanService().allItems();
            return items.map((item) => item.toJson()).toList();
          } catch (e) {
            throw Exception('Failed to retrieve meal plans: $e');
          }
        case DataType.allData:
          final allData = <String, dynamic>{};
          final failed = <String>[];
          for (final dataType in DataType.values) {
            if (dataType != DataType.allData) {
              try {
                final data = await _exportDataType(dataType);
                allData[dataType.name] = data;
              } catch (e) {
                debugPrint(
                  '❌ Export of ${dataType.name} failed: ${_logError(e)}',
                );
                failed.add(dataType.name);
              }
            }
          }
          // A backup missing a section would wipe it on restore.
          if (failed.isNotEmpty) throw _SectionExportException(failed);
          return allData;
      }
    } catch (e) {
      rethrow;
    }
  }

  int _findJsonErrorLine(String content, String error) {
    // Extract line number from JSON error message
    final lineMatch = RegExp(r'line (\d+)').firstMatch(error);
    if (lineMatch != null) {
      return int.parse(lineMatch.group(1)!);
    }
    // Try to find the line number in position-based error
    final positionMatch = RegExp(r'position (\d+)').firstMatch(error);
    if (positionMatch != null) {
      final position = int.parse(positionMatch.group(1)!);
      final lines = content.substring(0, position).split('\n');
      return lines.length;
    }
    return 1;
  }

  List<String> _getContextLines(String content, int errorLine) {
    final lines = content.split('\n');
    final start = (errorLine - 10).clamp(0, lines.length);
    final end = (errorLine + 10).clamp(0, lines.length);

    final context = <String>[];
    for (int i = start; i < end; i++) {
      final lineNumber = i + 1;
      final prefix = lineNumber == errorLine ? '>>> ' : '    ';
      context.add('$prefix$lineNumber: ${lines[i]}');
    }

    return context;
  }

  Future<DataValidationResult> _validateImportData(
    Map<String, dynamic> data,
  ) async {
    final errors = <String>[];
    var hasData = false;
    for (final name in _knownSections) {
      if (!data.containsKey(name)) continue;
      hasData = true;
      final value = data[name];
      // Old React Native exports store tables as {"data": [...]}.
      final items =
          value is List
              ? value
              : value is Map && value['data'] is List
              ? value['data'] as List
              : null;
      if (items == null) {
        errors.add('$name must be a list');
      }
    }
    if (!hasData) errors.add('No importable data found');
    if (errors.isNotEmpty) {
      return DataValidationResult(isValid: false, errors: errors);
    }

    final warnings = <String>[];
    final jsonString = await compute(_encodeJson, data);
    if (jsonString.contains('<script>') ||
        jsonString.contains('javascript:') ||
        jsonString.contains('eval(')) {
      warnings.add('Potentially malicious content detected');
    }

    return DataValidationResult(
      isValid: true,
      errors: const [],
      warnings: warnings,
    );
  }

  Map<String, dynamic> _transformBackwardCompatibility(
    Map<String, dynamic> data,
  ) {
    final transformed = Map<String, dynamic>.from(data);

    // Handle old format where dishLogs was used instead of mealLogs
    if (data.containsKey('dishLogs') && !data.containsKey('mealLogs')) {
      transformed['mealLogs'] = data['dishLogs'];
    }

    // Handle single dish JSON format
    if (data.containsKey('name') &&
        data.containsKey('calories') &&
        !data.containsKey('dishes')) {
      transformed['dishes'] = [data];
    }

    // Handle old userProfile format (singular vs plural)
    if (data.containsKey('userProfile') && !data.containsKey('userProfiles')) {
      transformed['userProfiles'] = [data['userProfile']];
    }

    return transformed;
  }

  String _getItemIdentifier(DataType type, dynamic item) {
    if (item is! Map<String, dynamic>) return 'unknown';

    final map = item;

    switch (type) {
      case DataType.dishes:
        return map['name']?.toString() ??
            map['id']?.toString() ??
            'unnamed dish';
      case DataType.userProfiles:
        return map['email']?.toString() ?? map['name']?.toString() ?? 'user';
      default:
        return map['id']?.toString() ?? map['name']?.toString() ?? 'item';
    }
  }

  /// Enhanced import data type processing for meal logs
  Future<ImportExportResult> _importDataTypeDetailed(
    DataType type,
    Map<String, dynamic> data,
    DuplicateHandling duplicateHandling,
    ImportDetailedResults detailedResults,
  ) async {
    try {
      // Processing data type: ${type.name}

      // Special handling for meal logs
      if (type == DataType.mealLogs) {
        return await _processMealLogs(data, detailedResults);
      }
      if (type == DataType.waterLogs) {
        return await _processWaterLogs(
          data,
          duplicateHandling,
          detailedResults,
        );
      }
      if (type == DataType.mealPlans) {
        return await _processMealPlans(
          data,
          duplicateHandling,
          detailedResults,
        );
      }
      if (type == DataType.restDays) {
        return await _processRestDays(data, detailedResults);
      }

      List<dynamic> items = [];

      // Handle different data structures based on type
      switch (type) {
        case DataType.dishes:
          items = _extractDishesFromData(data);
          break;
        case DataType.mealLogs:
          items = _extractMealLogsFromData(data);
          break;
        case DataType.userProfiles:
          items = _extractUserProfilesFromData(data);
          break;
        default:
          // Old table-format sections are Maps, handled via the dishes path.
          final raw = data[type.name];
          items = raw is List ? raw : [];
          break;
      }

      // Found ${items.length} items to process for ${type.name}

      int processed = 0;
      int duplicates = 0;
      int skipped = 0;
      int errorCount = 0;
      final errors = <String>[];
      final processedItems = <ProcessedItem>[];

      Future<void> processItems(DatabaseExecutor? executor) async {
        for (int index = 0; index < items.length; index++) {
          await _yieldPeriodically(index);
          var item = items[index];
          try {
            final itemValidation = _validateItem(type, item, index);
            if (itemValidation.isNotEmpty) {
              for (final error in itemValidation) {
                detailedResults.addValidationError(type.name, error);
              }
              skipped++;
              continue;
            }

            // Reuse the local ID of a same-named dish, or overwrite would add
            // a second dish under a new ID.
            if (type == DataType.dishes && item['id'] == null) {
              final localId = await _localDishIdByName(item['name']);
              if (localId != null) {
                item = <String, dynamic>{...item, 'id': localId};
              }
            }

            final exists = await _checkIfExists(type, item, executor);

            if (exists) {
              final duplicate = DuplicateItem(
                type: type.name,
                index: index,
                identifier: _getItemIdentifier(type, item),
                action: duplicateHandling.name,
              );
              detailedResults.duplicates.add(duplicate);

              if (duplicateHandling == DuplicateHandling.skip) {
                duplicates++;
                continue;
              }
            }

            await _saveItem(type, item, duplicateHandling, executor);
            processed++;

            processedItems.add(
              ProcessedItem(
                type: type.name,
                index: index,
                identifier: _getItemIdentifier(type, item),
                action: exists ? 'updated' : 'created',
              ),
            );
          } catch (e) {
            // Only a row's own constraint violation is a row error; anything
            // else (disk full, I/O) must fail and roll back the transaction.
            if (executor != null && _isFatalDatabaseError(e)) rethrow;
            errorCount++;
            detailedResults.addProcessingError(
              ProcessingError(
                type: type.name,
                index: index,
                error: e.toString(),
                item: item.toString(),
              ),
            );
            if (errors.length < ImportDetailedResults.maxErrorsPerSection) {
              errors.add(
                'Error processing ${type.name} item at index $index: $e',
              );
            }
            skipped++;
          }
        }
      }

      // Ingredient rows are plain statements: commit the section once
      // instead of once per row. Dishes already save in one transaction each.
      if (type == DataType.ingredients) {
        final db = await DatabaseService.instance.database;
        await db.transaction(processItems);
      } else {
        await processItems(null);
      }
      detailedResults.processedItems.addAll(processedItems);

      detailedResults.summary[type.name] = TypeSummary(
        total: items.length,
        processed: processed,
        duplicates: duplicates,
        skipped: skipped,
        errors: errorCount,
      );

      return ImportExportResult(
        success: errorCount == 0,
        message: 'Processed $processed ${type.name} items',
        itemsProcessed: processed,
        duplicatesFound: duplicates,
        errors: errors,
      );
    } catch (e) {
      debugPrint('❌ Error importing ${type.name}: ${_logError(e)}');
      return ImportExportResult(
        success: false,
        message: 'Failed to import ${type.name}: $e',
        errorCode: ImportExportErrorCode.importFailed,
        itemsProcessed: 0,
        duplicatesFound: 0,
        errors: [e.toString()],
      );
    }
  }

  List<dynamic> _extractDishesFromData(Map<String, dynamic> data) {
    // _extractDishesFromData: Analyzing import data structure
    // Available top-level keys: ${data.keys.toList()}

    // Check if it's the new format first
    if (data.containsKey('dishes') && data['dishes'] is List) {
      final dishes =
          data['dishes']
              as List<
                dynamic
              >; // Found dishes array with ${dishes.length} items (new format)
      return dishes;
    }

    // Check if it's a single dish (old format)
    if (data.containsKey('name') && data.containsKey('calories')) {
      // Found single dish data (old format)
      return [_convertOldDishFormat(data)];
    }

    // Check if it's the old React Native export format with table data
    if (data.containsKey('dishes') && data['dishes'] is Map) {
      final dishesTable = data['dishes'] as Map<String, dynamic>;
      // Found dishes table, keys: ${dishesTable.keys.toList()}

      if (dishesTable.containsKey('data') && dishesTable['data'] is List) {
        final dishes = <Map<String, dynamic>>[];
        final dishRows = dishesTable['data'] as List<dynamic>;
        // Found ${dishRows.length} dish rows in table format

        for (final row in dishRows) {
          if (row is Map<String, dynamic>) {
            dishes.add(_convertOldDishFormat(row));
          }
        }

        // Also handle ingredients if they exist
        if (data.containsKey('ingredients') && data['ingredients'] is Map) {
          final ingredientsTable = data['ingredients'] as Map<String, dynamic>;
          if (ingredientsTable.containsKey('data') &&
              ingredientsTable['data'] is List) {
            final ingredientRows =
                ingredientsTable['data']
                    as List<
                      dynamic
                    >; // Found ${ingredientRows.length} ingredient rows, attaching to dishes
            _attachIngredientsTooDishes(dishes, ingredientRows);
          }
        }

        // Returning ${dishes.length} converted dishes
        return dishes;
      }
    }

    debugPrint('❌ No dishes found in data structure');
    debugPrint('❌ Data keys: ${data.keys.toList()}');
    return [];
  }

  List<dynamic> _extractMealLogsFromData(Map<String, dynamic> data) {
    // Check new format first
    if (data.containsKey('mealLogs') && data['mealLogs'] is List) {
      return data['mealLogs'] as List<dynamic>;
    }

    // Check old format (dishLogs)
    if (data.containsKey('dishLogs')) {
      if (data['dishLogs'] is List) {
        return (data['dishLogs'] as List<dynamic>)
            .map((log) => _convertOldMealLogFormat(log))
            .toList();
      } else if (data['dishLogs'] is Map) {
        final dishLogsTable = data['dishLogs'] as Map<String, dynamic>;
        if (dishLogsTable.containsKey('data') &&
            dishLogsTable['data'] is List) {
          return (dishLogsTable['data'] as List<dynamic>)
              .map((log) => _convertOldMealLogFormat(log))
              .toList();
        }
      }
    }

    // Check old React Native table format
    if (data.containsKey('dish_logs') && data['dish_logs'] is Map) {
      final dishLogsTable = data['dish_logs'] as Map<String, dynamic>;
      if (dishLogsTable.containsKey('data') && dishLogsTable['data'] is List) {
        return (dishLogsTable['data'] as List<dynamic>)
            .map((log) => _convertOldMealLogFormat(log))
            .toList();
      }
    }

    return [];
  }

  /// Converts an old meal log format to the new format
  Map<String, dynamic> _convertOldMealLogFormat(dynamic oldLog) {
    if (oldLog is! Map<String, dynamic>) return {};

    // Attempt to map old keys to new keys
    return {
      'id': oldLog['id'] ?? _generateId(),
      'userId': oldLog['userId'] ?? oldLog['user_id'] ?? 'default_user',
      'dishId': oldLog['dishId'] ?? oldLog['dish_id'] ?? '',
      'servingSize':
          _safeParseDouble(oldLog['servingSize'] ?? oldLog['serving_size']) ??
          1.0,
      'mealType': oldLog['mealType'] ?? oldLog['meal_type'] ?? 'lunch',
      'loggedAt':
          oldLog['loggedAt'] ??
          oldLog['logged_at'] ??
          DateTime.now().toIso8601String(),
    };
  }

  List<dynamic> _extractUserProfilesFromData(Map<String, dynamic> data) {
    // Check new format first
    if (data.containsKey('userProfiles') && data['userProfiles'] is List) {
      return data['userProfiles'] as List<dynamic>;
    }

    // Check old format (singular)
    if (data.containsKey('userProfile')) {
      return [_convertOldUserProfileFormat(data['userProfile'])];
    }

    // Check old React Native table format
    if (data.containsKey('user_profile') && data['user_profile'] is Map) {
      final userProfileTable = data['user_profile'] as Map<String, dynamic>;
      if (userProfileTable.containsKey('data') &&
          userProfileTable['data'] is List) {
        final profiles = userProfileTable['data'] as List<dynamic>;
        return profiles
            .map((profile) => _convertOldUserProfileFormat(profile))
            .toList();
      }
    }

    return [];
  }

  Map<String, dynamic> _convertOldUserProfileFormat(dynamic oldProfile) {
    if (oldProfile is! Map<String, dynamic>) return {};

    final weight = _safeParseDouble(oldProfile['weight']) ?? 70.0;
    final now = DateTime.now().toIso8601String();
    String timestamp(dynamic value) =>
        value is String && DateTime.tryParse(value) != null ? value : now;
    final metric = _safeParseBool(
      oldProfile['useMetricSystem'] ?? oldProfile['use_metric_system'],
    );

    return {
      'id': oldProfile['id']?.toString() ?? _generateId(),
      'name': oldProfile['name']?.toString() ?? 'User',
      'email':
          oldProfile['email']?.toString() ?? 'imported.user@platepal.local',
      'age': _legacyAge(oldProfile['age'] ?? oldProfile['dateOfBirth']) ?? 25,
      'gender': oldProfile['gender']?.toString() ?? 'other',
      'height': _safeParseDouble(oldProfile['height']) ?? 170.0,
      'weight': weight,
      'activityLevel': _snakeCase(
        oldProfile['activityLevel'] ??
            oldProfile['activity_level'] ??
            'sedentary',
      ),
      'preferredUnit': metric == false ? 'imperial' : 'metric',
      'createdAt': timestamp(
        oldProfile['createdAt'] ?? oldProfile['created_at'],
      ),
      'updatedAt': timestamp(
        oldProfile['updatedAt'] ?? oldProfile['updated_at'],
      ),
      'goals': {
        'goal': _snakeCase(
          oldProfile['fitnessGoal'] ??
              oldProfile['fitness_goal'] ??
              'maintain_weight',
        ),
        'targetWeight':
            _safeParseDouble(
              oldProfile['targetWeight'] ?? oldProfile['target_weight'],
            ) ??
            weight,
        'targetCalories':
            _safeParseDouble(oldProfile['dailyCalorieTarget']) ?? 2000.0,
        'targetProtein':
            _safeParseDouble(oldProfile['dailyProteinTarget']) ?? 150.0,
        'targetCarbs':
            _safeParseDouble(oldProfile['dailyCarbsTarget']) ?? 250.0,
        'targetFat': _safeParseDouble(oldProfile['dailyFatTarget']) ?? 65.0,
        'targetFiber': _safeParseDouble(oldProfile['dailyFiberTarget']) ?? 25.0,
      },
    };
  }

  /// Legacy files hold either an age or an ISO date of birth.
  int? _legacyAge(dynamic value) {
    final birth = value is String ? DateTime.tryParse(value) : null;
    if (birth == null) return _safeParseInt(value);
    final now = DateTime.now();
    final hadBirthday =
        now.month > birth.month ||
        (now.month == birth.month && now.day >= birth.day);
    final age = now.year - birth.year - (hadBirthday ? 0 : 1);
    return age >= 0 && age <= 150 ? age : null;
  }

  /// `moderatelyActive` -> `moderately_active`; snake_case stays as is.
  String _snakeCase(dynamic value) => value.toString().replaceAllMapped(
    RegExp('[A-Z]'),
    (m) => '_${m[0]!.toLowerCase()}',
  );

  Map<String, dynamic> _convertOldDishFormat(Map<String, dynamic> oldDish) {
    return {
      // Left null when missing so a same-named local dish can be matched.
      'id': oldDish['id']?.toString(),
      'name': oldDish['name'] ?? 'Imported Dish',
      'description': oldDish['description'] ?? '',
      'imageUrl': oldDish['imageUri'] ?? oldDish['image_url'] ?? '',
      'category': oldDish['category'] ?? 'other',
      'isFavorite':
          _safeParseBool(oldDish['isFavorite'] ?? oldDish['is_favorite']) ??
          false,
      'createdAt':
          oldDish['createdAt'] ??
          oldDish['created_at'] ??
          DateTime.now().toIso8601String(),
      'updatedAt':
          oldDish['updatedAt'] ??
          oldDish['updated_at'] ??
          DateTime.now().toIso8601String(),
      'nutrition': {
        'calories': _safeParseDouble(oldDish['calories']) ?? 0.0,
        'protein': _safeParseDouble(oldDish['protein']) ?? 0.0,
        'carbs': _safeParseDouble(oldDish['carbs']) ?? 0.0,
        'fat': _safeParseDouble(oldDish['fat']) ?? 0.0,
        'fiber': _safeParseDouble(oldDish['fiber']) ?? 0.0,
      },
      'ingredients': oldDish['ingredients'] ?? [],
      'tags': _convertTags(oldDish['tags']),
      'defaultMealType':
          oldDish['defaultMealType'] ?? oldDish['default_meal_type'] ?? 'snack',
    };
  }

  void _attachIngredientsTooDishes(
    List<Map<String, dynamic>> dishes,
    List<dynamic> ingredientRows,
  ) {
    // Group ingredients by dishId
    final ingredientsByDish = <String, List<Map<String, dynamic>>>{};

    for (final row in ingredientRows) {
      if (row is Map<String, dynamic>) {
        final dishId = (row['dishId'] ?? row['dish_id'])?.toString();
        if (dishId != null) {
          ingredientsByDish.putIfAbsent(dishId, () => []).add({
            'id': row['id'] ?? _generateId(),
            'name': row['name'] ?? 'Unknown Ingredient',
            'quantity': _safeParseDouble(row['quantity']) ?? 0.0,
            'unit': row['unit'] ?? 'g',
            'calories': _safeParseDouble(row['calories']) ?? 0.0,
            'protein': _safeParseDouble(row['protein']) ?? 0.0,
            'carbs': _safeParseDouble(row['carbs']) ?? 0.0,
            'fat': _safeParseDouble(row['fat']) ?? 0.0,
            'fiber': _safeParseDouble(row['fiber']) ?? 0.0,
            'caloriesPer100': _safeParseDouble(row['caloriesPer100']) ?? 0.0,
            'proteinPer100': _safeParseDouble(row['proteinPer100']) ?? 0.0,
            'carbsPer100': _safeParseDouble(row['carbsPer100']) ?? 0.0,
            'fatPer100': _safeParseDouble(row['fatPer100']) ?? 0.0,
            'fiberPer100': _safeParseDouble(row['fiberPer100']) ?? 0.0,
            // Explicitly ignore sodium and sugar - they are no longer tracked
          });
        }
      }
    }

    // Attach ingredients to dishes
    for (final dish in dishes) {
      final dishId = dish['id'];
      if (dishId != null && ingredientsByDish.containsKey(dishId)) {
        dish['ingredients'] = ingredientsByDish[dishId];
      }
    }
  }

  // Safe parsing helper methods

  /// Error description for logs. Messages are left out: DB and parse errors
  /// can echo the imported values.
  static String _logError(Object e) =>
      e is DatabaseException
          ? 'DatabaseException(${e.getResultCode()})'
          : e.runtimeType.toString();

  static bool _isFatalDatabaseError(Object e) =>
      e is DatabaseException &&
      !(e.isUniqueConstraintError() || e.isNotNullConstraintError());

  double? _safeParseDouble(dynamic value) {
    if (value == null) return null;

    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();

    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return null;
      }
    }

    return null;
  }

  int? _safeParseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      try {
        return int.parse(value);
      } catch (e) {
        try {
          return double.parse(value).round();
        } catch (e) {
          return null;
        }
      }
    }
    return null;
  }

  bool? _safeParseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return null;
  }

  List<ValidationError> _validateItem(DataType type, dynamic item, int index) {
    final errors = <ValidationError>[];

    if (item is! Map<String, dynamic>) {
      errors.add(
        ValidationError(
          field: 'structure',
          error: 'Item must be a JSON object',
          value: item.toString(),
          itemIndex: index,
        ),
      );
      return errors;
    }

    final map = item;

    switch (type) {
      case DataType.dishes:
        if (!map.containsKey('name') ||
            map['name'] == null ||
            map['name'].toString().trim().isEmpty) {
          errors.add(
            ValidationError(
              field: 'name',
              error: 'Dish name is required',
              value: map['name']?.toString() ?? '',
              itemIndex: index,
            ),
          );
        }

        // Validate nutrition data structure
        if (map.containsKey('nutrition') && map['nutrition'] is Map) {
          final nutrition = map['nutrition'] as Map<String, dynamic>;
          final requiredNutrients = ['calories', 'protein', 'carbs', 'fat'];

          for (final nutrient in requiredNutrients) {
            if (nutrition.containsKey(nutrient)) {
              final value = _safeParseDouble(nutrition[nutrient]);
              if (value == null) {
                errors.add(
                  ValidationError(
                    field: 'nutrition.$nutrient',
                    error: '$nutrient must be a valid number',
                    value: nutrition[nutrient]?.toString() ?? '',
                    itemIndex: index,
                  ),
                );
              }
            }
          }
        } else {
          // Check old format
          if (map.containsKey('calories')) {
            final calories = _safeParseDouble(map['calories']);
            if (calories == null) {
              errors.add(
                ValidationError(
                  field: 'calories',
                  error: 'Calories must be a valid number',
                  value: map['calories']?.toString() ?? '',
                  itemIndex: index,
                ),
              );
            }
          }
        }
        break;
      case DataType.userProfiles:
        // Email validation - if missing, we'll add a default one
        if (map.containsKey('email') &&
            map['email'] != null &&
            map['email'].toString().trim().isNotEmpty) {
          final email = map['email'].toString();
          if (!email.contains('@')) {
            errors.add(
              ValidationError(
                field: 'email',
                error: 'Invalid email format',
                value: email,
                itemIndex: index,
              ),
            );
          }
        }
        // Don't add error for missing email, we'll handle it in conversion
        break;
      case DataType.mealLogs:
        if (!map.containsKey('dishId') ||
            map['dishId'] == null ||
            map['dishId'].toString().trim().isEmpty) {
          errors.add(
            ValidationError(
              field: 'dishId',
              error: 'Dish ID is required for meal logs',
              value: map['dishId']?.toString() ?? '',
              itemIndex: index,
            ),
          );
        }
        break;
      case DataType.ingredients:
        for (final field in const ['id', 'name']) {
          final value = map[field];
          if (value is! String || value.trim().isEmpty) {
            errors.add(
              ValidationError(
                field: field,
                error: 'Ingredient $field is required',
                value: value?.toString() ?? '',
                itemIndex: index,
              ),
            );
          }
        }
        final nutrition = map['nutrition'];
        if (nutrition is Map<String, dynamic>) {
          for (final nutrient in const [
            'calories',
            'protein',
            'carbs',
            'fat',
          ]) {
            if (nutrition[nutrient] is! num) {
              errors.add(
                ValidationError(
                  field: 'nutrition.$nutrient',
                  error: '$nutrient must be a number',
                  value: nutrition[nutrient]?.toString() ?? '',
                  itemIndex: index,
                ),
              );
            }
          }
        } else if (nutrition != null) {
          errors.add(
            ValidationError(
              field: 'nutrition',
              error: 'Nutrition must be an object',
              value: nutrition.toString(),
              itemIndex: index,
            ),
          );
        }
        break;
      default:
        break;
    }

    return errors;
  }

  Future<bool> _checkIfExists(
    DataType type,
    dynamic item, [
    DatabaseExecutor? executor,
  ]) async {
    if (item is! Map<String, dynamic>) return false;

    switch (type) {
      case DataType.dishes:
        final id = item['id']?.toString();
        if (id != null) {
          final dish = await _dishService.getDishById(id);
          return dish != null;
        }

        // Check by name if no ID
        final name = item['name'] as String?;
        if (name != null) {
          final dishes = await _dishService.getAllDishes();
          return dishes.any(
            (dish) => dish.name.toLowerCase() == name.toLowerCase(),
          );
        }
        return false;
      case DataType.userProfiles:
        final id = item['id']?.toString();
        if (id != null) {
          final profile = await _userProfileService.getUserProfile(id);
          return profile != null;
        }
        return false;
      case DataType.ingredients:
        final id = item['id'] as String?;
        if (id != null) {
          final db = executor ?? await DatabaseService.instance.database;
          final results = await db.query(
            'ingredients',
            where: 'id = ?',
            whereArgs: [id],
          );
          return results.isNotEmpty;
        }
        return false;
      case DataType.fitnessGoals:
        final id = item['id'] as int?;
        final userId = item['userId'] as String?;
        if (id != null) {
          final db = await DatabaseService.instance.database;
          final results = await db.query(
            'fitness_goals',
            where: 'id = ?',
            whereArgs: [id],
          );
          return results.isNotEmpty;
        } else if (userId != null) {
          // Check if user has any fitness goals
          final db = await DatabaseService.instance.database;
          final results = await db.query(
            'fitness_goals',
            where: 'user_id = ?',
            whereArgs: [userId],
          );
          return results.isNotEmpty;
        }
        return false;
      case DataType.mealLogs:
      case DataType.waterLogs:
      case DataType.restDays:
      case DataType.mealPlans:
      case DataType.allData:
        return false;
    }
  }

  /// ID of the local dish with this name (case-insensitive), if any.
  Future<String?> _localDishIdByName(dynamic name) async {
    if (name is! String) return null;
    final lower = name.toLowerCase();
    final dishes = await _dishService.getAllDishes();
    for (final dish in dishes) {
      if (dish.name.toLowerCase() == lower) return dish.id;
    }
    return null;
  }

  /// Save an item to the database based on its type
  Future<void> _saveItem(
    DataType type,
    dynamic item,
    DuplicateHandling duplicateHandling, [
    DatabaseExecutor? executor,
  ]) async {
    switch (type) {
      case DataType.dishes:
        await _saveDishItem(item as Map<String, dynamic>, duplicateHandling);
        break;
      case DataType.mealLogs:
        // Meal logs are handled separately in _processMealLogs
        throw Exception(
          'Meal logs should be processed through _processMealLogs method',
        );
      case DataType.userProfiles:
        await _saveUserProfileItem(
          item as Map<String, dynamic>,
          duplicateHandling,
        );
        break;
      case DataType.ingredients:
        await _saveIngredientItem(
          item as Map<String, dynamic>,
          duplicateHandling,
          executor,
        );
        break;
      case DataType.fitnessGoals:
        await _saveFitnessGoalItem(
          item as Map<String, dynamic>,
          duplicateHandling,
        );
        break;
      case DataType.waterLogs:
      case DataType.restDays:
        throw Exception('${type.name} are processed as a whole section');
      case DataType.mealPlans:
        throw Exception(
          'Meal plans should be processed through _processMealPlans',
        );
      case DataType.allData:
        throw Exception('allData should not be processed as individual items');
    }
  }

  /// Save a dish item to the database
  Future<void> _saveDishItem(
    Map<String, dynamic> dishData,
    DuplicateHandling duplicateHandling,
  ) async {
    try {
      // Convert the dish data to a Dish object
      var dish = _convertToDishObject(dishData);
      final imageUrl = sanitizeImportedImageUrl(
        dish.imageUrl,
        await _dishImagesPath(),
      );
      if (imageUrl != dish.imageUrl) {
        dish = Dish(
          id: dish.id,
          name: dish.name,
          description: dish.description,
          imageUrl: imageUrl,
          ingredients: dish.ingredients,
          nutrition: dish.nutrition,
          createdAt: dish.createdAt,
          updatedAt: dish.updatedAt,
          isFavorite: dish.isFavorite,
          category: dish.category,
          servings: dish.servings,
        );
      }

      // Check if dish already exists
      final existingDish = await _dishService.getDishById(dish.id);

      if (existingDish != null) {
        switch (duplicateHandling) {
          case DuplicateHandling.skip:
            return;
          case DuplicateHandling.overwrite:
            await _dishService.updateDish(dish);
            break;
          case DuplicateHandling.merge:
            final merged = mergeDish(existingDish, dish);
            if (!identical(merged, existingDish)) {
              await _dishService.updateDish(merged);
            }
            break;
        }
      } else {
        await _dishService.saveDish(dish);
      }
    } catch (e) {
      debugPrint('❌ Error saving dish: ${_logError(e)}');
      rethrow;
    }
  }

  /// Convert import data to a Dish object
  Dish _convertToDishObject(Map<String, dynamic> dishData) {
    try {
      final withId =
          dishData['id'] == null
              ? {...dishData, 'id': _generateId()}
              : dishData;
      // Handle direct Dish JSON format
      if (withId['ingredients'] is List) {
        return Dish.fromJson(withId);
      }

      // Handle old format conversion - convert to new format then create Dish object
      final convertedData = _convertOldDishFormat(withId);
      return Dish.fromJson(convertedData);
    } catch (e) {
      debugPrint('❌ Error converting dish data: ${_logError(e)}');
      rethrow;
    }
  }

  /// Save a user profile item to the database
  Future<void> _saveUserProfileItem(
    Map<String, dynamic> profileData,
    DuplicateHandling duplicateHandling,
  ) async {
    try {
      // Convert to UserProfile object
      final profile = _convertToUserProfileObject(profileData);

      // Check if profile already exists
      final existingProfile = await _userProfileService.getUserProfile(
        profile.id,
      );

      if (existingProfile != null) {
        switch (duplicateHandling) {
          case DuplicateHandling.skip:
            return;
          case DuplicateHandling.overwrite:
            await _userProfileService.saveUserProfile(profile);
            break;
          case DuplicateHandling.merge:
            await _userProfileService.saveUserProfile(
              mergeUserProfile(existingProfile, profile),
            );
            break;
        }
      } else {
        await _userProfileService.saveUserProfile(profile);
      }
    } catch (e) {
      debugPrint('❌ Error saving user profile: ${_logError(e)}');
      rethrow;
    }
  }

  /// Save an ingredient item to the database. Existing rows are already
  /// skipped by the caller for [DuplicateHandling.skip].
  Future<void> _saveIngredientItem(
    Map<String, dynamic> ingredientData,
    DuplicateHandling duplicateHandling, [
    DatabaseExecutor? executor,
  ]) async {
    try {
      final db = executor ?? await DatabaseService.instance.database;
      final id = ingredientData['id'] as String;
      final name = ingredientData['name'] as String;
      final barcode = ingredientData['barcode'] as String?;

      final nutrition =
          ingredientData['nutrition'] is Map<String, dynamic>
              ? ingredientData['nutrition'] as Map<String, dynamic>
              : null;
      final nutritionRow =
          nutrition == null
              ? null
              : {
                'ingredient_id': id,
                'calories': nutrition['calories'],
                'protein': nutrition['protein'],
                'carbs': nutrition['carbs'],
                'fat': nutrition['fat'],
                'fiber': nutrition['fiber'] ?? 0.0,
              };

      if (duplicateHandling == DuplicateHandling.merge) {
        // Keep the local row; only fill a missing barcode and nutrition.
        await db.insert('ingredients', {
          'id': id,
          'name': name,
          'barcode': barcode,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        if (barcode != null && barcode.isNotEmpty) {
          await db.update(
            'ingredients',
            {'barcode': barcode},
            where: "id = ? AND (barcode IS NULL OR barcode = '')",
            whereArgs: [id],
          );
        }
        if (nutritionRow != null) {
          await db.insert(
            'ingredient_nutrition',
            nutritionRow,
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
        return;
      }

      final conflict =
          duplicateHandling == DuplicateHandling.skip
              ? ConflictAlgorithm.ignore
              : ConflictAlgorithm.replace;
      await db.insert('ingredients', {
        'id': id,
        'name': name,
        'barcode': barcode,
      }, conflictAlgorithm: conflict);
      if (nutritionRow != null) {
        await db.insert(
          'ingredient_nutrition',
          nutritionRow,
          conflictAlgorithm: conflict,
        );
      }
    } catch (e) {
      debugPrint('❌ Error saving ingredient: ${_logError(e)}');
      rethrow;
    }
  }

  /// Save a fitness goal item to the database
  Future<void> _saveFitnessGoalItem(
    Map<String, dynamic> goalData,
    DuplicateHandling duplicateHandling,
  ) async {
    try {
      final db = await DatabaseService.instance.database;
      final userId = goalData['userId'] as String;
      final id = goalData['id'] as int?;

      // Check if goal exists
      if (id != null) {
        final existing = await db.query(
          'fitness_goals',
          where: 'id = ?',
          whereArgs: [id],
        );

        // Goals are history rows: merging keeps the existing one.
        if (existing.isNotEmpty &&
            duplicateHandling != DuplicateHandling.overwrite) {
          return;
        }
      }

      // Save fitness goal
      await db.insert(
        'fitness_goals',
        {
          'user_id': userId,
          'goal': goalData['goal'],
          'target_weight': goalData['targetWeight'],
          'target_calories': goalData['targetCalories'],
          'target_protein': goalData['targetProtein'],
          'target_carbs': goalData['targetCarbs'],
          'target_fat': goalData['targetFat'],
          'target_fiber': goalData['targetFiber'] ?? 25.0,
          'created_at':
              goalData['createdAt'] ?? DateTime.now().toIso8601String(),
          'updated_at':
              goalData['updatedAt'] ?? DateTime.now().toIso8601String(),
        },
        conflictAlgorithm:
            duplicateHandling == DuplicateHandling.skip
                ? ConflictAlgorithm.ignore
                : ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('❌ Error saving fitness goal: ${_logError(e)}');
      rethrow;
    }
  }

  /// Convert import data to a UserProfile object
  UserProfile _convertToUserProfileObject(Map<String, dynamic> profileData) {
    try {
      // Handle direct UserProfile JSON format
      if (profileData.containsKey('goals') && profileData['goals'] is Map) {
        return UserProfile.fromJson(profileData);
      }

      // Handle old format conversion
      final convertedData = _convertOldUserProfileFormat(profileData);
      return UserProfile.fromJson(convertedData);
    } catch (e) {
      debugPrint('❌ Error converting user profile data: ${_logError(e)}');
      rethrow;
    }
  }

  CSVParseResult _convertFromCSVWithErrors(String csvContent) {
    final lines = csvContent.split('\n');
    final data = <String, List<dynamic>>{};
    final errors = <ParsingError>[];
    var omittedErrors = 0;
    void addError(ParsingError error) {
      if (errors.length < ImportDetailedResults.maxErrorsPerSection) {
        errors.add(error);
      } else {
        omittedErrors++;
      }
    }

    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      try {
        final commaIndex = line.indexOf(',');
        if (commaIndex == -1) {
          addError(
            ParsingError(
              line: i + 1,
              column: 0,
              error: 'Invalid CSV format: missing comma separator',
              context: [line],
            ),
          );
          continue;
        }

        final type = line.substring(0, commaIndex);
        final jsonData = line.substring(commaIndex + 1);

        // Remove surrounding quotes and unescape internal quotes
        final cleanJson = jsonData
            .substring(1, jsonData.length - 1)
            .replaceAll('""', '"');
        final item = json.decode(cleanJson);

        data.putIfAbsent(type, () => []).add(item);
      } catch (e) {
        addError(
          ParsingError(
            line: i + 1,
            column: 0,
            error: 'JSON parsing error: ${e.toString()}',
            context: [line],
          ),
        );
      }
    }

    return CSVParseResult(
      data: data,
      errors: errors,
      omittedErrors: omittedErrors,
    );
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (DateTime.now().microsecond % 1000).toString();
  }

  List<String> _convertTags(dynamic tags) {
    if (tags == null) return [];

    if (tags is List) {
      return tags.map((tag) => tag.toString()).toList();
    } else if (tags is String) {
      // Handle comma-separated tags
      return tags
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();
    }

    return [];
  }

  /// Weight, height, body fat and calorie history, oldest first.
  Future<List<Map<String, dynamic>>> _getMetricsHistory() async {
    final db = await DatabaseService.instance.database;
    return db.query('user_metrics_history', orderBy: 'recorded_date ASC');
  }

  /// Get all dish logs from dish_logs table
  Future<List<Map<String, dynamic>>> _getAllDishLogs() async {
    final db = await DatabaseService.instance.database;
    return await db.query('dish_logs', orderBy: 'logged_at DESC');
  }

  /// Get all user profiles with their related data
  Future<List<Map<String, dynamic>>> _getAllUserProfiles() async {
    final db = await DatabaseService.instance.database;
    final userMaps = await db.query('user_profiles');
    final userProfiles = <Map<String, dynamic>>[];

    for (final userMap in userMaps) {
      final userId = userMap['id'] as String;

      // Get fitness goals
      final goalsMaps = await db.query(
        'fitness_goals',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
        limit: 1,
      );

      // Get dietary preferences
      final prefMaps = await db.query(
        'dietary_preferences',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
        limit: 1,
      );

      // Build user profile JSON
      final userProfile = <String, dynamic>{
        'id': userMap['id'],
        'name': userMap['name'],
        'email': userMap['email'],
        'age': userMap['age'],
        'gender': userMap['gender'],
        'height': userMap['height'],
        'weight': userMap['weight'],
        'activityLevel': userMap['activity_level'],
        'preferredUnit': userMap['preferred_unit'],
        'createdAt': userMap['created_at'],
        'updatedAt': userMap['updated_at'],
      };

      // Add fitness goals if available
      if (goalsMaps.isNotEmpty) {
        final goalsMap = goalsMaps.first;
        userProfile['goals'] = {
          'goal': goalsMap['goal'],
          'targetWeight': goalsMap['target_weight'],
          'targetCalories': goalsMap['target_calories'],
          'targetProtein': goalsMap['target_protein'],
          'targetCarbs': goalsMap['target_carbs'],
          'targetFat': goalsMap['target_fat'],
          'targetFiber': goalsMap['target_fiber'],
        };
      }

      // Add dietary preferences if available
      if (prefMaps.isNotEmpty) {
        final prefMap = prefMaps.first;
        final prefId = prefMap['id'] as int;

        // Get allergies
        final allergiesMaps = await db.query(
          'allergies',
          where: 'preference_id = ?',
          whereArgs: [prefId],
        );
        final allergies =
            allergiesMaps.map((m) => m['allergy'] as String).toList();

        // Get dislikes
        final dislikesMaps = await db.query(
          'dislikes',
          where: 'preference_id = ?',
          whereArgs: [prefId],
        );
        final dislikes =
            dislikesMaps.map((m) => m['dislike'] as String).toList();

        // Get cuisine preferences
        final cuisineMaps = await db.query(
          'cuisine_preferences',
          where: 'preference_id = ?',
          whereArgs: [prefId],
        );
        final cuisines =
            cuisineMaps.map((m) => m['cuisine'] as String).toList();

        userProfile['preferences'] = {
          'allergies': allergies,
          'dislikes': dislikes,
          'dietType': prefMap['diet_type'],
          'preferOrganic': (prefMap['prefer_organic'] as int) == 1,
          'cuisinePreferences': cuisines,
        };
      }

      userProfiles.add(userProfile);
    }

    return userProfiles;
  }

  /// Get all ingredients with their nutrition info
  Future<List<Map<String, dynamic>>> _getAllIngredients() async {
    final db = await DatabaseService.instance.database;
    final ingredientMaps = await db.query('ingredients');
    final ingredients = <Map<String, dynamic>>[];

    for (final ingMap in ingredientMaps) {
      final ingredientId = ingMap['id'] as String;

      // Get nutrition info for this ingredient
      final nutritionMaps = await db.query(
        'ingredient_nutrition',
        where: 'ingredient_id = ?',
        whereArgs: [ingredientId],
      );

      final ingredient = <String, dynamic>{
        'id': ingMap['id'],
        'name': ingMap['name'],
        'barcode': ingMap['barcode'],
      };

      if (nutritionMaps.isNotEmpty) {
        final nutMap = nutritionMaps.first;
        ingredient['nutrition'] = {
          'calories': nutMap['calories'],
          'protein': nutMap['protein'],
          'carbs': nutMap['carbs'],
          'fat': nutMap['fat'],
          'fiber': nutMap['fiber'],
        };
      }

      ingredients.add(ingredient);
    }

    return ingredients;
  }

  /// Get all fitness goals
  Future<List<Map<String, dynamic>>> _getAllFitnessGoals() async {
    final db = await DatabaseService.instance.database;
    final goalsMaps = await db.query(
      'fitness_goals',
      orderBy: 'created_at DESC',
    );

    return goalsMaps
        .map(
          (map) => {
            'id': map['id'],
            'userId': map['user_id'],
            'goal': map['goal'],
            'targetWeight': map['target_weight'],
            'targetCalories': map['target_calories'],
            'targetProtein': map['target_protein'],
            'targetCarbs': map['target_carbs'],
            'targetFat': map['target_fat'],
            'targetFiber': map['target_fiber'],
            'createdAt': map['created_at'],
            'updatedAt': map['updated_at'],
          },
        )
        .toList();
  }

  /// Create automatic backup of current data
  Future<bool> createBackupBeforeImport() async {
    try {
      final exportData = await _exportDataType(DataType.allData);
      final (backupPath, timestamp) = await _writeBackup(
        await compute(_encodeJsonPretty, exportData),
      );

      // Store backup path in SharedPreferences for "go back" functionality
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_backup_path', backupPath);
      await prefs.setInt('last_backup_timestamp', timestamp);
      await _pruneBackups(File(backupPath).parent, keep: backupPath);
      return true;
    } catch (e) {
      debugPrint('❌ Failed to create backup: ${_logError(e)}');
      return false;
    }
  }

  Future<Directory> _backupDirectory() async {
    if (Platform.isAndroid) {
      final directory = await getExternalStorageDirectory();
      if (directory != null) {
        return Directory('${directory.path}/PlatePal/backups');
      }
    }
    final directory = await getApplicationDocumentsDirectory();
    return Directory('${directory.path}/backups');
  }

  /// Writes [encoded] to a new backup file; returns its path and timestamp.
  Future<(String, int)> _writeBackup(String encoded) async {
    final dir = await _backupDirectory();
    await dir.create(recursive: true);
    var timestamp = DateTime.now().millisecondsSinceEpoch;
    // Two backups in the same millisecond must not overwrite each other.
    while (await File('${dir.path}/platepal_backup_$timestamp.json').exists()) {
      timestamp++;
    }
    final path = '${dir.path}/platepal_backup_$timestamp.json';
    await File(path).writeAsString(encoded);
    return (path, timestamp);
  }

  /// Deletes all but the newest [_backupsToKeep] app backups in [dir],
  /// never [keep].
  Future<void> _pruneBackups(Directory dir, {required String keep}) async {
    try {
      final backups = <(int, File)>[];
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final match = _backupName.firstMatch(entity.uri.pathSegments.last);
        final timestamp = match == null ? null : int.tryParse(match[1]!);
        if (timestamp != null) backups.add((timestamp, entity));
      }
      backups.sort((a, b) => b.$1.compareTo(a.$1));
      for (final (_, file) in backups.skip(_backupsToKeep)) {
        if (file.path != keep) await file.delete();
      }
    } catch (e) {
      debugPrint('⚠️ Could not prune old backups: ${_logError(e)}');
    }
  }

  Future<void> _deleteQuietly(String path) async {
    try {
      await File(path).delete();
    } catch (_) {}
  }

  /// Restore from the last backup (the "ah shit go back" functionality)
  ///
  /// Profiles and dishes are saved through services that open their own
  /// transactions, so clear + import cannot be one transaction. Instead the
  /// current data is snapshotted first and re-imported if the restore fails.
  Future<ImportExportResult> restoreFromLastBackup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastBackupPath = prefs.getString('last_backup_path');

      if (lastBackupPath == null || !await File(lastBackupPath).exists()) {
        return ImportExportResult(
          success: false,
          message: 'No backup found to restore from',
          errorCode: ImportExportErrorCode.restoreBackupMissing,
          itemsProcessed: 0,
          duplicatesFound: 0,
          errors: ['No backup file found'],
        );
      }

      // Read the backup before clearing anything, so a bad file loses nothing.
      final Map<String, dynamic> backup;
      try {
        final decoded = await compute(
          _decodeJson,
          await File(lastBackupPath).readAsString(),
        );
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Backup is not a JSON object');
        }
        backup = decoded;
      } catch (e) {
        return ImportExportResult(
          success: false,
          message: 'Backup file is unreadable: $e',
          errorCode: ImportExportErrorCode.restoreBackupUnreadable,
          itemsProcessed: 0,
          duplicatesFound: 0,
          errors: [e.toString()],
        );
      }

      final String snapshotJson;
      final String snapshotPath;
      try {
        snapshotJson = await compute(
          _encodeJsonPretty,
          await _exportDataType(DataType.allData),
        );
        snapshotPath = (await _writeBackup(snapshotJson)).$1;
      } catch (e) {
        return ImportExportResult(
          success: false,
          message: 'Could not save the current data, nothing was changed: $e',
          errorCode: ImportExportErrorCode.restoreSnapshotFailed,
          itemsProcessed: 0,
          duplicatesFound: 0,
          errors: [e.toString()],
        );
      }

      ImportExportResult result;
      try {
        await _clearAllData();
        result = await importData(
          filePath: lastBackupPath,
          jsonData: backup,
          dataTypes: [DataType.allData],
          duplicateHandling: DuplicateHandling.overwrite,
        );
      } catch (e) {
        result = ImportExportResult(
          success: false,
          message: 'Restore failed: $e',
          errorCode: ImportExportErrorCode.restoreFailed,
          itemsProcessed: 0,
          duplicatesFound: 0,
          errors: [e.toString()],
        );
      }

      if (result.success) {
        // Clear the backup reference since we've restored
        await prefs.remove('last_backup_path');
        await prefs.remove('last_backup_timestamp');
        await _deleteQuietly(snapshotPath);
        return result;
      }

      debugPrint('❌ Restore failed, putting the previous data back');
      ImportExportResult rollback;
      try {
        await _clearAllData();
        rollback = await importData(
          filePath: snapshotPath,
          jsonData:
              await compute(_decodeJson, snapshotJson) as Map<String, dynamic>,
          dataTypes: [DataType.allData],
          duplicateHandling: DuplicateHandling.overwrite,
        );
      } catch (e) {
        rollback = ImportExportResult(
          success: false,
          message: e.toString(),
          errorCode: ImportExportErrorCode.restoreFailed,
          itemsProcessed: 0,
          duplicatesFound: 0,
          errors: [e.toString()],
        );
      }

      if (rollback.success) {
        await _deleteQuietly(snapshotPath);
        return ImportExportResult(
          success: false,
          message:
              'Restore failed, your data was left unchanged: ${result.message}',
          errorCode: ImportExportErrorCode.restoreRolledBack,
          itemsProcessed: 0,
          duplicatesFound: 0,
          errors: result.errors,
          detailedResults: result.detailedResults,
          failedSections: result.failedSections,
        );
      }
      debugPrint('❌ Putting the previous data back failed');
      return ImportExportResult(
        success: false,
        message:
            'Restore failed and the previous data could not be fully put '
            'back. A copy is saved at $snapshotPath',
        errorCode: ImportExportErrorCode.restoreRollbackFailed,
        filePath: snapshotPath,
        itemsProcessed: 0,
        duplicatesFound: 0,
        errors: [...result.errors, ...rollback.errors],
      );
    } catch (e) {
      return ImportExportResult(
        success: false,
        message: 'Failed to restore from backup: $e',
        errorCode: ImportExportErrorCode.restoreFailed,
        itemsProcessed: 0,
        duplicatesFound: 0,
        errors: [e.toString()],
      );
    }
  }

  /// Check if backup exists for "go back" functionality
  Future<bool> hasBackupAvailable() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastBackupPath = prefs.getString('last_backup_path');
      return lastBackupPath != null && await File(lastBackupPath).exists();
    } catch (e) {
      return false;
    }
  }

  /// Get backup info for display
  Future<Map<String, dynamic>?> getBackupInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastBackupPath = prefs.getString('last_backup_path');
      final lastBackupTimestamp = prefs.getInt('last_backup_timestamp');

      if (lastBackupPath != null && lastBackupTimestamp != null) {
        final file = File(lastBackupPath);
        if (await file.exists()) {
          final stat = await file.stat();
          return {
            'path': lastBackupPath,
            'timestamp': lastBackupTimestamp,
            'size': stat.size,
            'date': DateTime.fromMillisecondsSinceEpoch(lastBackupTimestamp),
          };
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Imports the `mealPlans` section. Items are validated one by one; an
  /// existing id is skipped unless [duplicateHandling] overwrites.
  Future<ImportExportResult> _processMealPlans(
    Map<String, dynamic> data,
    DuplicateHandling duplicateHandling,
    ImportDetailedResults detailedResults,
  ) async {
    final raw = data[DataType.mealPlans.name];
    final items = raw is List ? raw : const [];
    final result = await MealPlanService().importItems(
      items,
      overwrite: duplicateHandling != DuplicateHandling.skip,
    );
    final skipped = result.invalid;
    detailedResults.summary[DataType.mealPlans.name] = TypeSummary(
      total: items.length,
      processed: result.imported,
      duplicates:
          duplicateHandling == DuplicateHandling.skip ? result.duplicates : 0,
      skipped: skipped,
      errors: 0,
    );
    return ImportExportResult(
      success: true,
      message: 'Processed ${result.imported} mealPlans items',
      itemsProcessed: result.imported,
      duplicatesFound: result.duplicates,
      errors: const [],
    );
  }

  /// Clear all data from database (for restore functionality)
  Future<void> _clearAllData() async {
    final db = await DatabaseService.instance.database;
    await db.transaction((txn) async {
      // Clear in reverse dependency order
      await txn.delete('dish_logs');
      await txn.delete('meal_logs');
      await txn.delete('water_logs');
      await txn.delete('rest_days');
      await txn.delete(MealPlanService.table);
      await txn.delete('dish_ingredients');
      await txn.delete('dish_nutrition');
      await txn.delete('ingredient_nutrition');
      await txn.delete('dishes');
      await txn.delete('ingredients');
      // Note: Not clearing user profiles, preferences, etc. for safety
    });
  }

  /// Sort data types by dependency order to ensure correct import sequence
  List<DataType> _sortDataTypesByDependency(List<DataType> dataTypes) {
    // Define dependencies: child -> parent (child depends on parent)
    final dependencies = <DataType, List<DataType>>{
      DataType.mealLogs: [DataType.dishes], // meal logs depend on dishes
      // Add more dependencies as needed in the future
    };

    final sorted = <DataType>[];
    final remaining = List<DataType>.from(dataTypes);

    // Keep processing until all types are sorted
    while (remaining.isNotEmpty) {
      bool progressMade = false;

      for (int i = remaining.length - 1; i >= 0; i--) {
        final type = remaining[i];
        final deps = dependencies[type] ?? [];

        // Check if all dependencies are already sorted or not in the list
        final allDepsReady = deps.every(
          (dep) => sorted.contains(dep) || !dataTypes.contains(dep),
        );

        if (allDepsReady) {
          sorted.add(type);
          remaining.removeAt(i);
          progressMade = true;
        }
      }

      // Safety check to prevent infinite loops
      if (!progressMade) {
        debugPrint('⚠️ Circular dependency detected, using fallback order');
        sorted.addAll(remaining);
        break;
      }
    }

    return sorted;
  }

  /// Helper method to get items for a data type (used for progress calculation)
  List<dynamic> _getItemsForDataType(DataType type, Map<String, dynamic> data) {
    switch (type) {
      case DataType.dishes:
        return _extractDishesFromData(data);
      case DataType.mealLogs:
        return _extractMealLogsFromData(data);
      case DataType.userProfiles:
        return _extractUserProfilesFromData(data);
      default:
        final items = data[type.name];
        return items is List ? items : const [];
    }
  }
}

/// Nutrition totals of one log (already scaled by its serving size).
typedef _Nutrients =
    ({double calories, double protein, double carbs, double fat, double fiber});

/// A validated meal log from an import file.
class _ImportedLog {
  final String source;
  final String dishId;
  final String? dishName;
  final DateTime loggedAt;
  final String mealType;
  final double servingSize;
  final _Nutrients? snapshot;
  final String? notes;

  const _ImportedLog({
    required this.source,
    required this.dishId,
    required this.dishName,
    required this.loggedAt,
    required this.mealType,
    required this.servingSize,
    required this.snapshot,
    required this.notes,
  });

  String get key =>
      ImportExportService._logKey(dishId, loggedAt, mealType, servingSize);
}

enum ImportExportErrorCode {
  exportSectionFailed,
  exportFailed,
  importFileMissing,
  importFileTooLarge,
  importInvalidJson,
  importInvalidArchive,
  importUnsupportedFormat,
  importInvalidData,
  importFailed,
  restoreBackupMissing,
  restoreBackupUnreadable,
  restoreSnapshotFailed,
  restoreFailed,
  restoreRolledBack,
  restoreRollbackFailed,
}

class ImportExportResult {
  final bool success;
  final String message;
  final ImportExportErrorCode? errorCode;
  final String? filePath;
  final int itemsProcessed;
  final int duplicatesFound;
  final List<String> errors;
  final ImportDetailedResults? detailedResults;

  /// Rows that were neither imported nor duplicates (invalid or failed).
  final int itemsSkipped;

  /// Sections that could not be read (export) or written (import).
  final List<String> failedSections;

  const ImportExportResult({
    required this.success,
    required this.message,
    this.errorCode,
    this.filePath,
    required this.itemsProcessed,
    required this.duplicatesFound,
    required this.errors,
    this.detailedResults,
    this.itemsSkipped = 0,
    this.failedSections = const [],
  });

  /// Something was imported, but not everything.
  bool get isPartial =>
      itemsProcessed > 0 && (itemsSkipped > 0 || failedSections.isNotEmpty);
}

class ImportDetailedResults {
  FileInfo? _fileInfo;
  final List<ParsingError> parsingErrors;
  final List<ValidationError> validationErrors;
  final List<ProcessingError> processingErrors;
  final List<DuplicateItem> duplicates;
  final List<ProcessedItem> processedItems;
  final Map<String, TypeSummary> summary;

  /// Detailed errors kept per section; further ones are only counted.
  static const int maxErrorsPerSection = 50;

  /// Errors counted but left out of the detailed lists.
  int omittedErrors;
  final Map<String, int> _errorCounts = {};

  ImportDetailedResults({
    FileInfo? fileInfo,
    List<ParsingError>? parsingErrors,
    List<ValidationError>? validationErrors,
    List<ProcessingError>? processingErrors,
    List<DuplicateItem>? duplicates,
    List<ProcessedItem>? processedItems,
    Map<String, TypeSummary>? summary,
    this.omittedErrors = 0,
  }) : _fileInfo = fileInfo,
       parsingErrors = parsingErrors ?? [],
       validationErrors = validationErrors ?? [],
       processingErrors = processingErrors ?? [],
       duplicates = duplicates ?? [],
       processedItems = processedItems ?? [],
       summary = summary ?? {};

  FileInfo? get fileInfo => _fileInfo;

  void setFileInfo(FileInfo info) {
    _fileInfo = info;
  }

  bool _keepError(String section) {
    final count = _errorCounts.update(section, (n) => n + 1, ifAbsent: () => 1);
    if (count <= maxErrorsPerSection) return true;
    omittedErrors++;
    return false;
  }

  void addValidationError(String section, ValidationError error) {
    if (_keepError(section)) validationErrors.add(error);
  }

  void addProcessingError(ProcessingError error) {
    if (_keepError(error.type)) processingErrors.add(error);
  }
}

class FileInfo {
  final String fileName;
  final int fileSize;
  final int totalLines;

  const FileInfo({
    required this.fileName,
    required this.fileSize,
    required this.totalLines,
  });
}

class ParsingError {
  final int line;
  final int column;
  final String error;
  final List<String> context;

  const ParsingError({
    required this.line,
    required this.column,
    required this.error,
    required this.context,
  });
}

class ValidationError {
  final String field;
  final String error;
  final String value;
  final int? itemIndex;

  const ValidationError({
    required this.field,
    required this.error,
    required this.value,
    this.itemIndex,
  });
}

class ProcessingError {
  final String type;
  final int index;
  final String error;
  final String item;

  const ProcessingError({
    required this.type,
    required this.index,
    required this.error,
    required this.item,
  });
}

class DuplicateItem {
  final String type;
  final int index;
  final String identifier;
  final String action;

  const DuplicateItem({
    required this.type,
    required this.index,
    required this.identifier,
    required this.action,
  });
}

class ProcessedItem {
  final String type;
  final int index;
  final String identifier;
  final String action;

  const ProcessedItem({
    required this.type,
    required this.index,
    required this.identifier,
    required this.action,
  });
}

class TypeSummary {
  final int total;
  final int processed;
  final int duplicates;
  final int skipped;
  final int errors;

  const TypeSummary({
    required this.total,
    required this.processed,
    required this.duplicates,
    required this.skipped,
    required this.errors,
  });
}

class CSVParseResult {
  final Map<String, List<dynamic>> data;
  final List<ParsingError> errors;
  final int omittedErrors;

  const CSVParseResult({
    required this.data,
    required this.errors,
    this.omittedErrors = 0,
  });
}

class DataValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;

  const DataValidationResult({
    required this.isValid,
    required this.errors,
    this.warnings = const [],
  });
}

class ImportResult {
  final bool success;
  final int itemsProcessed;
  final int duplicatesFound;
  final List<String> errors;
  final int itemsSkipped;
  final ImportExportErrorCode? errorCode;

  ImportResult({
    required this.success,
    required this.itemsProcessed,
    required this.duplicatesFound,
    required this.errors,
    this.itemsSkipped = 0,
    this.errorCode,
  });
}
