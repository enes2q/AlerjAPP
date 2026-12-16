/// Ekranların paylaştığı küçük yardımcılar.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';

import 'alerjenler.dart';
import 'analiz.dart';
import 'l10n/gen/app_localizations.dart';
import 'sozluk.dart';

/// pubspec.yaml'daki sürümle aynı olmalı (test kontrol eder).
const surum = '1.0.0';

String dilKodu(BuildContext context) => Localizations.localeOf(context).languageCode;

/// Bulgu adını (alerjen kimliği, sözlük kimliği ya da serbest metin) arayüz dilinde yazar.
String bulguAdi(String ad, String dil) =>
    (alerjenBul(ad) ?? besinler.where((b) => b.id == ad).firstOrNull)?.ad(dil) ?? ad;

String durumBasligi(S s, Durum d) => switch (d) {
      Durum.kirmizi => s.sonucKirmiziBaslik,
      Durum.turuncu => s.sonucTuruncuBaslik,
      Durum.sari => s.sonucSariBaslik,
      Durum.yesil => s.sonucYesilBaslik,
    };

String durumAlti(S s, Durum d) => switch (d) {
      Durum.kirmizi => s.sonucKirmiziAlt,
      Durum.turuncu => s.sonucTuruncuAlt,
      Durum.sari => s.sonucSariAlt,
      Durum.yesil => s.sonucYesilAlt,
    };

String durumKisa(S s, Durum d) => switch (d) {
      Durum.kirmizi => s.durumKirmizi,
      Durum.turuncu => s.durumTuruncu,
      Durum.sari => s.durumSari,
      Durum.yesil => s.durumYesil,
    };

String nedenMetni(S s, Bulgu b) => switch (b.neden) {
      Neden.icindekilerde => s.nedenIcindekilerde(b.kanit ?? ''),
      Neden.etikette => s.nedenEtikette,
      Neden.eserMiktar => s.nedenEserMiktar,
      Neden.genelYemis => b.kanit == null ? s.nedenGenelYemis : s.nedenGenelYemisKanit(b.kanit!),
      Neden.adindaVar => s.nedenAdindaVar,
      Neden.okunamadi => s.nedenOkunamadi,
      Neden.sozlukteYok => s.nedenSozlukteYok,
      Neden.eslesmeYok => s.nedenEslesmeYok,
    };

/// Besin anahtarı → (etiket, birim).
(String, String) besinEtiketi(S s, String anahtar) => switch (anahtar) {
      'energy-kcal' => (s.besinKalori, 'kcal'),
      'proteins' => (s.besinProtein, 'g'),
      'fat' => (s.besinYag, 'g'),
      'saturated-fat' => (s.besinDoymus, 'g'),
      'carbohydrates' => (s.besinKarbonhidrat, 'g'),
      'sugars' => (s.besinSeker, 'g'),
      'fiber' => (s.besinLif, 'g'),
      _ => (s.besinTuz, 'g'),
    };

/// "6,3 g" (tr) / "6.3 g" (en): ondalık ayırıcı dile göre.
String besinDegeri(double deger, String birim, String dil) =>
    '${NumberFormat(birim == 'kcal' ? '#,##0' : '#,##0.#', dil).format(deger)} $birim';

/// Yalnızca https bağlantısı, dış tarayıcıda. Açılamazsa kısa bir uyarı.
Future<void> baglantiAc(BuildContext context, String adres) async {
  final uri = Uri.parse(adres);
  final mesaj = ScaffoldMessenger.of(context);
  final hata = S.of(context).baglantiAcilamadi;
  var acildi = false;
  if (uri.scheme == 'https') {
    try {
      acildi = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      acildi = false;
    }
  }
  if (!acildi) mesaj.showSnackBar(SnackBar(content: Text(hata)));
}

String offUrunAdresi(String barkod) => 'https://world.openfoodfacts.org/product/$barkod';

/// İşaretli parçanın kenarlarındaki boşlukları işaretsiz ayırır: alt çizgi yalnızca kelimenin altında olsun.
List<(String, bool)> bosluklariAyir(List<(String, bool)> parcalar) => [
      for (final (metin, isaretli) in parcalar)
        if (!isaretli || metin.trim().isEmpty)
          (metin, false)
        else ...[
          if (RegExp(r'^\s+').stringMatch(metin) case final bas?) (bas, false),
          (metin.trim(), true),
          if (RegExp(r'\s+$').stringMatch(metin) case final son?) (son, false),
        ],
    ];

final _sagdanSola = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');

/// İçindekiler metni arayüz dilinden farklı yazılmış olabilir (Arapça ekranda İngilizce liste):
/// yönü metnin kendi harflerinden seç.
TextDirection metinYonu(String metin) => _sagdanSola.hasMatch(metin) ? TextDirection.rtl : TextDirection.ltr;
