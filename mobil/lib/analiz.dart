/// Ürünü profile göre değerlendirir. Kurallar Enes'in logic.py'sindeki _degerlendir ile aynı sırada:
/// içindekiler → alerjen etiketi → eser miktar → ürün adı → okunabilirlik. Hiçbir zaman "güvenli" demez;
/// en iyi sonuç "eşleşme yok"tur ve yalnızca içindekiler gerçekten okunabildiyse verilir.
library;

import 'alerjenler.dart';
import 'metin.dart';
import 'profil.dart';
import 'sozluk.dart';
import 'urun.dart';

/// Önem sırası: kirmizi en kötü. Enum sırası bu yüzden önemli.
enum Durum { kirmizi, turuncu, sari, yesil }

enum Neden {
  icindekilerde,
  etikette,
  eserMiktar,

  /// Tek tek yemiş seçili, üründe yalnızca "sert kabuklu yemiş" yazıyor (hangisi olduğu belli değil).
  genelYemis,
  adindaVar,
  okunamadi,

  /// Sözlükte olmayan kelime: başka dillerdeki karşılığını bilmediğimizden bulunamaması bir şey söylemez.
  sozlukteYok,
  eslesmeYok,
}

class Bulgu {
  const Bulgu(this.ad, this.durum, this.neden, [this.kanit]);

  /// Alerjen kimliği ("sut"), sözlük kimliği ("domates") ya da kullanıcının yazdığı serbest metin.
  final String ad;
  final Durum durum;
  final Neden neden;

  /// İçindekilerde bulunan madde, üründeki yazımla.
  final String? kanit;
}

class Sonuc {
  const Sonuc(this.durum, this.bulgular, {this.urunYok = false});
  final Durum durum;

  /// En kötüsü başta.
  final List<Bulgu> bulgular;
  final bool urunYok;
}

class _Aranan {
  const _Aranan(this.ad, this.kalip, {this.serbest = false});
  final String ad;
  final Alerjen kalip;
  final bool serbest;
}

/// Profildeki seçimler ve "Diğer" kelimeleri, tekrarsız. "Diğer"e yazılmış standart alerjen o alerjen sayılır.
List<_Aranan> _arananlar(Profil p) {
  final sonuc = <String, _Aranan>{};
  void ekle(Alerjen a) => sonuc.putIfAbsent(a.id, () => _Aranan(a.id, a));
  for (final id in p.alerjenIdleri) {
    if (alerjenBul(id) case final a?) ekle(a);
  }
  for (final d in p.digerleri) {
    if (besinBul(d) case final b?) {
      ekle(b);
    } else if (alerjenler.where((a) => adiUyar(a, d)).firstOrNull case final a?) {
      ekle(a);
    } else if (sadelestir(d) case final sade when sade.length >= 2) {
      sonuc.putIfAbsent('serbest:$sade', () {
        final ad = d.trim();
        return _Aranan(ad, Alerjen('serbest', {'en': ad}, null, [kacir(sade)]), serbest: true);
      });
    }
  }
  return sonuc.values.toList();
}

Sonuc analizEt(Urun? urun, Profil profil) {
  if (urun == null) return const Sonuc(Durum.sari, [], urunYok: true);
  final arananlar = _arananlar(profil);
  if (arananlar.isEmpty) return const Sonuc(Durum.sari, []);

  // shortcut: metindeki "eser miktarda fındık içerebilir" de kırmızı sayılır, çünkü cümlenin nerede
  // başladığı güvenilir değil; OFF'un eser etiketi olanlar turuncu görünür (logic.py ile aynı).
  final icerik = [...urun.metinler, for (final m in urun.maddeler) _oneksiz(m.ad)];
  final etiketler = [...urun.alerjenEtiketleri, ...urun.eserEtiketleri];
  final okunabildi = _okunabildi(urun) && etiketler.every((e) => e.startsWith('en:'));

  final bulgular = <Bulgu>[];
  for (final aranan in arananlar) {
    final a = aranan.kalip;
    final kanit = icerik.map((m) => bul(a, m)).nonNulls.firstOrNull;
    if (kanit != null) {
      bulgular.add(Bulgu(aranan.ad, Durum.kirmizi, Neden.icindekilerde, kanit));
    } else if (_etikette(a, urun.alerjenEtiketleri)) {
      bulgular.add(Bulgu(aranan.ad, Durum.kirmizi, Neden.etikette));
    } else if (_genelYemis(a, urun, icerik) case final genel?) {
      bulgular.add(Bulgu(aranan.ad, Durum.turuncu, Neden.genelYemis, genel.isEmpty ? null : genel));
    } else if (_etikette(a, urun.eserEtiketleri) || urun.eserEtiketleri.contains('en:${a.genelEtiket}')) {
      bulgular.add(Bulgu(aranan.ad, Durum.turuncu, Neden.eserMiktar));
    } else if (aranan.serbest) {
      bulgular.add(Bulgu(aranan.ad, Durum.sari, Neden.sozlukteYok));
    } else if (_adindaVar(a, urun)) {
      bulgular.add(Bulgu(aranan.ad, Durum.sari, Neden.adindaVar));
    } else if (!okunabildi) {
      bulgular.add(Bulgu(aranan.ad, Durum.sari, Neden.okunamadi));
    } else {
      bulgular.add(Bulgu(aranan.ad, Durum.yesil, Neden.eslesmeYok));
    }
  }
  // Dart'ın sort'u kararlı değil: eşit durumda profil sırası korunsun.
  final sirali = bulgular.indexed.toList()
    ..sort((x, y) => x.$2.durum != y.$2.durum ? x.$2.durum.index - y.$2.durum.index : x.$1 - y.$1);
  final sonuc = [for (final (_, b) in sirali) b];
  return Sonuc(sonuc.first.durum, sonuc);
}

