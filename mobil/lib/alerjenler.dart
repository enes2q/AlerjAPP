/// Seçilebilen alerjenler. Kelime listeleri Enes'in alerjenler.json'undan (Türkçe, İngilizce) alındı,
/// İspanyolca, Fransızca, Almanca ve Arapça eklendi. Kalıp parçaları sadeleştirilmiş metne yazılır
/// (bkz. metin.dart): küçük harf, aksansız; kelime başında aranır. [haric] önce metinden gizlenir.
///
/// Kural değişirse logic.py'deki alerjenler.json ile birlikte güncelleyin.
library;

import 'metin.dart';

class Alerjen {
  Alerjen(this.id, this.adlar, this.etiket, this.kelimeler, [this.haricler = const [], this.genelEtiket])
      : kalip = kelimeKalibi(kelimeler),
        haric = haricler.isEmpty ? null : kelimeKalibi(haricler);

  final String id;
  final Map<String, String> adlar;

  /// Open Food Facts alerjen etiketi, "en:" olmadan ("milk"). Tek tek yemişlerde yok.
  final String? etiket;
  final List<String> kelimeler;
  final List<String> haricler;

  /// Tek tek yemişler için genel etiket ("nuts"): görülürse hangi yemiş olduğu bilinmez, turuncu.
  final String? genelEtiket;
  final RegExp kalip;
  final RegExp? haric;

  String ad(String dil) => adlar[dil] ?? adlar['en']!;
}

/// [metin]'de alerjen geçiyorsa geçtiği maddeyi (kanıt), geçmiyorsa null döner.
String? bul(Alerjen a, String metin) => kalipBul(a.kalip, a.haric, metin);

final _findik = ['findi[kg]', 'hazelnut', 'avellana', 'noisette', 'haselnuss', 'gianduja', ar('بندق')];
final _antep = [
  'antep ?fisti[kg]', 'sam fisti[kg]', 'pistachio', 'pistacho', 'pistache', 'pistazie',
  '${ar('فستق')}(?! ?(?:ال)?(?:سوداني|عبيد))',
];
final _badem = [
  'badem', 'acibadem', 'almond', 'almendra', 'amande', 'mandel', 'marzipan', 'mazapan', 'massepain', ar('لوز'),
];
final _ceviz = [
  'ceviz', 'walnut', 'nuez', 'nueces', 'noix(?! de (?:coco|muscade|cajou|pecan|macadamia|bresil))', 'walnuss',
  ar('جوز'),
];
final _kaju = [
  'kaju', 'cashew', 'anacardo', 'cajou', '(?:nuez|nueces) de la india', 'castanha de caju', ar('كاجو'),
];

/// Hangi yemiş olduğunu söylemeyen ifadeler ve tek tek seçilemeyen yemişler.
final _genelYemis = [
  'nuts?\\b', 'kuru ?yemis', 'sert kabuklu', 'pralin', 'frutos (?:de cascara|secos)', 'fruits? a coque',
  'schalenfruchte', 'pikan', 'pecan', 'pekannuss', 'makademya', 'macadamia', 'brezilya ceviz', 'brazil nut',
  'paranuss', 'nuss\\b', 'nusse\\b', ar('مكسرات'),
];
final _hindistanCevizi = [
  'hindistan ceviz', 'muskat ceviz', 'kucuk hindistan', 'coconut', 'nuez moscada', 'nuez de coco',
  'noix de (?:coco|muscade)', '${ar('جوز')} ?(?:ال)?هند', '${ar('جوزه')} ?(?:ال)?طيب',
];

final RegExp _genelKalip = kelimeKalibi(_genelYemis);
final RegExp _genelHaric = kelimeKalibi(_hindistanCevizi);

/// Genel "sert kabuklu yemiş" ifadesi (hangi yemiş olduğu belli değil).
String? genelYemisBul(String metin) => kalipBul(_genelKalip, _genelHaric, metin);

