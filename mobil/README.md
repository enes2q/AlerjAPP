# AlerjApp — Android

Barkodu okutulan ürünü, telefondaki alerji profiline göre kontrol eden Flutter uygulaması.
Ürün bilgisi [Open Food Facts](https://world.openfoodfacts.org)'ten gelir; kurallar repo kökündeki
`logic.py`'nin (Enes) Dart karşılığıdır. Tasarım: `../docs/superpowers/specs/2026-12-15-android-mobil-design.md`.

> Sonuçlar tıbbi tavsiye değildir. Her zaman paketteki listeyi kontrol edin.

| Renk | Anlamı |
| --- | --- |
| Kırmızı | Alerjenin etikette veya içindekilerde var |
| Turuncu | Eser miktar içerebilir |
| Sarı | Kontrol edilemedi (içindekiler yok ya da ürün veritabanında yok) |
| Yeşil | Alerjenlerin bulunamadı — yine de paketi kontrol et |

## Gerekenler

Flutter 3.27 (Dart 3.6), Android SDK 36, Android Studio'nun Java'sı (21). `flutter doctor` temiz olmalı.

## Önemli: proje yolu

Repo `D:\piton proje dosyası\...` altında. **"dosyası"daki `ı` harfi** Android'in gölgelendirici
derleyicisini bozuyor. Bu yüzden derlemeyi ASCII bir sürücü harfi üzerinden yapın
(yeniden başlatınca kaybolur, her seferinde tekrar verin):

```powershell
subst P: "D:\piton proje dosyası\AlerjAPP"
cd P:\mobil
```

Kalıcı çözüm: repoyu yalnızca İngilizce harf içeren bir klasöre taşımak (ör. `D:\projeler\AlerjAPP`).
Testler (`flutter test`) her iki yoldan da çalışır.

## Komutlar

```powershell
flutter test                                  # tüm testler
flutter analyze                               # statik kontrol
flutter build apk --release --split-per-abi   # telefona kurulacak APK'lar
```

APK'lar `build\app\outputs\flutter-apk\` altında. Günümüz telefonlarının hemen hepsi için
`app-arm64-v8a-release.apk` doğru dosyadır.

## Telefona kurma

- **USB ile:** Telefonda Geliştirici seçenekleri → USB hata ayıklama açık, kabloyu tak, `P:\mobil`'de `flutter install`.
- **Dosyayla:** `app-arm64-v8a-release.apk`'yı telefona at, aç, "bilinmeyen kaynaklara izin ver" de, kur.

## Dosyalar

| Dosya | Görevi |
| --- | --- |
| `lib/metin.dart` | Türkçe harf sadeleştirme, kelime eşleme |
| `lib/alerjenler.dart` | 17 alerjen: Open Food Facts etiketleri + içindekiler kelimeleri |
| `lib/analiz.dart` | Kurallar: ürün + profil → renk ve bulgular |
| `lib/urun.dart`, `lib/profil.dart` | Veri modelleri |
| `lib/off_api.dart` | Open Food Facts istemcisi (dışarı yalnızca barkod gider) |
| `lib/depo.dart`, `lib/urun_servisi.dart` | Telefonda profil, son 50 ürün önbelleği |
| `lib/ekranlar/` | Profil, tarama, sonuç, geçmiş ekranları |

Alerjen kuralını değiştirirken `logic.py`'deki `TR2EN` ile `lib/alerjenler.dart`'ı birlikte güncelleyin.

## Sürüm notları (neden bu ayarlar)

- Gradle 8.7, Android Gradle eklentisi 8.6.1, Kotlin 2.1.0: kurulu Java 21 ve `mobile_scanner` 6.0.11'in kamera kütüphaneleri bunları istiyor.
- `compileSdk 36`, `minSdk 23` (Android 6.0+): yine kamera kütüphanesi.
- `gradle.properties`: `android.overridePathCheck=true` ve `kotlin.incremental=false` yol sorunu yüzünden; Gradle İngilizce yerel ayarla çalışır.
