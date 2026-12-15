import 'package:alerjapp/alerjenler.dart';
import 'package:alerjapp/oneri.dart';
import 'package:alerjapp/sozluk.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sözlükte en az 50 besin, kimlikler tekil, altı dilde ad', () {
    expect(besinler.length, greaterThanOrEqualTo(50));
    expect(besinler.map((b) => b.id).toSet().length, besinler.length);
    for (final b in besinler) {
      for (final dil in ['tr', 'en', 'ar', 'es', 'de', 'fr']) {
        expect(b.ad(dil), isNotEmpty, reason: '${b.id} $dil');
      }
    }
  });

  test('besinBul kimlik ya da herhangi bir dildeki adla bulur', () {
    expect(besinBul('domates')?.id, 'domates');
    expect(besinBul('Tomato')?.id, 'domates');
    expect(besinBul('طماطم')?.id, 'domates');
    expect(besinBul('yok böyle bir şey'), isNull);
  });

  test('domates her dilde bulunur (Tukas salça kaydı Fransızca)', () {
    final d = besinBul('domates')!;
    for (final metin in ['Tomates', 'Tomato', 'en:tomato-paste', 'domates salçası', 'Tomaten', 'معجون طماطم']) {
      expect(bul(d, metin), isNotNull, reason: metin);
    }
    expect(bul(d, 'şeker, tuz'), isNull);
  });

  test('besin kalıpları yaygın tuzaklara düşmez', () {
    expect(bul(besinBul('uzum')!, 'grapefruit'), isNull);
    expect(bul(besinBul('fasulye')!, 'cocoa beans'), isNull);
    expect(bul(besinBul('biber')!, 'karabiber'), isNull);
    expect(bul(besinBul('elma')!, 'pineapple'), isNull);
  });

  group('girdiCoz', () {
    test('standart alerjen yazılırsa o çip seçilir', () {
      expect(girdiCoz('süt', 'tr'), isA<StandartAlerjen>().having((s) => s.alerjenler.map((a) => a.id), 'id', ['sut']));
      expect(girdiCoz('Milk', 'en'), isA<StandartAlerjen>());
      expect(girdiCoz('süt alerjisi', 'tr'), isA<StandartAlerjen>());
      expect((girdiCoz('karides', 'tr') as StandartAlerjen).alerjenler.single.id, 'kabuklu');
    });

    test('sözlükteki besin bulunur, yabancı ad Türkçe kimliğe bağlanır', () {
      expect((girdiCoz('domates', 'tr') as SozlukBesini).besin.id, 'domates');
      expect((girdiCoz('tomato', 'en') as SozlukBesini).besin.id, 'domates');
      expect((girdiCoz('Çilek', 'tr') as SozlukBesini).besin.id, 'cilek');
    });

    test('yazım hatasına öneri', () {
      for (final yazilan in ['domat', 'domes', 'domatez']) {
        final s = girdiCoz(yazilan, 'tr');
        expect(s, isA<Belirsiz>(), reason: yazilan);
        expect((s as Belirsiz).oneriler.first.besin?.id, 'domates', reason: yazilan);
      }
      final su = girdiCoz('su', 'tr') as Belirsiz;
      final adlar = su.oneriler.map((o) => o.alerjen?.id ?? o.besin?.id).toList();
      expect(adlar, containsAll(['susam', 'sut']));
    });

    test('anlamsız kısa girdi geçersiz, uzun bilinmeyen kelime tanınmayan', () {
      expect(girdiCoz('xq', 'tr'), isA<Gecersiz>());
      expect(girdiCoz('  ', 'tr'), isA<Gecersiz>());
      expect(girdiCoz('zzyzxqw', 'tr'), isA<Taninmayan>());
    });
  });

  test('damerau mesafesi', () {
    expect(mesafe('domes', 'domates'), 2);
    expect(mesafe('susma', 'susam'), 1);
    expect(mesafe('abc', 'abc'), 0);
  });
}
