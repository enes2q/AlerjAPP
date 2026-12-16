# AlerjApp'i Google Play'e yükleme rehberi

Bu rehber, uygulamayı Play Store'a ilk kez yüklerken yapılacak her şeyi sırayla anlatır.
Formlardaki cevaplar benim önerimdir. Google'ın tanımları zamanla değişir; göndermeden önce
Play Console'daki açıklamaları oku. Hukuki konular için [mevzuat-notlari.md](mevzuat-notlari.md) dosyasına bak.

## 0. Yayından önce mutlaka yapılacaklar

- [x] **Gerçek iletişim bilgisi.** Veri sorumluları Mert Can Yıldırım ve Enes Küçükşahin, e-posta
      `alerjapp@outlook.com` (`mobil/lib/yasal.dart` ve `docs/yayin/` sayfaları). Play Console'daki
      geliştirici e-postası da bu adres olsun.
- [ ] **Hesap güvenliği.** [ihlal-plani.md](ihlal-plani.md) dosyasındaki "Şimdiden yapılacaklar"
      listesi: iki adımlı doğrulama, anahtar yedeği, GitHub uyarıları.
- [ ] **Hukukçuya kısa bir danışma.** [mevzuat-notlari.md](mevzuat-notlari.md) dosyasının sonundaki
      soruları sor. Ben hukukçu değilim.