bool _etikette(Alerjen a, List<String> etiketler) =>
    etiketler.any((e) => (a.etiket != null && e == 'en:${a.etiket}') || bul(a, _oneksiz(e)) != null);

/// Tek tek yemiş için genel yemiş bilgisi: kanıt, etiketse '' ya da yoksa null.
String? _genelYemis(Alerjen a, Urun urun, List<String> icerik) {
  if (a.genelEtiket == null) return null;
  if (urun.alerjenEtiketleri.contains('en:${a.genelEtiket}')) return '';
  return icerik.map(genelYemisBul).nonNulls.firstOrNull;
}

/// "Glutensiz Bisküvi" gibi adlar alerjen içermediğini söyler, onları saymıyoruz.
bool _adindaVar(Alerjen a, Urun urun) => urun.adlar.values
    .any((ad) => bul(a, ad) != null && !(a.haric?.hasMatch(sadelestir(ad)) ?? false));

final _onek = RegExp(r'^[a-z]{2}:');

/// Kelimelerini bildiğimiz diller (logic.py'deki DILLER ile aynı).
const _diller = {'tr', 'en', 'es', 'fr', 'de', 'ar'};
String _oneksiz(String s) => s.replaceFirst(_onek, '');

final _harf = RegExp(r'\p{L}', unicode: true);
final _eKodu = RegExp(r'^e ?\d+[a-z]*$');
final _kelime = RegExp(r'[\p{L}\p{N}]+', unicode: true);

Set<String> _kelimeler(Iterable<String> metinler) =>
    {for (final m in metinler) ..._kelime.allMatches(sadelestir(m)).map((k) => k[0]!)};

/// İçindekiler listesini gerçekten anlayabildik mi? Anlamadıysak "eşleşme yok" diyemeyiz.
bool _okunabildi(Urun u) {
  // OFF'un tanımadığı İtalyanca "it:latte in polvo" süt olabilir; çoğunluğu tanımak yetmez.
  if (u.maddeler.any((m) => !m.taniniyor && _onek.hasMatch(m.ad) && !_diller.contains(m.ad.substring(0, 2)))) {
    return false;
  }
  // OFF'un dil bilgisine güvenmiyoruz: İspanyolca metin "İngilizce" diye gelebiliyor.
  final maddeler = u.maddeler.isNotEmpty
      ? u.maddeler
      : [for (final m in u.metinler) for (final p in parcala(m)) Madde(p, false)];
  var taninan = 0, toplam = 0;
  for (final m in maddeler) {
    final ad = sadelestir(_oneksiz(m.ad));
    // E kodları ve sayılar her dilde aynıdır, metnin dilini anladığımızı göstermez.
    if (!_harf.hasMatch(ad) || _eKodu.hasMatch(ad)) continue;
    toplam++;
    if (m.taniniyor || _bilinen.hasMatch(ad)) taninan++;
  }
  // Tek maddelik liste çoğu zaman yanlış girilmiş metindir (bisküvi için "Sũ" gibi).
  // Ürün adıyla ortak kelimesi varsa gerçektir: "Çiçek Balı" için "süzme çiçek balı".
  if (toplam == 1) {
    final yazi = _kelimeler([...u.metinler, for (final m in u.maddeler) _oneksiz(m.ad)]);
    if (yazi.intersection(_kelimeler(u.adlar.values)).isEmpty) return false;
  }
  // shortcut: maddelerin yarısını tanımak yeterli sayılıyor, kalan yarıdaki yabancı kelime kaçabilir;
  // yanlış yeşil görülürse bu oranı yükselt (logic.py ile aynı).
  return toplam > 0 && taninan * 2 >= toplam;
}

