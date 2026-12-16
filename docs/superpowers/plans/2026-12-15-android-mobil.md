# AlerjApp Android Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Alerjen profiline göre barkodu okutulan ürün için kırmızı/turuncu/sarı/yeşil sonuç veren Flutter Android uygulaması.

**Architecture:** `mobil/` klasöründe tek Flutter projesi. Kurallar saf Dart fonksiyonları (`analizEt`), Open Food Facts'e doğrudan HTTP, profil + ürün önbelleği `shared_preferences`'ta. Barkod `mobile_scanner` (ML Kit, telefonda) ile okunur. Sunucu yok.

**Tech Stack:** Flutter 3.27.3 / Dart 3.6.1 (kurulu olan), `mobile_scanner`, `http`, `shared_preferences` — sürümleri `flutter pub add` çözer.

**Spec:** `docs/superpowers/specs/2026-12-15-android-mobil-design.md`

## Global Constraints

- Kod yalnızca `mobil/` altında; repo kökündeki Python dosyalarına dokunulmaz.
- Arayüz metinleri Türkçe. Hiçbir ekranda düz "GÜVENLİ" kelimesi geçmez.
- İçindekiler yoksa veya ürün bulunamazsa sonuç asla yeşil değildir.
- Dışarı giden tek istek: `GET https://world.openfoodfacts.org/api/v2/product/{barkod}?fields=product_name,brands,ingredients,ingredients_text,allergens_tags,traces_tags`, başlık `User-Agent: AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)`, zaman aşımı 8 sn.
- Renkler: zemin kırık beyaz `#FAF8F3`, ana yeşil `#2E7D32`. Durum renkleri: kırmızı `#C62828`, turuncu `#EF6C00`, sarı `#F9A825`, yeşil `#2E7D32`.
- Barkod biçimleri yalnızca EAN-13, EAN-8, UPC-A, UPC-E.
- Ek paket yok (yukarıdaki üçü dışında). Titreşim `HapticFeedback`, ikon vektör çizim (XML).
- Commit yok: Mert sabah gözden geçirecek (kullanıcı commit istemedi).

## Review Focus

1. Kamera aynı barkodu art arda onlarca kez bildirir → tek sorgu, tek sonuç ekranı (Task 5: `gecerliBarkod` + işleniyor bayrağı).
2. Elle girişte boşluklu/harfli barkod ("869 0504 01234 5", "abc") → boşluklar atılır, rakam dışıysa veya 8–14 hane değilse hata mesajı, istek atılmaz (Task 3: `barkodTemizle` testleri).
3. "Diğer" kutusuna ", ,  kivi ," yazılır → yalnızca "kivi" kaydedilir; boş giriş alerjen sayılmaz (Task 4: `digerAyristir` testleri).
4. Ürün adı/markası boş gelir → "İsimsiz ürün", marka gizlenir; çökme yok (Task 2: `Urun.offJson` testi).
5. İnternet yokken önceden taranmış ürün → anında sonuç; hiç taranmamış ürün → "Bağlantı yok" ve tekrar dene (Task 4: `UrunServisi` testleri).

---

### Task 1: Proje iskeleti, metin sadeleştirme ve alerjen listesi

**Files:**
- Create: `mobil/` (`flutter create --org com.alerjapp --project-name alerjapp --platforms android mobil`)
- Create: `mobil/lib/metin.dart`, `mobil/lib/alerjenler.dart`
- Test: `mobil/test/metin_test.dart`

**Interfaces:**
- Produces: `String sadelestir(String metin)`; `bool icerir(String sadeMetin, String sadeKelime)`;
  `class Alerjen { final String id, ad; final List<String> etiketler, kelimeler; }` (kelimeler sadeleştirilmiş);
  `const List<Alerjen> alerjenler`; `Alerjen? alerjenBul(String id)`.

- [ ] **Step 1:** Projeyi oluştur, `flutter pub add mobile_scanner http shared_preferences`. Varsayılan `widget_test.dart`'ı sil.
- [ ] **Step 2: Failing test** `metin_test.dart`:
  - `sadelestir("FINDIK") == "findik"`, `sadelestir("İçim  Yoğurt ") == "icim yogurt"`, `sadelestir("Süt Tozu") == "sut tozu"`
  - `icerir("inek sutu", "sut")`, `icerir("sutlu krema", "sut")`, `!icerir("soyulmus domates", "soy")`, `icerir("soya lesitini", "soy")`,
    `!icerir("coated sugar", "oat")`, `icerir("oat flakes", "oat")`, `icerir("yer fistigi ezmesi", "yer fistig")`, `icerir("buttermilk", "milk")`
  - `alerjenler.length == 17`, `alerjenBul("sut")!.etiketler == ["milk"]`, her alerjenin kelimeleri zaten sadeleştirilmiş (`k == sadelestir(k)`).
