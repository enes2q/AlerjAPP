import 'alerjenler.dart';
import 'metin.dart';
import 'profil.dart';
import 'urun.dart';

/// Önem sırası: kirmizi en kötü. Enum sırası bu yüzden önemli.
enum Durum { kirmizi, turuncu, sari, yesil }

class Bulgu {
  final String alerjenAdi;
  final Durum durum;
  final String yer;

  const Bulgu(this.alerjenAdi, this.durum, this.yer);
}

class Sonuc {
  final Durum durum;
  final String baslik;
  final String aciklama;
  final List<Bulgu> bulgular;

  const Sonuc(this.durum, this.baslik, this.aciklama, this.bulgular);
}

/// Enes'in logic.py sırası (etiket → içindekiler → eser miktar), profilin her
/// alerjeni için ayrı; genel sonuç en kötüsü. Hiçbir zaman düz "güvenli" demez.
Sonuc analizEt(Urun? urun, Profil profil) {
  if (urun == null) {
    return const Sonuc(Durum.sari, 'KONTROL EDİLEMEDİ', 'Ürün veritabanında yok. Paketteki listeyi oku.', []);
  }

  final aranacaklar = <Alerjen>[
    for (final id in profil.alerjenIdleri)
      if (alerjenBul(id) case final a?) a,
    for (final d in profil.digerleri) Alerjen('diger', d, const [], [sadelestir(d)]),
  ];
  final icindekiler = [for (final m in urun.icindekiler) (m, sadelestir(m))];
  final eserler = [for (final e in urun.eserEtiketleri) sadelestir(e)];

  final bulgular = <Bulgu>[
    for (final a in aranacaklar)
      if (_kontrolEt(a, urun, icindekiler, eserler) case final b?) b,
  ];

  if (bulgular.any((b) => b.durum == Durum.kirmizi)) {
    return Sonuc(Durum.kirmizi, 'İÇERİYOR — TÜKETME', 'Ürün alerjenlerinden en az birini içeriyor.', bulgular);
  }
  if (bulgular.isNotEmpty) {
    return Sonuc(Durum.turuncu, 'ESER MİKTAR RİSKİ',
        'Alerjenlerin içerikte yok ama ürün eser miktar içerebilir.', bulgular);
  }
  if (!urun.icindekilerVar) {
    return const Sonuc(Durum.sari, 'KONTROL EDİLEMEDİ', 'İçindekiler bilgisi yok. Paketteki listeyi oku.', []);
  }
  return const Sonuc(Durum.yesil, 'ALERJENLERİN BULUNAMADI', 'Yine de paketteki listeyi kontrol et.', []);
}

Bulgu? _kontrolEt(Alerjen a, Urun urun, List<(String, String)> icindekiler, List<String> eserler) {
  if (a.etiketler.any(urun.alerjenEtiketleri.contains)) {
    return Bulgu(a.ad, Durum.kirmizi, 'alerjen etiketinde');
  }
  for (final (ham, sade) in icindekiler) {
    if (a.kelimeler.any((k) => icerir(sade, k))) {
      return Bulgu(a.ad, Durum.kirmizi, "içindekilerde: '$ham'");
    }
  }
  if (a.etiketler.any(urun.eserEtiketleri.contains) ||
      eserler.any((e) => a.kelimeler.any((k) => icerir(e, k)))) {
    return Bulgu(a.ad, Durum.turuncu, 'eser miktar içerebilir');
  }
  return null;
}
