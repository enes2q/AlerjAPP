import 'package:flutter/material.dart';

import 'analiz.dart';

const kirikBeyaz = Color(0xFFFAF8F3);
const anaYesil = Color(0xFF2E7D32);
const acikYesil = Color(0xFF81C784);
const koyuMetin = Color(0xFF1F2A1F);
const koyuZemin = Color(0xFF121512);

/// Durum renkleri iki temada da aynı: uyarı rengi temaya göre değişmemeli.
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
      // Onay işareti "güvenli" der; burada yalnızca "içindekiler okundu" diyoruz.
      Durum.yesil => Icons.content_paste_search,
    };

ThemeData acikTema() => _tema(ColorScheme.fromSeed(seedColor: anaYesil, surface: kirikBeyaz)
    .copyWith(primary: anaYesil, onPrimary: Colors.white, onSurface: koyuMetin));

ThemeData koyuTema() => _tema(ColorScheme.fromSeed(seedColor: anaYesil, brightness: Brightness.dark, surface: koyuZemin)
    .copyWith(primary: acikYesil, onPrimary: koyuMetin));

ThemeData _tema(ColorScheme renkler) => ThemeData(
      colorScheme: renkler,
      scaffoldBackgroundColor: renkler.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: renkler.surface,
        foregroundColor: renkler.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      chipTheme: ChipThemeData(
        selectedColor: renkler.primary.withValues(alpha: 0.22),
        checkmarkColor: renkler.primary,
        side: BorderSide(color: renkler.primary.withValues(alpha: 0.45)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: renkler.primary.withValues(alpha: 0.22),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, color: renkler.onSurface)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
    );