- [ ] **Step 3:** `flutter test test/metin_test.dart` → FAIL (tanımsız).
- [ ] **Step 4:** Uygula. `sadelestir`: `ç→c ğ→g ı→i İ→i I→i ö→o ş→s ü→u` (büyükleri de), küçük harf, boşlukları tekle, kırp.
  `icerir`: kelime ≤3 harfse yalnızca kelime başında eşleşir (`(^|[^a-z0-9])` + kelime), değilse düz alt dize.
  `alerjenler`: spec'teki tablo aynen; ids `sut, gluten, yumurta, yer_fistigi, findik, antep_fistigi, badem, ceviz, kaju, soya, susam, balik, kabuklu, hardal, kereviz, sulfit, lupin`; sülfit kelimelerine `e220`…`e228` tek tek.
- [ ] **Step 5:** Test → PASS.

### Task 2: Ürün modeli ve sonuç kuralları

**Files:**
- Create: `mobil/lib/urun.dart`, `mobil/lib/profil.dart`, `mobil/lib/analiz.dart`
- Test: `mobil/test/urun_test.dart`, `mobil/test/analiz_test.dart`

**Interfaces:**
- Consumes: Task 1.
- Produces:
  - `class Urun { final String barkod, ad, marka; final List<String> icindekiler, alerjenEtiketleri, eserEtiketleri; bool get icindekilerVar; factory Urun.offJson(String barkod, Map<String, dynamic> product); Map<String, dynamic> toJson(); factory Urun.fromJson(Map<String, dynamic>); }`
  - `class Profil { final String ad; final List<String> alerjenIdleri, digerleri; bool get bos; toJson/fromJson }`; `List<String> digerAyristir(String girdi)` (virgülle böl, kırp, boşları at).
  - `enum Durum { kirmizi, turuncu, sari, yesil }`; `class Bulgu { final String alerjenAdi; final Durum durum; final String yer; }`;
    `class Sonuc { final Durum durum; final String baslik, aciklama; final List<Bulgu> bulgular; }`; `Sonuc analizEt(Urun? urun, Profil profil)`.

- [ ] **Step 1: Failing tests.**
  `urun_test.dart`: offJson — `product_name` boş → `ad == "İsimsiz ürün"`, `marka == ""`; `ingredients[].text` + `ingredients_text` ikisi de `icindekiler`'e girer; `"en:milk"` → `"milk"`; `toJson`/`fromJson` gidiş-dönüş eşit. `digerAyristir(", ,  kivi ,") == ["kivi"]`.
  `analiz_test.dart` (yardımcı `urun({icindekiler, alerjen, eser})`, `profil(ids, [diger])`):
  - etiket `milk`, profil `sut` → kirmizi, bulgu yeri `"alerjen etiketinde"`
  - içindekiler `["Fındık püresi"]`, `findik` → kirmizi, yer `"içindekilerde: 'Fındık püresi'"`
  - içindekiler `["şeker"]`, eser `nuts`, `badem` → turuncu, yer `"eser miktar içerebilir"`
  - içindekiler `["su","şeker"]`, `gluten` → yesil
  - boş ürün, `sut` → sari; etiket yalnız `soybeans`, içindekiler boş, `sut` → sari
  - `analizEt(null, …)` → sari, `aciklama` "Ürün veritabanında yok" içerir
  - gofret (`şeker, süt tozu, fındık, kakao kitlesi`), `[sut, findik, yumurta]` → kirmizi, 2 bulgu
  - etiket `milk` + eser `nuts`, `[sut, badem]` → kirmizi; bulgular: Süt kirmizi, Badem turuncu
  - içindekiler `["kivi"]`, diğer `["Kivi"]` → kirmizi
  - `["soyulmuş domates"]`, `soya` → yesil; `["yer fıstığı"]`, `yer_fistigi` → kirmizi
