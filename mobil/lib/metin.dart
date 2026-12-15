const _turkce = {
  'ç': 'c', 'Ç': 'c', 'ğ': 'g', 'Ğ': 'g', 'ı': 'i', 'I': 'i', 'İ': 'i',
  'ö': 'o', 'Ö': 'o', 'ş': 's', 'Ş': 's', 'ü': 'u', 'Ü': 'u',
};

final _bosluk = RegExp(r'\s+');

/// Türkçe harfleri sade harflere çevirir, küçültür, boşlukları tekler.
/// Önce harf eşlemesi yapılır: Dart'ta 'İ'.toLowerCase() noktalı bir i verir.
String sadelestir(String metin) {
  final b = StringBuffer();
  for (final h in metin.split('')) {
    b.write(_turkce[h] ?? h);
  }
  return b.toString().replaceAll('̇', '').toLowerCase().replaceAll(_bosluk, ' ').trim();
}

/// [sadeKelime] [sadeMetin] içinde geçiyor mu? 3 harf ve altı kelimeler yalnızca
/// kelime başında sayılır ("coated" yulaf değildir), uzunlar her yerde.
bool icerir(String sadeMetin, String sadeKelime) {
  if (sadeKelime.isEmpty) return false;
  if (sadeKelime.length > 3) return sadeMetin.contains(sadeKelime);
  return RegExp('(^|[^a-z0-9])${RegExp.escape(sadeKelime)}').hasMatch(sadeMetin);
}
