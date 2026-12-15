# AlerjApp v1.0 yayına hazırlık — uygulama planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mobil uygulamayı Play Store'a konabilir, çok dilli, Enes'in kurallarıyla aynı sonucu veren v1.0'a getirmek.

**Architecture:** Kurallar saf Dart (`lib/kurallar/`), veri ve önbellek (`lib/veri/`), uygulama durumu
(`lib/durum.dart`, ChangeNotifier), ekranlar (`lib/ekranlar/`), metinler ARB ile (`lib/l10n/`).

**Tech Stack:** Flutter 3.27 / Dart 3.6, mobile_scanner, http, shared_preferences, url_launcher,
flutter_localizations + intl (gen-l10n).

**Spec:** `docs/superpowers/specs/2026-12-16-yayina-hazirlik-design.md`

## Global Constraints

- Sağlık bilgisi (profil) hiçbir ağ isteğine girmez; OFF ürün isteğinde yalnızca barkod, aramada yalnızca kategori.
- Hiçbir metin "güvenli" demez. Durum sırası: kırmızı > turuncu > sarı > yeşil; genel sonuç en kötüsü.
- Sözlükte olmayan "Diğer" kelimesi bulunamazsa sarı; asla yeşil değil.
- OFF isteği: `User-Agent: AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)`, zaman aşımı 8 sn, önbellek 7 gün.
- Arayüz dilleri: tr (şablon), en, ar, es, de, fr. Her ekran metni ARB'den.
- Renkler: kırık beyaz #FAF8F3, ana yeşil #2E7D32; durum renkleri C62828 / EF6C00 / F9A825 / 2E7D32.
- compileSdk 36, targetSdk 36, minSdk 23. Derleme ASCII yoldan.
- Commit yerel; push yok (Mert sabah birlikte gönderecek).

## Review Focus

1. Yabancı dilde (Fransızca/İspanyolca/Arapça) içindekiler + Türkçe profil: yanlış yeşil olmamalı.
2. Bozuk OFF verisi (sayı yerine yazı, liste yerine metin, iç içe madde): uygulama çökmemeli, sarı göstermeli.
3. "Diğer"e standart alerjen ya da yazım hatası girilmesi: çift kayıt/yanlış kelime olmamalı.
4. Arapça (sağdan sola) ve koyu temada ekranlar okunur, taşma yok.
5. Android 16 geri tuşu: alt sayfadan geri dönme, sonuç ekranından taramaya dönme.

---

### Task 1: Metin sadeleştirme ve kelime kalıpları

**Files:** Modify `lib/metin.dart`; Create `lib/kurallar/alerjenler.dart` (eski `lib/alerjenler.dart` buraya taşınır); Test `test/metin_test.dart`, `test/alerjenler_test.dart`.

**Interfaces — Produces:**
- `String sadelestir(String)` — Türkçe harfler, Latin aksanları (é→e, ñ→n, ß→ss, œ→oe), Arapça hareke/tatvil silme ve elif birleştirme; `_`/`-` boşluk; küçük harf; tek boşluk.
- `List<String> parcala(String)` — `, ; : . ( ) [ ]` ile böler.
- `class Alerjen { id, adlar: Map<String,String>, etiket: String?, kelimeler: RegExp, haric: RegExp?, genel: RegExp? }`, `String ad(String dil)`.
- `String? bul(Alerjen a, String hamMetin)` — eşleşen parçayı (≤80 karakter, kırpılmış) döner.
- `const alerjenler` (19), `Alerjen? alerjenBul(String id)`.

- [ ] Enes'in `test_metinde_bulunur` ve `test_benzer_kelimeler_alarm_vermez` örneklerini + "Tomates/leche/lait/Milch/حليب" örneklerini test olarak yaz; çalıştır, kırmızı gör.
- [ ] Uygula; `flutter test test/metin_test.dart test/alerjenler_test.dart` yeşil.

### Task 2: Besin sözlüğü ve yazım önerisi

