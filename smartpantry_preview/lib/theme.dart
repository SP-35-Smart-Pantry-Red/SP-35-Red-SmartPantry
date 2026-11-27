// Theme for the preview. FlutterFlow's theme file isn't in the repo, so these
// stand in for the FlutterFlowTheme colors the pages reference.
import 'package:flutter/material.dart';

const _seed = Color(0xFF4B39EF);

final appTheme = ThemeData(colorSchemeSeed: _seed, useMaterial3: true);

/// FlutterFlowTheme error / warning / success.
abstract final class StatusColors {
  static const error = Color(0xFFE5484D);
  static const warning = Color(0xFFF5A524);
  static const success = Color(0xFF30A46C);
}

extension TintedColors on ColorScheme {
  /// FlutterFlowTheme primary10 / primary20 / primary30.
  Color get primary10 => primary.withValues(alpha: 0.10);
  Color get primary20 => primary.withValues(alpha: 0.20);
  Color get primary30 => primary.withValues(alpha: 0.30);
}
