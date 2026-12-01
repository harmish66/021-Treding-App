import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/decimal_utils.dart';
import 'package:trading_021/core/widgets/app_card.dart';
import 'package:trading_021/features/trading/domain/models/order.dart';

/// Computes realistic NSE-style strike steps, strikes around LTP, and
/// simulated live contract prices for Futures & Options.
abstract final class FnoPricingHelper {
  static const List<String> expiries = ['26 Dec (Cur)', '02 Jan', '30 Jan'];

  static int strikeStepFor(Decimal ltp) {
    final val = ltp.toDouble();
    if (val >= 3000) return 50;
    if (val >= 1000) return 20;
    return 10;
  }

  static List<int> generateStrikes(Decimal ltp) {
    final step = strikeStepFor(ltp);
    final atm = (ltp.toDouble() / step).round() * step;
    return [
      atm - step * 2,
      atm - step,
      atm,
      atm + step,
      atm + step * 2,
    ];
  }

  /// Computes a realistic live contract price for Futures or Options (CE/PE).
  static Decimal contractPrice({
    required FnoInstrument instrument,
    required Decimal ltp,
    required int strike,
    required int expiryIndex,
  }) {
    final expiryMultiplier = 1.0 + (expiryIndex * 0.28);
    switch (instrument) {
      case FnoInstrument.futures:
        // Futures trade at a small cost-of-carry premium over spot LTP
        final carry = ltp.toDouble() * (0.0035 * expiryMultiplier);
        return DecimalUtils.round(
          Decimal.parse((ltp.toDouble() + carry).toStringAsFixed(2)),
        );
      case FnoInstrument.callOption:
        final intrinsic = (ltp.toDouble() - strike).clamp(0.0, double.infinity);
        final timeValue =
            (ltp.toDouble() * 0.016 * expiryMultiplier) *
            (1.0 / (1.0 + ((ltp.toDouble() - strike).abs() / (ltp.toDouble() * 0.03))));
        final premium = (intrinsic + timeValue).clamp(2.50, double.infinity);
        return DecimalUtils.round(Decimal.parse(premium.toStringAsFixed(2)));
      case FnoInstrument.putOption:
        final intrinsic = (strike - ltp.toDouble()).clamp(0.0, double.infinity);
        final timeValue =
            (ltp.toDouble() * 0.016 * expiryMultiplier) *
            (1.0 / (1.0 + ((ltp.toDouble() - strike).abs() / (ltp.toDouble() * 0.03))));
        final premium = (intrinsic + timeValue).clamp(2.50, double.infinity);
        return DecimalUtils.round(Decimal.parse(premium.toStringAsFixed(2)));
    }
  }
}

/// F&O contract configuration panel (Futures / Call CE / Put PE, Expiry, Strike).
class FnoOptionsPanel extends StatelessWidget {
  const FnoOptionsPanel({
    super.key,
    required this.instrument,
    required this.expiryIndex,
    required this.selectedStrike,
    required this.strikes,
    required this.lotSize,
    required this.contractPrice,
    required this.onInstrumentChanged,
    required this.onExpiryChanged,
    required this.onStrikeChanged,
  });

  final FnoInstrument instrument;
  final int expiryIndex;
  final int selectedStrike;
  final List<int> strikes;
  final int lotSize;
  final Decimal contractPrice;
  final ValueChanged<FnoInstrument> onInstrumentChanged;
  final ValueChanged<int> onExpiryChanged;
  final ValueChanged<int> onStrikeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;

    return AppCard(
      padding: AppSpacing.compactCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('F&O Contract', style: theme.textTheme.titleSmall),
              Text(
                '1 Lot = $lotSize qty',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Futures / CE / PE selector
          Row(
            children: FnoInstrument.values.map((item) {
              final selected = item == instrument;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: item == FnoInstrument.values.last ? 0 : AppSpacing.xs,
                  ),
                  child: _SelectChip(
                    label: item.label,
                    selected: selected,
                    onTap: () => onInstrumentChanged(item),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),

          // Expiry selector
          Text('Expiry', style: theme.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: List.generate(FnoPricingHelper.expiries.length, (i) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == FnoPricingHelper.expiries.length - 1
                        ? 0
                        : AppSpacing.xs,
                  ),
                  child: _SelectChip(
                    label: FnoPricingHelper.expiries[i],
                    selected: i == expiryIndex,
                    onTap: () => onExpiryChanged(i),
                  ),
                ),
              );
            }),
          ),

          // Strike selector for Options (CE / PE)
          if (instrument != FnoInstrument.futures) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Strike Price', style: theme.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: strikes.map((strike) {
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: _SelectChip(
                      label: '$strike',
                      selected: strike == selectedStrike,
                      onTap: () => onStrikeChanged(strike),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                instrument == FnoInstrument.futures
                    ? 'Futures Price'
                    : 'Option Premium',
                style: theme.textTheme.bodySmall,
              ),
              Text(
                CurrencyFormatter.format(contractPrice),
                style: AppTypography.numericMedium(fintech.textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chip,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? fintech.primarySoft : fintech.surfaceElevated,
          borderRadius: AppRadius.chip,
          border: Border.all(
            color: selected ? theme.colorScheme.primary : fintech.border,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? theme.colorScheme.primary : fintech.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
