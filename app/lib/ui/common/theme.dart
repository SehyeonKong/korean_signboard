import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

ThemeData buildTheme(Brightness brightness) {
  final t = brightness == Brightness.light ? GanpanTokens.light : GanpanTokens.dark;
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF14213D), brightness: brightness).copyWith(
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
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: GFonts.body,
    scaffoldBackgroundColor: t.ground.first,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.bar,
      indicatorColor: t.sel,
      surfaceTintColor: Colors.transparent,
      height: 66,
      iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? t.selInk : t.barInk, size: 22)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => GFonts.label(
            s.contains(WidgetState.selected) ? t.selLabel : t.barInk,
          )),
    ),
    extensions: [t],
  );
}
