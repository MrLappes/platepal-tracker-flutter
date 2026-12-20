import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

double? parseLocalizedDouble(String input) {
  final value = double.tryParse(input.trim().replaceAll(',', '.'));
  return value?.isFinite == true ? value : null;
}

/// Formats [value] for display with the decimal separator of [locale].
String formatDecimal(num value, String locale, {int fractionDigits = 1}) =>
    (NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: fractionDigits,
    )..turnOffGrouping()).format(value);

/// Whole number for display with the locale's thousands separator (de 2.000,
/// en 2,000). Use [formatDecimal] for text the user edits.
String formatCount(num value, String locale) =>
    NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 0,
    ).format(value);

/// Formats [value] with up to two decimals and no trailing zeros.
String formatAmount(num value, String locale) =>
    NumberFormat('0.##', locale).format(value);

final TextInputFormatter decimalInputFormatter =
    TextInputFormatter.withFunction(
      (oldValue, newValue) =>
          RegExp(r'^\d*(?:[.,]\d*)?$').hasMatch(newValue.text)
              ? newValue
              : oldValue,
    );
