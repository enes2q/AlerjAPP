import 'package:alerjapp/metin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sadelestir', () {
    test('Türkçe harfler sadeleşir, büyük İ ve I dahil', () {
      expect(sadelestir('SÜT TOZU'), 'sut tozu');
      expect(sadelestir('İÇİNDEKİLER: Fındık'), 'icindekiler: findik');
      expect(sadelestir('Işık ğüşçö'), 'isik gusco');
    });

    test('Latin aksanları ve özel harfler', () {
      expect(sadelestir('Crème fraîche, œuf, blé'), 'creme fraiche, oeuf, ble');
      expect(sadelestir('Azúcar, piñones, Weißmehl, Käse'), 'azucar, pinones, weissmehl, kase');
      expect(sadelestir('Sũ'), 'su');
    });

    test('alt çizgi ve tire boşluk olur, boşluklar teklenir', () {
      expect(sadelestir('  _süt_  tozu\n'), 'sut tozu');
      expect(sadelestir('E-223'), 'e 223');
    });

    test('Arapça hareke ve tatvil silinir, elif ve ta marbuta birleşir', () {
      expect(sadelestir('حَلِيب'), 'حليب');
      expect(sadelestir('زبدة'), 'زبده');
      expect(sadelestir('أرز إضافي آمن'), 'ارز اضافي امن');
      expect(sadelestir('سكــر'), 'سكر');
    });
  });

  test('parcala içindekiler ayraçlarından böler', () {
    expect(parcala('şeker, süt tozu (%5); fındık. tuz: [e322]'),
        ['şeker', ' süt tozu ', '%5', '', ' fındık', ' tuz', ' ', 'e322', '']);
  });

  test('kelimeKalibi kelime başında arar', () {
    final k = kelimeKalibi(['nuts?\\b', 'soy\\b']);
    expect(k.hasMatch('mixed nuts'), isTrue);
    expect(k.hasMatch('coconuts'), isFalse);
    expect(k.hasMatch('soyulmus domates'), isFalse);
    expect(k.hasMatch('soy sauce'), isTrue);
    expect(kelimeKalibi(['حليب']).hasMatch('مسحوق حليب'), isTrue);
  });
}
