import 'depo.dart';
import 'off_api.dart';
import 'urun.dart';

/// Önce telefondaki önbellek (anında, internetsiz), yoksa Open Food Facts.
class UrunServisi {
  UrunServisi(this._depo, this._api);

  final Depo _depo;
  final OffApi _api;

  /// Bulunamazsa null; internet yok ve önbellekte de yoksa [BaglantiHatasi].
  Future<Urun?> getir(String barkod) async {
    final urun = _depo.urunOku(barkod) ?? await _api.urunGetir(barkod);
    if (urun != null) await _depo.urunYaz(urun);
    return urun;
  }
}
