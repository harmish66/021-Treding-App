import 'package:material_ui/material_ui.dart';

/// Centralized color tokens for light and dark themes.
abstract final class AppColors {
  // Brand & Primary Accent (Clean Fintech Slate Blue & Emerald, zero purple)
  static const Color primaryLight = Color(0xFF1D4ED8);
  static const Color primaryDark = Color(0xFF3B82F6);
  static const Color primarySoftLight = Color(0xFFEFF6FF);
  static const Color primarySoftDark = Color(0xFF1E293B);

  // Market Movement Semantics (Accessible contrast)
  static const Color gainLight = Color(0xFF00875A);
  static const Color gainDark = Color(0xFF10B981);
  static const Color gainBgLight = Color(0xFFE6F4EF);
  static const Color gainBgDark = Color(0xFF064E3B);

  static const Color lossLight = Color(0xFFD92D20);
  static const Color lossDark = Color(0xFFF87171);
  static const Color lossBgLight = Color(0xFFFEF3F2);
  static const Color lossBgDark = Color(0xFF7F1D1D);

  static const Color neutralLight = Color(0xFF64748B);
  static const Color neutralDark = Color(0xFF94A3B8);

  // Warning / Info
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFBBF24);

  // Surfaces & Backgrounds (Light)
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceElevatedLight = Color(0xFFF1F5F9);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color dividerLight = Color(0xFFEEF2F6);

  // Surfaces & Backgrounds (Dark)
  static const Color backgroundDark = Color(0xFF0B0F14);
  static const Color surfaceDark = Color(0xFF131922);
  static const Color surfaceElevatedDark = Color(0xFF1C2430);
  static const Color borderDark = Color(0xFF263040);
  static const Color dividerDark = Color(0xFF1E2633);

  // Text (Light)
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textTertiaryLight = Color(0xFF64748B);

  // Text (Dark)
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);
}

/// ThemeExtension providing semantic fintech colors cleanly via Theme.of(context).
@immutable
class FintechColors extends ThemeExtension<FintechColors> {
  const FintechColors({
    required this.gain,
    required this.gainBg,
    required this.loss,
    required this.lossBg,
    required this.neutral,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.primarySoft,
  });

  final Color gain;
  final Color gainBg;
  final Color loss;
  final Color lossBg;
  final Color neutral;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color primarySoft;

  static const light = FintechColors(
    gain: AppColors.gainLight,
    gainBg: AppColors.gainBgLight,
    loss: AppColors.lossLight,
    lossBg: AppColors.lossBgLight,
    neutral: AppColors.neutralLight,
    surfaceElevated: AppColors.surfaceElevatedLight,
    border: AppColors.borderLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    textTertiary: AppColors.textTertiaryLight,
    primarySoft: AppColors.primarySoftLight,
  );

  static const dark = FintechColors(
    gain: AppColors.gainDark,
    gainBg: AppColors.gainBgDark,
    loss: AppColors.lossDark,
    lossBg: AppColors.lossBgDark,
    neutral: AppColors.neutralDark,
    surfaceElevated: AppColors.surfaceElevatedDark,
    border: AppColors.borderDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    textTertiary: AppColors.textTertiaryDark,
    primarySoft: AppColors.primarySoftDark,
  );

  @override
  FintechColors copyWith({
    Color? gain,
    Color? gainBg,
    Color? loss,
    Color? lossBg,
    Color? neutral,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? primarySoft,
  }) {
    return FintechColors(
      gain: gain ?? this.gain,
      gainBg: gainBg ?? this.gainBg,
      loss: loss ?? this.loss,
      lossBg: lossBg ?? this.lossBg,
      neutral: neutral ?? this.neutral,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      primarySoft: primarySoft ?? this.primarySoft,
    );
  }

  @override
  FintechColors lerp(ThemeExtension<FintechColors>? other, double t) {
    if (other is! FintechColors) return this;
    return FintechColors(
      gain: Color.lerp(gain, other.gain, t)!,
      gainBg: Color.lerp(gainBg, other.gainBg, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      lossBg: Color.lerp(lossBg, other.lossBg, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
    );
  }
}

extension FintechThemeContext on BuildContext {
  FintechColors get fintechColors =>
      Theme.of(this).extension<FintechColors>() ?? FintechColors.light;
}
