import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/features/holdings/domain/models/holding.dart';
import 'package:trading_021/features/trading/data/trading_repository_impl.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';
import 'package:trading_021/features/trading/domain/repositories/trading_repository.dart';
import 'package:trading_021/features/trading/domain/services/trade_execution_service.dart';

final tradingRepositoryProvider = Provider<TradingRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return TradingRepositoryImpl(storage);
});

class TradingState {
  const TradingState({
    required this.walletBalance,
    required this.holdings,
    required this.orders,
    this.isSubmitting = false,
  });

  final Decimal walletBalance;
  final Map<String, Holding> holdings;
  final List<TradeOrder> orders;
  final bool isSubmitting;

  Holding? holdingFor(String symbol) => holdings[symbol];

  TradingState copyWith({
    Decimal? walletBalance,
    Map<String, Holding>? holdings,
    List<TradeOrder>? orders,
    bool? isSubmitting,
  }) {
    return TradingState(
      walletBalance: walletBalance ?? this.walletBalance,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

final tradingProvider = NotifierProvider<TradingNotifier, TradingState>(
  TradingNotifier.new,
);

class TradingNotifier extends Notifier<TradingState> {
  @override
  TradingState build() {
    final repo = ref.watch(tradingRepositoryProvider);
    return TradingState(
      walletBalance: repo.loadWalletBalance(),
      holdings: repo.loadHoldings(),
      orders: repo.loadOrders(),
    );
  }

  TradingRepository get _repo => ref.read(tradingRepositoryProvider);

  /// Executes a market, limit, or F&O order using the latest LTP (or custom
  /// limit/contract price) at the exact moment of submission.
  Future<TradeExecutionResult> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    Decimal? overridePrice,
    String productTag = 'Delivery',
    String orderTypeTag = 'Market',
    String? contractLabel,
    bool isFno = false,
  }) async {
    if (state.isSubmitting) {
      return const TradeExecutionFailure('Order submission already in progress');
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final marketService = ref.read(marketDataServiceProvider);
      final latestQuote = marketService.getQuote(symbol);
      final execPrice = overridePrice ?? latestQuote.ltp;

      final result = TradeExecutionService.execute(
        symbol: symbol,
        side: side,
        quantity: quantity,
        executionPrice: execPrice,
        currentWalletBalance: state.walletBalance,
        currentHoldings: state.holdings,
        currentOrders: state.orders,
        productTag: productTag,
        orderTypeTag: orderTypeTag,
        contractLabel: contractLabel,
        isFno: isFno,
      );

      if (result is TradeExecutionSuccess) {
        await Future.wait([
          _repo.saveWalletBalance(result.updatedWalletBalance),
          _repo.saveHoldings(result.updatedHoldings),
          _repo.saveOrders(result.updatedOrders),
        ]);
        state = TradingState(
          walletBalance: result.updatedWalletBalance,
          holdings: result.updatedHoldings,
          orders: result.updatedOrders,
          isSubmitting: false,
        );
      } else {
        state = state.copyWith(isSubmitting: false);
      }

      return result;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      return TradeExecutionFailure('Failed to place order: $e');
    }
  }
}