- [ ] **Step 2:** `flutter test` → FAIL.
- [ ] **Step 3:** Uygula. Her alerjen (ve her "diğer": etiketsiz, kelimesi kendisi) için sırayla ilk eşleşme:
  etiket ∈ alerjenEtiketleri → kirmizi; kelime `icerir` sadeleştirilmiş içindekiler maddesi → kirmizi; etiket ∈ eserEtiketleri **veya** kelime `icerir` sadeleştirilmiş eser etiketi → turuncu.
  Genel: kirmizi varsa kirmizi; yoksa turuncu varsa turuncu; yoksa `!icindekilerVar` → sari; yoksa yesil.
  Metinler (aynen): kirmizi `"İÇERİYOR — TÜKETME"` / `"Ürün alerjenlerinden en az birini içeriyor."`;
  turuncu `"ESER MİKTAR RİSKİ"` / `"Alerjenlerin içerikte yok ama ürün eser miktar içerebilir."`;
  sari `"KONTROL EDİLEMEDİ"` / `"İçindekiler bilgisi yok. Paketteki listeyi oku."` (ürün null: `"Ürün veritabanında yok. Paketteki listeyi oku."`);
  yesil `"ALERJENLERİN BULUNAMADI"` / `"Yine de paketteki listeyi kontrol et."`.
- [ ] **Step 4:** `flutter test` → PASS.

### Task 3: Open Food Facts istemcisi

**Files:** Create `mobil/lib/off_api.dart` · Test `mobil/test/off_api_test.dart`

**Interfaces:**
- Consumes: `Urun.offJson`.
- Produces: `class BaglantiHatasi implements Exception`; `String? barkodTemizle(String girdi)`;
  `class OffApi { OffApi({http.Client? client}); Future<Urun?> urunGetir(String barkod); }`

- [ ] **Step 1: Failing tests** (`MockClient`, `package:http/testing.dart`):
  `barkodTemizle(" 869 0504 01234 5 ") == "8690504012345"`, `barkodTemizle("abc") == null`, `barkodTemizle("1234567") == null`, 14 hane geçerli, 15 hane null.
  200 + `{"status":1,"product":{...}}` → `Urun`, istek yolu `/api/v2/product/3017620422003`, `fields` parametresi ve `User-Agent` başlığı doğru;
  404 → null; 200 + `{"status":0}` → null; 500 → `BaglantiHatasi`; istemci `SocketException`/`ClientException` atarsa → `BaglantiHatasi`; bozuk JSON → `BaglantiHatasi`;
  `urunGetir("abc")` istek atmadan null.
- [ ] **Step 2:** FAIL. **Step 3:** Uygula (zaman aşımı 8 sn → `BaglantiHatasi`). **Step 4:** PASS.

### Task 4: Depo (profil + önbellek + geçmiş) ve ürün servisi

**Files:** Create `mobil/lib/depo.dart`, `mobil/lib/urun_servisi.dart` · Test `mobil/test/depo_test.dart`

