/// "Diğer" alanı için besin sözlüğü: 14 ana alerjen dışında sık rastlanan alerji ve
/// hassasiyetler. Her besin altı dilde adlandırılır ve içindekilerde birden çok dilde aranır;
/// Open Food Facts'in madde kimlikleri ("en:tomato") İngilizce olduğundan İngilizce kelime
/// her zaman bulunur. Kalıp kuralları alerjenler.dart ile aynıdır.
library;

import 'alerjenler.dart';
import 'metin.dart';

Alerjen _b(String id, String tr, String en, String ar_, String es, String de, String fr, List<String> kelimeler,
        [List<String> haric = const []]) =>
    Alerjen(id, {'tr': tr, 'en': en, 'ar': ar_, 'es': es, 'de': de, 'fr': fr}, null, kelimeler, haric);

final List<Alerjen> besinler = [
  _b('domates', 'Domates', 'Tomato', 'الطماطم', 'Tomate', 'Tomate', 'Tomate',
      ['domates', 'tomat', 'jitomate', 'pomodor', 'passata', 'salca', 'ketc?h?ap', 'ketsap', ar('طماطم'), ar('بندورة'),
       ar('كاتشب')],
      ['biber salca']),
  _b('cilek', 'Çilek', 'Strawberry', 'الفراولة', 'Fresa', 'Erdbeere', 'Fraise',
      ['cilek', 'strawberr', 'fresa', 'erdbeer', 'fraise', ar('فراولة')]),
  _b('kivi', 'Kivi', 'Kiwi', 'الكيوي', 'Kiwi', 'Kiwi', 'Kiwi', ['kivi', 'kiwi', ar('كيوي')]),
  _b('muz', 'Muz', 'Banana', 'الموز', 'Plátano', 'Banane', 'Banane',
      ['muz(?!ik)', 'banan', 'platano', ar('موز')]),
  _b('avokado', 'Avokado', 'Avocado', 'الأفوكادو', 'Aguacate', 'Avocado', 'Avocat',
      ['avokado', 'avocado', 'aguacate', 'avocat\\b', ar('أفوكادو')]),
  _b('seftali', 'Şeftali', 'Peach', 'الخوخ', 'Melocotón', 'Pfirsich', 'Pêche',
      ['seftali', 'peach', 'melocoton', 'durazno', 'pfirsich', 'peches?\\b', ar('خوخ')]),
  _b('kayisi', 'Kayısı', 'Apricot', 'المشمش', 'Albaricoque', 'Aprikose', 'Abricot',
      ['kayisi', 'apricot', 'albaricoque', 'aprikose', 'abricot', ar('مشمش')]),
  _b('elma', 'Elma', 'Apple', 'التفاح', 'Manzana', 'Apfel', 'Pomme',
      ['elma', 'apple', 'manzana', 'apfel', 'pommes?\\b(?! de terre)', ar('تفاح')]),
  _b('armut', 'Armut', 'Pear', 'الكمثرى', 'Pera', 'Birne', 'Poire',
      ['armut', 'pears?\\b', 'pera\\b', 'birne', 'poire', ar('كمثرى')]),
  _b('kiraz', 'Kiraz', 'Cherry', 'الكرز', 'Cereza', 'Kirsche', 'Cerise',
      ['kiraz', 'cherr', 'cereza', 'kirsch', 'cerise', 'visne', 'griotte', 'guinda', ar('كرز')]),
  _b('uzum', 'Üzüm', 'Grape', 'العنب', 'Uva', 'Traube', 'Raisin',
      ['uzum', 'grape(?!fruit)', 'raisin', 'uvas?\\b', 'traube', 'rosine', 'sultanin', ar('عنب'), ar('زبيب')]),
  _b('narenciye', 'Narenciye (portakal, limon…)', 'Citrus fruits', 'الحمضيات', 'Cítricos', 'Zitrusfrüchte',
      'Agrumes', [
    'narenciye', 'turuncgil', 'citrus', 'citrico', 'zitrus', 'agrume', 'portakal', 'oranges?\\b', 'naranja',
    'apfelsine', 'limon', 'lemon', 'limes?\\b', 'lima\\b', 'zitron', 'citron', 'mandalin', 'mandarin', 'greyfurt',
    'grapefruit', 'pomelo', 'pamplemousse', 'bergamot', 'clementin', ar('حمضيات'), ar('برتقال'), ar('ليمون'),
    ar('يوسفي'), ar('جريب فروت'),
  ]),
  _b('ananas', 'Ananas', 'Pineapple', 'الأناناس', 'Piña', 'Ananas', 'Ananas',
      ['ananas', 'pineapple', 'pina\\b', ar('أناناس')]),
  _b('mango', 'Mango', 'Mango', 'المانجو', 'Mango', 'Mango', 'Mangue', ['mango', 'mangue', ar('مانجو'), ar('منجا')]),
  _b('hindistan_cevizi', 'Hindistan cevizi', 'Coconut', 'جوز الهند', 'Coco', 'Kokosnuss', 'Noix de coco', [
    'hindistan ceviz', 'coconut', 'coco\\b', 'cocos', 'kokos', 'noix de coco', '${ar('جوز')} ?(?:ال)?هند',
  ]),
  _b('kakao', 'Kakao (çikolata)', 'Cocoa (chocolate)', 'الكاكاو', 'Cacao', 'Kakao', 'Cacao',
      ['kakao', 'cocoa', 'cacao', 'cikolata', 'chocolat', 'schokolad', ar('كاكاو'), ar('شوكولا')]),
  _b('kahve', 'Kahve', 'Coffee', 'القهوة', 'Café', 'Kaffee', 'Café',
      ['kahve', 'coffee', 'cafes?\\b', 'kaffee', ar('قهوة')]),
  _b('kafein', 'Kafein', 'Caffeine', 'الكافيين', 'Cafeína', 'Koffein', 'Caféine',
      ['kafein', 'caffein', 'cafein', 'koffein', 'guarana', ar('كافيين')]),
  _b('bal', 'Bal', 'Honey', 'العسل', 'Miel', 'Honig', 'Miel',
      ['bal\\b', 'bali\\b', 'honey', 'miel', 'honig', ar('عسل')]),
  _b('havuc', 'Havuç', 'Carrot', 'الجزر', 'Zanahoria', 'Karotte', 'Carotte',
      ['havuc', 'carrot', 'zanahoria', 'karotte', 'mohre', 'carotte', ar('جزر')]),
  _b('patates', 'Patates', 'Potato', 'البطاطس', 'Patata', 'Kartoffel', 'Pomme de terre',
      ['patates', 'potato', 'patata', 'papas?\\b', 'kartoffel', 'pommes? de terre', ar('بطاطس'), ar('بطاطا')]),
  _b('patlican', 'Patlıcan', 'Eggplant', 'الباذنجان', 'Berenjena', 'Aubergine', 'Aubergine',
      ['patlican', 'eggplant', 'aubergine', 'berenjena', ar('باذنجان')]),
  _b('biber', 'Biber (acı, tatlı)', 'Pepper (capsicum)', 'الفلفل', 'Pimiento', 'Paprika', 'Poivron', [
    'biber', 'paprika', 'capsicum', 'chill?i', 'jalapeno', 'pepper', 'pimiento', 'pimenton', 'poivron', 'piment',
    ar('فلفل'),
  ], [
    'kara ?biber', '(?:black|white) pepper', 'peppermint', 'pimienta negra', 'schwarzer pfeffer',
  ]),
  _b('sarimsak', 'Sarımsak', 'Garlic', 'الثوم', 'Ajo', 'Knoblauch', 'Ail',
      ['sarimsak', 'garlic', 'ajo\\b', 'knoblauch', 'ail\\b', ar('ثوم')]),
  _b('sogan', 'Soğan', 'Onion', 'البصل', 'Cebolla', 'Zwiebel', 'Oignon',
      ['sogan', 'onion', 'cebolla', 'zwiebel', 'oignon', ar('بصل')]),
  _b('misir', 'Mısır', 'Corn (maize)', 'الذرة', 'Maíz', 'Mais', 'Maïs',
      ['misir', 'corn', 'maize', 'maiz', 'mais\\b', 'polenta', ar('ذرة')], ['popcorn']),
  _b('pirinc', 'Pirinç', 'Rice', 'الأرز', 'Arroz', 'Reis', 'Riz', ['pirinc', 'rice', 'arroz', 'reis\\b', 'riz\\b', ar('أرز')]),
  _b('yulaf', 'Yulaf', 'Oat', 'الشوفان', 'Avena', 'Hafer', 'Avoine',
      ['yulaf', 'oat', 'avena', 'hafer', 'avoine', ar('شوفان')]),
  _b('karabugday', 'Karabuğday', 'Buckwheat', 'الحنطة السوداء', 'Trigo sarraceno', 'Buchweizen', 'Sarrasin', [
    'kara ?bugday', 'buckwheat', 'trigo sarraceno', 'alforfon', 'buchweizen', 'sarrasin', 'ble noir',
    '${ar('حنطة')} ?(?:ال)?سوداء',
  ]),
  _b('kinoa', 'Kinoa', 'Quinoa', 'الكينوا', 'Quinoa', 'Quinoa', 'Quinoa', ['kinoa', 'quinoa', ar('كينوا')]),
  _b('nohut', 'Nohut', 'Chickpea', 'الحمص', 'Garbanzo', 'Kichererbse', 'Pois chiche',
      ['nohut', 'chickpea', 'garbanzo', 'kichererbse', 'pois chiche', 'hummus', 'humus', ar('حمص')]),
  _b('mercimek', 'Mercimek', 'Lentil', 'العدس', 'Lenteja', 'Linse', 'Lentille',
      ['mercimek', 'lentil', 'lenteja', 'linsen?\\b', 'lentille', ar('عدس')]),
  _b('fasulye', 'Fasulye', 'Beans', 'الفاصولياء', 'Judías', 'Bohnen', 'Haricots', [
    'fasulye', 'beans?\\b', 'judias?\\b', 'frijol', 'alubia', 'bohne', 'haricot', ar('فاصولياء'), ar('فاصوليا'),
  ], [
    'coc(?:oa|ao) beans?', 'coffee beans?', 'vanilla beans?', 'soya? beans?', 'jelly beans?', 'kakaobohne',
    'kaffeebohne', 'vanilleschote',
  ]),
  _b('bezelye', 'Bezelye', 'Pea', 'البازلاء', 'Guisante', 'Erbse', 'Petit pois', [
    'bezelye', 'peas?\\b', 'guisante', 'arveja', 'erbse', 'petits? pois', 'pois\\b', ar('بازلاء'), ar('بازيلا'),
  ], ['pois chiche', 'chick ?peas?']),
  _b('keten', 'Keten tohumu', 'Flaxseed', 'بذور الكتان', 'Linaza', 'Leinsamen', 'Graines de lin',
      ['keten', 'flax', 'linseed', 'linaza', 'leinsamen', 'leinsaat', 'graines? de lin', ar('كتان')]),
  _b('aycicegi', 'Ayçiçeği', 'Sunflower', 'عباد الشمس', 'Girasol', 'Sonnenblume', 'Tournesol', [
    'aycicek', 'aycicegi', 'sunflower', 'girasol', 'sonnenblume', 'tournesol', '${ar('عباد')} ?(?:ال)?شمس',
    '${ar('دوار')} ?(?:ال)?شمس',
  ]),
  _b('hashas', 'Haşhaş tohumu', 'Poppy seed', 'بذور الخشخاش', 'Semilla de amapola', 'Mohn', 'Graines de pavot',
      ['hashas', 'poppy', 'amapola', 'mohn', 'pavot', ar('خشخاش')]),
  _b('kabak', 'Kabak', 'Squash (zucchini, pumpkin)', 'الكوسة', 'Calabacín', 'Kürbis', 'Courgette', [
    'kabak', 'zucchini', 'courgette', 'squash', 'pumpkin', 'calabaza', 'calabacin', 'kurbis', 'zucchetti',
    'citrouille', 'potiron', ar('كوسا'), ar('كوسة'), ar('قرع'),
  ]),
  _b('cam_fistigi', 'Çam fıstığı', 'Pine nut', 'الصنوبر', 'Piñón', 'Pinienkern', 'Pignon de pin',
      ['cam fisti[kg]', 'pine ?nut', 'pinon', 'pinienkern', 'pignons?\\b', ar('صنوبر')]),
  _b('kestane', 'Kestane', 'Chestnut', 'الكستناء', 'Castaña', 'Kastanie', 'Châtaigne',
      ['kestane', 'chestnut', 'castana', 'kastanie', 'marrons?\\b', 'chataigne', ar('كستناء')]),
  _b('tavuk', 'Tavuk', 'Chicken', 'الدجاج', 'Pollo', 'Huhn', 'Poulet',
      ['tavuk', 'chicken', 'pollo', 'huhn', 'hahnchen', 'poulet', 'volaille', ar('دجاج')]),
  _b('sigir', 'Sığır eti', 'Beef', 'لحم البقر', 'Ternera', 'Rind', 'Bœuf',
      ['sigir', 'dana', 'beef', 'ternera', 'vacuno', 'rindfleisch', 'rind\\b', 'boeuf', ar('بقر'), ar('بقري')]),
  _b('domuz', 'Domuz eti', 'Pork', 'لحم الخنزير', 'Cerdo', 'Schwein', 'Porc', [
    'domuz', 'pork', 'bacon', 'ham\\b', 'lard\\b', 'cerdo', 'jamon', 'tocino', 'schwein', 'speck', 'porc',
    'jambon', 'lardons?\\b', 'saindoux', ar('خنزير'),
  ]),
  _b('jelatin', 'Jelatin', 'Gelatin', 'الجيلاتين', 'Gelatina', 'Gelatine', 'Gélatine',
      ['jelatin', 'gelatin', 'e ?441(?![0-9])', ar('جيلاتين')]),
  _b('maya', 'Maya', 'Yeast', 'الخميرة', 'Levadura', 'Hefe', 'Levure',
      ['maya\\b', 'mayasi', 'yeast', 'levadura', 'hefe', 'levure', ar('خميرة')]),
  _b('mantar', 'Mantar', 'Mushroom', 'الفطر', 'Champiñón', 'Pilz', 'Champignon',
      ['mantar', 'mushroom', 'champinon', 'setas?\\b', 'pilz', 'champignon', ar('فطر')]),
  _b('tarcin', 'Tarçın', 'Cinnamon', 'القرفة', 'Canela', 'Zimt', 'Cannelle',
      ['tarcin', 'cinnamon', 'canela', 'zimt', 'cannelle', ar('قرفة')]),
  _b('vanilya', 'Vanilya', 'Vanilla', 'الفانيليا', 'Vainilla', 'Vanille', 'Vanille',
      ['vanil', 'vainill', ar('فانيلا'), ar('فانيليا')]),
  _b('zencefil', 'Zencefil', 'Ginger', 'الزنجبيل', 'Jengibre', 'Ingwer', 'Gingembre',
      ['zencefil', 'ginger', 'jengibre', 'ingwer', 'gingembre', ar('زنجبيل')]),
  _b('kimyon', 'Kimyon', 'Cumin', 'الكمون', 'Comino', 'Kreuzkümmel', 'Cumin',
      ['kimyon', 'cumin', 'comino', 'kreuzkummel', ar('كمون')]),
  _b('nane', 'Nane', 'Mint', 'النعناع', 'Menta', 'Minze', 'Menthe',
      ['nane\\b', 'mint\\b', 'peppermint', 'spearmint', 'menta', 'minze', 'menthe', ar('نعناع')]),
  _b('laktoz', 'Laktoz', 'Lactose', 'اللاكتوز', 'Lactosa', 'Laktose', 'Lactose',
      alerjenBul('sut')!.kelimeler, alerjenBul('sut')!.haricler),
  _b('alkol', 'Alkol', 'Alcohol', 'الكحول', 'Alcohol', 'Alkohol', 'Alcool', [
    'alkol', 'alcohol', 'alkohol', 'alcool', 'etanol', 'ethanol', 'sarap', 'wine', 'vino', 'wein', 'vins?\\b',
    'bira\\b', 'beer', 'cerveza', 'bier', 'biere', 'rum\\b', 'liqueur', 'likor', 'brandy', 'konyak', 'cognac',
    'whisk', 'vodka', ar('كحول'),
  ], ['alkolsuz', 'alcohol ?free', 'non ?alcoholic', 'sin alcohol', 'sans alcool', 'alkoholfrei']),
  _b('aspartam', 'Aspartam (E951)', 'Aspartame (E951)', 'الأسبارتام', 'Aspartamo (E951)', 'Aspartam (E951)',
      'Aspartame (E951)', ['aspartam', 'e ?951(?![0-9])', 'fenilalanin', 'phenylalanin', ar('أسبارتام')]),
  _b('tartrazin', 'Tartrazin (E102)', 'Tartrazine (E102)', 'التارترازين', 'Tartrazina (E102)', 'Tartrazin (E102)',
      'Tartrazine (E102)', ['tartrazin', 'e ?102(?![0-9])', ar('تارترازين')]),
  _b('msg', 'Monosodyum glutamat (E621)', 'Monosodium glutamate (E621)', 'غلوتامات أحادي الصوديوم',
      'Glutamato monosódico (E621)', 'Mononatriumglutamat (E621)', 'Glutamate monosodique (E621)', [
    'monosodyum glutamat', 'monosodium glutamate', 'glutamato monosodico', 'mononatriumglutamat',
    'glutamate monosodique', 'msg\\b', 'e ?621(?![0-9])', ar('غلوتامات'),
  ]),
  _b('benzoat', 'Benzoatlar (E210–E213)', 'Benzoates (E210–E213)', 'البنزوات', 'Benzoatos (E210–E213)',
      'Benzoate (E210–E213)', 'Benzoates (E210–E213)',
      ['benzo(?:at|ic|ik|ico|ique|esaure)', 'e ?21[0-3](?![0-9])', ar('بنزوات')]),
  _b('karmin', 'Karmin (E120)', 'Carmine (E120)', 'القرمز', 'Carmín (E120)', 'Karmin (E120)', 'Carmin (E120)',
      ['karmin', 'carmin', 'kosnil', 'cochineal', 'cochinilla', 'cochenille', 'e ?120(?![0-9])', ar('قرمز')]),
];

/// Kimlikle ya da herhangi bir dildeki adla (büyük/küçük harf, aksan fark etmez) arar.
Alerjen? besinBul(String girdi) {
  for (final b in besinler) {
    if (b.id == girdi || adiUyar(b, girdi)) return b;
  }
  return null;
}

/// Yazılan, [a]'nın kimliği ya da bir dildeki adı mı? Arapça "ال" takısı yok sayılır.
bool adiUyar(Alerjen a, String yazilan) {
  final sade = _takisiz(sadelestir(yazilan));
  return a.id == sade || a.adlar.values.any((ad) => _takisiz(sadelestir(ad)) == sade);
}

String _takisiz(String s) => s.startsWith('ال') ? s.substring(2) : s;
