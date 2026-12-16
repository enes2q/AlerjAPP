import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'urun.dart';

/// İnternet yok, zaman aşımı, sunucu hatası, kota ya da anlaşılmayan yanıt.
class BaglantiHatasi implements Exception {
  const BaglantiHatasi();
}

final _bicim = RegExp(r'^(?:\d{8}|\d{12,14})$');

/// EAN-8, UPC-A (12), EAN-13, GTIN-14: uzunluk ve kontrol hanesi. 0 ile başlayan 8 hane UPC-E
/// sayılır (kontrol hanesi başka hesaplanır), kabul edilir.
bool barkodGecerli(String b) {
  if (!_bicim.hasMatch(b)) return false;
  if (b.length == 8 && b.startsWith('0')) return true;
  var toplam = 0;
  for (var i = 0; i < b.length; i++) {
    final rakam = b.codeUnitAt(b.length - 1 - i) - 48;
    toplam += i.isOdd ? rakam * 3 : rakam;
  }
  return toplam % 10 == 0;
}

/// Elle ya da kameradan gelen barkodu temizler (boşluk, Arapça rakam); geçersizse null.
String? barkodTemizle(String girdi) {
  final b = String.fromCharCodes(girdi.replaceAll(RegExp(r'\s'), '').runes.map((r) => switch (r) {
        >= 0x0660 && <= 0x0669 => r - 0x0660 + 48,
        >= 0x06F0 && <= 0x06F9 => r - 0x06F0 + 48,
        _ => r,
      }));
  return barkodGecerli(b) ? b : null;
}

/// Open Food Facts'e barkodla sorar. Dışarı giden tek şey barkoddur; profil hiçbir isteğe girmez.
class OffApi {
  OffApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Yavaş mobil ağda (market bodrumu, 3G) ilk TLS bağlantısı 8 sn'yi aşabiliyordu: yanlış "bağlantı yok" yerine biraz daha bekle.
  static const beklemeSuresi = Duration(seconds: 15);
  static const _basliklar = {'User-Agent': 'AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)'};

  /// Ürün yoksa ya da barkod geçersizse null; ağ/sunucu sorununda [BaglantiHatasi].
  Future<Urun?> urunGetir(String barkod) async {
    final temiz = barkodTemizle(barkod);
    if (temiz == null) return null;

    final url = Uri.https('world.openfoodfacts.org', '/api/v2/product/$temiz', {'fields': offAlanlari.join(',')});
    final http.Response yanit;
    try {
      yanit = await _client.get(url, headers: _basliklar).timeout(beklemeSuresi);
    } on IOException {
      throw const BaglantiHatasi(); // SocketException, HandshakeException (TLS) ve diğerleri
    } on http.ClientException {
      throw const BaglantiHatasi();
    } on TimeoutException {
      throw const BaglantiHatasi();
    }

    if (yanit.statusCode == 404) return null;
    if (yanit.statusCode != 200) throw const BaglantiHatasi();

    final Object? veri;
    try {
      veri = jsonDecode(utf8.decode(yanit.bodyBytes));
    } on FormatException {
      throw const BaglantiHatasi();
    }
    if (veri is! Map || veri['status'] != 1 || veri['product'] is! Map) return null;
    return Urun.offJson(temiz, Map<String, dynamic>.from(veri['product'] as Map));
  }
}
