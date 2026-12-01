import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/services/market_data_service.dart';
import 'package:trading_021/features/market/domain/models/stock_quote.dart';

void main() {
  group('MarketDataService', () {
    test('initializes all 10 master stocks with starting prices', () {
      final service = MarketDataService(random: Random(42));
      addTearDown(service.dispose);

      final quotes = service.getAllQuotes();
      expect(quotes.length, 10);
      for (final stock in StockConstants.stocks) {
        final quote = service.getQuote(stock.symbol);
        expect(quote.symbol, stock.symbol);
        expect(quote.ltp, stock.startingPrice);
      }
    });

    test('emits ticks on per-symbol stream and updates central snapshot', () async {
      final service = MarketDataService(random: Random(7));
      addTearDown(service.dispose);

      final received = <StockQuote>[];
      final sub = service.streamForSymbol('RELIANCE').listen(received.add);
      addTearDown(sub.cancel);

      // Trigger deterministic ticks until at least one price change occurs
      for (var i = 0; i < 10 && received.isEmpty; i++) {
        service.tickSymbol('RELIANCE');
        await Future<void>.delayed(Duration.zero);
      }

      expect(received, isNotEmpty);
      expect(received.last.ltp, service.getQuote('RELIANCE').ltp);
    });

    test('multiple subscribers to same symbol receive identical quotes', () async {
      final service = MarketDataService(random: Random(99));
      addTearDown(service.dispose);

      final listenerA = <StockQuote>[];
      final listenerB = <StockQuote>[];
      final subA = service.streamForSymbol('TCS').listen(listenerA.add);
      final subB = service.streamForSymbol('TCS').listen(listenerB.add);
      addTearDown(() async {
        await subA.cancel();
        await subB.cancel();
      });

      for (var i = 0; i < 10; i++) {
        service.tickSymbol('TCS');
      }
      await Future<void>.delayed(Duration.zero);

      expect(listenerA.length, listenerB.length);
      expect(listenerA.last.ltp, listenerB.last.ltp);
    });

    test('connects over local WebSocket and emits dynamic ticks', () async {
      final service = MarketDataService(tickIntervalMs: 100, random: Random(1));
      addTearDown(service.dispose);

      var tickCount = 0;
      final sub = service.allTicksStream.listen((_) => tickCount++);
      addTearDown(sub.cancel);

      service.start();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      service.stop();

      expect(service.isSocketConnected, isTrue);
      expect(service.socketUrl, startsWith('ws://127.0.0.1:'));
      expect(tickCount, greaterThan(0));
    });
  });
}
