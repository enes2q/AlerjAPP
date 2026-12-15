import 'package:alerjapp/analiz.dart';
import 'package:alerjapp/depo.dart';
import 'package:alerjapp/ekranlar/gecmis_ekrani.dart';
import 'package:alerjapp/ekranlar/profil_ekrani.dart';
import 'package:alerjapp/ekranlar/sonuc_ekrani.dart';
import 'package:alerjapp/ekranlar/tarama_ekrani.dart';
import 'package:alerjapp/profil.dart';
import 'package:alerjapp/tema.dart';
import 'package:alerjapp/urun.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget uygulama(Widget ekran) => MaterialApp(theme: uygulamaTemasi(), home: ekran);

FilledButton kaydetDugmesi(WidgetTester t) =>
    t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Kaydet'));

void main() {
  late Depo depo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    depo = await Depo.ac();
  });

  group('ProfilEkrani', () {
    testWidgets('alerjen seçilmeden Kaydet pasif, Süt seçilince kaydeder ve sonraki ekrana geçer', (t) async {
      await t.pumpWidget(uygulama(ProfilEkrani(depo: depo, sonrakiEkran: const Text('TARAMA'))));
      expect(kaydetDugmesi(t).onPressed, isNull);

      await t.tap(find.widgetWithText(FilterChip, 'Süt'));
      await t.pump();
      expect(kaydetDugmesi(t).onPressed, isNotNull);

      await t.tap(find.widgetWithText(FilledButton, 'Kaydet'));
      await t.pumpAndSettle();
      expect(depo.profilOku()!.alerjenIdleri, ['sut']);
      expect(find.text('TARAMA'), findsOneWidget);
    });

    testWidgets('yalnızca Diğer alanına yazmak da Kaydet\'i açar', (t) async {
      await t.pumpWidget(uygulama(ProfilEkrani(depo: depo, sonrakiEkran: const Text('TARAMA'))));
      await t.enterText(find.widgetWithText(TextField, 'Diğer (virgülle ayır)'), ' , kivi ');
      await t.pump();
      expect(kaydetDugmesi(t).onPressed, isNotNull);

      await t.tap(find.widgetWithText(FilledButton, 'Kaydet'));
      await t.pumpAndSettle();
      expect(depo.profilOku()!.digerleri, ['kivi']);
    });

    testWidgets('kayıtlı profil açılınca seçili gelir', (t) async {
      await depo.profilYaz(const Profil(ad: 'Mert', alerjenIdleri: ['findik'], digerleri: []));
      await t.pumpWidget(uygulama(ProfilEkrani(depo: depo)));
      expect(t.widget<FilterChip>(find.widgetWithText(FilterChip, 'Fındık')).selected, isTrue);
      expect(find.text('Mert'), findsOneWidget);
    });
  });

  group('SonucEkrani', () {
    testWidgets('kırmızı sonuç başlığı, bulgu ve uyarı metnini gösterir', (t) async {
      const urun = Urun(
        barkod: '123',
        ad: 'Gofret',
        marka: 'Ülker',
        icindekiler: [],
        alerjenEtiketleri: ['milk'],
        eserEtiketleri: [],
      );
      final sonuc = analizEt(urun, const Profil(ad: '', alerjenIdleri: ['sut'], digerleri: []));
      await t.pumpWidget(uygulama(SonucEkrani(sonuc: sonuc, urun: urun)));

      expect(find.text('İÇERİYOR — TÜKETME'), findsOneWidget);
      expect(find.text('Süt — alerjen etiketinde'), findsOneWidget);
      expect(find.text('Gofret'), findsOneWidget);
      expect(find.text('Sonuçlar Open Food Facts verisine dayanır, paketteki listeyi kontrol edin.'), findsOneWidget);
      expect(find.textContaining('GÜVENLİ'), findsNothing);
      expect(find.text('Yeni tarama'), findsOneWidget);
    });

    testWidgets('ürün yoksa sarı ve veritabanında yok yazar', (t) async {
      final sonuc = analizEt(null, const Profil(ad: '', alerjenIdleri: ['sut'], digerleri: []));
      await t.pumpWidget(uygulama(SonucEkrani(sonuc: sonuc)));
      expect(find.text('KONTROL EDİLEMEDİ'), findsOneWidget);
      expect(find.textContaining('veritabanında yok'), findsOneWidget);
    });
  });

  testWidgets('GecmisEkrani rengi güncel profile göre hesaplar', (t) async {
    await depo.urunYaz(const Urun(
      barkod: '11111111',
      ad: 'Sütlü Çikolata',
      marka: '',
      icindekiler: ['şeker', 'süt tozu'],
      alerjenEtiketleri: [],
      eserEtiketleri: [],
    ));
    await depo.profilYaz(const Profil(ad: '', alerjenIdleri: ['sut'], digerleri: []));
    await t.pumpWidget(uygulama(GecmisEkrani(depo: depo)));
    expect(find.text('Sütlü Çikolata'), findsOneWidget);
    expect(find.text('İÇERİYOR — TÜKETME'), findsOneWidget);

    await depo.profilYaz(const Profil(ad: '', alerjenIdleri: ['gluten'], digerleri: []));
    await t.pumpWidget(uygulama(GecmisEkrani(key: UniqueKey(), depo: depo)));
    expect(find.text('ALERJENLERİN BULUNAMADI'), findsOneWidget);
  });

  test('gecerliBarkod ilk geçerli değeri seçer', () {
    expect(gecerliBarkod([null, 'abc', '8690504012345']), '8690504012345');
    expect(gecerliBarkod([]), isNull);
    expect(gecerliBarkod([null, 'http://x']), isNull);
  });

  test('durumRengi plandaki renkler', () {
    expect(durumRengi(Durum.kirmizi), const Color(0xFFC62828));
    expect(durumRengi(Durum.turuncu), const Color(0xFFEF6C00));
    expect(durumRengi(Durum.sari), const Color(0xFFF9A825));
    expect(durumRengi(Durum.yesil), const Color(0xFF2E7D32));
  });
}
