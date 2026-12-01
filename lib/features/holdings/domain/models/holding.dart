import 'package:decimal/decimal.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';

/// Immutable equity holding entity.
class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePrice,
  });

  final String symbol;
  final int quantity;
  final Decimal averagePrice;

  Decimal get investedValue =>
      DecimalUtils.round(Decimal.fromInt(quantity) * averagePrice);

  Decimal currentValue(Decimal ltp) =>
      DecimalUtils.round(Decimal.fromInt(quantity) * ltp);

  Decimal pnl(Decimal ltp) =>
      DecimalUtils.round(currentValue(ltp) - investedValue);

  Decimal pnlPercent(Decimal ltp) => DecimalUtils.percentageChange(
    current: currentValue(ltp),
    base: investedValue,
  );

  Holding copyWith({
    String? symbol,
    int? quantity,
    Decimal? averagePrice,
  }) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      averagePrice: averagePrice ?? this.averagePrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'averagePrice': averagePrice.toString(),
    };
  }

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      averagePrice: DecimalUtils.tryParse(json['averagePrice'] as String?),
    );
  }
}
