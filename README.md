# AlerjApp

Barkodunu girdiğiniz gıda ürününü, profilinizdeki tüm alerjenlere göre kontrol eden bir Streamlit uygulaması. Ürün bilgisi [Open Food Facts](https://world.openfoodfacts.org) veritabanından alınır, API anahtarı veya hesap gerekmez.

> Sonuçlar tıbbi tavsiye değildir. Veritabanı eksik veya hatalı olabilir, her zaman paketin üzerindeki listeyi kontrol edin.

## Kurulum

```bash
pip install -r requirements.txt
streamlit run main.py
```

## Sonuçlar

Birden fazla alerjen varsa en kötü sonuç gösterilir.

| Sonuç | Anlamı |
| --- | --- |
| ⛔ Alerjen bulundu | Alerjen etiketinde veya içindekiler listesinde var |
| ⚠️ Riskli | Eser miktarda bulunabilir |
| ❔ Kontrol edilemedi | İçindekiler bilgisi yok, okunamadı veya alerjen listemizde değil |
| ✅ Eşleşme bulunamadı | İçindekiler okundu, alerjen görülmedi |

Barkod hatalıysa, ürün kayıtlı değilse veya bağlantı yoksa bunlar ayrı mesajlarla bildirilir.

## Dosyalar

- `main.py`: arayüz
- `logic.py`: ürün sorgulama ve alerjen eşleştirme
- `alerjenler.json`: AB'nin 14 ana alerjeni ve Türkçe/İngilizce karşılıkları (Android sürümü de bunu kullanabilir)
- `depo.py`: profilin ve çekilen ürünlerin yerel kaydı (`alerjapp.db`, GitHub'a gönderilmez)
- `tests.py`: testler

## Testler

```bash
python -m unittest tests -v
```
