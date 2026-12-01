import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/widgets/price_change_indicator.dart';
import 'package:trading_021/core/widgets/stock_logo.dart';
import 'package:trading_021/core/widgets/stock_price_text.dart';
import 'package:trading_021/features/market/presentation/providers/market_provider.dart';

/// Reusable stock row used across Watchlist, Market, and Pickers.
/// Uses a localized [Consumer] around the live price & change section so
/// price ticks only rebuild the numeric readout, never the entire list or row.
class StockRow extends StatelessWidget {
  const StockRow({
    super.key,
    required this.symbol,
    this.onTap,
    this.leading,
    this.trailingAction,
    this.enableFlash = true,
    this.showSector = false,
  });

  final String symbol;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailingAction;
  final bool enableFlash;
  final bool showSector;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final master = StockConstants.findBySymbol(symbol);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.sm),
            ],
            StockLogo(symbol: symbol),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          symbol,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (showSector && master != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: fintech.surfaceElevated,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            master.sector,
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    master?.companyName ?? symbol,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _LivePriceSection(symbol: symbol, enableFlash: enableFlash),
            if (trailingAction != null) ...[
              const SizedBox(width: AppSpacing.xs),
              trailingAction!,
            ],
          ],
        ),
      ),
    );
  }
}

class _LivePriceSection extends ConsumerWidget {
  const _LivePriceSection({
    required this.symbol,
    required this.enableFlash,
  });

  final String symbol;
  final bool enableFlash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteAsync = ref.watch(stockQuoteProvider(symbol));
    final quote = quoteAsync.asData?.value;
    if (quote == null) {
      return const SizedBox(width: 80);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        StockPriceText(
          price: quote.ltp,
          tickDirection: quote.tickDirection,
          enableFlash: enableFlash,
        ),
        const SizedBox(height: 2),
        PriceChangeIndicator(
          change: quote.change,
          changePercent: quote.changePercent,
          compact: true,
          showBadge: true,
        ),
      ],
    );
  }
}
