import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/theme/app_colors.dart';
import 'package:trading_021/core/theme/app_dimensions.dart';
import 'package:trading_021/core/theme/app_radius.dart';
import 'package:trading_021/core/theme/app_spacing.dart';
import 'package:trading_021/core/widgets/app_text_field.dart';

/// Market-standard quantity input with -/+ steppers, quick presets, and inline validation.
class QuantityInput extends StatelessWidget {
  const QuantityInput({
    super.key,
    required this.controller,
    required this.onChanged,
    this.errorText,
    this.maxSellableQty,
    this.label = 'Quantity (NSE)',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final int? maxSellableQty;
  final String label;

  void _step(int delta) {
    final current = int.tryParse(controller.text.trim()) ?? 0;
    final next = (current + delta).clamp(1, 1000000);
    final value = next.toString();
    controller.text = value;
    controller.selection = TextSelection.collapsed(offset: value.length);
    onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fintech = context.fintechColors;
    final presets = <int>[1, 5, 10, 25];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AppTextField(
                controller: controller,
                label: label,
                hintText: 'Enter whole number',
                errorText: errorText,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[-0-9.]')),
                ],
                onChanged: onChanged,
                suffixIcon: maxSellableQty != null && maxSellableQty! > 0
                    ? TextButton(
                        onPressed: () {
                          final value = maxSellableQty.toString();
                          controller.text = value;
                          controller.selection = TextSelection.collapsed(
                            offset: value.length,
                          );
                          onChanged(value);
                        },
                        child: const Text('MAX'),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _StepperButton(
              icon: Icons.remove,
              tooltip: 'Decrease quantity',
              onTap: () => _step(-1),
            ),
            const SizedBox(width: AppSpacing.xs),
            _StepperButton(
              icon: Icons.add,
              tooltip: 'Increase quantity',
              onTap: () => _step(1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: presets.map((qty) {
            return InkWell(
              onTap: () {
                final value = qty.toString();
                controller.text = value;
                controller.selection = TextSelection.collapsed(
                  offset: value.length,
                );
                onChanged(value);
              },
              borderRadius: AppRadius.chip,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: fintech.surfaceElevated,
                  borderRadius: AppRadius.chip,
                  border: Border.all(color: fintech.border),
                ),
                child: Text(
                  '$qty',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fintech.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fintech = context.fintechColors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.button,
        child: Container(
          width: AppDimensions.inputHeight,
          height: AppDimensions.inputHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fintech.surfaceElevated,
            borderRadius: AppRadius.button,
            border: Border.all(color: fintech.border),
          ),
          child: Icon(icon, size: 18, color: fintech.textPrimary),
        ),
      ),
    );
  }
}
