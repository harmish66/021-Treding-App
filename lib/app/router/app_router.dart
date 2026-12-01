import 'package:material_ui/material_ui.dart';
import 'package:trading_021/features/holdings/presentation/screens/holdings_screen.dart';
import 'package:trading_021/features/market/presentation/screens/market_screen.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';
import 'package:trading_021/features/trading/presentation/screens/buy_sell_screen.dart';
import 'package:trading_021/features/trading/presentation/screens/order_history_screen.dart';
import 'package:trading_021/features/watchlist/presentation/screens/watchlist_screen.dart';

/// Centralized navigation helpers and Zerodha Kite-style bottom-navigation shell.
/// Opens directly on Watchlist, followed by Market, Orders, and Portfolio.
abstract final class AppRouter {
  static Future<void> openBuySell(
    BuildContext context, {
    String? symbol,
    OrderSide initialSide = OrderSide.buy,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BuySellScreen(
          initialSymbol: symbol,
          initialSide: initialSide,
        ),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _setTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const WatchlistScreen(),
      const MarketScreen(),
      const OrderHistoryScreen(),
      HoldingsScreen(onExploreMarket: () => _setTab(1)),
    ];

    return Scaffold(
      body: Stack(
        children: List.generate(screens.length, (index) {
          final isActive = index == _currentIndex;
          return IgnorePointer(
            ignoring: !isActive,
            child: AnimatedOpacity(
              opacity: isActive ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: TickerMode(
                enabled: isActive,
                child: screens[index],
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Portfolio',
          ),
        ],
      ),
    );
  }
}
