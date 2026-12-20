import 'package:intl/intl.dart';

/// Water amounts are stored in ml; profiles set to imperial see US fl oz.
enum WaterUnit {
  ml,
  flOz;

  static const double mlPerFlOz = 29.5735;

  static WaterUnit fromPreferredUnit(String? preferredUnit) =>
      preferredUnit == 'imperial' ? WaterUnit.flOz : WaterUnit.ml;

  /// [ml] in this unit (fl oz with one decimal below 10, else whole),
  /// with [locale]'s digit grouping and decimal mark.
  String format(int ml, {String? locale}) {
    switch (this) {
      case WaterUnit.ml:
        return '${NumberFormat.decimalPattern(locale).format(ml)} ml';
      case WaterUnit.flOz:
        final oz = ml / mlPerFlOz;
        final pattern =
            NumberFormat.decimalPattern(locale)
              ..maximumFractionDigits = oz < 10 ? 1 : 0
              ..minimumFractionDigits = 0;
        return '${pattern.format(oz)} fl oz';
    }
  }

  String get label => this == WaterUnit.ml ? 'ml' : 'fl oz';

  /// A typed amount in this unit as ml, or null when not a positive number.
  int? toMl(double value) {
    if (!value.isFinite || value <= 0) return null;
    return switch (this) {
      WaterUnit.ml => value.round(),
      WaterUnit.flOz => (value * mlPerFlOz).round(),
    };
  }

  /// [ml] as an editable number in this unit.
  String editValue(int ml) => switch (this) {
    WaterUnit.ml => '$ml',
    WaterUnit.flOz => _trim((ml / mlPerFlOz).toStringAsFixed(1)),
  };

  static String _trim(String s) =>
      s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}
