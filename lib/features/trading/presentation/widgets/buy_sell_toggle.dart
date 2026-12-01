import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';

/// Segmented Buy / Sell toggle with semantic gain/loss colors.
class BuySellToggle extends StatelessWidget {
  const BuySellToggle({
    super.key,
    required this.side,
    required this.onChanged,
  });

  final OrderSide side;
  final ValueChanged<OrderSide> onChanged;

  @override
  Widget build(BuildContext context) {
    final fintech = context.fintechColors;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: fintech.surfaceElevated,
        borderRadius: AppRadius.button,
        border: Border.all(color: fintech.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentItem(
              label: 'BUY',
              isSelected: side == OrderSide.buy,
              activeColor: fintech.gain,
              theme: theme,
              fintech: fintech,
              onTap: () => onChanged(OrderSide.buy),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _SegmentItem(
              label: 'SELL',
              isSelected: side == OrderSide.sell,
              activeColor: fintech.loss,
              theme: theme,
              fintech: fintech,
              onTap: () => onChanged(OrderSide.sell),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.theme,
    required this.fintech,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
  final ThemeData theme;
  final FintechColors fintech;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chip,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: AppRadius.chip,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isSelected ? Colors.white : fintech.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
