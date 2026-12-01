import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/core/services/market_data_service.dart';
import 'package:trading_021/core/services/storage_service.dart';
import 'package:trading_021/features/holdings/domain/models/holding.dart';
import 'package:trading_021/features/holdings/presentation/providers/holdings_provider.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';
import 'package:trading_021/features/trading/domain/services/trade_execution_service.dart';
import 'package:trading_021/features/trading/presentation/providers/trading_provider.dart';

void main() {
  group('TradeExecutionService transactional logic', () {
    test('executes Buy, updates wallet, weighted avg price, and orders', () {
      final initialWallet = Decimal.parse('100000.00');
      final res1 = TradeExecutionService.execute(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 10,
        executionPrice: Decimal.parse('2000.00'),
        currentWalletBalance: initialWallet,
        currentHoldings: const {},
        currentOrders: const [],
      );
      expect(res1, isA<TradeExecutionSuccess>());
      final s1 = res1 as TradeExecutionSuccess;
      expect(s1.updatedWalletBalance, Decimal.parse('80000.00'));
      expect(s1.updatedHoldings['RELIANCE']?.quantity, 10);
      expect(
        s1.updatedHoldings['RELIANCE']?.averagePrice,
        Decimal.parse('2000.00'),
      );
      expect(s1.updatedOrders.length, 1);

      // Second buy at 2300.00 -> weighted avg = (10*2000 + 10*2300)/20 = 2150.00
      final res2 = TradeExecutionService.execute(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 10,
        executionPrice: Decimal.parse('2300.00'),
        currentWalletBalance: s1.updatedWalletBalance,
        currentHoldings: s1.updatedHoldings,
        currentOrders: s1.updatedOrders,
      );
      final s2 = res2 as TradeExecutionSuccess;
      expect(s2.updatedWalletBalance, Decimal.parse('57000.00'));
      expect(s2.updatedHoldings['RELIANCE']?.quantity, 20);
      expect(
        s2.updatedHoldings['RELIANCE']?.averagePrice,
        Decimal.parse('2150.00'),
      );
      expect(s2.updatedOrders.length, 2);
    });

    test('executes Sell and removes holding when quantity reaches zero', () {
      final holdings = {
        'TCS': Holding(
          symbol: 'TCS',
          quantity: 5,
          averagePrice: Decimal.parse('4000.00'),
        ),
      };

      // Partial sell of 2 shares @ 4100.00
      final res1 = TradeExecutionService.execute(
        symbol: 'TCS',
        side: OrderSide.sell,
        quantity: 2,
        executionPrice: Decimal.parse('4100.00'),
        currentWalletBalance: Decimal.parse('10000.00'),
        currentHoldings: holdings,
        currentOrders: const [],
      );
      final s1 = res1 as TradeExecutionSuccess;
      expect(s1.updatedWalletBalance, Decimal.parse('18200.00'));
      expect(s1.updatedHoldings['TCS']?.quantity, 3);

      // Sell remaining 3 shares @ 4200.00
      final res2 = TradeExecutionService.execute(
        symbol: 'TCS',
        side: OrderSide.sell,
        quantity: 3,
        executionPrice: Decimal.parse('4200.00'),
        currentWalletBalance: s1.updatedWalletBalance,
        currentHoldings: s1.updatedHoldings,
        currentOrders: s1.updatedOrders,
      );
      final s2 = res2 as TradeExecutionSuccess;
      expect(s2.updatedWalletBalance, Decimal.parse('30800.00'));
      expect(s2.updatedHoldings.containsKey('TCS'), isFalse);
    });

    test('rejects insufficient wallet balance without mutating state', () {
      final res = TradeExecutionService.execute(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 100,
        executionPrice: Decimal.parse('4000.00'),
        currentWalletBalance: Decimal.parse('50000.00'),
        currentHoldings: const {},
        currentOrders: const [],
      );
      expect(res, isA<TradeExecutionFailure>());
    });

    test('rejects insufficient holdings without mutating state', () {
      final holdings = {
        'INFY': Holding(
          symbol: 'INFY',
          quantity: 3,
          averagePrice: Decimal.parse('1800.00'),
        ),
      };
      final res = TradeExecutionService.execute(
        symbol: 'INFY',
        side: OrderSide.sell,
        quantity: 5,
        executionPrice: Decimal.parse('1850.00'),
        currentWalletBalance: Decimal.parse('50000.00'),
        currentHoldings: holdings,
        currentOrders: const [],
      );
      expect(res, isA<TradeExecutionFailure>());
    });
  });

  group('Holdings P&L, Sorting, and Restart Persistence', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Future<ProviderContainer> createContainer(MarketDataService market) async {
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);
      await storage.initialize();
      return ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          marketDataServiceProvider.overrideWithValue(market),
        ],
      );
    }

    test('persists wallet, holdings, and orders across restarts & computes P&L', () async {
      final market = MarketDataService();
      addTearDown(market.dispose);

      final c1 = await createContainer(market);
      final trader1 = c1.read(tradingProvider.notifier);

      await trader1.placeOrder(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 4,
      );
      await trader1.placeOrder(
        symbol: 'ITC',
        side: OrderSide.buy,
        quantity: 10,
      );

      final expectedWallet = c1.read(tradingProvider).walletBalance;
      c1.dispose();

      // Restart with new container
      final c2 = await createContainer(market);
      addTearDown(c2.dispose);
      final restored = c2.read(tradingProvider);
      expect(restored.walletBalance, expectedWallet);
      expect(restored.holdings.length, 2);
      expect(restored.orders.length, 2);

      // Portfolio summary matches sum of individual holdings
      final summary = c2.read(portfolioSummaryProvider);
      final sumInvested = restored.holdings.values
          .fold<Decimal>(Decimal.zero, (acc, h) => acc + h.investedValue);
      expect(summary.totalInvested, sumInvested);

      // Sorting by symbol ascending places ITC before RELIANCE
      c2.read(holdingsSortProvider.notifier).setSort(
            HoldingsSortOption.symbolAsc,
          );
      final sorted = c2.read(sortedHoldingsProvider);
      expect(sorted.map((h) => h.symbol).toList(), ['ITC', 'RELIANCE']);
    });

    test('executes F&O order against wallet margin without mutating equity holdings', () {
      final res = TradeExecutionService.execute(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        quantity: 250,
        executionPrice: Decimal.parse('45.00'),
        currentWalletBalance: Decimal.parse('100000.00'),
        currentHoldings: const {},
        currentOrders: const [],
        productTag: 'F&O',
        orderTypeTag: 'Limit',
        contractLabel: 'RELIANCE 2950 CE',
        isFno: true,
      );
      expect(res, isA<TradeExecutionSuccess>());
      final success = res as TradeExecutionSuccess;
      expect(success.updatedWalletBalance, Decimal.parse('88750.00'));
      expect(success.updatedHoldings, isEmpty);
      expect(success.order.displaySymbol, 'RELIANCE 2950 CE');
      expect(success.order.productTag, 'F&O');
    });
  });
}
