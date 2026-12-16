import 'package:alerjapp/ortak.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('işaretli parçanın baştaki ve sondaki boşlukları işaretsiz ayrılır', () {
    expect(bosluklariAyir([('şeker,', false), (' fındık ', true), ('(13%)', false)]), [
      ('şeker,', false),
      (' ', false),
      ('fındık', true),
      (' ', false),
      ('(13%)', false),
    ]);
    expect(bosluklariAyir([('süt', true)]), [('süt', true)]);
    expect(bosluklariAyir([('  ', true)]), [('  ', false)]);
  });

  test('içindekiler metninin yönü kendi harflerinden', () {
    expect(metinYonu('sugar, HAZELNUTS (13%).'), TextDirection.ltr);
    expect(metinYonu('şeker, fındık'), TextDirection.ltr);
    expect(metinYonu('سكر، بندق، حليب'), TextDirection.rtl);
    expect(metinYonu('E322 سكر'), TextDirection.rtl);
  });
}
