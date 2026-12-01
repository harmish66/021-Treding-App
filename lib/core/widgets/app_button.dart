import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_dimensions.dart';
import 'package:trading_021/core/theme/app_radius.dart';

enum AppButtonVariant { primary, secondary, buy, sell, danger, text }

/// Reusable button with subtle tactile press feedback and crisp rectangular corners.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isExpanded = false,
    this.compact = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isExpanded;
  final bool compact;
  final IconData? icon;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final height = widget.compact
        ? AppDimensions.compactButtonHeight
        : AppDimensions.buttonHeight;

    final effectiveOnPressed = widget.isLoading ? null : widget.onPressed;

    final Widget child = widget.isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: widget.variant == AppButtonVariant.secondary ||
                      widget.variant == AppButtonVariant.text
                  ? theme.colorScheme.primary
                  : Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(widget.label),
            ],
          );

    Widget button;
    switch (widget.variant) {
      case AppButtonVariant.primary:
        button = ElevatedButton(
          onPressed: effectiveOnPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(0, height),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          ),
          child: child,
        );
      case AppButtonVariant.buy:
        button = ElevatedButton(
          onPressed: effectiveOnPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: fintech.gain,
            foregroundColor: Colors.white,
            minimumSize: Size(0, height),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          ),
          child: child,
        );
      case AppButtonVariant.sell:
      case AppButtonVariant.danger:
        button = ElevatedButton(
          onPressed: effectiveOnPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: fintech.loss,
            foregroundColor: Colors.white,
            minimumSize: Size(0, height),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          ),
          child: child,
        );
      case AppButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(0, height),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          ),
          child: child,
        );
      case AppButtonVariant.text:
        button = TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            minimumSize: Size(0, height),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          ),
          child: child,
        );
    }

    final animated = Listener(
      onPointerDown: effectiveOnPressed != null
          ? (_) => setState(() => _pressed = true)
          : null,
      onPointerUp: (_) {
        if (_pressed) setState(() => _pressed = false);
      },
      onPointerCancel: (_) {
        if (_pressed) setState(() => _pressed = false);
      },
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: button,
      ),
    );

    if (widget.isExpanded) {
      return SizedBox(width: double.infinity, child: animated);
    }
    return animated;
  }
}
