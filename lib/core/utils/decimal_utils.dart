import 'package:decimal/decimal.dart';

/// Decimal-safe financial arithmetic utilities.
/// All monetary and quantity calculations use [Decimal] to avoid
/// IEEE 754 floating-point precision errors.
abstract final class DecimalUtils {
  static final Decimal zero = Decimal.zero;
  static final Decimal hundred = Decimal.fromInt(100);

  /// Safely parses a string into a [Decimal], returning [fallback] on error.
  static Decimal tryParse(String? raw, {Decimal? fallback}) {
    if (raw == null || raw.trim().isEmpty) {
      return fallback ?? zero;
    }
    return Decimal.tryParse(raw.trim()) ?? (fallback ?? zero);
  }

  /// Rounds a [Decimal] to [scale] decimal places (default 2 for INR paise).
  static Decimal round(Decimal value, {int scale = 2}) {
    return value.round(scale: scale);
  }

  /// Computes order value = quantity * price, rounded to 2 decimal places.
  static Decimal orderValue({
    required int quantity,
    required Decimal price,
  }) {
    if (quantity <= 0) return zero;
    return round(Decimal.fromInt(quantity) * price);
  }

  /// Computes percentage change: ((current - base) / base) * 100.
  /// Returns 0 if [base] <= 0.
  static Decimal percentageChange({
    required Decimal current,
    required Decimal base,
  }) {
    if (base <= zero) return zero;
    final diff = current - base;
    final ratio = (diff / base).toDecimal(scaleOnInfinitePrecision: 8);
    return round(ratio * hundred, scale: 2);
  }

  /// Computes quantity-weighted average purchase price after a Buy transaction:
  /// ((existingQty * existingAvg) + (buyQty * buyPrice)) / (existingQty + buyQty).
  static Decimal weightedAveragePrice({
    required int existingQty,
    required Decimal existingAvgPrice,
    required int buyQty,
    required Decimal buyPrice,
  }) {
    final totalQty = existingQty + buyQty;
    if (totalQty <= 0) return zero;
    final existingCost = Decimal.fromInt(existingQty) * existingAvgPrice;
    final newCost = Decimal.fromInt(buyQty) * buyPrice;
    final totalCost = existingCost + newCost;
    final avg = (totalCost / Decimal.fromInt(totalQty)).toDecimal(
      scaleOnInfinitePrecision: 6,
    );
    return round(avg, scale: 2);
  }
}
