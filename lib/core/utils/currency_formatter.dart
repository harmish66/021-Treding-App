import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:trading_021/core/constants/app_constants.dart';

/// Formats [Decimal] monetary values using Indian numbering (lakhs/crores).
abstract final class CurrencyFormatter {
  static final NumberFormat _indianFormat = NumberFormat.currency(
    locale: AppConstants.defaultLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  static final NumberFormat _compactIndianFormat = NumberFormat.currency(
    locale: AppConstants.defaultLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );

  /// Formats e.g. `123456.78` -> `₹1,23,456.78`.
  static String format(Decimal value) {
    final doubleVal = value.toDouble();
    return _indianFormat.format(doubleVal);
  }

  /// Formats with explicit +/- sign, e.g. `+₹1,234.50` or `-₹1,234.50`.
  static String formatSigned(Decimal value) {
    if (value > Decimal.zero) {
      return '+${format(value)}';
    }
    if (value < Decimal.zero) {
      return '-${format(value.abs())}';
    }
    return format(Decimal.zero);
  }

  /// Formats without decimals for compact summary chips when appropriate.
  static String formatWhole(Decimal value) {
    return _compactIndianFormat.format(value.toDouble());
  }
}