final List<Alerjen> alerjenler = [
  Alerjen('sut', const {'tr': 'Süt', 'en': 'Milk', 'ar': 'الحليب', 'es': 'Leche', 'de': 'Milch', 'fr': 'Lait'},
      'milk', [
    'sut', 'lakto[sz]', 'laktalbumin', 'laktoglobulin', 'peynir', 'kasar\\b', 'labne', 'lor\\b',
    'yog(?:h?u|ou)rt', 'yogur', 'tereyag', 'krema', 'krem santi', 'kaymak', 'kefir', 'ayran', 'kazein', 'kasein',
    'milk', 'lactos', 'lactalbumin', 'lactoglobulin', 'dairy', 'cheese', 'butter', 'cream', 'whey', 'casein', 'curd',
    'ghee', 'mozzarella', 'cheddar', 'parmesan', 'mascarpone', 'leche', 'lacteo', 'queso', 'mantequilla', 'nata\\b',
    'lait(?!ue)', 'laitier', 'fromage', 'beurre', 'cremes?\\b', 'lactoserum', 'babeurre', 'kase',
    // Almanca bileşik kelimeler: "Magermilchpulver", "Süßmolke", "Frischkäse".
    '[a-z]*milch', '[a-z]*molke', '[a-z]*sahne', '[a-z]*kase\\b', '[a-z]*quark', '(?:sauer|suss|schlag)?rahm',
    'markenbutter', 'joghurt', ar('حليب'), '${ar('لبن')}(?!ان)', ar('جبن'), ar('زبدة'), ar('قشدة'),
    ar('كازين'), ar('لاكتوز'), ar('ألبان'),
  ], [
    '(?:soya|badem|yulaf|pirinc|findik|hindistan cevizi) sutu',
    '(?:soy|almond|oat|rice|coconut|hazelnut) (?:milk|drink)', '(?:cocoa|peanut|shea|almond|nut) butter',
    'coconut (?:milk|cream)', 'cream of tartar', 'butternut', 'lait d\\S* ?(?:amande|avoine|soja|coco|riz)',
    'leche de (?:soja|almendra|coco|avena|arroz)', 'beurre de (?:cacao|cacahuete|karite)', 'manteca de cacao',
    '${ar('حليب')} ?(?:ال)?(?:صويا|لوز|شوفان|جوز هند)',
    '(?:kokos|soja|mandel|hafer|reis)(?: ?nuss)?milch', 'milchsaure', '(?:kakao|erdnuss|mandel|shea)butter',
  ]),
  Alerjen('gluten', const {
    'tr': 'Gluten', 'en': 'Gluten', 'ar': 'الغلوتين', 'es': 'Gluten', 'de': 'Gluten', 'fr': 'Gluten',
  }, 'gluten', [
    'gluten', 'bugday', 'tambugday', 'un(?= ?%|\$)', 'irmik', 'bulgur', 'kuskus', 'siyez', 'kavuzlu', 'arpa',
    'cavdar', 'yulaf', 'tritikale', 'galeta', 'ekmek', 'makarna', 'eriste', 'yufka', 'biskuvi', 'gofret', 'wheat',
    'wholewheat', '(?<![\\p{L}] )flour\\b', '(?:enriched|white|plain|bread) flour', 'semolina', 'couscous', 'spelt',
    'kamut', 'barley', 'rye\\b', 'oat', 'triticale', 'malt(?!od|os|oz|it|ol)', 'seitan', 'bread', 'biscuit',
    'cookie', 'wafer', 'trigo',
    'harina(?! de (?:maiz|arroz|garbanzo|soja|almendra|coco|trigo sarraceno|alforfon|patata|yuca|mandioca|castana))',
    'cebada', 'centeno', 'avena', 'espelta', 'semola', 'cuscus', 'pan\\b', 'galleta', 'ble\\b',
    'farine(?! de (?:riz|mais|sarrasin|pois|soja|amande|coco|chataigne|lupin|manioc))', 'orge', 'seigle', 'avoine',
    'epeautre', 'semoule', 'pain\\b', '[a-z]*weizen', 'gerste', 'roggen', '[a-z]*hafer', 'dinkel', '[a-z]*griess', 'mehl',
    'malz(?!eme)', 'brot(?!aufstrich|h)', 'keks', 'panier', ar('قمح'), '${ar('دقيق')}(?! ?(?:ال)?(?:ذره|ارز|رز))',
    '${ar('طحين')}(?!ه)', ar('شعير'), ar('شوفان'), ar('جاودار'), ar('سميد'), ar('غلوتين'), ar('جلوتين'),
    ar('خبز'), ar('بسكويت'), ar('برغل'), ar('كسكس'),
  ], [
    'glutensiz', 'gluten (?:free|frei)', 'glutenfrei', 'gluten icermez', '(?:sin|sans|without|no) gluten',
    'arpacik', 'kara bugday', 'trigo sarraceno', 'ble noir', 'خالي من (?:ال)?[غج]لوتين',
    'buchweizen', '(?:mais|reis)griess',
  ]),
  Alerjen('yumurta', const {'tr': 'Yumurta', 'en': 'Egg', 'ar': 'البيض', 'es': 'Huevo', 'de': 'Ei', 'fr': 'Œuf'},
      'eggs', [
    'yumurta', 'egg', 'albumin', 'albumen', 'ovalbumin', 'lizozim', 'lysozyme', 'mayon', 'e ?1105', 'huevo',
    'yema\\b', 'oeuf', 'ovoproduit', 'eier', 'ei\\b', 'eigelb', 'eiklar', 'eiweiss', 'eipulver', 'vollei', 'huhnerei',
    '${ar('بيض')}(?!اء)',
  ], ['eggplant', 'yumurtasiz', 'egg ?free', 'eggless']),
  Alerjen('yer_fistigi', const {
    'tr': 'Yer fıstığı', 'en': 'Peanut', 'ar': 'الفول السوداني', 'es': 'Cacahuete', 'de': 'Erdnuss',
    'fr': 'Arachide',
  }, 'peanuts', [
    'yer ?fisti[kg]', '(?<!antep )(?<!sam )(?<!cam )fisti[kg]', 'peanut', 'groundnut', 'arachid', 'cacahu',
    'mani\\b', 'erdnuss', ar('فول سوداني'), ar('فستق سوداني'), ar('فستق العبيد'),
  ], ['arachid(?:ic|on)']),
  Alerjen('kabuklu_yemis', const {
    'tr': 'Sert kabuklu yemişler (hepsi)', 'en': 'Tree nuts (all)', 'ar': 'المكسرات (جميعها)',
    'es': 'Frutos de cáscara (todos)', 'de': 'Schalenfrüchte (alle)', 'fr': 'Fruits à coque (tous)',
  }, 'nuts', [..._findik, ..._antep, ..._badem, ..._ceviz, ..._kaju, ..._genelYemis, '(?<!yer )fisti[kg]'],
      _hindistanCevizi),
  Alerjen('findik', const {
    'tr': 'Fındık', 'en': 'Hazelnut', 'ar': 'البندق', 'es': 'Avellana', 'de': 'Haselnuss', 'fr': 'Noisette',
  }, null, _findik, const [], 'nuts'),
  Alerjen('antep_fistigi', const {
    'tr': 'Antep fıstığı', 'en': 'Pistachio', 'ar': 'الفستق الحلبي', 'es': 'Pistacho', 'de': 'Pistazie',
    'fr': 'Pistache',
  }, null, _antep, const [], 'nuts'),
  Alerjen('badem', const {
    'tr': 'Badem', 'en': 'Almond', 'ar': 'اللوز', 'es': 'Almendra', 'de': 'Mandel', 'fr': 'Amande',
  }, null, _badem, const [], 'nuts'),
  Alerjen('ceviz', const {
    'tr': 'Ceviz', 'en': 'Walnut', 'ar': 'الجوز', 'es': 'Nuez', 'de': 'Walnuss', 'fr': 'Noix',
  }, null, _ceviz, [..._hindistanCevizi, 'nuez de (?:macadamia|brasil|pecan|la india|anacardo)', 'brezilya ceviz'],
      'nuts'),
  Alerjen('kaju', const {
    'tr': 'Kaju', 'en': 'Cashew', 'ar': 'الكاجو', 'es': 'Anacardo', 'de': 'Cashewnuss', 'fr': 'Noix de cajou',
  }, null, _kaju, const [], 'nuts'),
  Alerjen('soya', const {'tr': 'Soya', 'en': 'Soy', 'ar': 'الصويا', 'es': 'Soja', 'de': 'Soja', 'fr': 'Soja'},
      'soybeans', [
    'soya', 'soy\\b', 'soybean', 'soja', 'tofu', 'edamame', 'tempeh', 'miso\\b', 'tamari', ar('صويا'),
  ]),
  Alerjen('susam', const {
    'tr': 'Susam', 'en': 'Sesame', 'ar': 'السمسم', 'es': 'Sésamo', 'de': 'Sesam', 'fr': 'Sésame',
  }, 'sesame-seeds', ['susam', 'tahin', 'sesam', 'ajonjoli', ar('سمسم'), ar('طحينة')]),
  Alerjen('balik', const {
    'tr': 'Balık', 'en': 'Fish', 'ar': 'السمك', 'es': 'Pescado', 'de': 'Fisch', 'fr': 'Poisson',
  }, 'fish', [
    'bali[kg]', 'alabali[kg]', 'hamsi', 'ancuez', 'ancuv', 'somon', 'uskumru', 'sardal', 'havyar', 'surimi',
    'deniz urun', 'fish', 'anchov', 'salmon', 'tuna\\b', 'cod\\b', 'sardin', 'mackerel', 'herring', 'trout',
    'caviar', 'seafood', 'pescado', 'anchoa', 'atun\\b', 'bacalao', 'caballa', 'arenque', 'trucha', 'poisson',
    'anchois', 'saumon', 'thon\\b', 'cabillaud', 'morue', 'maquereau', 'hareng', 'truite', 'fisch', 'thunfisch',
    'sardelle', 'lachs', 'kabeljau', 'makrele', 'hering', 'forelle', ar('سمك'), ar('أسماك'), ar('تونة'),
    ar('سلمون'), ar('سردين'), ar('أنشوجة'),
  ]),
  Alerjen('kabuklu', const {
    'tr': 'Kabuklu deniz ürünleri', 'en': 'Crustaceans', 'ar': 'القشريات', 'es': 'Crustáceos', 'de': 'Krebstiere',
    'fr': 'Crustacés',
  }, 'crustaceans', [
    'karides', 'yengec', 'istakoz', 'kerevit', 'kabuklu deniz', 'deniz urun', 'crustace', 'shrimp', 'prawn',
    'crab', 'lobster', 'crayfish', 'langoust', 'langost', 'krill', 'shellfish', 'seafood', 'gamba', 'camaron',
    'cangrejo', 'crevette', 'homard', 'ecrevisse', 'garnele', 'krabbe', 'hummer', 'krebs', 'krustentier',
    ar('روبيان'), ar('جمبري'), ar('قريدس'), ar('سلطعون'), ar('كابوريا'), ar('قشريات'), ar('استاكوزا'), ar('كركند'),
  ]),
  Alerjen('yumusakcalar', const {
    'tr': 'Yumuşakçalar (midye, kalamar)', 'en': 'Molluscs', 'ar': 'الرخويات', 'es': 'Moluscos',
    'de': 'Weichtiere', 'fr': 'Mollusques',
  }, 'molluscs', [
    'yumusakca', 'midye', 'kalamar', 'ahtapot', 'istiridye', 'salyangoz', 'murekkep bali', 'deniz urun',
    'mollus[ck]', 'molus', 'mussel', 'calamar', 'squid', 'octopus', 'oyster', 'clams?\\b', 'scallop', 'snail',
    'cuttlefish', 'shellfish', 'seafood', 'mejillon', 'pulpo', 'ostra', 'almeja', 'vieira', 'caracol', 'sepia',
    'moules?\\b', 'calmar', 'poulpe', 'huitre', 'palourde', 'coquille saint jacques', 'escargot', 'seiche',
    'muschel', 'jakobsmuschel', 'tintenfisch', 'oktopus', 'krake', 'auster', 'schnecke', 'weichtier',
    ar('رخويات'), ar('محار'), ar('بلح البحر'), ar('حبار'), ar('كاليماري'), ar('أخطبوط'),
  ]),
  Alerjen('hardal', const {
    'tr': 'Hardal', 'en': 'Mustard', 'ar': 'الخردل', 'es': 'Mostaza', 'de': 'Senf', 'fr': 'Moutarde',
  }, 'mustard', ['hardal', 'mustard', 'mostaza', 'moutarde', 'senf', ar('خردل')]),
  Alerjen('kereviz', const {
    'tr': 'Kereviz', 'en': 'Celery', 'ar': 'الكرفس', 'es': 'Apio', 'de': 'Sellerie', 'fr': 'Céleri',
  }, 'celery', ['kereviz', 'celery', 'celeriac', 'apio', 'celeri', 'sellerie', ar('كرفس')]),
  Alerjen('sulfit', const {
    'tr': 'Sülfit', 'en': 'Sulphites', 'ar': 'الكبريتيت', 'es': 'Sulfitos', 'de': 'Sulfite', 'fr': 'Sulfites',
  }, 'sulphur-dioxide-and-sulphites', [
    'sulfit', 'metabisulfit', 'bisulfit', 'kukurt dioksit', 'sulphit', 'metabisulphit', 'bisulphit',
    'sul(?:ph|f)ur dioxide', 'e ?22[0-8](?![0-9])', 'dioxido de azufre', 'anhidrido sulfuroso',
    'dioxyde de soufre', 'anhydride sulfureux', 'schwefeldioxid', ar('كبريتيت'), 'ثاني ${sadelestir('أكسيد')} ?(?:ال)?كبريت',
  ]),
  Alerjen('lupin', const {
    'tr': 'Acı bakla (lupin)', 'en': 'Lupin', 'ar': 'الترمس', 'es': 'Altramuz', 'de': 'Lupine', 'fr': 'Lupin',
  }, 'lupin', ['aci bakla', 'termiye', 'lupin', 'lupen', 'altramuz', ar('ترمس')]),
];

Alerjen? alerjenBul(String id) {
  for (final a in alerjenler) {
    if (a.id == id) return a;
  }
  return null;
}
