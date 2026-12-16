import 'package:flutter/foundation.dart';

import 'ayarlar.dart';
import 'depo.dart';
import 'profil.dart';

/// Uygulamanın tek durumu: ayarlar, profil, onay. Değişince ekranlar yeniden çizilir.
class UygulamaDurumu extends ChangeNotifier {
  UygulamaDurumu(this.depo, {DateTime Function()? saat})
      : _saat = saat ?? DateTime.now,
        _ayarlar = depo.ayarlarOku(),
        _profil = depo.profilOku(),
        _onay = depo.onaySurumu();

  /// Aydınlatma metni ya da koşullar değişirse artırılır: kullanıcıdan yeniden onay istenir.
  static const onaySurumu = 2; // 2: veri sorumlusu adları ve e-posta eklendi

  final Depo depo;
  final DateTime Function() _saat;
  Ayarlar _ayarlar;
  Profil? _profil;
  int _onay;

  Ayarlar get ayarlar => _ayarlar;
  Profil? get profil => _profil;
  bool get onayVar => _onay >= onaySurumu;

  /// Karşılama ve profil kurulumu bitti mi?
  bool get hazir => onayVar && _profil != null;

  Future<void> ayarla(Ayarlar a) async {
    _ayarlar = a;
    notifyListeners();
    await depo.ayarlarYaz(a);
  }

  Future<void> onayla() async {
    _onay = onaySurumu;
    await depo.onayYaz(onaySurumu, _saat());
    notifyListeners();
  }

  Future<void> profilKaydet(Profil p) async {
    _profil = p;
    await depo.profilYaz(p);
    notifyListeners();
  }

  Future<void> hepsiniSil() async {
    await depo.hepsiniSil();
    _ayarlar = const Ayarlar();
    _profil = null;
    _onay = 0;
    notifyListeners();
  }
}
