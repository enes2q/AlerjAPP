import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:alerjapp/off_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response json(Object veri, [int kod = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(veri)), kod, headers: {'content-type': 'application/json'});

void main() {
  testWidgets('yavaş ağda 15 sn bekler, sonra bağlantı hatası verir', (t) async {
    final api = OffApi(client: MockClient((_) => Completer<http.Response>().future));
    Object? hata;
    var bitti = false;
    unawaited(api.urunGetir('3017620422003').then((_) => bitti = true, onError: (Object e) {
      hata = e;
      bitti = true;
    }));
    await t.pump(const Duration(seconds: 14));
    expect(bitti, isFalse);
    await t.pump(const Duration(seconds: 2));
    expect(hata, isA<BaglantiHatasi>());
  });

  group('barkod', () {
    test('kontrol hanesi doğru olanlar geçerli', () {
      for (final b in ['3017620422003', '5449000000996', '96385074', '012345678905', '04963406', '8690508101310']) {
        expect(barkodGecerli(b), isTrue, reason: b);
      }
    });

    test('hatalı olanlar geçersiz', () {
      for (final b in ['', 'abc/123', '123', '3017620422004', '1234567', '123456789', '123456789012345', '96385075']) {
        expect(barkodGecerli(b), isFalse, reason: b);
      }
    });

    test('temizle: boşluk atılır, Arapça rakamlar çevrilir, geçersizse null', () {
      expect(barkodTemizle(' 3017 6204 22003 '), '3017620422003');
      expect(barkodTemizle('٣٠١٧٦٢٠٤٢٢٠٠٣'), '3017620422003');
      expect(barkodTemizle('3017620422004'), isNull);
      expect(barkodTemizle('abc'), isNull);
    });
  });

  group('OffApi.urunGetir', () {
    test('ürünü döner; dışarı yalnızca barkod gider, alanlar ve User-Agent doğru', () async {
      late http.Request giden;
      final api = OffApi(client: MockClient((req) async {
        giden = req;
        return json({
          'status': 1,
          'product': {'product_name': 'Nutella', 'allergens_tags': ['en:milk', 'en:nuts']},
        });
      }));

      final u = await api.urunGetir('3017620422003');

      expect(u!.ad('tr'), 'Nutella');
      expect(u.alerjenEtiketleri, ['en:milk', 'en:nuts']);
      expect(giden.url.scheme, 'https');
      expect(giden.url.host, 'world.openfoodfacts.org');
      expect(giden.url.path, '/api/v2/product/3017620422003');
      expect(giden.url.queryParameters.keys, ['fields']);
      expect(giden.url.queryParameters['fields'], contains('nutriments'));
      expect(giden.headers['User-Agent'], 'AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)');
      expect(giden.body, isEmpty);
    });

    test('Türkçe karakterli yanıt bozulmaz', () async {
      final api = OffApi(client: MockClient((_) async => json({'status': 1, 'product': {'product_name': 'Çikolatalı Gofret'}})));
      expect((await api.urunGetir('8690508101310'))!.ad('tr'), 'Çikolatalı Gofret');
    });

    test('404 ya da status 0 → null', () async {
      expect(await OffApi(client: MockClient((_) async => json({'status': 0}, 404))).urunGetir('96385074'), isNull);
      expect(await OffApi(client: MockClient((_) async => json({'status': 0}))).urunGetir('96385074'), isNull);
    });

    test('product yanlış tipte → null', () async {
      final api = OffApi(client: MockClient((_) async => json({'status': 1, 'product': 'metin'})));
      expect(await api.urunGetir('96385074'), isNull);
    });

    test('sunucu, kota ve ağ hataları → BaglantiHatasi', () async {
      for (final c in [
        MockClient((_) async => http.Response('hata', 500)),
        MockClient((_) async => http.Response('yavas', 429)),
        MockClient((_) async => http.Response('<html>', 200)),
        MockClient((_) async => throw const SocketException('yok')),
        MockClient((_) async => throw http.ClientException('yok')),
        MockClient((_) async => throw const HandshakeException('sertifika')),
      ]) {
        await expectLater(OffApi(client: c).urunGetir('96385074'), throwsA(isA<BaglantiHatasi>()));
      }
    });

    test('geçersiz barkod istek atmadan null', () async {
      var cagri = 0;
      final api = OffApi(client: MockClient((_) async {
        cagri++;
        return json({});
      }));
      expect(await api.urunGetir('abc'), isNull);
      expect(await api.urunGetir('3017620422004'), isNull);
      expect(cagri, 0);
    });
  });
}