- [ ] **İsim kontrolü.** "AlerjApp" adının marka olarak tescilli olup olmadığına
      [TÜRKPATENT](https://www.turkpatent.gov.tr) üzerinden bak.

## 1. Geliştirici hesabı

1. [Play Console](https://play.google.com/console)'da hesap aç. Kayıt ücreti bir kerelik 25 ABD dolarıdır.
2. Kimlik doğrulamasını tamamla. Hesap tek bir kişi ya da kuruluş adına açılır; gizlilik metninde
   ise ikiniz veri sorumlusu olarak yazıyorsunuz. Mağazada görünen geliştirici adının bununla nasıl
   uyuşacağını avukata sor ([mevzuat-notlari.md](mevzuat-notlari.md), soru 6).
3. **Kişisel hesaplar için kapalı test zorunlu:** 13 Kasım 2023'ten sonra açılan kişisel hesaplar,
   üretime (herkese açık yayına) geçmeden önce **en az 12 test kullanıcısıyla, 14 gün kesintisiz**
   kapalı test yapmak zorunda ([Google'ın sayfası](https://support.google.com/googleplay/android-developer/answer/14151465)).
   12'nin biraz üstünde kişi bul (15-20); biri çıkarsa süre uzayabilir. Toplam süreyi en az 3 hafta planla.

## 2. Yükleme anahtarı (bir kez)

Uygulama dosyası senin anahtarınla imzalanır. Anahtarı **git'e koyma**, yedeğini al ve şifresini sakla.

```powershell
& "D:\AndroidStudio\jbr\bin\keytool.exe" -genkey -v -keystore D:\anahtarlar\alerjapp-yukleme.jks -keyalg RSA -keysize 2048 -validity 10000 -alias yukleme
```

Sonra `mobil/android/key.properties` dosyasını oluştur (git bu dosyayı zaten yok sayıyor):

```
storePassword=<anahtar deposu şifresi>
keyPassword=<anahtar şifresi>
keyAlias=yukleme
storeFile=D:/anahtarlar/alerjapp-yukleme.jks
```

Play Console'da **Play Uygulama İmzalama** açık kalsın (varsayılan). Böylece asıl imza anahtarını
Google saklar; senin anahtarın kaybolursa ya da çalınırsa destekten sıfırlatabilirsin.

`key.properties` yoksa `flutter build appbundle` bilerek hata verir: Play'e test anahtarıyla
imzalı paket gitmesin. Telefonda denemek için `flutter build apk` anahtarsız da çalışır.

## 3. Yükleme dosyası (AAB)

```powershell
cd mobil
flutter build appbundle --release
```

Dosya: `mobil/build/app/outputs/bundle/release/app-release.aab`.
Her yeni yüklemede `mobil/pubspec.yaml` içindeki `version: 1.0.0+1` satırının `+` sonrasını
bir artır (`+2`, `+3`…). Sürüm adını değiştirirsen `mobil/lib/ortak.dart` içindeki `surum`
sabitini de değiştir; test bunu kontrol ediyor.

## 4. Mağaza sayfası

**Uygulama adı (en çok 30 karakter)**
- TR: `AlerjApp: Alerjen Tarayıcı`
- EN: `AlerjApp: Allergen Scanner`

**Kısa açıklama (en çok 80 karakter)**
- TR: `Barkodu okut, içindekileri alerjenlerinle karşılaştır. Veriler telefonda kalır.`
- EN: `Scan a barcode, compare ingredients with your allergens. Data stays on-device.`

**Uzun açıklama (TR)**

```
Alerjin var ama her üründe içindekiler listesini satır satır okumak zor mu? AlerjApp bunu senin için hızlandırır.

NASIL ÇALIŞIR?
1. Alerjenlerini bir kez seç: süt, gluten, yumurta, fındık, yer fıstığı, susam, soya ve daha fazlası. Listede olmayanları (ör. domates, çilek) kendin ekle; yanlış yazarsan uygulama doğrusunu önerir.
2. Market ürününün barkodunu kameraya göster.
3. Sonucu renkle gör:
   • Kırmızı: alerjenin içindekilerde ya da etikette bulundu
   • Turuncu: eser miktar ya da türü belirtilmemiş risk
   • Sarı: kontrol edilemedi, paketi oku
   • Yeşil: kayıtlı bilgide alerjenin bulunamadı, yine de paketi kontrol et

ÖZELLİKLER
• İçindekiler listesinde alerjenin geçtiği yerler işaretlenir
• Kalori ve besin değerleri (Ayarlar'dan kapatılabilir)
• Tarama geçmişi; profilini değiştirince eski taramalar yeniden değerlendirilir
• Daha önce okuttuğun ürünler internetsiz de açılır
• Türkçe, English, العربية, Español, Deutsch, Français
• Açık ve koyu tema

GİZLİLİK
Hesap yok, reklam yok. Profilin ve alerjilerin yalnızca telefonunda saklanır. İnternete yalnızca barkod numarası gider.

ÖNEMLİ
AlerjApp tıbbi bir cihaz ya da tıbbi tavsiye değildir. Ürün bilgileri gönüllülerin oluşturduğu Open Food Facts veritabanından gelir ve eksik ya da hatalı olabilir. Ciddi alerjin varsa her zaman paketteki etiketi oku ve doktorunun önerilerine uy.

Ürün verileri © Open Food Facts katkıcıları, ODbL lisansı.
```

**Uzun açıklama (EN)**

```
Have an allergy but find it hard to read every ingredient list line by line? AlerjApp makes it faster.

HOW IT WORKS
1. Select your allergens once: milk, gluten, egg, hazelnut, peanut, sesame, soy and more. Add anything not on the list (e.g. tomato, strawberry); if you misspell it, the app suggests the right word.
2. Show a grocery product's barcode to the camera.
3. See the result by colour:
   • Red: your allergen was found in the ingredients or on the label
   • Orange: traces or an unspecified risk
   • Yellow: couldn't check, read the pack
   • Green: none of your allergens found in the recorded data; still check the pack

FEATURES
• Your allergens are highlighted in the ingredient list
• Calories and nutrition facts (can be turned off in Settings)
• Scan history, re-checked when you change your profile
• Products you scanned before open offline
• Türkçe, English, العربية, Español, Deutsch, Français
• Light and dark theme

PRIVACY
No account, no ads. Your profile and allergies are stored only on your phone. Only the barcode number goes over the internet.

IMPORTANT
AlerjApp is not a medical device or medical advice. Product data comes from the volunteer-built Open Food Facts database and may be incomplete or wrong. If you have a serious allergy, always read the label on the pack and follow your doctor's advice.

Product data © Open Food Facts contributors, ODbL.
```

Mağaza metinlerinde "güvenli", "alerji krizini önler", "teşhis", "doktor onaylı" gibi ifadeler
kullanma. Hem uygulamanın kuralı bu, hem de tıbbi iddia sayılabilir.

**Görseller** (`docs/yayin/gorseller/`)
- Uygulama simgesi 512×512: `play-ikon-512.png`
- Tanıtım görseli 1024×500: `tanitim-1024x500.png`
- Simge: yeşil kalkan içinde barkod çizgileri. Bilerek onay işareti yok, çünkü onay işareti
  "güvenli" der. Simge ve bu iki görsel, telefondaki ikonla birlikte tek betikten üretiliyor:
  `python docs/yayin/gorseller/uret.py docs/yayin/gorseller mobil/android/app/src/main/res`.
  Çizimi değiştirirsen `ic_launcher_foreground.xml` dosyasını da aynı şekilde değiştir.
- Telefon ekran görüntüleri (en az 2): `ekran-1-tara.png` … `ekran-6-koyu.png`, 1080×1920.
  Play, uzun kenarın kısa kenarın en fazla 2 katı olmasını istiyor; telefonun ham görüntüsü
  (1080×2400) bu yüzden doğrudan yüklenemiyor. Ham görüntüler `ham/` klasöründe; yeniden
  üretmek için `python docs/yayin/gorseller/ekranlar.py docs/yayin/gorseller`.
- Görüntülerde gerçek ürünler (Tukas, Coca-Cola) ve logoları var. Play'in fikri mülkiyet
  kuralları yüzünden inceleme sorun çıkarırsa ürün fotoğraflarını bulanıklaştır.
- Tarama ekranındaki görüntü emülatörün sanal odası. Gerçek telefonda bir ürünün barkodunu
  okuturken çekilmiş bir görüntü daha iyi durur.

**Kategori:** Yeme ve İçme (Food & Drink). Alternatif: Sağlık ve Fitness.
**Gizlilik politikası adresi:** herkese açık bir web adresi gerekir. En kolayı GitHub'da
`docs/yayin/gizlilik-politikasi.md` dosyasının adresi ya da GitHub Pages.

## 5. Uygulama içeriği formları (Play Console → Politika → Uygulama içeriği)

| Form | Önerilen cevap |
|---|---|
| Gizlilik politikası | Yukarıdaki adres |
| Reklamlar | Uygulamada reklam yok |
| Uygulama erişimi | Tüm işlevler özel erişim gerektirmeden kullanılabilir (giriş yok) |
| İçerik derecelendirmesi | Anket kategorisi "Yardımcı Program, Üretkenlik, İletişim veya Diğer". Şiddet, kumar, kullanıcılar arası iletişim, konum paylaşımı: hepsi Hayır. Beklenen sonuç: herkes / 3+ |
| Hedef kitle | 13-15, 16-17, 18+. **13 yaş altını seçme**: seçersen Aileler politikası devreye girer |
| Haber uygulaması | Hayır |
| Devlet uygulaması | Hayır |
| Finansal özellikler | Yok |
| Sağlık uygulamaları beyanı | Aşağıya bak |
| Veri güvenliği | Aşağıya bak |

### Sağlık uygulamaları beyanı

Uygulamanın özelliği "gıda ürünlerindeki alerjen bilgisini kullanıcının seçtiği alerjenlerle karşılaştırmak".
- Seçilecek kategori önerim: **Beslenme ve kilo yönetimi** (Nutrition and weight management).
  Form farklı bir alt kategori sunuyorsa en yakını "sağlık yönetimi" olur.
- **Tıbbi cihaz** ya da teşhis/tedavi kategorilerini seçme; uygulama bunları yapmıyor.
- Health Connect kullanılmıyor.

### Veri güvenliği (Data safety)

Google'ın tanımı: verinin **telefondan dışarı gönderilmesi** "toplama" sayılır. Yalnızca telefonda
kalan veri (profil, alerjiler, geçmiş) toplanmış sayılmaz.

Uygulamadan dışarı giden iki şey var:
1. **Barkod numarası → Open Food Facts.** Kullanıcı ürünü okuttuğunda gider.
2. **Google ML Kit tanılama verisi → Google.** Barkodu okuyan kütüphane, kendi çalışmasını izlemek için
   cihaz bilgisi, uygulama sürümü, kuruluma özgü bir kimlik ve performans ölçümleri gönderir
   ([Google'ın açıklaması](https://developers.google.com/ml-kit/android-data-disclosure)).
   Bunu kapatmanın belgelenmiş bir yolu yok.

Önerilen cevaplar:

| Soru | Cevap |
|---|---|
| Uygulama gerekli veri türlerinden herhangi birini topluyor ya da paylaşıyor mu? | Evet |
| Tüm kullanıcı verileri aktarım sırasında şifreleniyor mu? | Evet (yalnızca HTTPS; şifresiz trafik kapalı) |
| Kullanıcılar verilerinin silinmesini isteyebiliyor mu? | Hayır. Geliştiricinin elinde silinecek veri yok; telefondaki her şey Ayarlar → Tüm verilerimi sil ile silinir |

| Veri türü | Toplanıyor | Paylaşılıyor | Geçici mi | Zorunlu mu | Amaç |
|---|---|---|---|---|---|
| Uygulama etkinliği → Uygulama içi arama geçmişi (barkod) | Evet | Hayır | Hayır | Zorunlu | Uygulama işlevi |
| Uygulama bilgileri ve performans → Tanılama (ML Kit) | Evet | Hayır | Hayır | Zorunlu | Analiz |
| Cihaz veya diğer kimlikler (ML Kit kurulum kimliği) | Evet | Hayır | Hayır | Zorunlu | Analiz |

İşaretlenmeyecekler: Sağlık bilgisi, fotoğraf/video, konum, kişiler, ad, e-posta. Profil ve
alerjiler telefondan çıkmıyor; kamera görüntüsü telefonda işleniyor ve gönderilmiyor.

Barkodun "arama geçmişi" sayılması temkinli bir seçim. Barkod, bir ürün numarasıdır, kişiye ait bir
bilgi değildir; ama IP adresiyle birlikte gidiyor. Eksik beyan yerine fazla beyan Play'de daha az risklidir.

## 6. Kapalı test ve yayın

1. **Test → Kapalı test** altında bir kanal aç, AAB'yi yükle, test kullanıcılarının e-postalarını ekle.
2. Test bağlantısını paylaş. Herkes bağlantıdan "test kullanıcısı ol" deyip uygulamayı Play'den kursun.
3. 14 gün boyunca en az 12 kişi testte kalsın. Bu sürede gelen hataları düzelt, yeni sürüm yükle.
4. 14 gün dolunca **Üretim erişimi için başvur**. Formda testte ne öğrendiğini anlatman isteniyor.
5. Onaydan sonra üretime yükle. İlk inceleme birkaç gün sürebilir.

## 7. Her sürümde kontrol listesi

- [ ] `flutter analyze` temiz, `flutter test` hepsi geçiyor
- [ ] Gerçek telefonda: kamera izni, bir kırmızı ürün (ör. Nutella + Süt), bir yeşil ürün, internetsiz açılış
- [ ] `pubspec.yaml` sürüm numarası artırıldı
- [ ] Gizlilik ya da koşullar metni değiştiyse: `UygulamaDurumu.onaySurumu` bir artırıldı, `docs/yayin/` sayfaları güncellendi
- [ ] Yeni bir kütüphane eklendiyse: veri gönderiyor mu? Veri güvenliği formunu güncelle
