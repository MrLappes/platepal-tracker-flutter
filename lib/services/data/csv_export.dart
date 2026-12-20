import 'dart:convert';

import 'package:archive/archive.dart';

/// Spreadsheet export: one CSV file per entity, zipped.
///
/// Files are UTF-8 with a byte order mark (so Excel picks the encoding),
/// comma separated, CRLF terminated and quoted per RFC 4180. Numbers use a
/// decimal point and dates are ISO 8601. Free text that a spreadsheet would
/// read as a formula gets a leading apostrophe; [parseCsvFiles] removes it.
const String csvDishesFile = 'dishes.csv';
const String csvDishIngredientsFile = 'dish_ingredients.csv';
const String csvIngredientsFile = 'ingredients.csv';
const String csvMealLogsFile = 'meal_logs.csv';
const String csvProfileFile = 'profile.csv';
const String csvGoalsFile = 'fitness_goals.csv';
const String csvMetricsFile = 'weight_history.csv';
const String csvWaterFile = 'water_logs.csv';
const String csvRestDaysFile = 'rest_days.csv';
const String csvMealPlansFile = 'meal_plan_items.csv';

const String _bom = '\uFEFF';
const int _maxCsvCells = 5000000;

/// Files [parseCsvFiles] can read back. The others are for analysis only.
const Set<String> csvImportableFiles = {
  csvDishesFile,
  csvDishIngredientsFile,
  csvIngredientsFile,
  csvMealLogsFile,
};

String _cell(Object? value, {bool text = false}) {
  if (value == null) return '';
  var s = value is bool ? (value ? '1' : '0') : value.toString();
  if (text && s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(RegExp('[",\r\n]'))) s = '"${s.replaceAll('"', '""')}"';
  return s;
}

/// RFC 4180 document with a header row, CRLF line ends and a leading BOM.
/// [textColumns] are the header names whose values are free text.
String encodeCsv(
  List<String> header,
  Iterable<List<Object?>> rows, {
  Set<String> textColumns = const {},
}) {
  final buffer =
      StringBuffer(_bom)
        ..write(header.map(_cell).join(','))
        ..write('\r\n');
  final isText = [for (final h in header) textColumns.contains(h)];
  for (final row in rows) {
    buffer
      ..write(
        [
          for (var i = 0; i < row.length; i++) _cell(row[i], text: isText[i]),
        ].join(','),
      )
      ..write('\r\n');
  }
  return buffer.toString();
}

/// Parses RFC 4180 CSV (BOM, quotes, embedded line breaks, LF or CRLF).
List<List<String>> decodeCsv(String input) {
  var s = input.startsWith(_bom) ? input.substring(1) : input;
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var cells = 0;
  var pending = false;

  void endField() {
    row.add(field.toString());
    field.clear();
    pending = true;
    if (++cells > _maxCsvCells) {
      throw const FormatException('CSV file too large');
    }
  }

  void endRow() {
    endField();
    if (!(row.length == 1 && row.first.isEmpty)) rows.add(row);
    row = <String>[];
    pending = false;
  }

  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < s.length && s[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(c);
      }
    } else if (c == '"' && field.isEmpty) {
      inQuotes = true;
      pending = true;
    } else if (c == ',') {
      endField();
    } else if (c == '\r') {
      if (i + 1 < s.length && s[i + 1] == '\n') i++;
      endRow();
    } else if (c == '\n') {
      endRow();
    } else {
      field.write(c);
      pending = true;
    }
  }
  if (inQuotes) throw const FormatException('Unterminated quoted CSV field');
  if (pending || field.isNotEmpty) endRow();
  return rows;
}

List<Map<String, String>> _records(String csv) {
  final rows = decodeCsv(csv);
  if (rows.isEmpty) return const [];
  final header = rows.first;
  return [
    for (final row in rows.skip(1))
      {
        for (var i = 0; i < header.length; i++)
          header[i]: i < row.length ? row[i] : '',
      },
  ];
}