**Files:** Create `lib/kurallar/sozluk.dart`, `lib/kurallar/oneri.dart`; Test `test/sozluk_test.dart`.

**Interfaces — Produces:**
- `class Besin { id, adlar: Map<String,String>, kelimeler: RegExp, haric: RegExp? }`, `const besinler` (~55), `Besin? besinBul(String girdi)` (id ya da herhangi bir dildeki ad).
- `sealed class GirdiSonucu`: `StandartAlerjen(Alerjen)`, `SozlukBesini(Besin)`, `Belirsiz(List<Oneri>)`, `Taninmayan()`, `Gecersiz()`.
- `GirdiSonucu girdiCoz(String yazilan, String dil)`; `List<Oneri> oneriler(String yazilan, String dil, {int en = 5})`.
- Kurallar: tam eşleşme → standart/sözlük; önek (≥2 harf) ve Damerau-Levenshtein (≤4 harf: 1, ≥5 harf: 2) → öneri; <3 harf ve öneri yoksa geçersiz.

- [ ] Test: `domates`→sözlük; `tomato`→domates; `domat`, `domes`→öneri domates; `su`→önerilerde susam ve süt; `süt`→standart süt; `xq`→geçersiz; `kinoa`→sözlükte varsa sözlük, yoksa tanınmayan. Kırmızı gör.
- [ ] Uygula; testler yeşil.

### Task 3: Ürün verisi ve analiz v2

**Files:** Modify `lib/urun.dart` → `lib/veri/urun.dart`, `lib/analiz.dart` → `lib/kurallar/analiz.dart`, `lib/profil.dart`; Test `test/urun_test.dart`, `test/analiz_test.dart`.

**Interfaces — Produces:**
- `Urun { barkod, adlar: Map<dil,ad>, marka, metinler: List<String>, maddeler: List<Madde(ad, taniniyor)>, alerjenEtiketleri, eserEtiketleri (önekli, "en:milk"), kategoriler, resim, besinler: Map<String,double> }`, `String ad(String dil)`, `Urun.offJson`, `toJson/fromJson`, `String imza` (tarif değişimi için).
- `enum Durum { kirmizi, turuncu, sari, yesil }`; `enum Neden { icindekilerde, etikette, eserMiktar, genelYemis, adindaVar, okunamadi, sozlukteYok, eslesmeYok }`.
- `Bulgu { String ad (yerelleşmiş değil: alerjen id ya da sözlük id ya da serbest metin), Durum durum, Neden neden, String? kanit }`.
- `Sonuc { Durum durum, List<Bulgu> bulgular, bool urunYok }`; `Sonuc analizEt(Urun?, Profil)`.
- `List<(String parca, bool alerjen)> isaretle(String metin, Profil)`.

- [ ] Enes'in testlerinden: okunamayan metin, tek maddelik ilgisiz liste, adında geçen alerjen, çevrilemeyen etiket, eser miktar, en kötü kazanır, listede olmayan asla yeşil olmaz, tanınan yabancı madde (`en:hazelnut`), Tukas (`Tomates`, `en:tomato`) + domates → kırmızı; bozuk tipli JSON çökmez. Kırmızı gör.
- [ ] Uygula; testler yeşil.

### Task 4: Barkod, servis, önbellek

**Files:** Modify `lib/off_api.dart`, `lib/depo.dart`, `lib/urun_servisi.dart` → `lib/veri/`; Test `test/off_api_test.dart`, `test/depo_test.dart`, `test/servis_test.dart`.

**Interfaces — Produces:**
- `bool barkodGecerli(String)` (8 ya da 12–14 hane, kontrol hanesi; 0 ile başlayan 8 hane UPC-E).
- `Depo`: `urunOku → (Urun, DateTime)?`, kayıt sürümü; ayarlar ve onay okuma/yazma; `gecmisiTemizle`, `hepsiniSil`.
- `UrunServisi.getir(barkod) → Getirilen { Urun? urun, bool degisti, bool eski }`: 7 gün içinde önbellek; sonra ağ; ağ yoksa eski kayıt (`eski: true`).

