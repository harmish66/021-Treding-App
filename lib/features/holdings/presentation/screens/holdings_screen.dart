import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/app/router/app_router.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/widgets/app_app_bar.dart';
import 'package:trading_021/core/widgets/empty_state.dart';
import 'package:trading_021/features/holdings/presentation/providers/holdings_provider.dart';
import 'package:trading_021/features/holdings/presentation/widgets/holding_row.dart';
import 'package:trading_021/features/holdings/presentation/widgets/portfolio_summary_card.dart';
import 'package:trading_021/features/trading/presentation/providers/trading_provider.dart';
import 'package:trading_021/features/trading/presentation/screens/order_history_screen.dart';

/// Portfolio holdings screen with live P&L, sorting, and summary card.
class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key, this.onExploreMarket});

  final VoidCallback? onExploreMarket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final holdings = ref.watch(sortedHoldingsProvider);
    final summary = ref.watch(portfolioSummaryProvider);
    final sortOption = ref.watch(holdingsSortProvider);
    final walletBalance = ref.watch(
      tradingProvider.select((s) => s.walletBalance),
    );

    return Scaffold(
      appBar: AppAppBar(
        title: 'Portfolio',
        subtitle: '${holdings.length} holdings',
        actions: [
          IconButton(
            tooltip: 'Order history',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OrderHistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: holdings.isEmpty
          ? AppEmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No holdings yet',
              description:
                  'Place a Buy order from Watchlist or Market to start building your simulated portfolio.',
              actionLabel: 'Browse Market',
              onAction: onExploreMarket ??
                  () => AppRouter.openBuySell(context),
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: PortfolioSummaryCard(
                      summary: summary,
                      walletBalance: walletBalance,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Positions (${holdings.length})',
                          style: theme.textTheme.titleSmall,
                        ),
                        PopupMenuButton<HoldingsSortOption>(
                          initialValue: sortOption,
                          onSelected: (option) => ref
                              .read(holdingsSortProvider.notifier)
                              .setSort(option),
                          itemBuilder: (context) => HoldingsSortOption.values
                              .map(
                                (option) => PopupMenuItem(
                                  value: option,
                                  child: Row(
                                    children: [
                                      if (option == sortOption)
                                        Icon(
                                          Icons.check,
                                          size: 16,
                                          color: theme.colorScheme.primary,
                                        )
                                      else
                                        const SizedBox(width: 16),
                                      const SizedBox(width: 8),
                                      Text(option.label),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: fintech.surfaceElevated,
                              borderRadius: AppRadius.chip,
                              border: Border.all(color: fintech.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.sort,
                                  size: 15,
                                  color: fintech.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  sortOption.label,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: fintech.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: Divider(height: 1)),
                SliverList.separated(
                  itemCount: holdings.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final holding = holdings[index];
                    return HoldingRow(
                      key: ValueKey('holding_${holding.symbol}'),
                      holding: holding,
                      onTap: () => AppRouter.openBuySell(
                        context,
                        symbol: holding.symbol,
                      ),
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
              ],
            ),
    );
  }
}
