import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../../services/data/import_export_service.dart';
import 'package:platepal_tracker/themes/app_icons.dart';
import 'package:platepal_tracker/widgets/brand/tilli_snack_bar.dart';

class ExportDataScreen extends StatefulWidget {
  const ExportDataScreen({super.key});

  @override
  State<ExportDataScreen> createState() => _ExportDataScreenState();
}

class _ExportDataScreenState extends State<ExportDataScreen> {
  final ImportExportService _importExportService = ImportExportService();

  bool _isExporting = false;
  final Set<DataType> _selectedDataTypes = {DataType.dishes, DataType.mealLogs};
  ExportFormat _selectedFormat = ExportFormat.json;
  String? _lastExportPath;
  String? _lastError;
  ImportExportResult? _lastResults;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context).screensMenuExportData.toUpperCase()} //',
        ),
      ),
      body: _isExporting ? _buildLoadingView() : _buildExportForm(),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(strokeWidth: 3),
          const SizedBox(height: 24),
          Text(
            AppLocalizations.of(
              context,
            ).screensSettingsExportDataExportProgress,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).screensSettingsExportDataPreparing,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_lastResults != null) ...[
            _buildResultsCard(),
            const SizedBox(height: 16),
          ],
          if (_lastError != null) ...[
            _buildErrorCard(),
            const SizedBox(height: 16),
          ],
          _buildExportPreviewCard(),
          const SizedBox(height: 16),
          _buildDataTypeSelectionCard(),
          const SizedBox(height: 16),
          _buildFormatSelectionCard(),
          const SizedBox(height: 24),
          _buildExportButton(),
        ],
      ),
    );
  }

  Widget _buildExportPreviewCard() {
    final selectedCount = _selectedDataTypes.length;
    final formatName = switch (_selectedFormat) {
      ExportFormat.json => 'JSON',
      ExportFormat.csv => 'CSV',
      ExportFormat.zip => 'ZIP',
    };

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.eye, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).screensSettingsExportDataPreview,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        AppIcons.document,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).screensSettingsExportDataFormatLabel(formatName),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        AppIcons.folder,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).screensSettingsExportDataTypesSelected(selectedCount),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        AppIcons.clock,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context).screensSettingsExportDataReady,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTypeSelectionCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.checklist, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(
                    context,
                  ).screensSettingsExportDataSelectDataToExport,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDataTypeCheckbox(
              DataType.dishes,
              AppIcons.cutlery,
              Colors.orange,
            ),
            _buildDataTypeCheckbox(
              DataType.mealLogs,
              AppIcons.history,
              Colors.green,
            ),
            _buildDataTypeCheckbox(
              DataType.userProfiles,
              AppIcons.person,
              Colors.blue,
            ),
            _buildDataTypeCheckbox(
              DataType.ingredients,
              AppIcons.plate,
              Colors.purple,
            ),
            _buildDataTypeCheckbox(
              DataType.supplements,
              AppIcons.pill,
              Colors.teal,
            ),
            _buildDataTypeCheckbox(
              DataType.fitnessGoals,
              AppIcons.dumbbell,
              Colors.red,
            ),
            _buildDataTypeCheckbox(
              DataType.waterLogs,
              AppIcons.glass,
              Colors.lightBlue,
            ),
            const Divider(height: 24),
            _buildDataTypeCheckbox(
              DataType.allData,
              AppIcons.selectAll,
              Colors.deepPurple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTypeCheckbox(DataType dataType, IconData icon, Color color) {
    String title;
    String subtitle;

    switch (dataType) {
      case DataType.dishes:
        title = AppLocalizations.of(context).screensSettingsExportDataDishes;
        subtitle = AppLocalizations.of(context).screensSettingsExportDataDishesDescription;
        break;
      case DataType.mealLogs:
        title = AppLocalizations.of(context).screensSettingsExportDataMealLogs;
        subtitle = AppLocalizations.of(context).screensSettingsExportDataMealLogsDescription;
        break;
      case DataType.userProfiles:
        title =
            AppLocalizations.of(context).screensSettingsExportDataUserProfiles;
        subtitle = AppLocalizations.of(context).screensSettingsExportDataUserProfilesDescription;
        break;
      case DataType.ingredients:
        title =
            AppLocalizations.of(context).componentsChatMessageBubbleIngredients;
        subtitle = AppLocalizations.of(context).screensSettingsExportDataIngredientsDescription;
        break;
      case DataType.supplements:
        title =
            AppLocalizations.of(context).screensSettingsExportDataSupplements;
        subtitle = AppLocalizations.of(context).screensSettingsExportDataSupplementsDescription;
        break;
      case DataType.fitnessGoals:
        title =
            AppLocalizations.of(
              context,
            ).screensSettingsExportDataNutritionGoalsData;
        subtitle = AppLocalizations.of(context).screensSettingsExportDataFitnessGoalsDescription;
        break;
      case DataType.waterLogs:
        title = AppLocalizations.of(context).screensHabitsDataWater;
        subtitle = AppLocalizations.of(context).screensHabitsDataWaterDescription;
        break;
      case DataType.restDays:
        title = AppLocalizations.of(context).screensHabitsDataRestDays;
        subtitle = AppLocalizations.of(context).screensHabitsDataRestDaysDescription;
        break;
      case DataType.allData:
        title = AppLocalizations.of(context).screensSettingsExportDataAllData;
        subtitle = AppLocalizations.of(context).screensSettingsExportDataAllDataDescription;
        break;
    }

    return CheckboxListTile(
      value: _selectedDataTypes.contains(dataType),
      onChanged: (bool? value) {
        setState(() {
          if (value == true) {
            if (dataType == DataType.allData) {
              _selectedDataTypes.clear();
              _selectedDataTypes.add(DataType.allData);
            } else {
              _selectedDataTypes.remove(DataType.allData);
              _selectedDataTypes.add(dataType);
            }
          } else {
            _selectedDataTypes.remove(dataType);
          }
        });
      },
      secondary: Icon(icon, color: color),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      controlAffinity: ListTileControlAffinity.trailing,
    );
  }

  Widget _buildFormatSelectionCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.document, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).screensSettingsExportDataFormatTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            RadioGroup<ExportFormat>(
              groupValue: _selectedFormat,
              onChanged: (value) {
                if (value != null) setState(() => _selectedFormat = value);
              },
              child: Column(
                children: [
                  RadioListTile<ExportFormat>(
                    title: Text(
                      AppLocalizations.of(
                        context,
                      ).screensSettingsExportDataExportAsJson,
                    ),
                    subtitle: Text(
                      AppLocalizations.of(context).screensSettingsExportDataJsonDescription,
                    ),
                    value: ExportFormat.json,
                    secondary: const Icon(AppIcons.code, color: Colors.blue),
                  ),
                  RadioListTile<ExportFormat>(
                    title: Text(
                      AppLocalizations.of(
                        context,
                      ).screensSettingsExportDataExportAsCsv,
                    ),
                    subtitle: Text(
                      AppLocalizations.of(context).screensSettingsExportDataCsvDescription,
                    ),
                    value: ExportFormat.csv,
                    secondary: const Icon(
                      AppIcons.table,
                      color: Colors.green,
                    ),
                  ),
                  RadioListTile<ExportFormat>(
                    title: Text(
                      AppLocalizations.of(
                        context,
                      ).screensSettingsExportDataExportAsZip,
                    ),
                    subtitle: Text(
                      AppLocalizations.of(
                        context,
                      ).screensSettingsExportDataZipDescription,
                    ),
                    value: ExportFormat.zip,
                    secondary: const Icon(
                      AppIcons.archive,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      elevation: 2,
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AppIcons.errorCircle,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).screensSettingsExportDataError,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _lastError!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    if (_lastResults == null) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AppIcons.checkCircleFilled,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context).screensSettingsExportDataResults,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_lastExportPath != null) ...[
              Row(
                children: [
                  Icon(
                    AppIcons.document,
                    size: 16,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).screensSettingsExportDataFileLabel(
                        _lastExportPath!.split('/').last,
                      ),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    AppIcons.folder,
                    size: 16,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).screensSettingsExportDataLocationLabel(_lastExportPath!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(
                    context,
                  ).screensSettingsExportDataItemsExported,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${_lastResults!.itemsProcessed}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareExportedFile(),
                    icon: const Icon(AppIcons.share),
                    label: Text(
                      AppLocalizations.of(context).screensSettingsExportDataShare,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          Theme.of(context).colorScheme.onPrimaryContainer,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showExportLocationDialog(),
                    icon: const Icon(AppIcons.folder),
                    label: Text(
                      AppLocalizations.of(
                        context,
                      ).screensSettingsExportDataShowFileLocation,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          Theme.of(context).colorScheme.onPrimaryContainer,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportButton() {
    final canExport = _selectedDataTypes.isNotEmpty;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: canExport ? _exportData : null,
        icon: const Icon(AppIcons.upload),
        label: Text(
          AppLocalizations.of(context).screensMenuExportData,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              Theme.of(context).colorScheme.surfaceContainerHighest,
          disabledForegroundColor:
              Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  void _showExportLocationDialog() {
    if (_lastExportPath == null) return;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              AppLocalizations.of(context).screensSettingsExportDataLocationTitle,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(
                    context,
                  ).screensSettingsExportDataLocationDescription,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: SelectableText(
                    _lastExportPath!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  MaterialLocalizations.of(context).closeButtonLabel,
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _shareExportedFile() async {
    final localizations = AppLocalizations.of(context);
    if (_lastExportPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.screensSettingsExportDataNoFileToShare),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      final file = File(_lastExportPath!);
      if (await file.exists()) {
        final fileName = _lastExportPath!.split('/').last;
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(_lastExportPath!)],
            text: localizations.screensSettingsExportDataShareText(fileName),
            subject: localizations.screensSettingsExportDataShareSubject,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.screensSettingsExportDataFileNotFound),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('ExportDataScreen: Sharing failed (${e.runtimeType})');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.screensSettingsExportDataShareProblem),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _exportData() async {
    setState(() {
      _isExporting = true;
      _lastError = null;
      _lastExportPath = null;
      _lastResults = null;
    });

    try {
      final result = await _importExportService.exportData(
        dataTypes: _selectedDataTypes.toList(),
        format: _selectedFormat,
      );

      if (mounted) {
        setState(() {
          _isExporting = false;
          _lastResults = result.success ? result : null;
          if (result.success) {
            _lastExportPath = result.filePath;

            ScaffoldMessenger.of(context).showSnackBar(
              tilliSnackBar(
                AppLocalizations.of(
                  context,
                ).screensSettingsExportDataExportedItemsCount(
                  result.itemsProcessed,
                ),
              ),
            );
          } else {
            _lastError = result.errorCode == ImportExportErrorCode.exportSectionFailed
                ? AppLocalizations.of(context).screensSettingsExportDataSectionFailed
                : AppLocalizations.of(context).screensSettingsExportDataWriteFailed;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        debugPrint('ExportDataScreen: Export failed (${e.runtimeType})');
        setState(() {
          _isExporting = false;
          _lastError = AppLocalizations.of(context).screensSettingsExportDataWriteFailed;
        });
      }
    }
  }
}
