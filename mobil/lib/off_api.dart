import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'urun.dart';

/// İnternet yok, zaman aşımı, sunucu hatası ya da anlaşılmayan yanıt.
class BaglantiHatasi implements Exception {
  const BaglantiHatasi();
}

final _rakamlar = RegExp(r'^\d{8,14}$');

/// Elle ya da kameradan gelen barkodu temizler; geçersizse null.
String? barkodTemizle(String girdi) {
  final b = girdi.replaceAll(RegExp(r'\s'), '');
  return _rakamlar.hasMatch(b) ? b : null;
}

/// Open Food Facts'e barkodla sorar. Dışarı giden tek şey barkoddur.
class OffApi {
  OffApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _alanlar = 'product_name,brands,ingredients,ingredients_text,allergens_tags,traces_tags';
  static const _basliklar = {'User-Agent': 'AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)'};

  /// Ürün yoksa null; ağ/sunucu sorununda [BaglantiHatasi].
  Future<Urun?> urunGetir(String barkod) async {
    final temiz = barkodTemizle(barkod);
    if (temiz == null) return null;

    final url = Uri.https('world.openfoodfacts.org', '/api/v2/product/$temiz', {'fields': _alanlar});
    final http.Response yanit;
    try {
      yanit = await _client.get(url, headers: _basliklar).timeout(const Duration(seconds: 8));
    } on SocketException {
      throw const BaglantiHatasi();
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
