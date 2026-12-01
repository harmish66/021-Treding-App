import 'package:decimal/decimal.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';

enum TickDirection { up, down, none }

/// Immutable live quote snapshot for a single stock.
class StockQuote {
  const StockQuote({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.ltp,
    required this.previousClose,
    required this.previousTickPrice,
    required this.dayHigh,
    required this.dayLow,
    required this.updatedAt,
  });

  final String symbol;
  final String companyName;
  final String sector;
  final Decimal ltp;
  final Decimal previousClose;
  final Decimal previousTickPrice;
  final Decimal dayHigh;
  final Decimal dayLow;
  final DateTime updatedAt;

  Decimal get change => DecimalUtils.round(ltp - previousClose);

  Decimal get changePercent =>
      DecimalUtils.percentageChange(current: ltp, base: previousClose);

  bool get isGain => change > Decimal.zero;
  bool get isLoss => change < Decimal.zero;

  TickDirection get tickDirection {
    if (ltp > previousTickPrice) return TickDirection.up;
    if (ltp < previousTickPrice) return TickDirection.down;
    return TickDirection.none;
  }

  StockQuote copyWith({
    Decimal? ltp,
    Decimal? previousTickPrice,
    Decimal? dayHigh,
    Decimal? dayLow,
    DateTime? updatedAt,
  }) {
    return StockQuote(
      symbol: symbol,
      companyName: companyName,
      sector: sector,
      ltp: ltp ?? this.ltp,
      previousClose: previousClose,
      previousTickPrice: previousTickPrice ?? this.previousTickPrice,
      dayHigh: dayHigh ?? this.dayHigh,
      dayLow: dayLow ?? this.dayLow,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
