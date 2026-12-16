# AlerjApp Android — Tasarım

Tarih: 2026-12-15 · Durum: onaylandı (Mert, "sadece telefonda")

## Amaç ve neden

AlerjAPP'in (Enes'in Streamlit sürümü) mantığını temel alan, önce Android'de çalışan hızlı bir telefon uygulaması.
Kullanıcı alerjenlerini bir kez seçer; market ürününün barkodunu kamerayla okutur; uygulama ürünün kendi
alerjenlerine göre sorunlu olup olmadığını büyük, renkli bir sonuçla söyler.

Neden: alerji ciddi bir sağlık durumu ve insanlar paketteki içindekiler listesini okumaya üşeniyor.
Uygulama bu okuma işini birkaç saniyeye indirmeli.

## Hedefler

- Android telefonda çalışan uygulama (iOS sonra).
- **Hızlı:** profil kurulduysa uygulama doğrudan kamerayla açılır; barkod telefonda okunur; sonuç internetle
  ~1-2 sn içinde, daha önce taranmış üründe anında gelir.
- **Profil sadece telefonda:** ad + alerjen listesi. Giriş, hesap, sunucu yok.
- Alerjenler dokunarak seçilen listeden (aşağıdaki tablo) + "Diğer" serbest metin.
- Sonuç 4 renk: kırmızı / turuncu / sarı / yeşil (kurallar aşağıda). Hangi alerjenin nerede bulunduğu yazar.
- Son taranan ürünler telefonda saklanır; aynı barkod internetsiz ve anında sonuç verir.
- Tema: kırık beyaz zemin, yeşil ana renk. Kırmızı/turuncu/sarı yalnızca uyarılarda.
- Arayüz Türkçe.

## Kapsam dışı (bu sürüm)

- iOS, giriş/hesap, bulut eşitleme, birden fazla profil (aile/çocuk) — sonra eklenebilir.
- Paketteki içindekiler yazısının fotoğrafla okunması (OCR) — Open Food Facts'te olmayan ürünler için
  iyi bir sonraki adım, ama bu sürümde yok.
