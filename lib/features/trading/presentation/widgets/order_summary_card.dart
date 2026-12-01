import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/core/widgets/app_card.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';

/// Displays order valuation, estimated SEBI/exchange statutory charges,
/// available funds/holdings, and post-trade balance preview.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    super.key,
    required this.side,
    required this.ltp,
    required this.quantity,
    required this.projectedValue,
    required this.walletBalance,
    required this.availableHoldingQty,
    required this.hasSufficientFundsOrHoldings,
    this.productLabel = 'Delivery',
    this.orderTypeLabel = 'Market',
    this.validityLabel = 'DAY',
    this.isFno = false,
  });

  final OrderSide side;
  final Decimal ltp;
  final int quantity;
  final Decimal projectedValue;
  final Decimal walletBalance;
  final int availableHoldingQty;
  final bool hasSufficientFundsOrHoldings;
  final String productLabel;
  final String orderTypeLabel;
  final String validityLabel;
  final bool isFno;

  /// Indicative statutory levies (STT, Exchange Txn, SEBI turnover fee, Stamp Duty)
  /// displayed transparently per SEBI brokerage disclosure norms.
  Decimal get _estimatedCharges {
    if (projectedValue <= Decimal.zero) return Decimal.zero;
    final rate = isFno ? Decimal.parse('0.0006') : Decimal.parse('0.0011');
    return DecimalUtils.round(projectedValue * rate);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final remainingBalance = DecimalUtils.round(walletBalance - projectedValue);
    final remainingShares = availableHoldingQty - quantity;
    final estCharges = _estimatedCharges;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order & Margin Summary', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.md),
          _SummaryRow(
            label: isFno ? 'Contract Price' : 'Execution Price',
            value: CurrencyFormatter.format(ltp),
            theme: theme,
            valueColor: fintech.textPrimary,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SummaryRow(
            label: 'Product / Type / Validity',
            value: '$productLabel  |  $orderTypeLabel  |  $validityLabel',
            theme: theme,
            valueColor: fintech.textSecondary,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SummaryRow(
            label: 'Est. Statutory & SEBI Charges',
            value: CurrencyFormatter.format(estCharges),
            theme: theme,
            valueColor: fintech.textSecondary,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1),
          ),
          _SummaryRow(
            label: isFno ? 'Required Margin / Value' : 'Projected Order Value',
            value: CurrencyFormatter.format(projectedValue),
            theme: theme,
            isBold: true,
            valueColor: hasSufficientFundsOrHoldings
                ? fintech.textPrimary
                : fintech.loss,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (side == OrderSide.buy || isFno) ...[
            _SummaryRow(
              label: 'Available Wallet Margin',
              value: CurrencyFormatter.format(walletBalance),
              theme: theme,
              valueColor: hasSufficientFundsOrHoldings
                  ? fintech.gain
                  : fintech.loss,
            ),
            if (quantity > 0 &&
                hasSufficientFundsOrHoldings &&
                side == OrderSide.buy) ...[
              const SizedBox(height: AppSpacing.sm),
              _SummaryRow(
                label: 'Balance After Order',
                value: CurrencyFormatter.format(remainingBalance),
                theme: theme,
                valueColor: fintech.textSecondary,
              ),
            ],
          ] else ...[
            _SummaryRow(
              label: 'Available Shares to Sell',
              value: '$availableHoldingQty shares',
              theme: theme,
              valueColor: hasSufficientFundsOrHoldings
                  ? fintech.textPrimary
                  : fintech.loss,
            ),
            if (quantity > 0 && hasSufficientFundsOrHoldings) ...[
              const SizedBox(height: AppSpacing.sm),
              _SummaryRow(
                label: 'Shares Remaining After Order',
                value: '$remainingShares shares',
                theme: theme,
                valueColor: fintech.textSecondary,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.theme,
    required this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final Color valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: isBold
                ? theme.textTheme.titleSmall
                : theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          value,
          style: (isBold
                  ? AppTypography.numericMedium(valueColor)
                  : AppTypography.numericSmall(valueColor))
              .copyWith(fontSize: isBold ? 16 : 13),
        ),
      ],
    );
  }
}
