import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_radius.dart';

/// Geometric fintech brand mark for 021 Trading.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: fintech.border, width: 1.5),
      ),
      padding: EdgeInsets.all(size * 0.2),
      child: CustomPaint(
        painter: _LogoMarkPainter(
          primaryColor: theme.colorScheme.primary,
          gainColor: fintech.gain,
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter({
    required this.primaryColor,
    required this.gainColor,
  });

  final Color primaryColor;
  final Color gainColor;

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = size.width * 0.22;
    final radius = Radius.circular(barWidth * 0.25);

    // Three ascending market bars representing steady portfolio growth
    final bar1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        0,
        size.height * 0.56,
        barWidth,
        size.height * 0.44,
      ),
      radius,
    );
    final bar2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.39,
        size.height * 0.32,
        barWidth,
        size.height * 0.68,
      ),
      radius,
    );
    final bar3 = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.78,
        size.height * 0.06,
        barWidth,
        size.height * 0.94,
      ),
      radius,
    );

    final primaryPaint = Paint()..color = primaryColor;
    final gainPaint = Paint()..color = gainColor;

    canvas.drawRRect(bar1, primaryPaint);
    canvas.drawRRect(bar2, primaryPaint);
    canvas.drawRRect(bar3, gainPaint);
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.gainColor != gainColor;
  }
}
