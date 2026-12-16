import 'package:alerjapp/analiz.dart';
import 'package:alerjapp/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hiçbir sonuç ikonu onay işareti değil (uygulama asla "güvenli" demez)', () {
    final onayIkonlari = {
      Icons.check,
      Icons.check_circle,
      Icons.check_circle_outline,
      Icons.done,
      Icons.done_all,
      Icons.task_alt,
      Icons.verified,
      Icons.verified_user,
      Icons.thumb_up,
    };
    for (final d in Durum.values) {
      expect(onayIkonlari, isNot(contains(durumIkonu(d))), reason: '$d');
    }
  });
}
