import 'dart:convert';

import 'package:alerjapp/ayarlar.dart';
import 'package:alerjapp/depo.dart';
import 'package:alerjapp/off_api.dart';
import 'package:alerjapp/profil.dart';
import 'package:alerjapp/urun.dart';
import 'package:alerjapp/urun_servisi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Urun urun(String barkod, [String metin = 'şeker']) =>
    Urun(barkod: barkod, adlar: {'': 'Ürün $barkod'}, metinler: [metin]);

http.Response bulundu(String ad, [String metin = 'şeker']) => http.Response.bytes(
    utf8.encode(jsonEncode({'status': 1, 'product': {'product_name': ad, 'ingredients_text': metin}})), 200);

void main() {
  late Depo depo;
  final simdi = DateTime(2026, 12, 16, 12);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    depo = await Depo.ac();
  });

  group('Depo', () {
    test('profil yoksa null, yazılınca aynısı okunur', () async {
      expect(depo.profilOku(), isNull);
      await depo.profilYaz(const Profil(ad: 'Mert', alerjenIdleri: ['sut'], digerleri: ['domates']));
      final p = depo.profilOku()!;
      expect(p.ad, 'Mert');
      expect(p.alerjenIdleri, ['sut']);
      expect(p.digerleri, ['domates']);
    });

    test('bozuk profil kaydı çökertmez', () async {
      SharedPreferences.setMockInitialValues({'profil': '{bozuk'});
      expect((await Depo.ac()).profilOku(), isNull);
    });

    test('ürün zamanıyla okunur, geçmişin başına geçer, tekrar etmez', () async {
      await depo.urunYaz(urun('11111111'), zaman: simdi);
      await depo.urunYaz(urun('22222222'), zaman: simdi);
      await depo.urunYaz(urun('11111111'), zaman: simdi);
      final (u, t) = depo.urunOku('11111111')!;
      expect((u.ad('tr'), t), ('Ürün 11111111', simdi));
      expect(depo.gecmis(), ['11111111', '22222222']);
    });

    test('geçmiş 50 ile sınırlı, düşen ürün önbellekten de silinir', () async {
      for (var i = 0; i < 51; i++) {
        await depo.urunYaz(urun('${10000000 + i}'), zaman: simdi);
      }
      expect(depo.gecmis().length, 50);
      expect(depo.gecmis().first, '10000050');
      expect(depo.urunOku('10000000'), isNull);
      expect(depo.urunOku('10000001'), isNotNull);
    });

    test('geçmişten tek ürün ya da hepsi silinir', () async {
      await depo.urunYaz(urun('11111111'), zaman: simdi);
      await depo.urunYaz(urun('22222222'), zaman: simdi);
      await depo.gecmistenSil('11111111');
      expect(depo.gecmis(), ['22222222']);
      expect(depo.urunOku('11111111'), isNull);
      await depo.gecmisiTemizle();
      expect(depo.gecmis(), isEmpty);
      expect(depo.urunOku('22222222'), isNull);
    });

    test('bozuk ürün kaydı yok sayılır ve silinir', () async {
      SharedPreferences.setMockInitialValues({'urun4:11111111': '{"t":1,"u":{}}', 'gecmis': ['11111111']});
      final d = await Depo.ac();
      expect(d.urunOku('11111111'), isNull);
      expect((await SharedPreferences.getInstance()).getString('urun4:11111111'), isNull);
    });

    test('ilk sürümün önbellek kayıtları açılışta temizlenir', () async {
      SharedPreferences.setMockInitialValues({
        'profil': '{"ad":"Mert","alerjenIdleri":["sut"],"digerleri":["domates"]}',
        'urun:3017620422003': '{"barkod":"3017620422003"}',
        'gecmis': ['3017620422003'],
      });
      final d = await Depo.ac();
      expect(d.gecmis(), isEmpty);
      expect((await SharedPreferences.getInstance()).getKeys(), isNot(contains('urun:3017620422003')));
      expect(d.profilOku()!.digerleri, ['domates']);
    });

    test('ayarlar ve onay kalıcı; hepsini sil her şeyi siler', () async {
      expect(depo.ayarlarOku().tema, ThemeMode.system);
      await depo.ayarlarYaz(const Ayarlar(dil: 'ar', tema: ThemeMode.dark, besinGoster: false, titresim: false));
      await depo.onayYaz(1, simdi);
      final yeni = await Depo.ac();
      final a = yeni.ayarlarOku();
      expect((a.dil, a.tema, a.besinGoster, a.titresim), ('ar', ThemeMode.dark, false, false));
      expect(yeni.onaySurumu(), 1);
      await yeni.hepsiniSil();
      expect((yeni.onaySurumu(), yeni.profilOku(), yeni.ayarlarOku().dil), (0, null, null));
    });
  });

  group('UrunServisi', () {
    UrunServisi servis(MockClient c, [DateTime? saat]) =>
        UrunServisi(depo, OffApi(client: c), saat: () => saat ?? simdi);

    test('7 günden yeni kayıt ağa gitmeden döner', () async {
      var cagri = 0;
      await depo.urunYaz(urun('96385074'), zaman: simdi.subtract(const Duration(days: 6)));
      final g = await servis(MockClient((_) async {
        cagri++;
        return http.Response('', 500);
      })).getir('96385074');
      expect((g.urun!.ad('tr'), g.eski, g.degisti, cagri), ('Ürün 96385074', false, false, 0));
    });

    test('süresi geçmiş kayıt yeniden çekilir; içerik değiştiyse haber verir', () async {
      await depo.urunYaz(urun('96385074', 'su, şeker'), zaman: simdi.subtract(const Duration(days: 8)));
      final g = await servis(MockClient((_) async => bulundu('Yeni', 'su, şeker, fındık'))).getir('96385074');
      expect((g.urun!.ad('tr'), g.degisti, g.eski), ('Yeni', true, false));
      expect(depo.urunOku('96385074')!.$2, simdi);
    });

    test('içerik aynıysa değişti denmez', () async {
      await depo.urunYaz(urun('96385074', 'su, şeker'), zaman: simdi.subtract(const Duration(days: 8)));
      final g = await servis(MockClient((_) async => bulundu('Yeni', 'Su,  ŞEKER'))).getir('96385074');
      expect(g.degisti, isFalse);
    });

    test('ağ yokken eski kayıt "eski" işaretiyle döner', () async {
      await depo.urunYaz(urun('96385074'), zaman: simdi.subtract(const Duration(days: 30)));
      final g = await servis(MockClient((_) async => throw http.ClientException('yok'))).getir('96385074');
      expect((g.urun!.ad('tr'), g.eski), ('Ürün 96385074', true));
    });

    test('yeni ürün önbelleğe ve geçmişe yazılır', () async {
      final g = await servis(MockClient((_) async => bulundu('Yeni'))).getir('96385074');
      expect(g.urun!.ad('tr'), 'Yeni');
      expect(depo.gecmis(), ['96385074']);
    });

    test('bulunamayan ürün yazılmaz', () async {
      final g = await servis(MockClient((_) async => http.Response('', 404))).getir('96385074');
      expect(g.urun, isNull);
      expect(depo.gecmis(), isEmpty);
    });

    test('internet yok ve kayıt yok → BaglantiHatasi', () async {
      await expectLater(servis(MockClient((_) async => throw http.ClientException('yok'))).getir('96385074'),
          throwsA(isA<BaglantiHatasi>()));
    });
  });
}
