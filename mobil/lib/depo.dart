import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'profil.dart';
import 'urun.dart';

/// Telefonda kalan her şey: profil, taranan ürünlerin ham verisi, geçmiş sırası.
class Depo {
  Depo._(this._p);

  final SharedPreferences _p;

  static const _profil = 'profil';
  static const _gecmis = 'gecmis';
  static const gecmisSiniri = 50;

  static Future<Depo> ac() async => Depo._(await SharedPreferences.getInstance());

  Profil? profilOku() {
    final s = _p.getString(_profil);
    return s == null ? null : Profil.fromJson(jsonDecode(s) as Map<String, dynamic>);
  }

  Future<void> profilYaz(Profil profil) => _p.setString(_profil, jsonEncode(profil.toJson()));

  Urun? urunOku(String barkod) {
    final s = _p.getString('urun:$barkod');
    return s == null ? null : Urun.fromJson(jsonDecode(s) as Map<String, dynamic>);
  }

  /// Ürünü saklar, barkodu geçmişin başına alır; sınırı aşanı tamamen siler.
  Future<void> urunYaz(Urun urun) async {
    await _p.setString('urun:${urun.barkod}', jsonEncode(urun.toJson()));
    final liste = [urun.barkod, ...gecmis().where((b) => b != urun.barkod)];
    for (final eski in liste.skip(gecmisSiniri)) {
      await _p.remove('urun:$eski');
    }
    await _p.setStringList(_gecmis, liste.take(gecmisSiniri).toList());
  }

  List<String> gecmis() => _p.getStringList(_gecmis) ?? const [];
}
