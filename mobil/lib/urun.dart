/// Open Food Facts'ten gelen ürünün, kurallar ve ekran için gereken kısmı.
/// Önbelleğe sonuç değil bu ham veri yazılır: profil değişince sonuç yeniden hesaplanır.
/// OFF verisi kullanıcıların girdiği açık veridir; her alan yanlış tipte gelebilir, hiçbiri çökertmemeli.
library;

import 'metin.dart';

/// İçindekiler listesindeki bir madde. [ad] OFF kimliği ("en:sugar") ya da yazıldığı gibi metindir.
class Madde {
  const Madde(this.ad, this.taniniyor);
  final String ad;

  /// OFF bu maddeyi kendi sözlüğünde tanıdı mı (is_in_taxonomy)?
  final bool taniniyor;
}

/// Gösterilen besin değerleri (100 g için), OFF anahtarı ve akla yatkın en büyük değer.
const besinAnahtarlari = {
  'energy-kcal': 900.0,
  'proteins': 100.0,
  'fat': 100.0,
  'saturated-fat': 100.0,
  'carbohydrates': 100.0,
  'sugars': 100.0,
  'fiber': 100.0,
  'salt': 100.0,
};

/// OFF'tan istenen alanlar (diğerleri indirilmez).
const offAlanlari = [
  'product_name',
  'product_name_tr',
  'product_name_en',
  'product_name_es',
  'product_name_ar',
  'product_name_de',
  'product_name_fr',
  'brands',
  'ingredients',
  'ingredients_text',
  'ingredients_text_tr',
  'ingredients_text_en',
  'allergens_tags',
  'traces_tags',
  'categories_tags',
  'image_front_url',
  'nutriments',
];

class Urun {
  const Urun({
    required this.barkod,
    this.adlar = const {},
    this.marka = '',
    this.metinler = const [],
    this.maddeler = const [],
    this.alerjenEtiketleri = const [],
    this.eserEtiketleri = const [],
    this.kategoriler = const [],
    this.resim = '',
    this.besinler = const {},
  });

  final String barkod;

  /// Dil kodu → ad. '' anahtarı ürünün ana adıdır.
  final Map<String, String> adlar;
  final String marka;

  /// İçindekiler metinleri (Türkçe, İngilizce, ana dil), tekrarsız.
  final List<String> metinler;
  final List<Madde> maddeler;

  /// "en:milk" gibi, dil önekiyle ve küçük harfle.
  final List<String> alerjenEtiketleri;
  final List<String> eserEtiketleri;
  final List<String> kategoriler;

  /// Yalnızca https adresi; yoksa boş.
  final String resim;

  /// [besinAnahtarlari] → 100 g'daki değer. Bilinmeyen ya da tahmini değerler yok.
  final Map<String, double> besinler;

  String ad(String dil) => adlar[dil] ?? adlar[''] ?? (adlar.isEmpty ? '' : adlar.values.first);

  bool get icindekilerVar => metinler.isNotEmpty || maddeler.isNotEmpty;