/// Sık geçen, alerjen olmayan içerik kelimeleri (Enes'in bilinen_kelimeler listesi + diğer diller).
const _yaygin = [
  // Türkçe, İngilizce (alerjenler.json)
  'su\\b', 'suyu', 'seker', 'tuz', 'yag', 'aycicek', 'palm', 'misir', 'nisasta', 'kakao', 'cikolata', 'surub',
  'glikoz', 'glukoz', 'fruktoz', 'dekstroz', 'aroma(?:si|lar)', 'renklendirici', 'emulgator', 'lesitin', 'asitlik',
  'duzenleyici', 'koruyucu', 'kabartici', 'kivam', 'antioksidan', 'tatlandirici', 'stabilizator', 'mineralli',
  'karbon', 'vitamini', 'maya', 'sirke', 'salca', 'domates', 'biber', 'sogan', 'sarimsak', 'baharat', 'patates',
  'pirinc', 'nohut', 'mercimek', 'fasulye', 'elma', 'portakal', 'limon', 'meyve', 'sebze', 'konsantre', 'dana',
  'tavuk', 'hindi', 'et\\b', 'eti\\b', 'kahve', 'cay\\b', 'bal\\b', 'bali\\b', 'zeytin', 'tozu', 'icerir', 'water',
  'sugar', 'salt\\b', 'oil', 'starch', 'syrup', 'cocoa', 'chocolate', 'flavou?r', 'colou?r', 'emulsifier', 'acidity',
  'regulator', 'preservative', 'sweetener', 'thickener', 'stabili[sz]er', 'antioxidant', 'raising agent', 'yeast',
  'vinegar', 'tomato', 'pepper', 'onion', 'garlic', 'spice', 'potato', 'rice', 'corn', 'apple', 'orange', 'lemon',
  'fruit', 'vegetable', 'juice', 'concentrate', 'beef', 'chicken', 'coffee', 'tea\\b', 'honey', 'powder',
  'carbonated',
  // Ek Türkçe, İngilizce
  'dekstrin', 'maltodekstrin', 'puresi', 'ozu', 'ekstrakt', 'asit', 'mineral', 'dogal', 'bitkisel', 'natural',
  'extract', 'acid', 'vitamin', 'fat\\b', 'glucose', 'fructose', 'dextrose', 'paste', 'puree', 'dextrin',
  'lecithin', 'citric',
  // İspanyolca
  'agua', 'azucar', 'sal\\b', 'aceite', 'almidon', 'jarabe', 'aroma\\b', 'colorante', 'emulsionante', 'conservante',
  'acidulante', 'corrector', 'estabilizante', 'espesante', 'edulcorante', 'antioxidante', 'gasificante', 'vinagre',
  'especia', 'zumo', 'jugo', 'fruta', 'verdura', 'grasa', 'vegetal', 'glucosa', 'fructosa', 'dextrosa', 'sabor',
  'concentrado', 'polvo', 'extracto', 'vitamina', 'acido',
  // Fransızca
  'eau', 'sucre', 'sel\\b', 'huile', 'amidon', 'sirop', 'arome', 'colorant', 'emulsifiant', 'conservateur',
  'acidifiant', 'correcteur', 'stabilisant', 'epaississant', 'edulcorant', 'antioxydant', 'vinaigre', 'epice',
  'jus\\b', 'legume', 'graisse', 'vegetale?', 'concentre', 'poudre', 'extrait', 'acide', 'naturel',
  // Almanca
  'wasser', 'zucker', 'salz', 'ol\\b', 'oel', 'starke', 'sirup', 'farbstoff', 'konservierungsstoff',
  'sauerungsmittel', 'saureregulator', 'verdickungsmittel', 'susstoff', 'antioxidationsmittel', 'essig', 'gewurz',
  'saft', 'frucht', 'gemuse', 'fett', 'pflanzlich', 'glukose', 'fruktose', 'konzentrat', 'pulver', 'extrakt',
  'saure', 'naturlich',
];

final RegExp _bilinen = kelimeKalibi([
  ..._yaygin,
  for (final k in ['ماء', 'مياه', 'سكر', 'ملح', 'زيت', 'نشا', 'شراب', 'نكهة', 'ملون', 'مستحلب', 'حافظة', 'منظم',
    'حمض', 'مثبت', 'مكثف', 'محلي', 'مضاد', 'خل', 'بهارات', 'توابل', 'عصير', 'فاكهة', 'فواكه', 'خضار', 'دهون',
    'نباتي', 'جلوكوز', 'فركتوز', 'مركز', 'مسحوق', 'مستخلص', 'طبيعي', 'فيتامين', 'معادن', 'كاكاو'])
    ar(k),
  for (final a in [...alerjenler, ...besinler]) ...a.kelimeler,
]);

/// İçindekiler metnini (parça, profildeki bir şeye uyuyor mu) çiftlerine böler, ekranda renklendirmek için.
/// Parçalar birleştirilince metnin kendisi çıkar.
List<(String, bool)> isaretle(String metin, Profil profil) {
  final arananlar = _arananlar(profil);
  final yemis = arananlar.any((a) => a.kalip.genelEtiket != null);
  final sonuc = <(String, bool)>[];
  void ekle(String p) {
    if (p.isEmpty) return;
    final var_ = arananlar.any((a) => bul(a.kalip, p) != null) || (yemis && genelYemisBul(p) != null);
    sonuc.add((p, var_));
  }

  var bas = 0;
  for (final m in ayrac.allMatches(metin)) {
    ekle(metin.substring(bas, m.start));
    ekle(m[0]!);
    bas = m.end;
  }
  ekle(metin.substring(bas));
  return sonuc;
}
