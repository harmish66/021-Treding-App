import 'package:material_ui/material_ui.dart';

/// Centralized border radius tokens.
/// Avoids pill-shaped buttons per design standards.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;

  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius button = BorderRadius.circular(md);
  static final BorderRadius input = BorderRadius.circular(md);
  static final BorderRadius chip = BorderRadius.circular(sm);
  static final BorderRadius badge = BorderRadius.circular(xs);
}
