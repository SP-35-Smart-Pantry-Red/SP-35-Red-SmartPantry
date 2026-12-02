// Theme for the preview. FlutterFlow's theme file isn't in the repo, so these
// stand in for the FlutterFlowTheme colors the pages reference.
import 'package:flutter/material.dart';

/// SmartPantry brand green, FlutterFlowTheme primary.
const brandGreen = Color(0xFF86C144);

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: brandGreen,
    // Pin the exact brand color; fromSeed alone shifts it to a darker tone.
    primary: brandGreen,
    onPrimary: Colors.white,
  ),
);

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
