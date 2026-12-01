import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/app/app.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/core/services/market_data_service.dart';
import 'package:trading_021/core/services/storage_service.dart';

void main() {
  testWidgets('App opens on Watchlist and switches across Kite-style tabs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    await storage.initialize();
    final market = MarketDataService();
    addTearDown(market.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          marketDataServiceProvider.overrideWithValue(market),
        ],
        child: const TradingApp(showSplash: false),
      ),
    );
    await tester.pump();

    // Opens directly on Watchlist tab (Kite-style)
    expect(find.text('Nifty Core (5)'), findsOneWidget);

    // Navigate to Market tab
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Market'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('RELIANCE'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('BHARTIARTL'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('BHARTIARTL'), findsOneWidget);

    // Navigate to Orders tab
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No orders yet'), findsOneWidget);

    // Navigate to Portfolio tab (initially empty)
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Portfolio'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No holdings yet'), findsOneWidget);
  });
}
