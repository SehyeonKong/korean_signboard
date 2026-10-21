import 'package:flutter/material.dart';

import 'tokens.dart';

ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.light ? GanpanTokens.light : GanpanTokens.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF14213D),
    brightness: brightness,
  ).copyWith(
    primary: t.navy,
    onPrimary: brightness == Brightness.light ? Colors.white : const Color(0xFF14213D),
    secondary: t.accent,
    surface: t.paper,
    onSurface: t.ink,
    onSurfaceVariant: t.inkSoft,
    outline: t.line,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.ground.first,
    extensions: [t],
  );
}
