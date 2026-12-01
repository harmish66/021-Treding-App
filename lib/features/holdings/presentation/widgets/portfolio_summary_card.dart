import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/percentage_formatter.dart';
import 'package:trading_021/core/widgets/app_card.dart';
import 'package:trading_021/core/widgets/price_change_indicator.dart';
import 'package:trading_021/features/holdings/domain/models/portfolio_summary.dart';

/// Reusable portfolio summary card showing Current Value, Total Invested,
/// Overall P&L, and return percentage badge.
class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({
    super.key,
    required this.summary,
    this.walletBalance,
  });

  final PortfolioSummary summary;
  final Decimal? walletBalance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final hasPositions = summary.totalInvested > Decimal.zero;
    final pnlColor = summary.isGain
        ? fintech.gain
        : summary.isLoss
            ? fintech.loss
            : fintech.neutral;
    final pnlBg = summary.isGain
        ? fintech.gainBg
        : summary.isLoss
            ? fintech.lossBg
            : fintech.surfaceElevated;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Portfolio Value', style: theme.textTheme.bodyMedium),
              if (hasPositions)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: pnlBg,
                    borderRadius: AppRadius.badge,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        summary.isGain
                            ? Icons.trending_up
                            : summary.isLoss
                                ? Icons.trending_down
                                : Icons.trending_flat,
                        size: 14,
                        color: pnlColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        PercentageFormatter.formatSigned(
                          summary.totalPnlPercent,
                        ),
                        style: AppTypography.numericSmall(pnlColor).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                )
              else if (walletBalance != null)
                Text(
                  'Cash: ${CurrencyFormatter.format(walletBalance!)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fintech.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            CurrencyFormatter.format(summary.totalCurrent),
            style: AppTypography.numericLarge(fintech.textPrimary),
          ),
          if (walletBalance != null && hasPositions) ...[
            const SizedBox(height: 2),
            Text(
              'Available Cash: ${CurrencyFormatter.format(walletBalance!)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invested Amount', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 3),
                    Text(
                      CurrencyFormatter.format(summary.totalInvested),
                      style: AppTypography.numericMedium(fintech.textPrimary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Total P&L', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 3),
                    PriceChangeIndicator(
                      change: summary.totalPnl,
                      changePercent: summary.totalPnlPercent,
                      showAbsolute: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
