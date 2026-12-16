# AlerjApp

Barkodunu bilgisayar kamerasına tuttuğunuz (veya elle yazdığınız) gıda ürününü, profilinizdeki tüm alerjenlere göre kontrol eden bir Streamlit uygulaması. Ürün bilgisi [Open Food Facts](https://world.openfoodfacts.org) veritabanından alınır, API anahtarı veya hesap gerekmez.

> Sonuçlar tıbbi tavsiye değildir. Veritabanı eksik veya hatalı olabilir, her zaman paketin üzerindeki listeyi kontrol edin.

## Ekran görüntüleri

Android sürümünden ([mobil/README.md](mobil/README.md)):

<p>
  <img src="docs/yayin/gorseller/ekran-1-tara.png" width="190" alt="Barkod tarama ekranı">
  <img src="docs/yayin/gorseller/ekran-2-kirmizi.png" width="190" alt="Alerjen bulunan ürün sonucu">
  <img src="docs/yayin/gorseller/ekran-3-yesil.png" width="190" alt="Alerjen bulunmayan ürün sonucu">
  <img src="docs/yayin/gorseller/ekran-4-profil.png" width="190" alt="Alerjen seçme ekranı">
</p>

## Kurulum

```bash
pip install -r requirements.txt
streamlit run main.py
```

## Özellikler

- **Kamerayla tarama:** Barkod kendiliğinden okunur. Görüntü bilgisayardan çıkmaz. Kamera yalnızca `localhost` veya HTTPS adresinde çalışır.
- **Ürün sayfası:** Fotoğraf, kalori, protein ve diğer besin değerleri, alerjenleri işaretli içindekiler listesi.
- **"Bunun yerine" önerileri:** Alerjen bulunan ürün için aynı türden, kayıtlarında alerjeniniz görünmeyen en fazla 5 ürün, içindekileriyle. Arama servisine alerjenleriniz gönderilmez.
- **Geçmiş ve favoriler:** Baktığınız ürünler listelenir, yeniden kontrol edilebilir. İçindekiler bilgisi değişmişse uyarı çıkar.
- **Profil:** Ad ve alerjenler yalnızca bu bilgisayarda saklanır, istediğinizde silinir. Yemişler tek tek seçilebilir, elle yazılan alerjende yazım hatası varsa doğrusu sorulur.

## Sonuçlar

Birden fazla alerjen varsa en kötü sonuç gösterilir.

| Sonuç | Anlamı |
| --- | --- |
| ⛔ Alerjen bulundu | Alerjen etiketinde veya içindekiler listesinde var |
| ⚠️ Riskli | Eser miktarda bulunabilir veya türü yazmayan kabuklu yemiş var |
| ❔ Kontrol edilemedi | İçindekiler bilgisi yok, okunamadı, ürün adıyla çelişiyor veya alerjen listemizde değil |
| ✅ Eşleşme bulunamadı | İçindekiler okundu, alerjen görülmedi |

Barkod hatalıysa, ürün kayıtlı değilse veya bağlantı yoksa bunlar ayrı mesajlarla bildirilir.

## Dosyalar

- `main.py`: başlangıç ve menü
- `sayfalar.py`: karşılama, ürün kontrolü, geçmiş ve profil sayfaları
- `tarayici.py`, `tarayici_js/`, `static/zxing_reader.wasm`: kamerayla barkod okuma ([zxing-wasm](https://github.com/Sec-ant/zxing-wasm), lisanslar `tarayici_js/LISANSLAR.txt` içinde)
- `logic.py`: ürün sorgulama ve alerjen eşleştirme
- `alerjenler.json`: AB'nin 14 ana alerjeni, tek tek yemişler ve 55 besin; 6 dilde kelimeleri. Android sürümünün listeleri `mobil/lib/alerjenler.dart` ve `sozluk.dart` içinde, birlikte güncelleyin
- `depo.py`: profilin, geçmişin ve çekilen ürünlerin yerel kaydı (`alerjapp.db`, GitHub'a gönderilmez)
- `tests.py`: testler

## Testler

```bash
python -m unittest tests -v
```
