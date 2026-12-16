# Enes için not: masaüstü (Streamlit) sürümü

Yayından önce mevzuat ve güvenlik taraması yaptık. Mobil uygulamada düzelttik; senin
dosyalarına dokunmadık. Masaüstü sürümünde yapman gerekenler aşağıda, önem sırasıyla.

**Bilmen gerekenler:**
- Gizlilik metninde veri sorumlusu olarak ikimiz yazıyoruz: Mert Can Yıldırım ve Enes Küçükşahin.
  Ortak e-posta: `alerjapp@outlook.com`. Adının yazılışı yanlışsa söyle.
- Bir ihlal olursa ne yapacağımız [ihlal-plani.md](ihlal-plani.md) dosyasında. "Şimdiden yapılacaklar"
  listesinde senin hesapların da var: GitHub'da iki adımlı doğrulama, depoda Dependabot ve gizli
  anahtar taraması.

## 1. Ürün resmini yalnızca Open Food Facts'ten yükle

`logic.py:138` her `https://` adresini kabul ediyor. Open Food Facts'teki kayıtları herkes
düzenleyebiliyor; resim adresi başka bir siteye çevrilirse, sonucu açan kişinin tarayıcısı o siteye
bağlanır ve IP adresi oraya gider. Mobilde yalnızca `openfoodfacts.org` ve alt alan adlarına izin
veriyoruz (`mobil/lib/urun.dart:230-235`). Aynısı:

```python
from urllib.parse import urlparse


def _resim_adresi(adres):
    """Yalnizca https ve Open Food Facts sunucusu; degilse bos."""
    u = urlparse(adres)
    ana = (u.hostname or "").lower()
    if u.scheme == "https" and (ana == "openfoodfacts.org" or ana.endswith(".openfoodfacts.org")):
        return adres
    return ""
```

`logic.py:138` satırı: `"resim": _resim_adresi(resim),`

Ürün ve öneri aramalarının ikisi de `_urun_yap` fonksiyonundan geçtiği için bu tek satır ikisini de
düzeltir. `alerjapp.db` içinde kayıtlı eski ürünler en geç 7 gün içinde yeniden çekilir.
`tests.py` dosyasına şöyle bir test eklemeni öneririz:
`logic._urun_yap({"image_front_url": "https://kotu.site/a.jpg"}, [], [], [])["resim"]` boş olmalı.

## 2. Başkalarına dağıtacaksan: KVKK aydınlatma metni ve açık rıza

Profil formunda (`sayfalar.py:63-77`) alerji bilgisi alınıyor. Alerji bilgisi sağlık verisi sayılıyor.
Bu formda şu an aydınlatma metni linki ve açık rıza onayı yok. Sürüm yalnızca senin
bilgisayarında kalacaksa bunu bilerek böyle bırakabilirsin. Başka birine verilecekse mobildeki gibi:

- Aydınlatma metnine bir link (metin: `docs/yayin/gizlilik-politikasi.md`).
- Kullanım koşulları için bir onay kutusu.
- Sağlık verisi için **ayrı** bir açık rıza kutusu.
- İki kutu işaretlenmeden "Başla" düğmesi çalışmasın.

Mobildeki örnek: `mobil/lib/ekranlar/karsilama_ekrani.dart:91-105`. Rıza metni:
`mobil/lib/l10n/app_tr.arb:133`.

## 3. İnternete açma

`.streamlit/config.toml:15` (`address = "localhost"`) böyle kalmalı. Uygulamada tek profil var
(`sayfalar.py:25`). İnternete açılırsa:

- Herkes aynı profili görür.
- Sağlık verisi sunucuda birikir.
- Kullanıcı girişi, şifreleme ve veri ihlali planı gerekir.

Açmadan önce konuşalım.

## Zaten iyi olanlar (değiştirme)

- `config.toml:23` içindeki `gatherUsageStats = false`: Streamlit kullanım istatistiği göndermiyor.
- Barkod okuyucu yerel `static/zxing_reader.wasm` dosyasını kullanıyor (`tarayici_js/tarayici.js:4-6`).
  `zxing.js` içindeki jsDelivr adresine istek gitmiyor.
- Benzer ürün aramasına alerjenler eklenmiyor (`logic.py:318`).
- `alerjapp.db` git dışında (`.gitignore:210`).
