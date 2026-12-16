import 'package:alerjapp/urun.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Urun.offJson', () {
    test('boş ad ve marka çökmeden boş kalır', () {
      final u = Urun.offJson('123', {'product_name': '', 'brands': null});
      expect(u.ad('tr'), '');
      expect(u.marka, '');
      expect(u.icindekilerVar, isFalse);
    });

    test('dile göre ad, yoksa genel ad', () {
      final u = Urun.offJson('1', {'product_name': 'Tomato Paste', 'product_name_tr': 'Domates Salçası'});
      expect(u.ad('tr'), 'Domates Salçası');
      expect(u.ad('fr'), 'Tomato Paste');
    });

    test('içindekiler metinleri tekil, HTML kaçışları çözülür', () {
      final u = Urun.offJson('1', {
        'ingredients_text': 'Sucre, &quot;noisettes&quot; 13%',
        'ingredients_text_tr': 'Şeker, fındık',
        'ingredients_text_en': 'Şeker, fındık',
      });
      expect(u.metinler, ['Şeker, fındık', 'Sucre, "noisettes" 13%']);
    });

    test('iç içe maddeler düzleşir, taksonomi bilgisi okunur', () {
      final u = Urun.offJson('1', {
        'ingredients': [
          {'id': 'en:sugar', 'text': 'sucre', 'is_in_taxonomy': 1},
          {
            'id': 'en:emulsifier',
            'is_in_taxonomy': true,
            'ingredients': [
              {'id': 'en:soya-lecithin', 'is_in_taxonomy': 1},
            ],
          },
          {'text': 'xyz', 'is_in_taxonomy': 0},
          'bozuk',
        ],
      });
      expect(u.maddeler.map((m) => m.ad), ['en:sugar', 'en:emulsifier', 'en:soya-lecithin', 'xyz']);
      expect(u.maddeler.map((m) => m.taniniyor), [true, true, true, false]);
    });

    test('etiketler önekli ve küçük harf; yazı olmayanlar atlanır', () {
      final u = Urun.offJson('1', {
        'allergens_tags': ['en:Milk', 'fr:lait', 42],
        'traces_tags': ['en:nuts'],
        'categories_tags': ['en:tomato-pastes'],
      });
      expect(u.alerjenEtiketleri, ['en:milk', 'fr:lait']);
      expect(u.eserEtiketleri, ['en:nuts']);
      expect(u.kategoriler, ['en:tomato-pastes']);
    });

    test('marka liste olarak da gelebilir', () {
      expect(
          Urun.offJson('1', {
            'brands': ['xx:Tukas', 'Kraft']
          }).marka,
          'Tukas, Kraft');
    });

    test('yalnızca https resim', () {
      expect(Urun.offJson('1', {'image_front_url': 'http://x/y.jpg'}).resim, '');
      expect(Urun.offJson('1', {'image_front_url': 'https://images.openfoodfacts.org/a.jpg'}).resim,
          'https://images.openfoodfacts.org/a.jpg');
    });

    test('resim yalnızca Open Food Facts sunucusundan (gizlilik metni böyle diyor)', () {
      expect(Urun.offJson('1', {'image_front_url': 'https://izleyici.example.com/a.jpg'}).resim, '');
      expect(Urun.offJson('1', {'image_front_url': 'https://openfoodfacts.org.example.com/a.jpg'}).resim, '');
      expect(Urun.offJson('1', {'image_front_url': 'https://static.openfoodfacts.org/a.jpg'}).resim,
          'https://static.openfoodfacts.org/a.jpg');
    });

    test('besin değerleri: tahmini ve imkânsız değerler atlanır, yazı sayılar okunur', () {
      final u = Urun.offJson('1', {
        'nutriments': {
          'energy-kcal_100g': 539,
          'proteins_100g': '6.3',
          'fat_100g': 30.9,
          'fat_modifier': '',
          'sugars_100g': 56.3,
          'sugars_modifier': '~',
          'salt_100g': 250,
          'fiber_100g': 0,
        },
      });
      expect(u.besinler, {'energy-kcal': 539, 'proteins': 6.3, 'fat': 30.9, 'fiber': 0});
    });

    test('kcal yoksa kJ değerinden hesaplanır', () {
      final u = Urun.offJson('1', {
        'nutriments': {'energy-kj_100g': 418.4}
      });
      expect(u.besinler['energy-kcal'], 100);
    });

    test('yanlış tipte alanlar çökertmez', () {
      final u = Urun.offJson('1', {
        'product_name': 42,
        'brands': {'a': 1},
        'ingredients': 'metin',
        'ingredients_text': ['liste'],
        'allergens_tags': 'en:milk',
        'nutriments': [1, 2],
        'image_front_url': 5,
      });
      expect(u.ad('tr'), '');
      expect(u.icindekilerVar, isFalse);
      expect(u.alerjenEtiketleri, isEmpty);
      expect(u.besinler, isEmpty);
    });
  });

  test('toJson / fromJson gidiş-dönüş', () {
    final u = Urun.offJson('8690508101310', {
      'product_name': 'Tukas Tomato Paste',
      'brands': 'Tukas',
      'ingredients_text': 'Tomates',
      'ingredients': [
        {'id': 'en:tomato', 'is_in_taxonomy': 1}
      ],
      'allergens_tags': <String>[],
      'traces_tags': ['en:celery'],
      'categories_tags': ['en:tomato-pastes'],
      'image_front_url': 'https://images.openfoodfacts.org/x.jpg',
      'nutriments': {'energy-kcal_100g': 100},
    });
    final g = Urun.fromJson(u.toJson());
    expect(g.toJson(), u.toJson());
    expect(g.imza, u.imza);
  });

  test('imza büyük/küçük harf, boşluk ve sıra farkını yok sayar; içerik değişince değişir', () {
    Urun u(String metin, List<String> alerjen) =>
        Urun.offJson('1', {'ingredients_text': metin, 'allergens_tags': alerjen});
    expect(u('su, şeker', ['en:milk', 'en:nuts']).imza, u('Su,  ŞEKER', ['en:nuts', 'en:milk']).imza);
    expect(u('su, şeker', ['en:milk']).imza, isNot(u('su, şeker, fındık', ['en:milk']).imza));
  });
}
