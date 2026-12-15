import 'dart:convert';
import 'dart:io';

import 'package:alerjapp/alerjenler.dart';
import 'package:alerjapp/ayarlar.dart';
import 'package:alerjapp/sozluk.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> arb(String dil) =>
    jsonDecode(File('lib/l10n/app_$dil.arb').readAsStringSync()) as Map<String, dynamic>;

Set<String> anahtarlar(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@')).toSet();

final _yerTutucu = RegExp(r'\{(\w+)\}');

void main() {
  final sablon = arb('tr');

  for (final dil in Ayarlar.diller) {
    test('$dil: şablonla aynı anahtarlar, boş metin yok, aynı yer tutucular', () {
      final m = arb(dil);
      expect(m['@@locale'], dil);
      expect(anahtarlar(m), anahtarlar(sablon));
      for (final k in anahtarlar(m)) {
        final metin = m[k] as String;
        expect(metin.trim(), isNotEmpty, reason: '$dil.$k');
        expect(_yerTutucu.allMatches(metin).map((e) => e[1]).toSet(),
            _yerTutucu.allMatches(sablon[k] as String).map((e) => e[1]).toSet(), reason: '$dil.$k');
      }
    });
  }

  test('hiçbir metin "güvenli" demez', () {
    final yasak = RegExp(r'güvenli|\bsafe\b|آمن|seguro|sicher|sûr', caseSensitive: false);
    for (final dil in Ayarlar.diller) {
      for (final e in arb(dil).entries.where((e) => e.value is String)) {
        expect(yasak.hasMatch(e.value as String), isFalse, reason: '$dil.${e.key}: ${e.value}');
      }
    }
  });

  test('alerjen ve besin adları her dilde var', () {
    for (final a in [...alerjenler, ...besinler]) {
      expect(a.adlar.keys.toSet(), containsAll(Ayarlar.diller), reason: a.id);
    }
  });
}
