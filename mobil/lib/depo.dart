import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'ayarlar.dart';
import 'profil.dart';
import 'urun.dart';

/// Telefonda kalan her şey: profil, ayarlar, onay, taranan ürünlerin ham verisi, geçmiş sırası.
/// Hiçbiri telefondan çıkmaz (yedekleme de kapalı, bkz. AndroidManifest).
class Depo {
  Depo._(this._p);

  final SharedPreferences _p;

  static const _profil = 'profil';
  static const _ayarlar = 'ayarlar';
  static const _onay = 'onay';
  static const _gecmis = 'gecmis';
  static const _urun = 'urun4:';
  static const gecmisSiniri = 50;

  static Future<Depo> ac() async {
    final p = await SharedPreferences.getInstance();
    // İlk deneme sürümünün önbelleği başka biçimdeydi; geçmişiyle birlikte atılır, profil kalır.
    final eskiler = p.getKeys().where((k) => k.startsWith('urun:')).toList();
    if (eskiler.isNotEmpty) {
      for (final k in eskiler) {
        await p.remove(k);
      }
      await p.remove(_gecmis);
    }
    return Depo._(p);
  }

  Map<String, dynamic>? _json(String anahtar) {
    final s = _p.getString(anahtar);
    if (s == null) return null;
    try {
      final v = jsonDecode(s);
      return v is Map<String, dynamic> ? v : null;
    } on FormatException {
      return null;
    }
  }

  Profil? profilOku() {
    final j = _json(_profil);
    if (j == null) return null;
    try {
      return Profil.fromJson(j);
    } on TypeError {
      return null;
    }
  }

  Future<void> profilYaz(Profil profil) => _p.setString(_profil, jsonEncode(profil.toJson()));

  Ayarlar ayarlarOku() => Ayarlar.fromJson(_json(_ayarlar) ?? const {});

  Future<void> ayarlarYaz(Ayarlar a) => _p.setString(_ayarlar, jsonEncode(a.toJson()));

  /// Kabul edilen aydınlatma/açık rıza metninin sürümü; hiç onay yoksa 0.
  int onaySurumu() => switch (_json(_onay)?['surum']) { final int s => s, _ => 0 };

  Future<void> onayYaz(int surum, DateTime zaman) =>
      _p.setString(_onay, jsonEncode({'surum': surum, 'zaman': zaman.toIso8601String()}));

  /// Ürün ve kaydedildiği zaman. Bozuk kayıt silinir.
  (Urun, DateTime)? urunOku(String barkod) {
    final j = _json('$_urun$barkod');
    if (j == null) return null;
    try {
      return (Urun.fromJson(j['u'] as Map<String, dynamic>), DateTime.fromMillisecondsSinceEpoch(j['t'] as int));
    } on Object {
      _p.remove('$_urun$barkod');
      return null;
    }
  }

  /// Ürünü saklar, barkodu geçmişin başına alır; sınırı aşanı tamamen siler.
  Future<void> urunYaz(Urun urun, {required DateTime zaman}) async {
    await _p.setString('$_urun${urun.barkod}', jsonEncode({'t': zaman.millisecondsSinceEpoch, 'u': urun.toJson()}));
    final liste = [urun.barkod, ...gecmis().where((b) => b != urun.barkod)];
    for (final eski in liste.skip(gecmisSiniri)) {
      await _p.remove('$_urun$eski');
    }
    await _p.setStringList(_gecmis, liste.take(gecmisSiniri).toList());
  }

  List<String> gecmis() => _p.getStringList(_gecmis) ?? const [];

  Future<void> gecmistenSil(String barkod) async {
    await _p.remove('$_urun$barkod');
    await _p.setStringList(_gecmis, gecmis().where((b) => b != barkod).toList());
  }

  Future<void> gecmisiTemizle() async {
    for (final b in gecmis()) {
      await _p.remove('$_urun$b');
    }
    await _p.remove(_gecmis);
  }

  /// Profil, ayarlar, onay, geçmiş: hepsi.
  Future<void> hepsiniSil() => _p.clear();
}
