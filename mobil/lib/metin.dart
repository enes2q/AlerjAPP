/// Metin sadeleştirme ve kelime kalıpları. Kurallar Enes'in logic.py'si ile aynı:
/// küçük harf, aksansız, "_" ve "-" boşluk, tek boşluk; arama kelime başında.
library;

const _harfler = {
  'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u',
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a', 'æ': 'ae',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', 'ę': 'e',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i',
  'ñ': 'n', 'ń': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ø': 'o', 'ō': 'o', 'œ': 'oe',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ũ': 'u', 'ū': 'u', 'ý': 'y', 'ÿ': 'y', 'ß': 'ss',
  'ł': 'l', 'ś': 's', 'ź': 'z', 'ż': 'z', 'č': 'c', 'ř': 'r', 'š': 's', 'ž': 'z',
  // Arapça: elif biçimleri tek elif, elif maksure ye, ta marbuta he.
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ى': 'ي', 'ة': 'ه',
};

/// Birleşik işaretler (aksan), Arapça harekeler ve tatvil (uzatma çizgisi).
final _isaretler = RegExp('[̀-ًͯ-ٰٟـ]');
final _bosluk = RegExp(r'[\s_\-]+');

/// "_SÜT_  tozu" → "sut tozu". Önce büyük İ/I: Dart'ta 'İ'.toLowerCase() noktalı i verir.
String sadelestir(String metin) {
  final kucuk = metin.replaceAll('İ', 'i').replaceAll('I', 'i').toLowerCase();
  final b = StringBuffer();
  for (final h in kucuk.split('')) {
    b.write(_harfler[h] ?? h);
  }
  return b.toString().replaceAll(_isaretler, '').replaceAll(_bosluk, ' ').trim();
}

/// İçindekiler metnini madde parçalarına böler (Enes: AYRAC).
final ayrac = RegExp(r'[,;:.()\[\]]');
List<String> parcala(String metin) => metin.split(ayrac);

/// Parçalardan kelime başında arayan tek kalıp. Parçalar sadeleştirilmiş metne yazılmış
/// düzenli ifade parçalarıdır ("nuts?\b", "yer ?fisti[kg]").
RegExp kelimeKalibi(Iterable<String> parcalar) =>
    RegExp('(?<![\\p{L}])(?:${parcalar.join('|')})', unicode: true);

/// Arapça kelime: başına "ve/ile/için" ve "el" takıları gelebilir ("الحليب", "وحليب").
String ar(String kelime) => '(?:[وفبل]?ال|[وفبل]|لل)?${sadelestir(kelime)}';

/// Kullanıcının yazdığı kelimeyi kalıp parçasına çevirir.
String kacir(String sadeKelime) => RegExp.escape(sadeKelime);

/// [parca] içinden, kalıbın bulduğu yeri gösteren okunur kanıt (en fazla ~80 karakter).
String kanit(String parca, int bulunanYer) {
  final duz = parca.replaceAll('_', ' ').trim().split(RegExp(r'\s+')).join(' ');
  if (duz.length <= 80) return duz;
  final bas = (bulunanYer - 30).clamp(0, duz.length);
  final son = (bas + 80).clamp(0, duz.length);
  return '…${duz.substring(bas, son)}…';
}

/// [metin]'i parçalara böler; [haric] kalıbını gizleyip [kalip] ile arar. Bulursa kanıtı döner.
String? kalipBul(RegExp kalip, RegExp? haric, String metin) {
  for (final parca in parcala(metin)) {
    var sade = sadelestir(parca);
    if (haric != null) sade = sade.replaceAllMapped(haric, (m) => '#' * m[0]!.length);
    final m = kalip.firstMatch(sade);
    if (m != null) return kanit(parca, m.start);
  }
  return null;
}
