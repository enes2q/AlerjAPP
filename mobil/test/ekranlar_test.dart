import 'dart:io';

import 'package:alerjapp/analiz.dart';
import 'package:alerjapp/ayarlar.dart';
import 'package:alerjapp/depo.dart';
import 'package:alerjapp/durum.dart';
import 'package:alerjapp/ekranlar/sonuc_ekrani.dart';
import 'package:alerjapp/ekranlar/tarama_ekrani.dart';
import 'package:alerjapp/l10n/gen/app_localizations.dart';
import 'package:alerjapp/main.dart';
import 'package:alerjapp/off_api.dart';
import 'package:alerjapp/ortak.dart';
import 'package:alerjapp/profil.dart';
import 'package:alerjapp/urun.dart';
import 'package:alerjapp/urun_servisi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profilJson = '{"ad":"Mert","alerjenIdleri":["sut","findik"],"digerleri":["domates"]}';
const _onayJson = '{"surum":${UygulamaDurumu.onaySurumu},"zaman":"2026-12-16T00:00:00.000"}'; // güncel metin onaylanmış

Future<UygulamaDurumu> uygulamayiAc(WidgetTester t, [Map<String, Object> kayit = const {}]) async {
  // Test ortamının dili İngilizce; uygulama telefonun dilini izler.
  t.platformDispatcher.localesTestValue = const [Locale('tr', 'TR')];
  addTearDown(t.platformDispatcher.clearLocalesTestValue);
  SharedPreferences.setMockInitialValues(kayit);
  final depo = await Depo.ac();
  final durum = UygulamaDurumu(depo);
  final api = OffApi(client: MockClient((_) async => http.Response('', 404)));
  await t.pumpWidget(AlerjApp(durum: durum, servis: UrunServisi(depo, api)));
  await t.pump();
  return durum;
}

/// Metin kutularının da kendi Scrollable'ı var: dıştaki listeyi kaydır.
Future<void> kaydir(WidgetTester t, Finder f, [double d = 200]) =>
    t.scrollUntilVisible(f, d, scrollable: find.byType(Scrollable).first);

Widget sar(Widget w, {String dil = 'tr', ThemeMode tema = ThemeMode.light}) => MaterialApp(
      locale: Locale(dil),
      themeMode: tema,
      darkTheme: ThemeData.dark(),
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      home: w,
    );

const _profil = Profil(ad: 'Mert', alerjenIdleri: ['sut', 'findik'], digerleri: ['domates']);

final _nutella = Urun(
  barkod: '3017620422003',
  adlar: const {'': 'Nutella'},
  marka: 'Ferrero',
  metinler: const ['Şeker, palm yağı, fındık (%13), yağsız süt tozu (%8,7), kakao'],
  alerjenEtiketleri: const ['en:milk', 'en:nuts'],
  besinler: const {'energy-kcal': 539, 'proteins': 6.3, 'fat': 30.9},
);

final _tukas = Urun(
  barkod: '8690508101310',
  adlar: const {'': 'Tukas Tomato Paste'},
  metinler: const ['Tomates'],
  maddeler: const [Madde('en:tomato', true)],
);

