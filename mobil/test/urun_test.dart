import 'package:alerjapp/profil.dart';
import 'package:alerjapp/urun.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Urun.offJson', () {
    test('boş ad ve marka çökmeden varsayılan alır', () {
      final u = Urun.offJson('123', {'product_name': '', 'brands': null});
      expect(u.ad, 'İsimsiz ürün');
      expect(u.marka, '');
      expect(u.icindekiler, isEmpty);
      expect(u.icindekilerVar, isFalse);
    });

    test('ingredients[].text ve ingredients_text ikisi de alınır', () {
      final u = Urun.offJson('123', {
        'product_name': 'Gofret',
        'brands': 'Ülker',
        'ingredients': [
          {'text': 'şeker'},
          {'text': ''},
          {'id': 'en:x'},
          {'text': 'süt tozu'},
        ],
        'ingredients_text': 'şeker, süt tozu, fındık',
      });
      expect(u.icindekiler, ['şeker', 'süt tozu', 'şeker, süt tozu, fındık']);
      expect(u.icindekilerVar, isTrue);
    });

    test('etiketlerin dil öneki atılır', () {
      final u = Urun.offJson('123', {
        'allergens_tags': ['en:milk', 'fr:lait', 42],
        'traces_tags': ['en:nuts'],
      });
      expect(u.alerjenEtiketleri, ['milk', 'lait']);
      expect(u.eserEtiketleri, ['nuts']);
    });
  });

  test('toJson / fromJson gidiş-dönüş aynı ürünü verir', () {
    final u = Urun.offJson('3017620422003', {
      'product_name': 'Nutella',
      'brands': 'Ferrero',
      'ingredients_text': 'şeker, palm yağı, fındık',
      'allergens_tags': ['en:milk', 'en:nuts'],
      'traces_tags': ['en:gluten'],
    });
    final g = Urun.fromJson(u.toJson());
    expect(g.barkod, u.barkod);
    expect(g.ad, u.ad);
    expect(g.marka, u.marka);
    expect(g.icindekiler, u.icindekiler);
    expect(g.alerjenEtiketleri, u.alerjenEtiketleri);
    expect(g.eserEtiketleri, u.eserEtiketleri);
  });

  group('Profil', () {
    test('digerAyristir boş parçaları atar', () {
      expect(digerAyristir(', ,  kivi ,'), ['kivi']);
      expect(digerAyristir(''), isEmpty);
      expect(digerAyristir('kivi, mango'), ['kivi', 'mango']);
    });

    test('bos: ne alerjen ne diğer', () {
      expect(const Profil(ad: 'A', alerjenIdleri: [], digerleri: []).bos, isTrue);
      expect(const Profil(ad: 'A', alerjenIdleri: [], digerleri: ['kivi']).bos, isFalse);
    });

    test('toJson / fromJson gidiş-dönüş', () {
      const p = Profil(ad: 'Mert', alerjenIdleri: ['sut', 'findik'], digerleri: ['kivi']);
      final g = Profil.fromJson(p.toJson());
      expect(g.ad, 'Mert');
      expect(g.alerjenIdleri, ['sut', 'findik']);
      expect(g.digerleri, ['kivi']);
    });
  });
}
