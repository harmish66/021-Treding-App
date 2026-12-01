import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/features/market/domain/models/stock_quote.dart';

/// Per-symbol live quote provider.
/// Watches only the WebSocket-backed stream for [symbol] so ticks for other
/// stocks never trigger rebuilds for this widget.
final stockQuoteProvider = StreamProvider.family<StockQuote, String>((
  ref,
  symbol,
) async* {
  final service = ref.watch(marketDataServiceProvider);
  yield service.getQuote(symbol);
  yield* service.streamForSymbol(symbol);
});

/// Controls the WebSocket market feed cadence and running state.
final marketEngineControllerProvider =
    NotifierProvider<MarketEngineController, MarketEngineState>(
      MarketEngineController.new,
    );

class MarketEngineState {
  const MarketEngineState({
    required this.tickIntervalMs,
    required this.isRunning,
  });

  final int tickIntervalMs;
  final bool isRunning;

  double get ticksPerSecond =>
      (1000 / tickIntervalMs) * StockConstants.stocks.length;

  MarketEngineState copyWith({int? tickIntervalMs, bool? isRunning}) {
    return MarketEngineState(
      tickIntervalMs: tickIntervalMs ?? this.tickIntervalMs,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class MarketEngineController extends Notifier<MarketEngineState> {
  @override
  MarketEngineState build() {
    final service = ref.watch(marketDataServiceProvider);
    return MarketEngineState(
      tickIntervalMs: service.tickIntervalMs,
      isRunning: service.isRunning,
    );
  }

  Future<void> setTickInterval(int intervalMs) async {
    final service = ref.read(marketDataServiceProvider);
    service.setTickInterval(intervalMs);
    state = state.copyWith(tickIntervalMs: service.tickIntervalMs);
    final storage = ref.read(storageServiceProvider);
    await storage.setInt(AppConstants.keyTickIntervalMs, service.tickIntervalMs);
  }

  void toggleRunning() {
    final service = ref.read(marketDataServiceProvider);
    if (service.isRunning) {
      service.stop();
    } else {
      service.start();
    }
    state = state.copyWith(isRunning: service.isRunning);
  }
}

/// Event-driven snapshot of all quotes for overview/gainers/losers views.
/// Reacts directly to incoming WebSocket ticks without any static polling timer.
final throttledMarketSnapshotProvider = StreamProvider<List<StockQuote>>((
  ref,
) {
  final service = ref.watch(marketDataServiceProvider);
  final controller = StreamController<List<StockQuote>>();
  controller.add(service.getAllQuotes());

  DateTime lastEmitted = DateTime.fromMillisecondsSinceEpoch(0);
  final sub = service.allTicksStream.listen((_) {
    if (controller.isClosed) return;
    final now = DateTime.now();
    if (now.difference(lastEmitted) >= const Duration(milliseconds: 250)) {
      lastEmitted = now;
      controller.add(service.getAllQuotes());
    }
  });

  ref.onDispose(() {
    sub.cancel();
    controller.close();
  });

  return controller.stream;
});