String? _text(String? v) {
  if (v == null || v.isEmpty) return null;
  if (v.length > 1 && v[0] == "'" && '=+-@\t\r'.contains(v[1])) {
    return v.substring(1);
  }
  return v;
}

num? _num(String? v) => v == null || v.isEmpty ? null : num.tryParse(v);

Map<String, dynamic>? _asMap(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : null;

const _nutrients = ['calories', 'protein', 'carbs', 'fat', 'fiber'];
const _nutrientsFull = [..._nutrients, 'sugar', 'sodium'];

List<Object?> _nutritionCells(Map<String, dynamic>? n, List<String> keys) => [
  for (final k in keys) n?[k],
];

String _datePart(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}

String _timePart(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}

/// CSV text per file name for the sections present in [data] (the export
/// map, same shape as the JSON export). [metricsHistory] holds rows of the
/// `user_metrics_history` table.
Map<String, String> buildCsvFiles(
  Map<String, dynamic> data, {
  List<Map<String, dynamic>> metricsHistory = const [],
}) {
  final files = <String, String>{};
  List<Map<String, dynamic>> list(String key) => [
    for (final e in (data[key] as List? ?? const []))
      if (_asMap(e) case final m?) m,
  ];

  if (data['dishes'] is List) {
    final dishes = list('dishes');
    files[csvDishesFile] = encodeCsv(
      [
        'id',
        'name',
        'description',
        'category',
        'servings',
        'is_favorite',
        ..._nutrientsFull,
        'image_url',
        'created_at',
        'updated_at',
      ],
      [
        for (final d in dishes)
          [
            d['id'],
            d['name'],
            d['description'],
            d['category'],
            d['servings'],
            d['isFavorite'] == true,
            ..._nutritionCells(_asMap(d['nutrition']), _nutrientsFull),
            d['imageUrl'],
            d['createdAt'],
            d['updatedAt'],
          ],
      ],
      textColumns: {'name', 'description', 'category', 'image_url'},
    );
    files[csvDishIngredientsFile] = encodeCsv(
      [
        'dish_id',
        'dish_name',
        'position',
        'ingredient_id',
        'ingredient_name',
        'amount',
        'unit',
        'barcode',
        ..._nutrientsFull,
      ],
      [
        for (final d in dishes)
          for (final (i, ing)
              in [
                for (final e in (d['ingredients'] as List? ?? const []))
                  if (_asMap(e) case final m?) m,
              ].indexed)
            [
              d['id'],
              d['name'],
              i + 1,
              ing['id'],
              ing['name'],
              ing['amount'],
              ing['unit'],
              ing['barcode'],
              ..._nutritionCells(_asMap(ing['nutrition']), _nutrientsFull),
            ],
      ],
      textColumns: {'dish_name', 'ingredient_name', 'unit'},
    );
  }

  if (data['ingredients'] is List) {
    files[csvIngredientsFile] = encodeCsv(
      ['id', 'name', 'barcode', ..._nutrients],
      [
        for (final i in list('ingredients'))
          [
            i['id'],
            i['name'],
            i['barcode'],
            ..._nutritionCells(_asMap(i['nutrition']), _nutrients),
          ],
      ],
      textColumns: {'name'},
    );
  }

  if (data['mealLogs'] is List) {
    files[csvMealLogsFile] = encodeCsv(
      [
        'id',
        'date',
        'time',
        'meal_type',
        'dish_id',
        'dish_name',
        'servings',
        ..._nutrients,
        'notes',
        'logged_at',
      ],
      [
        for (final l in list('mealLogs'))
          [
            l['id'],
            _datePart('${l['loggedAt']}'),
            _timePart('${l['loggedAt']}'),
            l['mealType'],
            l['dishId'],
            l['dishName'],
            l['servingSize'],
            for (final k in _nutrients) l[k],
            l['notes'],
            l['loggedAt'],
          ],
      ],
      textColumns: {'dish_name', 'notes'},
    );
  }

  if (data['userProfiles'] is List) {
    files[csvProfileFile] = encodeCsv(
      [
        'id',
        'name',
        'age',
        'gender',
        'height_cm',
        'weight_kg',
        'activity_level',
        'goal',
        'target_weight_kg',
        'target_calories',
        'target_protein_g',
        'target_carbs_g',
        'target_fat_g',
        'target_fiber_g',
      ],
      [
        for (final p in list('userProfiles'))
          [
            p['id'],
            p['name'],
            p['age'],
            p['gender'],
            p['height'],
            p['weight'],
            p['activityLevel'],
            _asMap(p['goals'])?['goal'],
            _asMap(p['goals'])?['targetWeight'],
            _asMap(p['goals'])?['targetCalories'],
            _asMap(p['goals'])?['targetProtein'],
            _asMap(p['goals'])?['targetCarbs'],
            _asMap(p['goals'])?['targetFat'],
            _asMap(p['goals'])?['targetFiber'],
          ],
      ],
      textColumns: {'name'},
    );
    files[csvMetricsFile] = encodeCsv(
      [
        'date',
        'user_id',
        'weight_kg',
        'height_cm',
        'body_fat_percent',
        'daily_calories',
      ],
      [
        for (final m in metricsHistory)
          [
            m['recorded_date'],
            m['user_id'],
            m['weight'],
            m['height'],
            m['body_fat'],
            m['daily_calories'],
          ],
      ],
    );
  }

  if (data['waterLogs'] is List) {
    files[csvWaterFile] = encodeCsv(
      ['id', 'logged_at', 'amount_ml', 'updated_at'],
      [
        for (final w in list('waterLogs'))
          [w['id'], w['loggedAt'], w['amountMl'], w['updatedAt']],
      ],
    );
  }

  if (data['restDays'] is List) {
    files[csvRestDaysFile] = encodeCsv(
      ['day'],
      [
        for (final d in (data['restDays'] as List)) [d],
      ],
    );
  }

  if (data['mealPlans'] is List) {
    files[csvMealPlansFile] = encodeCsv(
      [
        'id',
        'date',
        'meal_type',
        'position',
        'dish_id',
        'name',
        'servings',
        ..._nutrients,
        'notes',
        'source',
        'logged_log_id',
        'created_at',
        'updated_at',
      ],
      [
        for (final m in list('mealPlans'))
          [
            m['id'],
            m['date'],
            m['mealType'],
            m['position'],
            m['dishId'],
            m['name'],
            m['servings'],
            ..._nutritionCells(_asMap(m['nutritionPerServing']), _nutrients),
            m['notes'],
            m['source'],
            m['loggedLogId'],
            m['createdAt'],
            m['updatedAt'],
          ],
      ],
      textColumns: {'name', 'notes'},
    );
  }

  if (data['fitnessGoals'] is List) {
    files[csvGoalsFile] = encodeCsv(
      [
        'id',
        'user_id',
        'goal',
        'target_weight_kg',
        'target_calories',
        'target_protein_g',
        'target_carbs_g',
        'target_fat_g',
        'target_fiber_g',
        'created_at',
        'updated_at',
      ],
      [
        for (final g in list('fitnessGoals'))
          [
            g['id'],
            g['userId'],
            g['goal'],
            g['targetWeight'],
            g['targetCalories'],
            g['targetProtein'],
            g['targetCarbs'],
            g['targetFat'],
            g['targetFiber'],
            g['createdAt'],
            g['updatedAt'],
          ],
      ],
    );
  }
  return files;
}

/// ZIP with [files] as UTF-8 entries.
List<int> encodeCsvArchive(Map<String, String> files) {
  final archive = Archive();
  for (final MapEntry(key: name, value: text) in files.entries) {
    final bytes = utf8.encode(text);
    archive.add(ArchiveFile(name, bytes.length, bytes));
  }
  return ZipEncoder().encode(archive);
}

/// Whether [archive] is a spreadsheet export rather than a full backup.
bool isCsvArchive(Archive archive) =>
    archive.files.any((f) => f.isFile && csvImportableFiles.contains(f.name));

/// Reads the importable CSV files of [archive] into the JSON export shape.
Map<String, dynamic> readCsvArchive(
  Archive archive, {
  int maxBytes = 50 << 20,
}) {
  final files = <String, String>{};
  for (final f in archive.files) {
    if (!f.isFile || !csvImportableFiles.contains(f.name)) continue;
    if (f.size > maxBytes) throw const FormatException('CSV file too large');
    final bytes = f.readBytes();
    if (bytes == null || bytes.length > maxBytes) {
      throw const FormatException('CSV file too large');
    }
    files[f.name] = utf8.decode(bytes, allowMalformed: true);
  }
  return parseCsvFiles(files);
}

NutritionMap _nutritionFrom(Map<String, String> r, List<String> keys) {
  final out = <String, dynamic>{};
  var any = false;
  for (final k in keys) {
    final v = _num(r[k]);
    if (v != null) any = true;
    out[k] = v ?? 0;
  }
  return (map: out, any: any);
}

typedef NutritionMap = ({Map<String, dynamic> map, bool any});

/// Rebuilds the JSON export shape (`dishes`, `ingredients`, `mealLogs`) from
/// CSV file contents keyed by file name. Throws [FormatException] on
/// malformed CSV.
Map<String, dynamic> parseCsvFiles(Map<String, String> files) {
  final out = <String, dynamic>{};

  final dishText = files[csvDishesFile];
  if (dishText != null) {
    final byDish = <String, List<Map<String, dynamic>>>{};
    final ingText = files[csvDishIngredientsFile];
    if (ingText != null) {
      final recs = _records(ingText);
      recs.sort(
        (a, b) =>
            (_num(a['position']) ?? 0).compareTo(_num(b['position']) ?? 0),
      );
      for (final r in recs) {
        final n = _nutritionFrom(r, _nutrientsFull);
        byDish.putIfAbsent(r['dish_id'] ?? '', () => []).add({
          'id': r['ingredient_id'] ?? '',
          'name': _text(r['ingredient_name']) ?? '',
          'amount': _num(r['amount']) ?? 0,
          'unit': _text(r['unit']) ?? '',
          'barcode': _text(r['barcode']),
          'nutrition': n.any ? n.map : null,
        });
      }
    }
    out['dishes'] = [
      for (final r in _records(dishText))
        {
          'id': r['id'],
          'name': _text(r['name']),
          'description': _text(r['description']),
          'category': _text(r['category']),
          'servings': _num(r['servings']) ?? 1,
          'isFavorite': r['is_favorite'] == '1',
          'imageUrl': _text(r['image_url']),
          'nutrition': _nutritionFrom(r, _nutrientsFull).map,
          'ingredients': byDish[r['id']] ?? <Map<String, dynamic>>[],
          'createdAt': r['created_at'],
          'updatedAt': r['updated_at'],
        },
    ];
  }

  final ingredientText = files[csvIngredientsFile];
  if (ingredientText != null) {
    out['ingredients'] = [
      for (final r in _records(ingredientText))
        {
          'id': r['id'],
          'name': _text(r['name']),
          'barcode': _text(r['barcode']),
          if (_nutritionFrom(r, _nutrients) case (
            :final map,
            :final any,
          ) when any)
            'nutrition': map,
        },
    ];
  }

  final logText = files[csvMealLogsFile];
  if (logText != null) {
    out['mealLogs'] = [
      for (final r in _records(logText))
        {
          'id': r['id'],
          'dishId': r['dish_id'],
          'dishName': _text(r['dish_name']),
          'servingSize': _num(r['servings']),
          'mealType': r['meal_type'],
          'loggedAt': r['logged_at'],
          for (final k in _nutrients) k: _num(r[k]),
          'notes': _text(r['notes']),
          'source': 'dish_logs',
        },
    ];
  }
  return out;
}
