import 'package:alerjapp/durum.dart';
import 'package:alerjapp/yasal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final dil in ['tr', 'en']) {
    test('$dil: gizlilik metni iki veri sorumlusunu ve e-postayı yazar', () {
      expect(
        gizlilikMetni(dil),
        allOf(contains('Mert Can Yıldırım'), contains('Enes Küçükşahin'), contains('alerjapp@outlook.com')),
      );
    });

    test('$dil: kullanım koşullarında iletişim e-postası var', () {
      expect(kosullarMetni(dil), contains('alerjapp@outlook.com'));
    });
  }

  test('metinler değişti: herkes yeni metni yeniden onaylar', () {
    expect(UygulamaDurumu.onaySurumu, 2);
  });
}
