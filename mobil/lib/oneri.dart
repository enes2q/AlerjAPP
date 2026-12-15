/// "Diğer" alanına yazılanı çözer: standart alerjen mi, sözlükteki besin mi, yazım hatası mı?
/// Amaç kullanıcının yanlış ya da eksik kelime kaydetmesini önlemek ("domat" → domates).
library;

import 'alerjenler.dart';
import 'metin.dart';
import 'sozluk.dart';

sealed class GirdiSonucu {
  const GirdiSonucu();
}

/// Bir ya da birden çok standart alerjen ("deniz ürünleri" → balık, kabuklular, yumuşakçalar).
class StandartAlerjen extends GirdiSonucu {
  const StandartAlerjen(this.alerjenler);
  final List<Alerjen> alerjenler;
}

class SozlukBesini extends GirdiSonucu {
  const SozlukBesini(this.besin);
  final Alerjen besin;
}

/// Tam eşleşme yok; kullanıcıya "bunu mu demek istediniz?" diye sorulacak öneriler.
class Belirsiz extends GirdiSonucu {
  const Belirsiz(this.oneriler);
  final List<Oneri> oneriler;
}

/// Anlamlı uzunlukta ama bilinmeyen kelime: yalnızca aynen geçerse bulunur, bulunmazsa sonuç sarı.
class Taninmayan extends GirdiSonucu {
  const Taninmayan(this.metin);
  final String metin;
}

class Gecersiz extends GirdiSonucu {
  const Gecersiz();
}

class Oneri {
  const Oneri({this.alerjen, this.besin});
  final Alerjen? alerjen;
  final Alerjen? besin;
  Alerjen get hedef => (alerjen ?? besin)!;
  String ad(String dil) => hedef.ad(dil);
}

/// "süt alerjisi", "fındık ve ürünleri" gibi yazımlarda tek başına anlamı olmayan kelimeler.
const _dolgu = {
  'alerjisi', 'alerji', 'alerjim', 'alerjik', 'urunleri', 'urunu', 'urun', 've', 'dahil', 'allergy', 'allergic',
  'alergia', 'allergie', 'allergique', 'حساسيه',
};

GirdiSonucu girdiCoz(String yazilan, String dil) {
  final temiz = sadelestir(yazilan).split(' ').where((k) => k.isNotEmpty && !_dolgu.contains(k)).join(' ');
  if (temiz.length < 2) return const Gecersiz();

  for (final a in alerjenler) {
    if (adiUyar(a, temiz)) return StandartAlerjen([a]);
  }
  final besin = besinBul(temiz);
  if (besin != null) return SozlukBesini(besin);

  final bulunan = [for (final a in alerjenler) if (bul(a, temiz) != null) a];
  final ids = bulunan.map((a) => a.id).toSet();
  // Yalnız "fıstık": yer fıstığı mı Antep fıstığı mı belli değil, kullanıcı seçsin.
  if (ids.length == 2 && ids.containsAll({'yer_fistigi', 'kabuklu_yemis'})) {
    return Belirsiz([
      for (final id in ['yer_fistigi', 'antep_fistigi']) Oneri(alerjen: alerjenBul(id)),
      Oneri(besin: besinBul('cam_fistigi')),
    ]);
  }
  // "fındık ezmesi" fındığı seçsin, bütün yemişleri değil.
  if (ids.contains('kabuklu_yemis') && bulunan.any((a) => a.genelEtiket != null)) {
    bulunan.removeWhere((a) => a.id == 'kabuklu_yemis');
  }
  if (bulunan.isNotEmpty) return StandartAlerjen(bulunan);

  for (final b in besinler) {
    if (bul(b, temiz) != null) return SozlukBesini(b);
  }

  final liste = oneriler(temiz, dil);
  if (liste.isNotEmpty) return Belirsiz(liste);
  if (temiz.length < 3) return const Gecersiz();
  return Taninmayan(yazilan.trim());
}

final _kelimeAyrac = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Arayüz dilindeki adlara göre, önce baştan uyanlar sonra yazım mesafesi en kısa olanlar.
List<Oneri> oneriler(String yazilan, String dil, {int en = 5}) {
  final girdi = _takisiz(sadelestir(yazilan));
  if (girdi.length < 2) return const [];
  final sinir = girdi.length <= 4 ? 1 : 2;
  final puanlar = <String, (double, Oneri)>{};

  void dene(Alerjen hedef, Oneri oneri) {
    final ad = _takisiz(sadelestir(hedef.ad(dil)));
    final parcalar = [ad, ...ad.split(_kelimeAyrac).where((k) => k.length >= 2)];
    double? puan;
    if (parcalar.any((p) => p.startsWith(girdi))) {
      puan = 0;
    } else {
      for (final p in parcalar) {
        final d = mesafe(girdi, p);
        if (d > sinir) continue;
        // Harf atlamak en sık yazım hatası: "domes" → "domates".
        final aday = d - (_altDizi(girdi, p) ? 0.5 : 0.0);
        if (puan == null || aday < puan) puan = aday;
      }
    }
    if (puan == null) return;
    final eski = puanlar[hedef.id];
    if (eski == null || puan < eski.$1) puanlar[hedef.id] = (puan, oneri);
  }

  for (final a in alerjenler) {
    dene(a, Oneri(alerjen: a));
  }
  for (final b in besinler) {
    dene(b, Oneri(besin: b));
  }
  final sirali = puanlar.values.toList()
    ..sort((x, y) => x.$1 != y.$1 ? x.$1.compareTo(y.$1) : x.$2.ad(dil).length.compareTo(y.$2.ad(dil).length));
  return [for (final (_, o) in sirali.take(en)) o];
}

/// [kisa]'nın harfleri sırasıyla [uzun] içinde var mı?
bool _altDizi(String kisa, String uzun) {
  var i = 0;
  for (final h in uzun.split('')) {
    if (i < kisa.length && kisa[i] == h) i++;
  }
  return i == kisa.length;
}

String _takisiz(String s) => s.startsWith('ال') ? s.substring(2) : s;

/// Damerau-Levenshtein (bitişik yer değiştirme bir hata sayılır).
int mesafe(String a, String b) {
  final d = List.generate(a.length + 1, (i) => List.filled(b.length + 1, 0));
  for (var i = 0; i <= a.length; i++) {
    d[i][0] = i;
  }
  for (var j = 0; j <= b.length; j++) {
    d[0][j] = j;
  }
  for (var i = 1; i <= a.length; i++) {
    for (var j = 1; j <= b.length; j++) {
      final maliyet = a[i - 1] == b[j - 1] ? 0 : 1;
      var v = [d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + maliyet].reduce((x, y) => x < y ? x : y);
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] && d[i - 2][j - 2] + 1 < v) {
        v = d[i - 2][j - 2] + 1;
      }
      d[i][j] = v;
    }
  }
  return d[a.length][b.length];
}
