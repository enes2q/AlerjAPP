import 'package:alerjapp/alerjenler.dart';
import 'package:alerjapp/analiz.dart';
import 'package:alerjapp/profil.dart';
import 'package:alerjapp/urun.dart';
import 'package:flutter_test/flutter_test.dart';

Urun urun(
  List<String> metinler, {
  List<Madde> maddeler = const [],
  List<String> alerjen = const [],
  List<String> eser = const [],
  String ad = 'Test Ürünü',
}) =>
    Urun(
      barkod: '1',
      adlar: {'': ad},
      metinler: metinler,
      maddeler: maddeler,
      alerjenEtiketleri: alerjen,
      eserEtiketleri: eser,
    );

Profil profil(List<String> ids, [List<String> diger = const []]) =>
    Profil(ad: 'Test', alerjenIdleri: ids, digerleri: diger);

Durum durum(Urun? u, List<String> ids, [List<String> diger = const []]) => analizEt(u, profil(ids, diger)).durum;

void main() {
  test('her alerjenin OFF etiketi kırmızı; tek tek yemişlerde genel "nuts" turuncu', () {
    for (final a in alerjenler) {
      if (a.etiket != null) {
        expect(durum(urun(['sugar'], alerjen: ['en:${a.etiket}']), [a.id]), Durum.kirmizi, reason: a.id);
      } else {
        final s = analizEt(urun(['sugar'], alerjen: ['en:nuts']), profil([a.id]));
        expect((s.durum, s.bulgular.single.neden), (Durum.turuncu, Neden.genelYemis), reason: a.id);
      }
    }
  });

  test('içindekilerde bulunur', () {
    for (final (id, metin) in [
      ('gluten', 'buğday unu, tuz'), ('gluten', 'Un, su, tuz'), ('gluten', 'sugar, flour'),
      ('findik', 'Fındık püresi'), ('sut', 'SÜT TOZU'), ('sut', 'skimmed _MILK_ powder'),
      ('antep_fistigi', 'antep fıstığı'), ('yer_fistigi', 'yerfıstığı ezmesi'), ('sulfit', 'koruyucu (E-223)'),
      ('balik', 'balığı'), ('yumurta', 'pastörize yumurta sarısı'), ('sut', 'Sucre, lait écrémé en poudre'),
    ]) {
      final s = analizEt(urun([metin]), profil([id]));
      expect((s.durum, s.bulgular.single.neden), (Durum.kirmizi, Neden.icindekilerde), reason: metin);
    }
  });

  test('benzer kelimeler alarm vermez ve okunabilen listede yeşil olur', () {
    for (final (id, metin) in [
      ('gluten', 'glutensiz, mısır nişastası, maltodekstrin'), ('gluten', 'rice flour, salt'),
      ('gluten', 'karabuğday, tuz'), ('sut', 'kakao yağı, şeker'), ('sut', 'cocoa butter, sugar'),
      ('findik', 'hindistan cevizi, şeker'), ('findik', 'yer fıstığı, tuz'), ('soya', 'soyulmuş domates, tuz'),
      ('yer_fistigi', 'antep fıstığı, şeker'), ('yer_fistigi', 'water, arachidic acid'),
    ]) {
      expect(durum(urun([metin]), [id]), Durum.yesil, reason: metin);
    }
  });

  test('kanıt üründeki yazımla gösterilir', () {
    final s = analizEt(urun(['Şeker, yağsız _süt_ tozu (%5)']), profil(['sut']));
    expect(s.bulgular.single.kanit, 'yağsız süt tozu');
  });

  test('yabancı dilde tanınan madde (OFF kimliği)', () {
    expect(durum(urun([], maddeler: const [Madde('en:hazelnut', true)]), ['findik']), Durum.kirmizi);
  });

  test('Tukas salça: Fransızca "Tomates" + en:tomato, profilde domates → kırmızı', () {
    final tukas = urun(['Tomates', 'Tomato'], maddeler: const [Madde('en:tomato', true)], ad: 'Tukas Tomato Paste');
    final s = analizEt(tukas, profil([], ['domates']));
    expect(s.durum, Durum.kirmizi);
    expect(s.bulgular.single.ad, 'domates');
  });

  test('eser miktar turuncu, en kötü sonuç kazanır ve başa gelir', () {
    expect(durum(urun(['şeker'], eser: ['en:nuts']), ['badem']), Durum.turuncu);
    final s = analizEt(urun(['şeker, süt tozu'], eser: ['en:nuts']), profil(['gluten', 'badem', 'sut']));
    expect(s.durum, Durum.kirmizi);
    expect(s.bulgular.map((b) => (b.ad, b.durum)).toList(),
        [('sut', Durum.kirmizi), ('badem', Durum.turuncu), ('gluten', Durum.yesil)]);
  });

  test('genel yemiş ifadesi tek tek yemiş seçene turuncu', () {
    final s = analizEt(urun(['şeker, kuruyemiş karışımı']), profil(['findik']));
    expect((s.durum, s.bulgular.single.neden), (Durum.turuncu, Neden.genelYemis));
    expect(durum(urun(['şeker, fındık']), ['kabuklu_yemis']), Durum.kirmizi);
  });

  test('eşleşme yok → yeşil', () {
    expect(durum(urun(['su, şeker']), ['gluten']), Durum.yesil);
  });

  test('veri yoksa ya da bilinmeyen dildeyse asla yeşil değil', () {
    expect(durum(urun([]), ['sut']), Durum.sari);
    expect(durum(urun([], alerjen: ['en:soybeans']), ['sut']), Durum.sari);
    // Lehçe: hiçbir kelimesini bilmiyoruz ("mleko" süt demek).
    final s = analizEt(urun(['Woda, cukier, mleko w proszku']), profil(['sut']));
    expect((s.durum, s.bulgular.single.neden), (Durum.sari, Neden.okunamadi));
  });

  test('Almanca bileşik kelimedeki süt yeşile kaçmaz', () {
    expect(durum(urun(['Zucker, Magermilchpulver, Palmöl']), ['sut']), Durum.kirmizi);
  });

  test('bilmediğimiz dilde tek madde bile yeşili engeller', () {
    const taninan = [Madde('en:sugar', true), Madde('en:palm-oil', true), Madde('en:cocoa', true)];
    expect(durum(urun([], maddeler: taninan), ['sut']), Durum.yesil);
    final s = analizEt(urun([], maddeler: const [...taninan, Madde('it:latte in polvo', false)]), profil(['sut']));
    expect((s.durum, s.bulgular.single.neden), (Durum.sari, Neden.okunamadi));
  });

  test('sözlükte olmayan kelime bulunursa kırmızı, bulunmazsa sarı (asla yeşil)', () {
    expect(durum(urun(['su, zerdeçal tozu']), [], ['zerdeçal']), Durum.kirmizi);
    final s = analizEt(urun(['su, şeker']), profil(['sut'], ['zerdeçal']));
    expect(s.durum, Durum.sari);
    expect(s.bulgular.first.neden, Neden.sozlukteYok);
  });

  test('sözlükteki besin standart alerjen gibi davranır', () {
    expect(durum(urun(['su, kivi püresi']), [], ['kivi']), Durum.kirmizi);
    expect(durum(urun(['su, şeker']), [], ['kivi']), Durum.yesil);
  });

  test('eski profilde "Diğer"e yazılmış standart alerjen tek bulgu olur', () {
    final s = analizEt(urun(['şeker'], alerjen: ['en:milk']), profil(['sut'], ['Süt']));
    expect(s.bulgular.single.ad, 'sut');
    expect(s.durum, Durum.kirmizi);
  });

  test('yanlış girilmiş kısa listeye yeşil denmez', () {
    expect(
        durum(urun(['yag doymus trans yag karbonhidrat protéines'], ad: 'Peripella Kakaolu Fındıklı Krema'), ['findik']),
        Durum.sari);
    expect(durum(urun(['Sũ'], ad: "Mc vitie's"), ['sut']), Durum.sari);
    expect(durum(urun(['Süzme çiçek balı'], ad: 'Yayla Çiçek Balı'), ['sut']), Durum.yesil);
  });

  test('adında geçen alerjen', () {
    for (final (ad, id, beklenen) in [
      ('Fındıklı Gofret', 'findik', Durum.sari), ('Glutensiz Bisküvi', 'gluten', Durum.yesil),
      ('Hindistan Cevizli Bar', 'findik', Durum.yesil), ('Çilekli Bar', 'findik', Durum.yesil),
    ]) {
      expect(durum(urun(['su, şeker, tuz'], ad: ad), [id]), beklenen, reason: ad);
    }
  });

  test('etiket: çevrilebilen yabancı etiket bulunur, çevrilemeyen varsa yeşil denmez', () {
    expect(durum(urun(['su, şeker'], alerjen: ['es:lacteos']), ['sut']), Durum.kirmizi);
    expect(durum(urun(['su, şeker'], alerjen: ['pl:mleko']), ['sut']), Durum.sari);
  });

  test('ürün yok ve boş profil', () {
    final yok = analizEt(null, profil(['sut']));
    expect((yok.durum, yok.urunYok), (Durum.sari, true));
    expect(yok.bulgular, isEmpty);
    final bos = analizEt(urun(['su']), profil([]));
    expect(bos.durum, Durum.sari);
    expect(bos.bulgular, isEmpty);
  });

  test('içindekiler işaretlenir', () {
    const metin = 'Şeker, _süt_ tozu (%5), kivi.';
    final parcalar = isaretle(metin, profil(['sut'], ['kivi']));
    expect(parcalar.map((p) => p.$1).join(), metin);
    expect([for (final (p, var_) in parcalar) if (var_) p.trim()], ['_süt_ tozu', 'kivi']);
    expect(isaretle(metin, profil([])).any((p) => p.$2), isFalse);
  });
}
