import 'dart:convert';
import 'dart:io';

import 'package:alerjapp/off_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('barkodTemizle', () {
    test('boşluklar atılır', () {
      expect(barkodTemizle(' 869 0504 01234 5 '), '8690504012345');
    });

    test('harf içeren geçersiz', () {
      expect(barkodTemizle('abc'), isNull);
      expect(barkodTemizle('abc/123'), isNull);
    });

    test('8 ile 14 hane arası geçerli', () {
      expect(barkodTemizle('1234567'), isNull);
      expect(barkodTemizle('12345678'), '12345678');
      expect(barkodTemizle('12345678901234'), '12345678901234');
      expect(barkodTemizle('123456789012345'), isNull);
    });
  });

  group('OffApi.urunGetir', () {
    test('200 ürünü döner; yol, alanlar ve User-Agent doğru', () async {
      late http.Request giden;
      final api = OffApi(client: MockClient((req) async {
        giden = req;
        return http.Response(
          jsonEncode({
            'status': 1,
            'product': {'product_name': 'Nutella', 'allergens_tags': ['en:milk', 'en:nuts']},
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }));

      final u = await api.urunGetir('3017620422003');

      expect(u!.ad, 'Nutella');
      expect(u.barkod, '3017620422003');
      expect(u.alerjenEtiketleri, ['milk', 'nuts']);
      expect(giden.url.host, 'world.openfoodfacts.org');
      expect(giden.url.path, '/api/v2/product/3017620422003');
      expect(giden.url.queryParameters['fields'],
          'product_name,brands,ingredients,ingredients_text,allergens_tags,traces_tags');
      expect(giden.headers['User-Agent'], 'AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)');
    });

    test('Türkçe karakterli yanıt bozulmaz', () async {
      final api = OffApi(client: MockClient((_) async => http.Response.bytes(
            utf8.encode(jsonEncode({'status': 1, 'product': {'product_name': 'Çikolatalı Gofret'}})),
            200,
            headers: {'content-type': 'application/json'},
          )));
      expect((await api.urunGetir('8690504012345'))!.ad, 'Çikolatalı Gofret');
    });

    test('404 → null', () async {
      final api = OffApi(client: MockClient((_) async => http.Response('{"status":0}', 404)));
      expect(await api.urunGetir('12345678'), isNull);
    });

    test('200 ama status 0 → null', () async {
      final api = OffApi(client: MockClient((_) async => http.Response('{"status":0}', 200)));
      expect(await api.urunGetir('12345678'), isNull);
    });

    test('500 → BaglantiHatasi', () async {
      final api = OffApi(client: MockClient((_) async => http.Response('hata', 500)));
      expect(api.urunGetir('12345678'), throwsA(isA<BaglantiHatasi>()));
    });

    test('ağ hatası → BaglantiHatasi', () async {
      final api = OffApi(client: MockClient((_) async => throw const SocketException('yok')));
      expect(api.urunGetir('12345678'), throwsA(isA<BaglantiHatasi>()));
      final api2 = OffApi(client: MockClient((_) async => throw http.ClientException('yok')));
      expect(api2.urunGetir('12345678'), throwsA(isA<BaglantiHatasi>()));
    });

    test('bozuk JSON → BaglantiHatasi', () async {
      final api = OffApi(client: MockClient((_) async => http.Response('<html>', 200)));
      expect(api.urunGetir('12345678'), throwsA(isA<BaglantiHatasi>()));
    });

    test('geçersiz barkod istek atmadan null', () async {
      var cagri = 0;
      final api = OffApi(client: MockClient((_) async {
        cagri++;
        return http.Response('{}', 200);
      }));
      expect(await api.urunGetir('abc'), isNull);
      expect(cagri, 0);
    });
  });
}
