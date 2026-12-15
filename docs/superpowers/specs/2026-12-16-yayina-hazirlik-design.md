# AlerjApp Android — yayına hazırlık (v1.0) tasarımı

Önceki tasarım: `2026-12-15-android-mobil-design.md`. Bu belge onun üstüne eklenenleri yazar.

## Neden

Mert uygulamayı telefonda denedi; çalışıyor. İstediği: Play Store'a konabilecek, mevzuata uygun,
hatasız, kullanıcı deneyimi yüksek bir uygulama. Sabah birlikte GitHub'a gönderilecek; o zamana kadar
yalnızca yerel commit. Mert kararları bana bıraktı ("istediğin gibi değişiklik ve seçim yapabilirsin").

## Kullanıcının bildirdiği hata

"Diğer"e `domates` yazıldı, Tukas salça (8690508101310) okutuldu, sonuç yeşil. Sebep: Open Food Facts
kaydında içindekiler Fransızca `Tomates`, İngilizce `Tomato`; sözcük birebir aranıyordu.
Kural: listede olmayan (sözlükte de olmayan) bir kelime bulunamazsa sonuç **asla yeşil olmaz**, sarı olur
(Enes'in `logic.py` kuralıyla aynı). Sözlükteki besinler çok dilli eş anlamlılarla ve Open Food Facts'in
dilden bağımsız madde kimlikleriyle (`en:tomato`) aranır; bunlar okunabilir listede bulunmazsa yeşil olabilir.

## Hedefler

1. **Eşleşme motoru Enes'in kurallarıyla aynı:** kelime başı arama, hariç kalıplar ("glutensiz",
   "hindistan cevizi", "soya sütü", "kakao yağı"), içindekiler okunamıyorsa sarı (yarısından azı tanınıyorsa,
   tek maddelik ilgisiz liste, çevrilmemiş etiket), alerjen ürün adında geçip içindekilerde yoksa sarı.
   Kanıt olarak eşleşen madde gösterilir. İspanyolca, Fransızca, Almanca, Arapça kelimeler eklenir.
2. **Alerjen listesi:** mevcut 17 + Yumuşakçalar (midye, kalamar) + "Sert kabuklu yemişler (hepsi)" = 19.
   Tek tek yemişler (fındık…) kendi kelimesiyle kırmızı; yalnızca genel "nuts" etiketi/ifadesi varsa turuncu.
3. **"Diğer" alanı:** yazarken öneri listesi; "domat" → domates, "domes" → "domates mi demek istediniz?",
   "su" → susam/süt önerisi; standart bir alerjen yazılırsa o çip seçilir (çift kayıt yok);
   tanınmayan kelime için uyarı ("yalnızca aynen geçerse bulunur, bulunmazsa sonuç sarı olur").
4. **Besin değerleri** (100 g için 8 değer, tahmini "~" değerler hariç); ayarlardan açılıp kapanır (varsayılan açık).
5. **Önbellek** 7 gün; süresi geçince yeniden çekilir, internet yoksa eski kayıt kullanılır.
   Tarif değişmişse sonuç ekranında uyarı. Elle girilen barkodda kontrol hanesi doğrulanır.
6. **Ekranlar:** alt menü (Tara — yeşil kamera, Geçmiş, Profil, Ayarlar). Kamera yalnızca Tara sekmesindeyken çalışır.
   Sonuç ekranı: ürün resmi, her alerjen için satır, işaretli içindekiler, besin tablosu, Open Food Facts
   atfı ve "bilgi hatalıysa düzelt" bağlantısı. Geçmişi temizleme.
7. **Ayarlar:** dil (sistem, Türkçe, English, العربية, Español, Deutsch, Français), tema (sistem/açık/koyu),
   besin değerleri, titreşim, gizlilik politikası, kullanım koşulları, veri kaynağı, lisanslar,
   tüm verileri sil, sürüm.
8. **İlk açılış:** karşılama → önemli bilgiler (tıbbi tavsiye değildir; ayrı onay kutusu ile sağlık verisinin
   yalnızca telefonda saklanmasına açık rıza — KVKK md. 6) → profil.
9. **Yayın:** targetSdk 36 (Play şartı), Android 16 geri tuşu (OnBackInvokedCallback), yedeklemeye sağlık
   verisi girmez, açık metin trafiği kapalı, imzalama `key.properties` ile (anahtarı Mert üretir), AAB.
   Belgeler: gizlilik politikası (TR/EN), Play Store adım adım rehber (Veri güvenliği, Sağlık uygulaması
   beyanı, içerik derecelendirmesi, hedef kitle, mağaza metinleri), mevzuat notları, mağaza görselleri.
10. **Klasör adı:** `piton proje dosyası` → `piton proje dosyasi` (Mert izin verdi); `subst` gerekmez.

## Hedef dışı

iOS, hesap/sunucu, birden çok profil, OCR ile paket okuma, reklam, analitik.

## Asla olmayacaklar (anti-hedefler)

- Sağlık bilgisi telefondan çıkmaz. Open Food Facts'e yalnızca barkod; benzer ürün aramasında yalnızca kategori.
- Uygulama hiçbir zaman "güvenli" demez; yeşil bile "paketi kontrol et" der.
- Fotoğraf/kamera görüntüsü kaydedilmez.

## Yaklaşımlar

| Yaklaşım | Artı | Eksi |
| --- | --- | --- |
| **A. Kuralları Dart'a taşımak, Enes'in testlerini Dart testine çevirmek (seçilen)** | İnternetsiz, hızlı; iki uygulama aynı sonucu verir | Kurallar iki yerde; değişince ikisi güncellenmeli (README'de yazılı) |
| B. `alerjenler.json`'u ortak dosya olarak paylaşmak | Tek kaynak | Mobil 19 alerjen (tek tek yemişler), web 14; JSON yapısı uymuyor |
| C. Python'u sunucu yapıp mobilin ona sorması | Tek kural | Sunucu, maliyet, sağlık verisi dışarı çıkar — anti-hedef |

## Yerelleştirme

Flutter `gen-l10n` (ARB). Şablon Türkçe; arayüz metinleri 6 dilde. Alerjen ve sözlük adları veri
dosyasında dil başına. Arapça sağdan sola; düzen `EdgeInsetsDirectional` ile.

## Kurucuya bırakılanlar

Sözlükteki besinlerin seçimi, ekran yerleşimi ayrıntıları, renk tonları (koyu tema), metin üslubu.
