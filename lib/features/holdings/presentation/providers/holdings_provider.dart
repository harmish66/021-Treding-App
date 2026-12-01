import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/providers/app_providers.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/features/holdings/domain/models/holding.dart';
import 'package:trading_021/features/holdings/domain/models/portfolio_summary.dart';
import 'package:trading_021/features/market/presentation/providers/market_provider.dart';
import 'package:trading_021/features/trading/presentation/providers/trading_provider.dart';

enum HoldingsSortOption {
  pnlDesc('P&L (High to Low)'),
  pnlAsc('P&L (Low to High)'),
  symbolAsc('Symbol (A to Z)'),
  marketValueDesc('Current Value');

  const HoldingsSortOption(this.label);
  final String label;
}

final holdingsSortProvider =
    NotifierProvider<HoldingsSortNotifier, HoldingsSortOption>(
      HoldingsSortNotifier.new,
    );

class HoldingsSortNotifier extends Notifier<HoldingsSortOption> {
  @override
  HoldingsSortOption build() => HoldingsSortOption.pnlDesc;

  void setSort(HoldingsSortOption option) {
    state = option;
  }
}

/// Computes the live [PortfolioSummary] as the exact sum of all holdings.
final portfolioSummaryProvider = Provider<PortfolioSummary>((ref) {
  final holdings = ref.watch(tradingProvider.select((s) => s.holdings));
  if (holdings.isEmpty) {
    return PortfolioSummary.empty;
  }

  // Subscribe to throttled snapshot so summary updates smoothly with live prices
  ref.watch(throttledMarketSnapshotProvider);
  final marketService = ref.read(marketDataServiceProvider);

  var totalInvested = Decimal.zero;
  var totalCurrent = Decimal.zero;

  for (final holding in holdings.values) {
    final ltp = marketService.getQuote(holding.symbol).ltp;
    totalInvested += holding.investedValue;
    totalCurrent += holding.currentValue(ltp);
  }

  return PortfolioSummary(
    totalInvested: DecimalUtils.round(totalInvested),
    totalCurrent: DecimalUtils.round(totalCurrent),
  );
});

/// Returns the holdings sorted according to [holdingsSortProvider].
/// Re-sorts when holdings list changes, sort option changes, or throttled
/// market snapshot ticks when sorting by P&L or Current Value.
final sortedHoldingsProvider = Provider<List<Holding>>((ref) {
  final holdingsMap = ref.watch(tradingProvider.select((s) => s.holdings));
  final sortOption = ref.watch(holdingsSortProvider);
  if (holdingsMap.isEmpty) return const [];

  if (sortOption != HoldingsSortOption.symbolAsc) {
    ref.watch(throttledMarketSnapshotProvider);
  }
  final marketService = ref.read(marketDataServiceProvider);

  final list = holdingsMap.values.toList();
  list.sort((a, b) {
    switch (sortOption) {
      case HoldingsSortOption.pnlDesc:
        final pnlA = a.pnl(marketService.getQuote(a.symbol).ltp);
        final pnlB = b.pnl(marketService.getQuote(b.symbol).ltp);
        final cmp = pnlB.compareTo(pnlA);
        return cmp != 0 ? cmp : a.symbol.compareTo(b.symbol);
      case HoldingsSortOption.pnlAsc:
        final pnlA = a.pnl(marketService.getQuote(a.symbol).ltp);
        final pnlB = b.pnl(marketService.getQuote(b.symbol).ltp);
        final cmp = pnlA.compareTo(pnlB);
        return cmp != 0 ? cmp : a.symbol.compareTo(b.symbol);
      case HoldingsSortOption.symbolAsc:
        return a.symbol.compareTo(b.symbol);
      case HoldingsSortOption.marketValueDesc:
        final valA = a.currentValue(marketService.getQuote(a.symbol).ltp);
        final valB = b.currentValue(marketService.getQuote(b.symbol).ltp);
        final cmp = valB.compareTo(valA);
        return cmp != 0 ? cmp : a.symbol.compareTo(b.symbol);
    }
  });

  return List<Holding>.unmodifiable(list);
});
