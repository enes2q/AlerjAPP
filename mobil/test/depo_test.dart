import 'package:alerjapp/depo.dart';
import 'package:alerjapp/off_api.dart';
import 'package:alerjapp/profil.dart';
import 'package:alerjapp/urun.dart';
import 'package:alerjapp/urun_servisi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Urun urun(String barkod) => Urun(
      barkod: barkod,
      ad: 'Ürün $barkod',
      marka: '',
      icindekiler: const ['şeker'],
      alerjenEtiketleri: const [],
      eserEtiketleri: const [],
    );

void main() {
  late Depo depo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    depo = await Depo.ac();
  });

  group('Depo', () {
    test('profil yoksa null, yazılınca aynısı okunur', () async {
      expect(depo.profilOku(), isNull);
      await depo.profilYaz(const Profil(ad: 'Mert', alerjenIdleri: ['sut'], digerleri: ['kivi']));
      final p = depo.profilOku()!;
      expect(p.ad, 'Mert');
      expect(p.alerjenIdleri, ['sut']);
      expect(p.digerleri, ['kivi']);
    });

    test('ürün yazılınca okunur ve geçmişin başına geçer', () async {
      await depo.urunYaz(urun('11111111'));
      await depo.urunYaz(urun('22222222'));
      expect(depo.urunOku('11111111')!.ad, 'Ürün 11111111');
      expect(depo.gecmis(), ['22222222', '11111111']);
    });

    test('aynı barkod geçmişte bir kez, başta', () async {
      await depo.urunYaz(urun('11111111'));
      await depo.urunYaz(urun('22222222'));
      await depo.urunYaz(urun('11111111'));
      expect(depo.gecmis(), ['11111111', '22222222']);
    });

    test('geçmiş 50 ile sınırlı, düşen ürün önbellekten de silinir', () async {
      for (var i = 0; i < 51; i++) {
        await depo.urunYaz(urun('${10000000 + i}'));
      }
      expect(depo.gecmis().length, 50);
      expect(depo.gecmis().first, '10000050');
      expect(depo.urunOku('10000000'), isNull);
      expect(depo.urunOku('10000001'), isNotNull);
    });

    test('yeniden açılan depo aynı veriyi görür', () async {
      await depo.urunYaz(urun('11111111'));
      final yeni = await Depo.ac();
      expect(yeni.gecmis(), ['11111111']);
    });
  });

  group('UrunServisi', () {
    test('önbellekteki ürün API çağrılmadan döner', () async {
      var cagri = 0;
      final servis = UrunServisi(depo, OffApi(client: MockClient((_) async {
        cagri++;
        return http.Response('{}', 500);
      })));
      await depo.urunYaz(urun('11111111'));

      final u = await servis.getir('11111111');

      expect(u!.ad, 'Ürün 11111111');
      expect(cagri, 0);
    });

    test('API bulursa önbelleğe ve geçmişe yazar', () async {
      final servis = UrunServisi(depo, OffApi(client: MockClient((_) async => http.Response(
            '{"status":1,"product":{"product_name":"Yeni"}}',
            200,
          ))));
      expect((await servis.getir('33333333'))!.ad, 'Yeni');
      expect(depo.urunOku('33333333')!.ad, 'Yeni');
      expect(depo.gecmis(), ['33333333']);
    });

    test('bulunamayan ürün önbelleğe yazılmaz', () async {
      final servis = UrunServisi(depo, OffApi(client: MockClient((_) async => http.Response('', 404))));
      expect(await servis.getir('44444444'), isNull);
      expect(depo.gecmis(), isEmpty);
    });

    test('internet yok ve önbellekte yok → BaglantiHatasi', () async {
      final servis = UrunServisi(depo, OffApi(client: MockClient((_) async => throw http.ClientException('yok'))));
      expect(servis.getir('55555555'), throwsA(isA<BaglantiHatasi>()));
    });
  });
}
