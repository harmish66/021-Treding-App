import 'package:decimal/decimal.dart';

/// Formats percentage changes consistently across the app.
abstract final class PercentageFormatter {
  /// Formats e.g. `1.45` -> `+1.45%`, `-0.8` -> `-0.80%`, `0` -> `0.00%`.
  static String formatSigned(Decimal value) {
    final rounded = value.round(scale: 2);
    final str = rounded.toStringAsFixed(2);
    if (rounded > Decimal.zero) {
      return '+$str%';
    }
    return '$str%';
  }

  /// Formats without a leading `+` sign.
  static String format(Decimal value) {
    final rounded = value.round(scale: 2);
    return '${rounded.toStringAsFixed(2)}%';
  }
}
