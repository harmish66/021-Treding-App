import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/percentage_formatter.dart';

/// Displays absolute change and percentage change with semantic gain/loss color
/// and directional indicator.
class PriceChangeIndicator extends StatelessWidget {
  const PriceChangeIndicator({
    super.key,
    required this.change,
    required this.changePercent,
    this.showAbsolute = true,
    this.compact = false,
    this.showBadge = false,
  });

  final Decimal change;
  final Decimal changePercent;
  final bool showAbsolute;
  final bool compact;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final fintech = context.fintechColors;
    final isGain = change > Decimal.zero;
    final isLoss = change < Decimal.zero;

    final color = isGain
        ? fintech.gain
        : isLoss
            ? fintech.loss
            : fintech.neutral;

    final bgColor = isGain
        ? fintech.gainBg
        : isLoss
            ? fintech.lossBg
            : fintech.surfaceElevated;

    final pctText = PercentageFormatter.formatSigned(changePercent);
    final text = showAbsolute
        ? '${CurrencyFormatter.formatSigned(change)} ($pctText)'
        : pctText;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isGain || isLoss) ...[
          Icon(
            isGain ? Icons.arrow_drop_up : Icons.arrow_drop_down,
            size: compact ? 16 : 18,
            color: color,
          ),
        ],
        Flexible(
          child: Text(
            text,
            style: AppTypography.numericSmall(color).copyWith(
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (!showBadge) return row;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.badge,
      ),
      child: row,
    );
  }
}
