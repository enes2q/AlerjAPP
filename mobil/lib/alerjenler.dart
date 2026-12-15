/// Kullanıcının seçebildiği alerjenler. [etiketler] Open Food Facts'in
/// `allergens_tags` / `traces_tags` değerleri (dil öneki olmadan),
/// [kelimeler] içindekiler metninde aranan sadeleştirilmiş kökler.
class Alerjen {
  final String id;
  final String ad;
  final List<String> etiketler;
  final List<String> kelimeler;

  const Alerjen(this.id, this.ad, this.etiketler, this.kelimeler);
}

const List<Alerjen> alerjenler = [
  Alerjen('sut', 'Süt', ['milk'], [
    'sut', 'milk', 'laktoz', 'lactose', 'whey', 'peynir', 'cheese', 'krema',
    'cream', 'tereyag', 'butter', 'kazein', 'casein',
  ]),
  Alerjen('gluten', 'Gluten', ['gluten'], [
    'gluten', 'bugday', 'wheat', 'arpa', 'barley', 'cavdar', 'rye', 'yulaf', 'oat',
  ]),
  Alerjen('yumurta', 'Yumurta', ['eggs'], ['yumurta', 'egg']),
  Alerjen('yer_fistigi', 'Yer fıstığı', ['peanuts'], ['yer fistik', 'yer fistig', 'peanut']),
  Alerjen('findik', 'Fındık', ['nuts'], ['findik', 'hazelnut']),
  Alerjen('antep_fistigi', 'Antep fıstığı', ['nuts'], ['antep fistik', 'antep fistig', 'pistachio']),
  Alerjen('badem', 'Badem', ['nuts'], ['badem', 'almond']),
  Alerjen('ceviz', 'Ceviz', ['nuts'], ['ceviz', 'walnut']),
  Alerjen('kaju', 'Kaju', ['nuts'], ['kaju', 'cashew']),
  // Çıplak "soy" yok: "soyulmuş domates" soya sayılmasın.
  Alerjen('soya', 'Soya', ['soybeans'], [
    'soya', 'soja', 'soybean', 'soy sauce', 'soy lecithin', 'soy protein', 'soy flour',
  ]),
  Alerjen('susam', 'Susam', ['sesame-seeds'], ['susam', 'sesame', 'tahin']),
  Alerjen('balik', 'Balık', ['fish'], ['balik', 'fish']),
  Alerjen('kabuklu', 'Kabuklu deniz ürünleri', ['crustaceans', 'molluscs'], [
    'karides', 'shrimp', 'yengec', 'crab', 'istakoz', 'midye', 'mussel', 'kalamar',
  ]),
  Alerjen('hardal', 'Hardal', ['mustard'], ['hardal', 'mustard']),
  Alerjen('kereviz', 'Kereviz', ['celery'], ['kereviz', 'celery']),
  Alerjen('sulfit', 'Sülfit', ['sulphur-dioxide-and-sulphites'], [
    'sulfit', 'sulphite', 'sulfite', 'kukurt dioksit',
    'e220', 'e221', 'e222', 'e223', 'e224', 'e225', 'e226', 'e227', 'e228',
  ]),
  Alerjen('lupin', 'Acı bakla (lupin)', ['lupin'], ['lupin', 'aci bakla']),
];

Alerjen? alerjenBul(String id) {
  for (final a in alerjenler) {
    if (a.id == id) return a;
  }
  return null;
}
