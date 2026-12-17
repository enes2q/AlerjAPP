import 'package:alerjapp/alerjenler.dart';
import 'package:flutter_test/flutter_test.dart';

String? b(String id, String metin) => bul(alerjenBul(id)!, metin);

void main() {
  test('19 alerjen, her birinin altı dilde adı var', () {
    expect(alerjenler.length, 19);
    for (final a in alerjenler) {
      for (final dil in ['tr', 'en', 'ar', 'es', 'de', 'fr']) {
        expect(a.ad(dil), isNotEmpty, reason: '${a.id} $dil');
      }
    }
    expect(alerjenler.map((a) => a.id).toSet().length, 19);
  });

  group('metinde bulunur (Enes logic.py örnekleri)', () {
    for (final (id, metin) in [
      ('gluten', 'buğday unu, tuz'), ('gluten', 'Un, su, tuz'), ('gluten', 'sugar, flour'),
      ('findik', 'Fındık püresi'), ('sut', 'SÜT TOZU'), ('sut', 'skimmed _MILK_ powder'),
      ('sut', 'yağsız süt tozu'), ('antep_fistigi', 'antep fıstığı'),
      ('yer_fistigi', 'yerfıstığı ezmesi'), ('sulfit', 'koruyucu (E-223)'),
      ('balik', 'balığı'), ('yumurta', 'pastörize yumurta sarısı'),
      ('kabuklu_yemis', 'Fındık püresi'), ('kabuklu_yemis', 'mixed nuts'),
    ]) {
      test('$id ← $metin', () => expect(b(id, metin), isNotNull));
    }
  });

  group('benzer kelimeler alarm vermez', () {
    for (final (id, metin) in [
      ('gluten', 'glutensiz, mısır nişastası, maltodekstrin'), ('gluten', 'rice flour, salt'),
      ('gluten', 'karabuğday, tuz'), ('sut', 'kakao yağı, şeker'), ('sut', 'cocoa butter, sugar'),
      ('findik', 'hindistan cevizi, şeker'), ('kabuklu_yemis', 'hindistan cevizi, şeker'),
      ('ceviz', 'hindistan cevizi'), ('findik', 'yer fıstığı, tuz'), ('soya', 'soyulmuş domates, tuz'),
      ('yer_fistigi', 'antep fıstığı, şeker'), ('yer_fistigi', 'water, arachidic acid'),
      ('yumurta', 'eggplant'), ('sut', 'lait de coco, laitue'), ('ceviz', 'nuez moscada'),
      ('gluten', 'harina de arroz'), ('yumurta', 'شوكولاتة بيضاء'), ('gluten', 'طحينة'),
      ('sut', 'leche de soja'), ('sut', 'Kokosmilch'), ('sut', 'Kokosnussmilch'), ('sut', 'Hafermilch'),
      ('sut', 'Milchsäure'), ('sut', 'Kakaobutter'), ('gluten', 'Buchweizen'), ('gluten', 'Maisgrieß'),
      ('gluten', 'malzeme'),
    ]) {
      test('$id ✗ $metin', () => expect(b(id, metin), isNull));
    }
  });

  group('diğer dillerde bulunur', () {
    for (final (id, metin) in [
      ('sut', 'Agua, azúcar, leche en polvo'), ('sut', 'lait écrémé'), ('sut', 'Vollmilchpulver, Milch'),
      ('sut', 'سكر، حليب مجفف'), ('sut', 'الحليب'), ('gluten', 'farine de blé'), ('gluten', 'Weizenmehl'),
      ('gluten', 'harina de trigo'), ('gluten', 'دقيق القمح'), ('findik', 'noisettes 13%'),
      ('findik', 'Haselnüsse'), ('findik', 'avellanas'), ('findik', 'بندق'), ('yumurta', 'huevo'),
      ('yumurta', 'œufs frais'), ('yumurta', 'Eigelb'), ('yer_fistigi', 'cacahuète'),
      ('yer_fistigi', 'Erdnüsse'), ('soya', 'lécithine de soja'), ('susam', 'sésamo'),
      ('susam', 'طحينة'), ('balik', 'thon'), ('balik', 'pescado'), ('kabuklu', 'crevettes'),
      ('yumusakcalar', 'mejillones'), ('hardal', 'Senf'), ('kereviz', 'céleri'),
      ('sulfit', 'anhydride sulfureux'), ('lupin', 'altramuz'), ('badem', 'Mandeln'),
      ('kaju', 'noix de cajou'), ('ceviz', 'Walnüsse'), ('sut', 'Magermilchpulver'), ('sut', 'Süßmolkenpulver'),
      ('sut', 'Frischkäse'), ('sut', 'Schlagsahne'), ('sut', 'Sauerrahm'), ('sut', 'Markenbutter'),
      ('gluten', 'Hartweizengrieß'), ('gluten', 'Vollkornhafer'), ('yumurta', 'Hühnereiweiß'),
      ('kaju', 'nuez de la India'),
    ]) {
      test('$id ← $metin', () => expect(b(id, metin), isNotNull));
    }
  });

  test('kanıt üründeki yazımla, uzun parça kırpılarak döner', () {
    expect(b('sut', 'Şeker, yağsız _süt_ tozu (%5)'), 'yağsız süt tozu');
    final uzun = b('sut', '${'x ' * 100}süt ${'y ' * 100}')!;
    expect(uzun, contains('süt'));
    expect(uzun.length, lessThanOrEqualTo(82));
  });

  test('tek tek yemişler genel "nuts" ifadesini genel olarak tanır', () {
    final findik = alerjenBul('findik')!;
    expect(findik.genelEtiket, 'nuts');
    expect(genelYemisBul('may contain nuts'), isNotNull);
    expect(genelYemisBul('kuruyemiş karışımı'), isNotNull);
    expect(genelYemisBul('coconut'), isNull);
  });
}