**Interfaces:**
- Consumes: `Profil`, `Urun`, `OffApi`, `BaglantiHatasi`.
- Produces: `class Depo { static Future<Depo> ac(); Profil? profilOku(); Future<void> profilYaz(Profil p); Urun? urunOku(String barkod); Future<void> urunYaz(Urun u); List<String> gecmis(); }`
  (anahtarlar `profil`, `urun:<barkod>`, `gecmis`; `urunYaz` barkodu geçmişin başına alır, tekrarı siler, 50'yi aşanın ürününü de siler);
  `class UrunServisi { UrunServisi(Depo depo, OffApi api); Future<Urun?> getir(String barkod); }` (önce önbellek; yoksa API; bulunursa `urunYaz`; bulunamayan önbelleğe yazılmaz; API `BaglantiHatasi` atarsa aynen iletir).

- [ ] **Step 1: Failing tests** (`SharedPreferences.setMockInitialValues({})`):
  profil yaz/oku eşit; 51 ürün yazılınca `gecmis().length == 50`, en yeni başta, en eski ürün `urunOku` → null; aynı barkod iki kez → geçmişte bir kez, başta;
  servis: önbellekte olan ürün API çağrılmadan döner (MockClient çağrı sayacı 0); API null → null ve geçmiş boş; API `BaglantiHatasi` + önbellek boş → `BaglantiHatasi`.
- [ ] **Step 2:** FAIL. **Step 3:** Uygula. **Step 4:** PASS.

### Task 5: Tema, ekranlar, Android ayarları

**Files:**
- Create: `mobil/lib/tema.dart`, `mobil/lib/ekranlar/profil_ekrani.dart`, `tarama_ekrani.dart`, `sonuc_ekrani.dart`, `gecmis_ekrani.dart`
- Modify: `mobil/lib/main.dart`, `mobil/android/app/src/main/AndroidManifest.xml`, ikon kaynakları (`res/drawable/ic_launcher_foreground.xml`, `mipmap-anydpi-v26/ic_launcher.xml`)
- Test: `mobil/test/ekranlar_test.dart`

**Interfaces:**
- Consumes: Task 1–4.
- Produces: `ThemeData uygulamaTemasi()`; `Color durumRengi(Durum d)`; `String? gecerliBarkod(Iterable<String?> hamDegerler)` (ilk `barkodTemizle`'den geçen);
  `ProfilEkrani({required Depo depo, bool ilkKurulum = false})`; `TaramaEkrani({required Depo depo, required UrunServisi servis})`;
  `SonucEkrani({required Sonuc sonuc, Urun? urun})`; `GecmisEkrani({required Depo depo})`; `AlerjApp({required Depo depo, required UrunServisi servis})`.

- [ ] **Step 1: Failing widget tests:**
  ProfilEkrani — başta "Kaydet" pasif; "Süt" çipine dokununca aktif; Kaydet → `depo.profilOku()!.alerjenIdleri == ["sut"]`; yalnızca "Diğer"e `"kivi"` yazmak da Kaydet'i açar.
  SonucEkrani — `"İÇERİYOR — TÜKETME"`, `"Süt — alerjen etiketinde"` ve `"Sonuçlar Open Food Facts verisine dayanır, paketteki listeyi kontrol edin."` görünür; hiçbir yerde `"GÜVENLİ"` yok.
  GecmisEkrani — önbellekteki ürün adı görünür; profil değişince rengi güncel profile göre.
  `gecerliBarkod([null, "abc", "8690504012345"]) == "8690504012345"`, `gecerliBarkod([]) == null`.
- [ ] **Step 2:** FAIL.
- [ ] **Step 3:** Uygula.
  - `main`: `Depo.ac()` → profil yoksa `ProfilEkrani(ilkKurulum: true)`, varsa `TaramaEkrani`.
  - Profil: ad alanı, `FilterChip`'ler (17), "Diğer (virgülle ayır)" alanı; ilk kurulumda Kaydet → `pushReplacement` taramaya, değilse `pop`.
  - Tarama: `MobileScanner(formats: [ean13, ean8, upcA, upcE])`; `onDetect` → `gecerliBarkod`; `_isleniyor` bayrağı tek sorgu garantiler; `HapticFeedback.heavyImpact()`; sorgu sırasında ortada ilerleme göstergesi; `BaglantiHatasi` → "Bağlantı yok" diyaloğu (Tekrar dene / Vazgeç); sonuç ekranından dönünce bayrak sıfırlanır.
    Üstte profil ve geçmiş ikonları; altta "Elle barkod gir" (diyalog, `barkodTemizle` null → "Geçersiz barkod").
    Kamera izni reddi (`errorBuilder`): "Kamera izni verilmedi. Ayarlar > Uygulamalar > AlerjApp > İzinler'den açabilirsin." + "Tekrar dene" + elle giriş. (Spec'teki "ayarları açan düğme" yerine — ek paket gerektirmesin diye; kurucu kararı.)
  - Sonuç: zemin `durumRengi`, beyaz büyük başlık, ürün adı + marka (boşsa gizli), bulgular listesi `"<Alerjen> — <yer>"`, uyarı metni, "Yeni tarama".
  - Geçmiş: `depo.gecmis()` → her ürün için `analizEt(urun, güncel profil)` rengiyle satır; dokununca `SonucEkrani`.
  - Manifest: `INTERNET` ve `CAMERA` izinleri, `android:label="AlerjApp"`. İkon: kırık beyaz zemin üzerinde yeşil kalkan + onay işareti (vektör).
- [ ] **Step 4:** `flutter test` → PASS; `flutter analyze` → "No issues found".

### Task 6: Derleme ve emülatörde doğrulama

**Files:** Create `mobil/README.md` (kurulum, çalıştırma, test, APK yolu, telefona kurma)

- [ ] **Step 1:** `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` oluşur.
- [ ] **Step 2:** `flutter emulators --launch Medium_Phone_API_35`, `flutter install` / `flutter run --release`.
- [ ] **Step 3:** Emülatörde (adb ekran görüntüsüyle) kontrol: ilk açılışta profil ekranı; Fındık seç → Kaydet → tarama ekranı; elle `3017620422003` (Nutella) → kırmızı, "Fındık" bulgusu; geri → geçmişte Nutella; profili Gluten'e çevir → geçmişte renk değişir; uçak modunda Nutella yine anında.
- [ ] **Step 4:** Python testleri bozulmadı: repo kökünde `python -m unittest tests -v` (requests yoksa atla ve not et).
