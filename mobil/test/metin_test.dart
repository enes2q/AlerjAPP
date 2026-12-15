import 'package:alerjapp/alerjenler.dart';
import 'package:alerjapp/metin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sadelestir', () {
    test('büyük Türkçe I ve ı aynı i olur', () {
      expect(sadelestir('FINDIK'), 'findik');
      expect(sadelestir('fındık'), 'findik');
    });

    test('İ noktasız i olur, boşluklar teklenir ve kırpılır', () {
      expect(sadelestir('İçim  Yoğurt '), 'icim yogurt');
    });

    test('ü ve ş sadeleşir', () {
      expect(sadelestir('Süt Tozu'), 'sut tozu');
      expect(sadelestir('ŞEKER'), 'seker');
    });
  });

  group('icerir', () {
    test('kısa kelime kelime başında eşleşir', () {
      expect(icerir('inek sutu', 'sut'), isTrue);
      expect(icerir('sutlu krema', 'sut'), isTrue);
      expect(icerir('soya lesitini', 'soy'), isTrue);
      expect(icerir('oat flakes', 'oat'), isTrue);
    });

    test('kısa kelime kelime ortasında eşleşmez', () {
      expect(icerir('coated sugar', 'oat'), isFalse);
      expect(icerir('karpuz', 'rye'), isFalse);
    });

    test('uzun kelime alt dize olarak eşleşir', () {
      expect(icerir('yer fistigi ezmesi', 'yer fistig'), isTrue);
      expect(icerir('buttermilk', 'milk'), isTrue);
    });
  });

  group('alerjenler', () {
    test('17 alerjen var', () {
      expect(alerjenler.length, 17);
    });

    test('süt etiketi milk', () {
      expect(alerjenBul('sut')!.etiketler, ['milk']);
    });

    test('bilinmeyen id null döner', () {
      expect(alerjenBul('yok'), isNull);
    });

    test('kelimeler zaten sadeleştirilmiş', () {
      for (final a in alerjenler) {
        for (final k in a.kelimeler) {
          expect(k, sadelestir(k), reason: '${a.id}: $k');
        }
      }
    });

    test('soya listesinde çıplak "soy" yok (soyulmuş domates yakalanmasın)', () {
      expect(alerjenBul('soya')!.kelimeler, isNot(contains('soy')));
    });

    test('idler benzersiz', () {
      expect(alerjenler.map((a) => a.id).toSet().length, alerjenler.length);
    });
  });
}
