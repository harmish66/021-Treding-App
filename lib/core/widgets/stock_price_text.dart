import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_typography.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/features/market/domain/models/stock_quote.dart';

/// Displays formatted LTP cleanly without background flash effects.
class StockPriceText extends StatelessWidget {
  const StockPriceText({
    super.key,
    required this.price,
    this.tickDirection = TickDirection.none,
    this.enableFlash = false,
    this.style,
  });

  final Decimal price;
  final TickDirection tickDirection;
  final bool enableFlash;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final fintech = context.fintechColors;
    final baseStyle =
        style ?? AppTypography.numericMedium(fintech.textPrimary);

    return Text(
      CurrencyFormatter.format(price),
      style: baseStyle,
      maxLines: 1,
    );
  }
}
