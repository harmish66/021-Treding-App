import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/widgets/price_change_indicator.dart';
import 'package:trading_021/core/widgets/stock_logo.dart';
import 'package:trading_021/features/holdings/domain/models/holding.dart';
import 'package:trading_021/features/market/presentation/providers/market_provider.dart';

/// Displays a single holding row with quantity, average price, and live
/// market value & P&L badge. Isolates live quote updates to its own subtree.
class HoldingRow extends ConsumerWidget {
  const HoldingRow({
    super.key,
    required this.holding,
    required this.onTap,
  });

  final Holding holding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final quote = ref.watch(stockQuoteProvider(holding.symbol)).asData?.value;
    final ltp = quote?.ltp ?? holding.averagePrice;

    final currentValue = holding.currentValue(ltp);
    final pnl = holding.pnl(ltp);
    final pnlPercent = holding.pnlPercent(ltp);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            StockLogo(symbol: holding.symbol),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        holding.symbol,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${holding.quantity} qty',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: fintech.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Avg ${CurrencyFormatter.format(holding.averagePrice)}  |  LTP ${CurrencyFormatter.format(ltp)}',
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(currentValue),
                  style: AppTypography.numericMedium(fintech.textPrimary),
                ),
                const SizedBox(height: 4),
                PriceChangeIndicator(
                  change: pnl,
                  changePercent: pnlPercent,
                  compact: true,
                  showBadge: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