void main() {
  group('karşılama ve onay', () {
    testWidgets('iki kutu işaretlenmeden devam edilemez; onaydan sonra profil kurulur ve ana ekrana geçilir',
        (t) async {
      final durum = await uygulamayiAc(t);
      expect(find.text("AlerjApp'e hoş geldin"), findsOneWidget);

      Finder devam() => find.widgetWithText(FilledButton, 'Devam');
      await kaydir(t, devam());
      expect(t.widget<FilledButton>(devam()).onPressed, isNull);
      await t.tap(find.byType(Checkbox).first);
      await t.pump();
      expect(t.widget<FilledButton>(devam()).onPressed, isNull);
      await t.tap(find.byType(Checkbox).last);
      await t.pump();
      await t.ensureVisible(devam());
      await t.tap(devam());
      await t.pump();
      await t.pump();
      expect(durum.onayVar, isTrue);
      expect(find.text('Profilim'), findsOneWidget);

      Finder basla() => find.widgetWithText(FilledButton, 'Başla');
      await kaydir(t, basla());
      expect(t.widget<FilledButton>(basla()).onPressed, isNull);
      await kaydir(t, find.widgetWithText(FilterChip, 'Süt'), -200);
      await t.ensureVisible(find.widgetWithText(FilterChip, 'Süt'));
      await t.pump();
      await t.tap(find.widgetWithText(FilterChip, 'Süt'));
      await t.pump();
      await kaydir(t, basla());
      await t.ensureVisible(basla());
      await t.pump();
      expect(t.widget<FilledButton>(basla()).onPressed, isNotNull);
      await t.tap(basla());
      await t.pump();
      await t.pump();
      expect(durum.profil!.alerjenIdleri, ['sut']);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('dil düğmesi karşılamayı İngilizceye çevirir', (t) async {
      final durum = await uygulamayiAc(t);
      await t.tap(find.byIcon(Icons.language));
      await t.pumpAndSettle();
      await t.tap(find.text('English'));
      await t.pumpAndSettle();
      expect(durum.ayarlar.dil, 'en');
      expect(find.text('Welcome to AlerjApp'), findsOneWidget);
    });

    testWidgets('eski sürümden gelen (onaysız) profil onaydan sonra doğrudan ana ekrana gider', (t) async {
      final durum = await uygulamayiAc(t, {'profil': _profilJson});
      expect(find.text("AlerjApp'e hoş geldin"), findsOneWidget);
      await durum.onayla();
      await t.pump();
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('eski metni onaylamış kullanıcıya yeni metin yeniden sorulur', (t) async {
      final durum = await uygulamayiAc(t, {
        'profil': _profilJson,
        'onay': '{"surum":${UygulamaDurumu.onaySurumu - 1},"zaman":"2026-12-15T00:00:00.000"}',
      });
      expect(durum.onayVar, isFalse);
      expect(find.text("AlerjApp'e hoş geldin"), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });
  });

  group('ana ekran', () {
    testWidgets('alt menü: kamera, geçmiş, profil, ayarlar; geri tuşu önce kameraya döner', (t) async {
      await uygulamayiAc(t, {'profil': _profilJson, 'onay': _onayJson});
      for (final ad in ['Tara', 'Geçmiş', 'Profil', 'Ayarlar']) {
        expect(find.text(ad), findsOneWidget);
      }
      expect(find.byIcon(Icons.photo_camera), findsOneWidget);
      await t.tap(find.text('Ayarlar'));
      await t.pump();
      expect(find.text('Görünüm'), findsOneWidget);

      final geri = await t.binding.handlePopRoute();
      await t.pump();
      expect(geri, isTrue);
      expect(t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    });

    testWidgets('ayarlar: koyu tema, dil ve tüm verileri silme', (t) async {
      final durum = await uygulamayiAc(t, {'profil': _profilJson, 'onay': _onayJson});
      await t.tap(find.text('Ayarlar'));
      await t.pump();
      await t.tap(find.text('Koyu'));
      await t.pump();
      expect(durum.ayarlar.tema, ThemeMode.dark);
      expect(t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);

      await t.tap(find.text('Besin değerlerini göster'));
      await t.pump();
      expect(durum.ayarlar.besinGoster, isFalse);

      await t.tap(find.text('Dil'));
      await t.pumpAndSettle();
      await t.tap(find.text('العربية'));
      await t.pumpAndSettle();
      expect(find.text('الإعدادات'), findsWidgets);
      expect(Directionality.of(t.element(find.byType(NavigationBar))), TextDirection.rtl);

      await kaydir(t, find.text('حذف كل بياناتي'));
      await t.tap(find.text('حذف كل بياناتي'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'حذف'));
      await t.pumpAndSettle();
      expect(durum.profil, isNull);
      expect(durum.onayVar, isFalse);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('profil: yazım hatasına öneri, standart alerjen seçimi, tanınmayan kelime', (t) async {
      final durum = await uygulamayiAc(t, {'profil': _profilJson, 'onay': _onayJson});
      await t.tap(find.text('Profil'));
      await t.pump();
      final girdi = find.widgetWithText(TextField, 'Listede yoksa yaz: ör. domates, kivi');
      await kaydir(t, girdi);

      await t.enterText(girdi, 'çilk');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(find.text('"çilk" yazdın. Şunu mu demek istedin?'), findsOneWidget);
      await t.ensureVisible(find.widgetWithText(ActionChip, 'Çilek'));
      await t.pump();
      await t.tap(find.widgetWithText(ActionChip, 'Çilek'));
      await t.pump();
      expect(durum.profil!.digerleri, ['domates', 'cilek']);

      await t.enterText(girdi, 'yumurta');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(durum.profil!.alerjenIdleri, contains('yumurta'));

      await t.enterText(girdi, 'zzyzxqw');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      await t.ensureVisible(find.text('Yine de ekle'));
      await t.pump();
      await t.tap(find.text('Yine de ekle'));
      await t.pump();
      expect(durum.profil!.digerleri, ['domates', 'cilek', 'zzyzxqw']);

      await t.enterText(girdi, 'Domates');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(durum.profil!.digerleri.where((d) => d == 'domates').length, 1);
    });

    testWidgets('profil: klavye açıkken yazım önerisi kartı görünür alana kaydırılır', (t) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 2.625;
      addTearDown(t.view.reset);
      await uygulamayiAc(t, {'profil': _profilJson, 'onay': _onayJson});
      await t.tap(find.text('Profil'));
      await t.pump();
      final girdi = find.widgetWithText(TextField, 'Listede yoksa yaz: ör. domates, kivi');
      await kaydir(t, girdi);
      await t.ensureVisible(girdi);
      await t.showKeyboard(girdi);
      t.view.viewInsets = const FakeViewPadding(bottom: 900);
      await t.pumpAndSettle();

      await t.enterText(girdi, 'domes');
      await t.pumpAndSettle();
      expect(find.widgetWithText(ActionChip, 'Domates').hitTestable(), findsOneWidget);

      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.text('"domes" yazdın. Şunu mu demek istedin?').hitTestable(), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Domates').hitTestable(), findsOneWidget);
    });

    testWidgets('geçmiş: güncel profile göre renk, dokununca sonuç açılır', (t) async {
      final durum = await uygulamayiAc(t, {'profil': _profilJson, 'onay': _onayJson});
      await durum.depo.urunYaz(_tukas, zaman: DateTime.now());
      await t.tap(find.text('Geçmiş'));
      await t.pump();
      expect(find.text('Tukas Tomato Paste'), findsOneWidget);
      expect(find.byIcon(Icons.dangerous_outlined), findsOneWidget);
      await t.tap(find.text('Tukas Tomato Paste'));
      await t.pumpAndSettle();
      expect(find.text('İÇERİYOR — TÜKETME'), findsOneWidget);
      expect(find.text('Domates'), findsOneWidget);
    });
  });

  group('SonucEkrani', () {
    Widget sonuc(Urun? u, {bool besin = true, bool eski = false, bool degisti = false}) => SonucEkrani(
          barkod: u?.barkod ?? '96385074',
          urun: u,
          sonuc: analizEt(u, _profil),
          profil: _profil,
          besinGoster: besin,
          eski: eski,
          degisti: degisti,
        );

    testWidgets('kırmızı: başlık, bulgular, işaretli içindekiler, besin değerleri, kaynak', (t) async {
      await t.pumpWidget(sar(sonuc(_nutella)));
      expect(find.text('İÇERİYOR — TÜKETME'), findsOneWidget);
      expect(find.text('Süt'), findsOneWidget);
      expect(find.text('Fındık'), findsOneWidget);
      expect(find.text('İçindekilerde: yağsız süt tozu'), findsOneWidget);
      await t.scrollUntilVisible(find.text('539 kcal'), 200);
      expect(find.text('6,3 g'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Veriler: Open Food Facts katkıcıları (ODbL lisansı)'), 200);
      expect(find.textContaining('güvenli'), findsNothing);
    });

    testWidgets('besin değerleri ayardan kapatılabilir', (t) async {
      await t.pumpWidget(sar(sonuc(_nutella, besin: false)));
      await t.scrollUntilVisible(find.text('Yeni tarama'), 200);
      expect(find.text('539 kcal'), findsNothing);
    });

    testWidgets('ürün yok: sarı ve Open Food Facts\'e ekle', (t) async {
      await t.pumpWidget(sar(sonuc(null)));
      expect(find.text('ÜRÜN BULUNAMADI'), findsOneWidget);
      await t.scrollUntilVisible(find.text("Open Food Facts'e ekle"), 200);
    });

    testWidgets('eski kayıt ve değişen içerik notları', (t) async {
      await t.pumpWidget(sar(sonuc(_nutella, eski: true, degisti: true)));
      expect(find.textContaining('bir haftadan eski'), findsOneWidget);
      expect(find.textContaining('Tarif değişmiş olabilir'), findsOneWidget);
    });

    for (final dil in Ayarlar.diller) {
      for (final tema in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('$dil / ${tema.name}: küçük ekranda taşma yok', (t) async {
          t.view.physicalSize = const Size(720, 1280);
          t.view.devicePixelRatio = 2;
          addTearDown(t.view.reset);
          await t.pumpWidget(sar(sonuc(_nutella, eski: true, degisti: true), dil: dil, tema: tema));
          await t.pump();
          expect(t.takeException(), isNull);
          await t.scrollUntilVisible(find.text(S.of(t.element(find.byType(SonucEkrani))).yeniTarama), 300);
          expect(t.takeException(), isNull);
        });
      }
    }
  });

  test('gecerliBarkod kontrol hanesi doğru ilk değeri seçer', () {
    expect(gecerliBarkod([null, 'abc', '3017620422004', '3017620422003', '96385074']), '3017620422003');
    expect(gecerliBarkod(['123']), isNull);
  });

  test('sürüm pubspec ile aynı', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(RegExp(r'^version: (\S+)\+\d+$', multiLine: true).firstMatch(pubspec)![1], surum);
  });
}