- [ ] Testler: kontrol hanesi (Enes'in örnekleri), süresi geçmiş kayıt yeniden çekilir, ağ yokken eski kayıt döner, imza değişince `degisti`. Kırmızı → yeşil.

### Task 5: Dil, ayarlar, tema, uygulama durumu

**Files:** Create `l10n.yaml`, `lib/l10n/app_{tr,en,ar,es,de,fr}.arb`, `lib/durum.dart`, `lib/ayarlar.dart`; Modify `lib/tema.dart` (koyu tema), `pubspec.yaml`; Test `test/ayarlar_test.dart`, `test/l10n_test.dart`.

**Interfaces — Produces:** `Ayarlar { String? dil, ThemeMode tema, bool besinGoster, bool titresim }`; `UygulamaDurumu extends ChangeNotifier { ayarlar, profil, onayVar, ayarla(...), profilKaydet(...), hepsiniSil() }`; `ThemeData acikTema()`, `ThemeData koyuTema()`.

- [ ] Test: ayarlar kalıcı; her ARB aynı anahtarlara sahip. Kırmızı → yeşil.

### Task 6: Ekranlar

**Files:** Create `lib/ekranlar/{ana_kabuk,ayarlar_ekrani,karsilama_ekrani,yasal_ekran}.dart`; Modify `tarama_ekrani`, `sonuc_ekrani`, `gecmis_ekrani`, `profil_ekrani`, `main.dart`; Test `test/ekranlar_test.dart`, `test/tarama_ekrani_test.dart`.

- [ ] Widget testleri: ilk açılışta karşılama, onaylar işaretlenmeden devam yok; alt menüde 4 sekme; profilde "domes" → öneri diyaloğu; sonuçta besin tablosu ayara göre; Arapçada yön sağdan sola; koyu tema. Kırmızı → yeşil.

### Task 7: Android ve güvenlik

**Files:** `android/app/build.gradle`, `AndroidManifest.xml`, `res/xml/data_extraction_rules.xml`, `res/xml/backup_rules.xml`; `README.md`.

- [ ] targetSdk 36, `enableOnBackInvokedCallback`, yedekleme kuralları, `usesCleartextTraffic=false`, `<queries>` (https), `key.properties` ile imzalama (yoksa debug imza + uyarı), sürüm 1.0.0+1.
- [ ] `flutter build apk --release --split-per-abi` ve `flutter build appbundle` çalışır; APK izinleri yalnızca INTERNET, CAMERA (+ kütüphane kaynaklı olanlar listelenir).

### Task 8: Yayın belgeleri ve görseller

**Files:** `docs/yayin/gizlilik-politikasi.md`, `docs/yayin/privacy-policy.md`, `docs/yayin/kullanim-kosullari.md`, `docs/yayin/PLAY-STORE-REHBERI.md`, `docs/yayin/MEVZUAT-NOTLARI.md`, `docs/yayin/gorseller/*`.

- [ ] Belgeler yazılır; uygulama içindeki yasal metinlerle aynı.

### Task 9 (zaman kalırsa): Benzer ürün önerileri

**Files:** `lib/veri/benzerler.dart`, sonuç ekranı. Enes'in `oneriler()` kuralı: aynı kategoriden, Türkiye'de satılan, içindekileri tamamlanmış, profile göre yeşil, en az 3 maddeli, en fazla 5. Yalnızca kırmızı/turuncu sonuçta.

### Task 10: Klasör adı, uçtan uca deneme, son inceleme

- [ ] Klasörü yeniden adlandır, `subst` olmadan derle.
- [ ] Emülatör: Tukas + domates kırmızı; "domes" önerisi; Arapça; koyu tema; geri tuşu; uçak modu.
- [ ] Son inceleme, APK/AAB, rapor.
