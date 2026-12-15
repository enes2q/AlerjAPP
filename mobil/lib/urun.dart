/// Open Food Facts'ten gelen ürünün, kurallar için gereken kısmı.
/// Önbelleğe sonuç değil bu ham veri yazılır: profil değişince yeniden hesaplanır.
class Urun {
  final String barkod;
  final String ad;
  final String marka;
  final List<String> icindekiler;
  final List<String> alerjenEtiketleri;
  final List<String> eserEtiketleri;

  const Urun({
    required this.barkod,
    required this.ad,
    required this.marka,
    required this.icindekiler,
    required this.alerjenEtiketleri,
    required this.eserEtiketleri,
  });

  bool get icindekilerVar => icindekiler.any((m) => m.trim().isNotEmpty);

  factory Urun.offJson(String barkod, Map<String, dynamic> p) {
    final icindekiler = <String>[];
    final ingredients = p['ingredients'];
    if (ingredients is List) {
      for (final ing in ingredients) {
        final t = ing is Map ? ing['text'] : null;
        if (t is String && t.trim().isNotEmpty) icindekiler.add(t.trim());
      }
    }
    final metin = p['ingredients_text'];
    if (metin is String && metin.trim().isNotEmpty) icindekiler.add(metin.trim());

    return Urun(
      barkod: barkod,
      ad: _yazi(p['product_name']) ?? 'İsimsiz ürün',
      marka: _yazi(p['brands']) ?? '',
      icindekiler: icindekiler,
      alerjenEtiketleri: _etiketler(p['allergens_tags']),
      eserEtiketleri: _etiketler(p['traces_tags']),
    );
  }

  Map<String, dynamic> toJson() => {
        'barkod': barkod,
        'ad': ad,
        'marka': marka,
        'icindekiler': icindekiler,
        'alerjenEtiketleri': alerjenEtiketleri,
        'eserEtiketleri': eserEtiketleri,
      };

  factory Urun.fromJson(Map<String, dynamic> j) => Urun(
        barkod: j['barkod'] as String,
        ad: j['ad'] as String,
        marka: j['marka'] as String,
        icindekiler: List<String>.from(j['icindekiler'] as List),
        alerjenEtiketleri: List<String>.from(j['alerjenEtiketleri'] as List),
        eserEtiketleri: List<String>.from(j['eserEtiketleri'] as List),
      );
}

String? _yazi(Object? v) => v is String && v.trim().isNotEmpty ? v.trim() : null;

/// "en:milk" → "milk". Yazı olmayanlar atlanır.
List<String> _etiketler(Object? v) => [
      if (v is List)
        for (final t in v)
          if (t is String) t.split(':').last.toLowerCase(),
    ];