- Open Food Facts'e ürün ekleme/düzeltme.
- Python/Streamlit uygulamasında değişiklik (Enes'in alanı).

## Olmaması gerekenler (çalışsa bile başarısızlık sayılır)

- Uygulama hiçbir zaman düz "GÜVENLİ" demez. Yeşil en fazla "Alerjenlerin bulunamadı — yine de paketi kontrol et".
- İçindekiler bilgisi yoksa veya ürün bulunamazsa asla yeşil gösterilmez.
- Sağlık bilgisi telefondan çıkmaz: dışarı giden tek şey barkod numarasıdır (Open Food Facts isteği).
- Reklam, analitik, izleme yok.

## Kısıtlar

- **Veri kaynağı:** Open Food Facts, ücretsiz, anahtarsız.
  `GET https://world.openfoodfacts.org/api/v2/product/{barkod}?fields=product_name,brands,ingredients,ingredients_text,allergens_tags,traces_tags`
  Kendini tanıtan bir `User-Agent` ister (Enes'in kodu: `AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)`).
  Ölçülen yanıt süresi 0,2–1,3 sn. Arama uç noktası artık hesap istiyor; kullanılmayacak.
- **Kapsam:** Open Food Facts'te birçok Türk ürünü yok ya da içindekiler eksik → sarı sonuç sık görülecek.
- **Kuralların kaynağı:** Enes'in `logic.py`'si (GitHub `origin/main`, commit `ec0c97e`). Telefon sürümü
  aynı kuralları Dart'a taşır; iki sürüm aynı ürüne aynı rengi vermeli.
- **Araçlar:** Flutter 3.27.3 / Dart 3.6.1, Android SDK 35, Android Studio kurulu. Paket sürümleri bu
  Dart sürümüyle uyumlu seçilmeli (ya da Flutter yükseltilir — kurucunun kararı, gerekçesiyle).
- **Kod yeri:** aynı repoda `mobil/` klasörü. Repo kökündeki Python dosyalarına dokunulmaz.
- **Test cihazı:** USB hata ayıklaması açık gerçek Android telefon (kamera ile barkod okumak için).

## Yaklaşımlar

| Yol | Artısı | Eksisi |
| --- | --- | --- |
| **A. Flutter, kurallar Dart'a taşınır, telefon Open Food Facts'e doğrudan sorar** (seçildi) | Sunucu yok, en hızlı, internetsiz önbellek mümkün, sağlık verisi telefonda kalır; Flutter kurulu | Kurallar Python ve Dart'ta iki kopya; değişince ikisi birlikte güncellenmeli |
| B. Flutter + Enes'in Python kodunu çalıştıran sunucu | Kurallar tek yerde | Sunucu barındırma, maliyet, ek gecikme; alerjen listesi sunucuya gider |
| C. Kotlin ile yerel Android | En iyi performans | Daha yavaş geliştirme, iOS'a taşınamaz; Flutter zaten yeterince hızlı |

A seçildi: hız ve "sadece telefonda" kararıyla uyumlu tek yol.

## Ekranlar ve akış

1. **İlk açılış — Profil:** ad alanı + alerjen çipleri (çoklu seçim) + "Diğer" metin kutusu.
   En az bir alerjen seçilmeden "Kaydet" çalışmaz. Sonra doğrudan tarama ekranı.
2. **Tarama (ana ekran):** tam ekran kamera, ortada barkod çerçevesi. Üstte profil/ayar ve geçmiş ikonları.
   Elle barkod girme düğmesi (kamera izni reddedilirse ve emülatörde test için).
   İlk okumada kamera durur, telefon titrer, sonuç ekranı açılır (aynı barkod iki kez işlenmez).
   Kamera izni reddedilirse: neden gerektiğini ve ayarlardan nasıl açılacağını anlatan metin + "Tekrar dene" + elle giriş
   (ayarları doğrudan açan düğme ek paket gerektirdiği için yok — kurucu kararı).
3. **Sonuç:** tam ekran renkli kart.
   - Başlık (renk + kısa söz), ürün adı ve markası.
   - Bulunanlar listesi: "Süt — alerjen etiketinde", "Fındık — içindekilerde ('fındık püresi')",
     "Badem — eser miktar içerebilir".
   - Altta her zaman: "Sonuçlar Open Food Facts verisine dayanır, paketteki listeyi kontrol edin."
   - "Yeni tarama" düğmesi kameraya döner.
4. **Geçmiş:** son taranan ürünler, her biri **güncel profile göre** yeniden hesaplanmış renkle.

```
┌──────────────────────────┐   ┌──────────────────────────┐
│ ⚙                    🕘  │   │ ██████ KIRMIZI █████████ │
│                          │   │  İÇERİYOR — TÜKETME      │
│     ┌──────────────┐     │   │  Ülker Çikolatalı Gofret │
│     │ ▌▌▌▌▌▌▌▌▌▌▌▌ │     │   │                          │
│     └──────────────┘     │   │  • Süt — alerjen etiketi │
│  Barkodu çerçeveye tut   │   │  • Fındık — içindekiler  │
│                          │   │                          │
│   [ Elle barkod gir ]    │   │  Paketi yine kontrol et  │
└──────────────────────────┘   │     [ Yeni tarama ]      │
                               └──────────────────────────┘
```

## Sonuç kuralları (Enes'in `logic.py` sırası, çok alerjene genişletilmiş)

Ürün bilgisi bir kez alınır; kullanıcının **her** alerjeni için ayrı kontrol yapılır, genel sonuç en kötüsüdür
(kırmızı > turuncu > sarı > yeşil).

Her alerjen için sırayla:
1. Ürünün `allergens_tags` listesinde alerjenin etiketlerinden biri var → **kırmızı** ("alerjen etiketinde").
2. İçindekiler metninde (Türkçe karakterleri sadeleştirilmiş, küçük harf) alerjenin kelimelerinden biri geçiyor → **kırmızı** ("içindekilerde").
3. `traces_tags` listesinde alerjenin etiketlerinden biri var → **turuncu** ("eser miktar içerebilir").

Bunlardan sonra:
- Hiç kırmızı/turuncu yok ve içindekiler bilgisi boş → **sarı** "Kontrol edilemedi: içindekiler bilgisi yok".
- Ürün bulunamadı → **sarı** "Kontrol edilemedi: ürün veritabanında yok" (Enes'in sürümünde HATA; telefonda kullanıcı açısından anlamı aynı).
- İnternet yok / zaman aşımı (8 sn) ve önbellekte yok → ayrı hata ekranı "Bağlantı yok, tekrar dene".
- Geri kalan → **yeşil** "Alerjenlerin bulunamadı — yine de paketi kontrol et".

Sadeleştirme: `ç→c ğ→g ı→i İ→i ö→o ş→s ü→u`, sonra küçük harf (Python'daki `"I".lower()` tuzağına düşmeden).
Kelimeler kök olarak yazılır ki Türkçe ek yumuşaması kaçmasın (ör. `yer fistig` hem "yer fıstığı" hem "yer fıstığı ezmesi"ni yakalar; "yer fıstık" ayrıca listelenir).
Kısa kelimeler (soy, oat, rye, egg, sut) yalnızca kelime başında eşleşir: "soyulmuş domates" soya, "coated" yulaf sayılmamalı.
İçindekiler metni = `ingredients[].text` + `ingredients_text` birlikte (biri boşsa diğeri).

### Alerjen listesi

| Çip | Open Food Facts etiketleri | İçindekiler kelimeleri (sadeleştirilmiş; kurucu tamamlar) |
| --- | --- | --- |
| Süt | `milk` | sut, milk, laktoz, lactose, whey, peynir, cheese, krema, cream, tereyag, butter, kazein, casein |
| Gluten | `gluten` | gluten, bugday, wheat, arpa, barley, cavdar, rye, yulaf, oat |
| Yumurta | `eggs` | yumurta, egg |
| Yer fıstığı | `peanuts` | yer fistik, yer fistig, peanut |
| Fındık | `nuts` | findik, hazelnut |
| Antep fıstığı | `nuts` | antep fistik, antep fistig, pistachio |
| Badem | `nuts` | badem, almond |
| Ceviz | `nuts` | ceviz, walnut |
| Kaju | `nuts` | kaju, cashew |
| Soya | `soybeans` | soya, soy |
| Susam | `sesame-seeds` | susam, sesame, tahin |
| Balık | `fish` | balik, fish |
| Kabuklu deniz ürünleri | `crustaceans`, `molluscs` | karides, shrimp, yengec, crab, istakoz, midye, mussel, kalamar |
| Hardal | `mustard` | hardal, mustard |
| Kereviz | `celery` | kereviz, celery |
| Sülfit | `sulphur-dioxide-and-sulphites` | sulfit, sulphite, sulfite, kukurt dioksit, e220–e228 |
| Acı bakla (lupin) | `lupin` | lupin, aci bakla |
| Diğer (serbest metin) | — | yazılan metnin kendisi (sadeleştirilmiş) |

`nuts` etiketi bütün sert kabuklu yemişleri kapsar: fındık alerjisi olan birine sadece bademli üründe de
kırmızı çıkabilir. Bu bilerek tutucu bırakıldı (yanlış alarm, yanlış "temiz"den iyidir).

## Kurucuya bırakılanlar (kararını belgeye/koda kısa notla yaz)

- Paket seçimi ve sürümleri (barkod: Google ML Kit tabanlı bir tarayıcı önerilir — telefonda, internetsiz, hızlı;
  yalnızca EAN-13, EAN-8, UPC-A, UPC-E biçimleri açılsın).
- Yerel saklama yöntemi (profil + ürün önbelleği). Önbelleğe **sonuç değil ham ürün verisi** yazılır,
  böylece profil değişince geçmiş yeniden hesaplanır. Geçmiş uzunluğu (öneri: son 50).
- Durum yönetimi: en basit olan (ek çatı gerekmedikçe yok).
- Uygulama kimliği / paket adı, ikon (gerekirse Gemini ile üretilebilir — Mert izin verdi), tam renk kodları.
- Testler: kurallar için Dart birim testleri; Enes'in `tests.py` vakaları + çok alerjenli vakalar
  (ör. "Ülker Çikolatalı Gofret" verisinde süt + fındık → kırmızı, iki madde listelenir;
  içindekiler boş → sarı; yalnızca başka bir alerjenin etiketi var, içindekiler boş → sarı).

## Kurucunun verdiği kararlar (Claude)

- Ürün bulunamadığında sarı göstermek (Enes'teki HATA yerine).
- Elle barkod girişi düğmesi.
- Bu sürümde tek profil.
- "Fıstık" iki anlamlı olduğu için iki ayrı çip: Yer fıstığı ve Antep fıstığı.
