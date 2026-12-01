import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/widgets/app_app_bar.dart';
import 'package:trading_021/core/widgets/app_button.dart';
import 'package:trading_021/core/widgets/app_card.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';
import 'package:trading_021/features/trading/presentation/screens/order_history_screen.dart';

/// Displays executed order details after a successful Buy or Sell transaction.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final master = StockConstants.findBySymbol(order.symbol);
    final isBuy = order.side == OrderSide.buy;
    final accentColor = isBuy ? fintech.gain : fintech.loss;
    final formattedTime = DateFormat('dd MMM yyyy, hh:mm:ss a').format(
      order.timestamp,
    );

    return Scaffold(
      appBar: const AppAppBar(title: 'Order Confirmation'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: fintech.gainBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: fintech.gain.withValues(alpha: 0.3)),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 34,
                  color: fintech.gain,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                '${isBuy ? 'Buy' : 'Sell'} Order Executed',
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${order.displaySymbol}  -  ${order.productTag} (${order.orderTypeTag})',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (master != null)
                Text(
                  master.companyName,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: AppSpacing.xxl),
              AppCard(
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Order ID',
                      value: order.id,
                      theme: theme,
                    ),
                    const Divider(height: AppSpacing.xl),
                    _DetailRow(
                      label: 'Side',
                      value: isBuy ? 'BUY' : 'SELL',
                      valueColor: accentColor,
                      theme: theme,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: 'Quantity',
                      value: '${order.quantity} shares',
                      theme: theme,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: 'Execution Price',
                      value: CurrencyFormatter.format(order.executionPrice),
                      theme: theme,
                    ),
                    const Divider(height: AppSpacing.xl),
                    _DetailRow(
                      label: 'Total Order Value',
                      value: CurrencyFormatter.format(order.totalValue),
                      isBold: true,
                      theme: theme,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DetailRow(
                      label: 'Timestamp',
                      value: formattedTime,
                      theme: theme,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AppButton(
                label: 'View Order History',
                variant: AppButtonVariant.secondary,
                isExpanded: true,
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const OrderHistoryScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Done',
                isExpanded: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.theme,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final fintech = context.fintechColors;
    final color = valueColor ?? fintech.textPrimary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold
              ? theme.textTheme.titleSmall
              : theme.textTheme.bodyMedium,
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            value,
            style: (isBold
                    ? AppTypography.numericMedium(color)
                    : AppTypography.numericSmall(color))
                .copyWith(fontSize: isBold ? 16 : 13),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
