import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared preference-backed number display configuration.
class NumberFormatSettings {
  static const String _preferenceKey = 'number_format_use_persian_digits';
  static final ValueNotifier<bool> usePersianDigits = ValueNotifier<bool>(false);
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    usePersianDigits.value = prefs.getBool(_preferenceKey) ?? false;
    _loaded = true;
  }

  static Future<void> setPersianDigits(bool value) async {
    usePersianDigits.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_preferenceKey, value);
  }
}

const String _persianDigits = '۰۱۲۳۴۵۶۷۸۹';
const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';
const String _latinDigits = '0123456789';

String formatDigits(String value) {
  if (!NumberFormatSettings.usePersianDigits.value) return value;
  final out = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    final latinIndex = _latinDigits.indexOf(char);
    final arabicIndex = _arabicDigits.indexOf(char);
    if (latinIndex >= 0) {
      out.write(_persianDigits[latinIndex]);
    } else if (arabicIndex >= 0) {
      out.write(_persianDigits[arabicIndex]);
    } else {
      out.write(char);
    }
  }
  return out.toString();
}

String localizeDigits(String value) => formatDigits(value);

String normalizeNumberInput(String value) {
  var normalized = value.trim();
  for (var i = 0; i < 10; i++) {
    normalized = normalized.replaceAll(_persianDigits[i], _latinDigits[i]);
    normalized = normalized.replaceAll(_arabicDigits[i], _latinDigits[i]);
  }
  return normalized
      .replaceAll('٬', '')
      .replaceAll('،', '.')
      .replaceAll('٫', '.')
      .replaceAll(RegExp(r'[^0-9+\\-.]'), '');
}

String formatInteger(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),
    (match) => ',',
  );
  return formatDigits('${negative ? '-' : ''}$grouped');
}

String formatNumber(
  num value, {
  int decimals = 2,
  bool trimTrailingZeros = true,
}) {
  final safeDecimals = decimals.clamp(0, 12).toInt();
  final fixed = value.abs().toStringAsFixed(safeDecimals);
  final parts = fixed.split('.');
  final integerPart = parts.first.replaceAllMapped(
    RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),
    (match) => ',',
  );
  var fraction = parts.length > 1 ? parts[1] : '';
  if (trimTrailingZeros) fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
  final sign = value < 0 ? '-' : '';
  final result = fraction.isEmpty ? '$sign$integerPart' : '$sign$integerPart.$fraction';
  return formatDigits(result);
}
