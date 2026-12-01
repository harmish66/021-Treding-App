import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:trading_021/app/router/app_router.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/widgets/app_app_bar.dart';
import 'package:trading_021/core/widgets/empty_state.dart';
import 'package:trading_021/core/widgets/stock_logo.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';
import 'package:trading_021/features/trading/presentation/providers/trading_provider.dart';

/// Displays persisted chronological history of all executed orders.
class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(tradingProvider.select((s) => s.orders));
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final dateFmt = DateFormat('dd MMM, hh:mm a');

    return Scaffold(
      appBar: AppAppBar(
        title: 'Orders',
        subtitle: '${orders.length} executed',
        actions: [
          IconButton(
            tooltip: 'Place new order',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => AppRouter.openBuySell(context),
          ),
        ],
      ),
      body: orders.isEmpty
          ? AppEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              description:
                  'Your executed Buy and Sell orders will appear here.',
              actionLabel: 'Place Order',
              onAction: () => AppRouter.openBuySell(context),
            )
          : ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final order = orders[index];
                final isBuy = order.side == OrderSide.buy;
                final sideColor = isBuy ? fintech.gain : fintech.loss;
                final sideBg = isBuy ? fintech.gainBg : fintech.lossBg;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      StockLogo(symbol: order.symbol),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sideBg,
                                    borderRadius: AppRadius.badge,
                                  ),
                                  child: Text(
                                    isBuy ? 'BUY' : 'SELL',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: sideColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Flexible(
                                  child: Text(
                                    order.displaySymbol,
                                    style: theme.textTheme.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  order.productTag,
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${order.quantity} shares @ ${CurrencyFormatter.format(order.executionPrice)}',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              dateFmt.format(order.timestamp),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.format(order.totalValue),
                            style: AppTypography.numericMedium(
                              fintech.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Executed',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: fintech.gain,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
