import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/constants/stock_constants.dart';
import 'package:trading_021/core/theme/app_dimensions.dart';
import 'package:trading_021/core/theme/app_radius.dart';

/// Clean monogram badge for a stock symbol.
class StockLogo extends StatelessWidget {
  const StockLogo({
    super.key,
    required this.symbol,
    this.size = AppDimensions.stockLogoSize,
  });

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final master = StockConstants.findBySymbol(symbol);
    final brandColor = Color(master?.brandColorValue ?? 0xFF334155);
    final label = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: brandColor.withValues(alpha: 0.12),
        borderRadius: AppRadius.button,
        border: Border.all(color: brandColor.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: brandColor,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
