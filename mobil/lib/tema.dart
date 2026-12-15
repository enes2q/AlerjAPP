import 'package:flutter/material.dart';

import 'analiz.dart';

const kirikBeyaz = Color(0xFFFAF8F3);
const anaYesil = Color(0xFF2E7D32);
const koyuMetin = Color(0xFF1F2A1F);

Color durumRengi(Durum d) => switch (d) {
      Durum.kirmizi => const Color(0xFFC62828),
      Durum.turuncu => const Color(0xFFEF6C00),
      Durum.sari => const Color(0xFFF9A825),
      Durum.yesil => anaYesil,
    };

/// Sarı zeminde beyaz yazı okunmaz; orada koyu yazı.
Color durumYaziRengi(Durum d) => d == Durum.sari ? koyuMetin : Colors.white;

IconData durumIkonu(Durum d) => switch (d) {
      Durum.kirmizi => Icons.dangerous_outlined,
      Durum.turuncu => Icons.warning_amber_rounded,
      Durum.sari => Icons.help_outline,
      Durum.yesil => Icons.check_circle_outline,
    };

ThemeData uygulamaTemasi() {
  final renkler = ColorScheme.fromSeed(seedColor: anaYesil, surface: kirikBeyaz)
      .copyWith(primary: anaYesil, onSurface: koyuMetin);
  return ThemeData(
    colorScheme: renkler,
    scaffoldBackgroundColor: kirikBeyaz,
    appBarTheme: const AppBarTheme(backgroundColor: kirikBeyaz, foregroundColor: koyuMetin, elevation: 0),
    chipTheme: ChipThemeData(
      selectedColor: anaYesil.withValues(alpha: 0.18),
      checkmarkColor: anaYesil,
      side: BorderSide(color: anaYesil.withValues(alpha: 0.4)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
