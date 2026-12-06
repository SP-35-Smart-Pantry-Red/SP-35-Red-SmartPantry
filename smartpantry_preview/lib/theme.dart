// Theme for the preview. FlutterFlow's theme file isn't in the repo, so these
// stand in for the FlutterFlowTheme colors the pages reference.
import 'package:flutter/material.dart';

/// SmartPantry brand green, FlutterFlowTheme primary.
const brandGreen = Color(0xFF86C144);

/// Soft off-white Dashboard background; light, but still distinct from the
/// white cards and buttons on it.
const offWhite = Color(0xFFF5F5F0);

/// Eggshell white, the background for the other app pages.
const eggshellWhite = Color(0xFFF0EAD6);

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: brandGreen,
    // Pin the exact brand color; fromSeed alone shifts it to a darker tone.
    primary: brandGreen,
    onPrimary: Colors.white,
  ),
);

extension TintedColors on ColorScheme {
  /// FlutterFlowTheme primary10 / primary20 / primary30.
  Color get primary10 => primary.withValues(alpha: 0.10);
  Color get primary20 => primary.withValues(alpha: 0.20);
  Color get primary30 => primary.withValues(alpha: 0.30);
}
