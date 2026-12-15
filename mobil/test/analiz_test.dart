import 'package:alerjapp/analiz.dart';
import 'package:alerjapp/profil.dart';
import 'package:alerjapp/urun.dart';
import 'package:flutter_test/flutter_test.dart';

Urun urun({List<String> icindekiler = const [], List<String> alerjen = const [], List<String> eser = const []}) =>
    Urun(
      barkod: '123',
      ad: 'Test Ürünü',
      marka: 'Test',
      icindekiler: icindekiler,
      alerjenEtiketleri: alerjen,
      eserEtiketleri: eser,
    );

Profil profil(List<String> ids, [List<String> diger = const []]) =>
    Profil(ad: 'Test', alerjenIdleri: ids, digerleri: diger);

void main() {
  test('alerjen etiketi → kırmızı', () {
    final s = analizEt(urun(alerjen: ['milk']), profil(['sut']));
    expect(s.durum, Durum.kirmizi);
    expect(s.bulgular.single.yer, 'alerjen etiketinde');
    expect(s.bulgular.single.alerjenAdi, 'Süt');
  });

  test('içindekilerde Türkçe karakter farkı yakalanır', () {
    final s = analizEt(urun(icindekiler: ['Fındık püresi']), profil(['findik']));
    expect(s.durum, Durum.kirmizi);
    expect(s.bulgular.single.yer, "içindekilerde: 'Fındık püresi'");
  });

  test('eser miktar → turuncu', () {
    final s = analizEt(urun(icindekiler: ['şeker'], eser: ['nuts']), profil(['badem']));
    expect(s.durum, Durum.turuncu);
    expect(s.bulgular.single.yer, 'eser miktar içerebilir');
  });

  test('eşleşme yok → yeşil', () {
    final s = analizEt(urun(icindekiler: ['su', 'şeker']), profil(['gluten']));
    expect(s.durum, Durum.yesil);
    expect(s.baslik, 'ALERJENLERİN BULUNAMADI');
    expect(s.bulgular, isEmpty);
  });

  test('veri yoksa sarı', () {
    expect(analizEt(urun(), profil(['sut'])).durum, Durum.sari);
  });

  test('yalnızca başka alerjenin etiketi var, içindekiler boş → sarı', () {
    expect(analizEt(urun(alerjen: ['soybeans']), profil(['sut'])).durum, Durum.sari);
  });

  test('ürün bulunamadı → sarı, veritabanında yok', () {
    final s = analizEt(null, profil(['sut']));
    expect(s.durum, Durum.sari);
    expect(s.aciklama, contains('Ürün veritabanında yok'));
  });

  test('çok alerjen: gofrette süt ve fındık iki bulgu', () {
    final s = analizEt(
      urun(icindekiler: ['şeker', 'süt tozu', 'fındık', 'kakao kitlesi']),
      profil(['sut', 'findik', 'yumurta']),
    );
    expect(s.durum, Durum.kirmizi);
    expect(s.bulgular.map((b) => b.alerjenAdi), ['Süt', 'Fındık']);
  });

  test('en kötü sonuç kazanır, turuncu bulgu da listelenir', () {
    final s = analizEt(urun(icindekiler: ['şeker'], alerjen: ['milk'], eser: ['nuts']), profil(['sut', 'badem']));
    expect(s.durum, Durum.kirmizi);
    expect(s.bulgular.map((b) => (b.alerjenAdi, b.durum)), [('Süt', Durum.kirmizi), ('Badem', Durum.turuncu)]);
  });

  test('diğer serbest metin içindekilerde aranır', () {
    final s = analizEt(urun(icindekiler: ['kivi']), profil([], ['Kivi']));
    expect(s.durum, Durum.kirmizi);
    expect(s.bulgular.single.alerjenAdi, 'Kivi');
  });

  test('soyulmuş domates soya sayılmaz', () {
    expect(analizEt(urun(icindekiler: ['soyulmuş domates']), profil(['soya'])).durum, Durum.yesil);
  });

  test('yer fıstığı ek yumuşamasına rağmen yakalanır', () {
    expect(analizEt(urun(icindekiler: ['yer fıstığı']), profil(['yer_fistigi'])).durum, Durum.kirmizi);
  });

  test('etiket bulunduysa içindekiler boş olsa da kırmızı', () {
    expect(analizEt(urun(alerjen: ['milk']), profil(['sut'])).durum, Durum.kirmizi);
  });

  test('hiçbir sonuç başlığında GÜVENLİ geçmez', () {
    final sonuclar = [
      analizEt(urun(icindekiler: ['su']), profil(['sut'])),
      analizEt(urun(), profil(['sut'])),
      analizEt(null, profil(['sut'])),
    ];
    for (final s in sonuclar) {
      expect('${s.baslik} ${s.aciklama}'.toUpperCase(), isNot(contains('GÜVENLİ')));
    }
  });
}