  /// İçerik bilgisinin özeti: değişirse "tarif değişmiş olabilir" uyarısı gösterilir.
  String get imza {
    final parcalar = [
      ...(metinler.map(sadelestir).toList()..sort()),
      '|',
      ...([...alerjenEtiketleri]..sort()),
      '|',
      ...([...eserEtiketleri]..sort()),
    ];
    // FNV-1a, 32 bit: kısa ve kararlı (Dart'ın hashCode'u çalıştırmalar arasında değişebilir).
    var h = 0x811c9dc5;
    for (final k in parcalar.join('\n').codeUnits) {
      h = ((h ^ k) * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }

  factory Urun.offJson(String barkod, Map<String, dynamic> p) {
    final adlar = <String, String>{};
    if (_yazi(p['product_name']) case final a?) adlar[''] = a;
    for (final dil in ['tr', 'en', 'es', 'ar', 'de', 'fr']) {
      if (_yazi(p['product_name_$dil']) case final a?) adlar[dil] = a;
    }

    final metinler = <String>[];
    for (final alan in ['ingredients_text_tr', 'ingredients_text_en', 'ingredients_text']) {
      final m = _yazi(p[alan]);
      if (m != null && !metinler.contains(m)) metinler.add(m);
    }

    final maddeler = <Madde>[];
    void ekle(Object? liste, int derinlik) {
      if (liste is! List || derinlik > 5) return;
      for (final m in liste) {
        if (m is! Map) continue;
        final ad = _yazi(m['id']) ?? _yazi(m['text']);
        if (ad != null) {
          final t = m['is_in_taxonomy'];
          maddeler.add(Madde(ad, t == true || t == 1 || t == '1'));
        }
        ekle(m['ingredients'], derinlik + 1);
      }
    }

    ekle(p['ingredients'], 0);

    final resim = _yazi(p['image_front_url']) ?? '';
    return Urun(
      barkod: barkod,
      adlar: adlar,
      marka: _marka(p['brands']),
      metinler: metinler,
      maddeler: maddeler,
      alerjenEtiketleri: _etiketler(p['allergens_tags']),
      eserEtiketleri: _etiketler(p['traces_tags']),
      kategoriler: _etiketler(p['categories_tags']),
      resim: _offResmi(resim) ? resim : '',
      besinler: _besinler(p['nutriments']),
    );
  }

  Map<String, dynamic> toJson() => {
        'barkod': barkod,
        'adlar': adlar,
        'marka': marka,
        'metinler': metinler,
        'maddeler': [
          for (final m in maddeler) [m.ad, m.taniniyor]
        ],
        'alerjenEtiketleri': alerjenEtiketleri,
        'eserEtiketleri': eserEtiketleri,
        'kategoriler': kategoriler,
        'resim': resim,
        'besinler': besinler,
      };

  /// Önbellekten okur. Bozuk kayıt hata fırlatır; çağıran kaydı yok sayar.
  factory Urun.fromJson(Map<String, dynamic> j) => Urun(
        barkod: j['barkod'] as String,
        adlar: Map<String, String>.from(j['adlar'] as Map),
        marka: j['marka'] as String,
        metinler: List<String>.from(j['metinler'] as List),
        maddeler: [for (final m in j['maddeler'] as List) Madde(m[0] as String, m[1] as bool)],
        alerjenEtiketleri: List<String>.from(j['alerjenEtiketleri'] as List),
        eserEtiketleri: List<String>.from(j['eserEtiketleri'] as List),
        kategoriler: List<String>.from(j['kategoriler'] as List),
        resim: j['resim'] as String,
        besinler: {
          for (final e in (j['besinler'] as Map).entries) e.key as String: (e.value as num).toDouble(),
        },
      );
}

String? _yazi(Object? v) {
  if (v is! String) return null;
  final t = htmlCoz(v).trim();
  return t.isEmpty ? null : t;
}

String _marka(Object? v) {
  final liste = v is List ? v : (v is String ? v.split(',') : const []);
  return [
    for (final m in liste)
      if (_yazi(m) case final y?) y.replaceFirst(RegExp(r'^[a-z]{2}:'), ''),
  ].join(', ');
}

List<String> _etiketler(Object? v) => [
      if (v is List)
        for (final t in v)
          if (t is String && t.trim().isNotEmpty) t.trim().toLowerCase(),
    ];

Map<String, double> _besinler(Object? v) {
  if (v is! Map) return const {};
  double? sayi(Object? x) => x is num ? x.toDouble() : (x is String ? double.tryParse(x.replaceAll(',', '.')) : null);
  final sonuc = <String, double>{};
  for (final MapEntry(key: anahtar, value: enBuyuk) in besinAnahtarlari.entries) {
    if (v['${anahtar}_modifier'] == '~') continue;
    var deger = sayi(v['${anahtar}_100g']);
    if (deger == null && anahtar == 'energy-kcal') {
      final kj = sayi(v['energy-kj_100g']);
      if (kj != null) deger = (kj / 4.184 * 10).roundToDouble() / 10;
    }
    if (deger != null && deger.isFinite && deger >= 0 && deger <= enBuyuk) sonuc[anahtar] = deger;
  }
  return sonuc;
}

final _htmlVarlik = RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|quot|amp|lt|gt|apos|nbsp);');

/// OFF metinlerinde bazen kalan HTML kaçışlarını çözer ("&quot;" → '"').
String htmlCoz(String s) => s.replaceAllMapped(_htmlVarlik, (m) {
      final v = m[1]!;
      if (v.startsWith('#')) {
        final kod = v.startsWith('#x') ? int.tryParse(v.substring(2), radix: 16) : int.tryParse(v.substring(1));
        return kod != null && kod > 0 && kod <= 0x10ffff ? String.fromCharCode(kod) : m[0]!;
      }
      return const {'quot': '"', 'amp': '&', 'lt': '<', 'gt': '>', 'apos': "'", 'nbsp': ' '}[v]!;
    });

/// Resim yalnızca https ile ve Open Food Facts sunucusundan: gizlilik metni böyle söylüyor.
bool _offResmi(String adres) {
  final uri = Uri.tryParse(adres);
  return uri != null &&
      uri.scheme == 'https' &&
      (uri.host == 'openfoodfacts.org' || uri.host.endsWith('.openfoodfacts.org'));
}
