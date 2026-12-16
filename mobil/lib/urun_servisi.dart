import 'depo.dart';
import 'off_api.dart';
import 'urun.dart';

class Getirilen {
  const Getirilen(this.urun, {this.degisti = false, this.eski = false});

  /// null: Open Food Facts'te yok.
  final Urun? urun;

  /// İçerik bilgisi son bakılandan farklı (tarif değişmiş olabilir).
  final bool degisti;

  /// İnternet yok; bir haftadan eski kayıt gösteriliyor.
  final bool eski;
}

/// Önce telefondaki kayıt (anında, internetsiz), bir haftadan eskiyse Open Food Facts.
class UrunServisi {
  UrunServisi(this._depo, this._api, {DateTime Function()? saat}) : _saat = saat ?? DateTime.now;

  static const kayitSuresi = Duration(days: 7);

  final Depo _depo;
  final OffApi _api;
  final DateTime Function() _saat;

  /// İnternet yok ve kayıt da yoksa [BaglantiHatasi].
  Future<Getirilen> getir(String barkod) async {
    final kayit = _depo.urunOku(barkod);
    final simdi = _saat();
    if (kayit != null && simdi.difference(kayit.$2) < kayitSuresi && !simdi.isBefore(kayit.$2)) {
      await _depo.urunYaz(kayit.$1, zaman: kayit.$2);
      return Getirilen(kayit.$1);
    }
    final Urun? yeni;
    try {
      yeni = await _api.urunGetir(barkod);
    } on BaglantiHatasi {
      if (kayit == null) rethrow;
      await _depo.urunYaz(kayit.$1, zaman: kayit.$2);
      return Getirilen(kayit.$1, eski: true);
    }
    if (yeni == null) return const Getirilen(null);
    await _depo.urunYaz(yeni, zaman: simdi);
    return Getirilen(yeni, degisti: kayit != null && kayit.$1.imza != yeni.imza);
  }
}
