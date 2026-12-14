# AlerjApp

Barkodunu girdiğiniz gıda ürününde, yazdığınız alerjenin bulunup bulunmadığını kontrol eden bir Streamlit uygulaması. Ürün bilgisi [Open Food Facts](https://world.openfoodfacts.org) veritabanından alınır.

> Sonuçlar tıbbi tavsiye değildir. Veritabanı eksik veya hatalı olabilir, her zaman paketin üzerindeki listeyi kontrol edin.

## Kurulum

```bash
pip install -r requirements.txt
streamlit run main.py
```

## Sonuçlar

| Sonuç | Anlamı |
| --- | --- |
| Kırmızı | Alerjen etiketinde veya içindekiler listesinde bulundu |
| Turuncu | Eser miktarda bulunabilir |
| Sarı | İçindekiler bilgisi yok, kontrol edilemedi |
| Yeşil | Eşleşme bulunamadı |

## Dosyalar

- `main.py`: arayüz
- `logic.py`: ürün sorgulama ve alerjen eşleştirme
- `urun_data.py`: örnek ürün listesi (uygulama şu an kullanmıyor)
- `tests.py`: testler

## Testler

```bash
python -m unittest tests -v
```
