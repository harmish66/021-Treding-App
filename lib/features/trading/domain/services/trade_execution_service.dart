import 'package:decimal/decimal.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/features/holdings/domain/models/holding.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';

sealed class TradeExecutionResult {
  const TradeExecutionResult();
}

class TradeExecutionSuccess extends TradeExecutionResult {
  const TradeExecutionSuccess({
    required this.order,
    required this.updatedWalletBalance,
    required this.updatedHoldings,
    required this.updatedOrders,
  });

  final TradeOrder order;
  final Decimal updatedWalletBalance;
  final Map<String, Holding> updatedHoldings;
  final List<TradeOrder> updatedOrders;
}

class TradeExecutionFailure extends TradeExecutionResult {
  const TradeExecutionFailure(this.message);

  final String message;
}

/// Pure transactional domain service for executing Buy and Sell orders.
/// Supports Equity (Delivery/Intraday) and F&O contract orders atomically.
abstract final class TradeExecutionService {
  static TradeExecutionResult execute({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Decimal executionPrice,
    required Decimal currentWalletBalance,
    required Map<String, Holding> currentHoldings,
    required List<TradeOrder> currentOrders,
    String productTag = 'Delivery',
    String orderTypeTag = 'Market',
    String? contractLabel,
    bool isFno = false,
    DateTime? now,
  }) {
    if (StockConstants.findBySymbol(symbol) == null) {
      return TradeExecutionFailure('Unknown stock symbol: $symbol');
    }
    if (quantity <= 0) {
      return const TradeExecutionFailure('Quantity must be at least 1 share');
    }
    if (executionPrice <= Decimal.zero) {
      return const TradeExecutionFailure('Invalid execution price');
    }

    final orderValue = DecimalUtils.orderValue(
      quantity: quantity,
      price: executionPrice,
    );
    final timestamp = now ?? DateTime.now();
    final updatedHoldings = Map<String, Holding>.from(currentHoldings);
    late final Decimal nextWallet;

    if (isFno) {
      // F&O orders validate margin/premium against wallet balance and record
      // the derivative contract order without modifying equity holdings.
      if (orderValue > currentWalletBalance) {
        return TradeExecutionFailure(
          'Insufficient wallet margin. Required ${CurrencyFormatter.format(orderValue)}, available ${CurrencyFormatter.format(currentWalletBalance)}.',
        );
      }
      nextWallet = side == OrderSide.buy
          ? DecimalUtils.round(currentWalletBalance - orderValue)
          : DecimalUtils.round(currentWalletBalance + orderValue);
    } else {
      switch (side) {
        case OrderSide.buy:
          if (orderValue > currentWalletBalance) {
            return TradeExecutionFailure(
              'Insufficient wallet balance. Required ${CurrencyFormatter.format(orderValue)}, available ${CurrencyFormatter.format(currentWalletBalance)}.',
            );
          }
          nextWallet = DecimalUtils.round(currentWalletBalance - orderValue);
          final existing = updatedHoldings[symbol];
          if (existing == null) {
            updatedHoldings[symbol] = Holding(
              symbol: symbol,
              quantity: quantity,
              averagePrice: executionPrice,
            );
          } else {
            final nextQty = existing.quantity + quantity;
            final nextAvg = DecimalUtils.weightedAveragePrice(
              existingQty: existing.quantity,
              existingAvgPrice: existing.averagePrice,
              buyQty: quantity,
              buyPrice: executionPrice,
            );
            updatedHoldings[symbol] = Holding(
              symbol: symbol,
              quantity: nextQty,
              averagePrice: nextAvg,
            );
          }

        case OrderSide.sell:
          final existing = updatedHoldings[symbol];
          final availableQty = existing?.quantity ?? 0;
          if (existing == null || availableQty < quantity) {
            return TradeExecutionFailure(
              'Insufficient holdings for $symbol. Available: $availableQty shares.',
            );
          }
          nextWallet = DecimalUtils.round(currentWalletBalance + orderValue);
          final remainingQty = availableQty - quantity;
          if (remainingQty == 0) {
            updatedHoldings.remove(symbol);
          } else {
            updatedHoldings[symbol] = existing.copyWith(quantity: remainingQty);
          }
      }
    }

    final order = TradeOrder(
      id: 'ORD_${timestamp.microsecondsSinceEpoch}',
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPrice: executionPrice,
      totalValue: orderValue,
      timestamp: timestamp,
      productTag: productTag,
      orderTypeTag: orderTypeTag,
      contractLabel: contractLabel,
    );

    final nextOrders = List<TradeOrder>.unmodifiable([
      order,
      ...currentOrders,
    ]);

    return TradeExecutionSuccess(
      order: order,
      updatedWalletBalance: nextWallet,
      updatedHoldings: Map<String, Holding>.unmodifiable(updatedHoldings),
      updatedOrders: nextOrders,
    );
  }
}
