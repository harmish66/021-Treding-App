import 'package:decimal/decimal.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';

enum OrderSide { buy, sell }

enum OrderStatus { executed, rejected }

enum TradingProduct {
  delivery('Delivery'),
  intraday('Intraday'),
  fno('F&O');

  const TradingProduct(this.label);
  final String label;
}

enum OrderType {
  market('Market'),
  limit('Limit'),
  stopLoss('SL');

  const OrderType(this.label);
  final String label;
}

enum OrderValidity {
  day('DAY'),
  ioc('IOC');

  const OrderValidity(this.label);
  final String label;
}

enum FnoInstrument {
  futures('Futures'),
  callOption('Call (CE)'),
  putOption('Put (PE)');

  const FnoInstrument(this.label);
  final String label;
}

/// Immutable simulated order record.
class TradeOrder {
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.totalValue,
    required this.timestamp,
    this.status = OrderStatus.executed,
    this.productTag = 'Delivery',
    this.orderTypeTag = 'Market',
    this.contractLabel,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Decimal executionPrice;
  final Decimal totalValue;
  final DateTime timestamp;
  final OrderStatus status;
  final String productTag;
  final String orderTypeTag;
  final String? contractLabel;

  String get displaySymbol => contractLabel ?? symbol;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'side': side.name,
      'quantity': quantity,
      'executionPrice': executionPrice.toString(),
      'totalValue': totalValue.toString(),
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'productTag': productTag,
      'orderTypeTag': orderTypeTag,
      if (contractLabel != null) 'contractLabel': contractLabel,
    };
  }

  factory TradeOrder.fromJson(Map<String, dynamic> json) {
    final sideRaw = json['side'] as String?;
    final statusRaw = json['status'] as String?;
    return TradeOrder(
      id: json['id'] as String? ?? '',
      symbol: json['symbol'] as String? ?? '',
      side: sideRaw == 'sell' ? OrderSide.sell : OrderSide.buy,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      executionPrice: DecimalUtils.tryParse(json['executionPrice'] as String?),
      totalValue: DecimalUtils.tryParse(json['totalValue'] as String?),
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      status: statusRaw == 'rejected'
          ? OrderStatus.rejected
          : OrderStatus.executed,
      productTag: json['productTag'] as String? ?? 'Delivery',
      orderTypeTag: json['orderTypeTag'] as String? ?? 'Market',
      contractLabel: json['contractLabel'] as String?,
    );
  }
}
