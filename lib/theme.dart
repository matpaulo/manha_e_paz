import 'package:material_ui/material_ui.dart';

import 'period.dart';

const _dark = Color(0xFF121212);

/// O período define as cores; o brilho (claro/escuro) define a intensidade.
List<Color> gradientFor(Period period, Brightness brightness) {
  if (brightness == Brightness.light) {
    return switch (period) {
      Period.manha => const [Color(0xFFBFE3FF), Color(0xFFFFD98A)],
      Period.tarde => const [Color(0xFFFFD98A), Color(0xFFFFC09A)],
      Period.noite => const [Color(0xFFC5CAF5), Color(0xFFDCC6F0)],
      Period.madrugada => const [Color(0xFFB8C7E6), Color(0xFFD5DEF2)],
    };
  }
  return switch (period) {
    Period.manha => const [Color(0xFF17324D), Color(0xFF4A3713)],
    Period.tarde => const [Color(0xFF4A3713), Color(0xFF4D2A1C)],
    Period.noite => const [Color(0xFF1E1B4B), Color(0xFF2E1447)],
    Period.madrugada => const [Color(0xFF0A1633), _dark],
  };
}

Color textColorFor(Brightness brightness) => brightness == Brightness.light
    ? const Color(0xFF1A1A2E)
    : const Color(0xFFE0E0E0);

ThemeData appTheme(Brightness brightness) => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF5B5BD6),
        brightness: brightness,
      ),
      scaffoldBackgroundColor:
          brightness == Brightness.dark ? _dark : Colors.white,
    );
