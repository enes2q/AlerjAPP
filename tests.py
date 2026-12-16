"""AlerjApp testleri. Calistirmak icin: python -m unittest tests -v

Testler internete cikmaz, API cevaplari sahte veriyle degistirilir.
"""
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch

import requests
from streamlit.testing.v1 import AppTest

import depo
import logic

NUTELLA = "3017620422003"


def urun(metinler=None, maddeler=None, alerjenler=None, eser_miktar=None):
    return {
        "ad": "Test Urunu",
        "marka": "Test",
        "metinler": metinler or [],
        "maddeler": maddeler or [],
        "alerjenler": alerjenler or [],
        "eser_miktar": eser_miktar or [],
        "kategoriler": [],
        "resim": "",
        "besinler": {},
    }


class GeciciDepo(unittest.TestCase):
    """Her test kendi bos veritabanini kullanir, gercek profile dokunmaz."""

    def setUp(self):
        klasor = tempfile.TemporaryDirectory()
        self.addCleanup(klasor.cleanup)
        yama = patch("depo.DB", Path(klasor.name) / "test.db")
        yama.start()
        self.addCleanup(yama.stop)


class AnalizTestleri(unittest.TestCase):
    def analiz(self, veri, *alerjiler):
        with patch("logic.urun_getir", return_value=veri):
            return logic.analiz_et(NUTELLA, list(alerjiler))["durum"]

    def test_her_alerjenin_etiketi_taninir(self):
        for a in logic.ALERJENLER:
            with self.subTest(a["id"]):
                veri = urun(["sugar"], alerjenler=[f"en:{a['etiket'] or 'nuts'}"])
                # Tek tek yemislerde genel "nuts" etiketi hangisi oldugunu soylemez.
                self.assertEqual(self.analiz(veri, a["ad"]), "KIRMIZI" if a["etiket"] else "TURUNCU")

    def test_serbest_yazim_dogru_alerjene_baglanir(self):
        for yazilan, etiket in [
            ("susam", "sesame-seeds"), ("fıstık", "peanuts"), ("kuruyemiş", "nuts"),
            ("tereyağı", "milk"), ("karides", "crustaceans"), ("SÜT", "milk"),
            ("süt, yumurta", "eggs"), ("süt ve yumurta", "milk"), ("deniz ürünleri", "molluscs"),
        ]:
            with self.subTest(yazilan=yazilan, etiket=etiket):
                self.assertEqual(self.analiz(urun(["sugar"], alerjenler=["en:" + etiket]), yazilan), "KIRMIZI")

    def test_metinde_bulunur(self):
        for alerjen, metin in [
            ("gluten", "buğday unu, tuz"), ("gluten", "Un, su, tuz"), ("gluten", "sugar, flour"),
            ("fındık", "Fındık püresi"), ("süt", "SÜT TOZU"), ("süt", "skimmed _MILK_ powder"),
            ("süt", "yağsız süt tozu"), ("antep fıstığı", "antep fıstığı"),
            ("yer fıstığı", "yerfıstığı ezmesi"), ("Kükürt dioksit", "koruyucu (E-223)"),
            ("balık", "balığı"), ("yumurta", "pastörize yumurta sarısı"), ("antep fıstığı", "fıstık"),
            ("süt", "leche en polvo"), ("süt", "lait écrémé"), ("süt", "Vollmilchpulver"), ("süt", "Süßmolkenpulver"),
            ("süt", "Frischkäse"), ("süt", "سكر، حليب مجفف"), ("süt", "الحليب"), ("gluten", "Hartweizengrieß"),
            ("gluten", "farine de blé"), ("gluten", "دقيق القمح"), ("fındık", "noisettes"), ("fındık", "Haselnüsse"),
            ("yumurta", "œufs frais"), ("susam", "طحينة"), ("kaju", "noix de cajou"), ("çilek", "strawberry"),
            ("domates", "Tomates"), ("Sert kabuklu", "Mandeln"),
        ]:
            with self.subTest(metin=metin):
                self.assertEqual(self.analiz(urun([metin]), alerjen), "KIRMIZI")

    def test_benzer_kelimeler_alarm_vermez(self):
        for alerjen, metin in [
            ("gluten", "glutensiz, mısır nişastası, maltodekstrin"), ("gluten", "rice flour, salt"),
            ("gluten", "karabuğday, tuz"), ("süt", "kakao yağı, şeker"), ("süt", "cocoa butter, sugar"),
            ("fındık", "hindistan cevizi, şeker"), ("fındık", "yer fıstığı, tuz"), ("soya", "soyulmuş domates, tuz"),
            ("yer fıstığı", "antep fıstığı, şeker"), ("yer fıstığı", "water, arachidic acid"),
            ("fındık", "badem, şeker"), ("ceviz", "hindistan cevizi, şeker"), ("süt", "Kokosmilch, Zucker"),
            ("süt", "leche de soja, azúcar"), ("gluten", "harina de arroz, sal"), ("gluten", "malzeme, su, tuz"),
            ("gluten", "Buchweizen, Salz"), ("yumuşakçalar", "kraker, su, tuz"), ("domuz", "ham ayçiçek yağı, tuz"),
            ("üzüm", "grapefruit, raising agents"), ("gluten", "chicken broth, salt"), ("süt", "Abdurrahmangazi Mah, su, tuz"),
            ("domuz", "su, tuz, domuz yağı içermez"), ("biber", "karabiber, tuz"),
        ]:
            with self.subTest(metin=metin):
                self.assertEqual(self.analiz(urun([metin]), alerjen), "YESIL")

    def test_kanit_urundeki_yazimla_gosterilir(self):
        with patch("logic.urun_getir", return_value=urun(["Şeker, yağsız _süt_ tozu (%5)"])):
            self.assertIn("yağsız süt tozu", logic.analiz_et(NUTELLA, ["süt"])["bulgular"][0]["aciklama"])
        with patch("logic.urun_getir", return_value=urun(["x " * 100 + "süt " + "y " * 100])):
            self.assertIn("süt", logic.analiz_et(NUTELLA, ["süt"])["bulgular"][0]["aciklama"])

    def test_yabanci_dilde_taninan_madde(self):
        veri = urun(maddeler=[{"ad": "en:hazelnut", "taniniyor": True}])
        self.assertEqual(self.analiz(veri, "fındık"), "KIRMIZI")

    def test_eser_miktar(self):
        self.assertEqual(self.analiz(urun(["şeker"], eser_miktar=["en:nuts"]), "badem"), "TURUNCU")

    def test_en_kotu_sonuc_kazanir(self):
        veri = urun(["şeker, süt tozu"], eser_miktar=["en:nuts"])
        self.assertEqual(self.analiz(veri, "badem", "gluten", "süt"), "KIRMIZI")

    def test_eslesme_yok(self):
        self.assertEqual(self.analiz(urun(["su, şeker"]), "gluten"), "YESIL")

    def test_veri_yoksa_guvenli_denmez(self):
        self.assertEqual(self.analiz(urun(), "süt"), "BILINMIYOR")
        self.assertEqual(self.analiz(urun(alerjenler=["en:soybeans"]), "süt"), "BILINMIYOR")

    def test_turu_yazmayan_yemis_riskli_sayilir(self):
        self.assertEqual(self.analiz(urun(["şeker, kuruyemiş karışımı"]), "fındık"), "TURUNCU")
        self.assertEqual(self.analiz(urun(["şeker, kuruyemiş karışımı"]), "kuruyemiş"), "KIRMIZI")

    def test_okunamayan_metne_guvenli_denmez(self):
        # Gercek Coca-Cola kaydi gibi: yabanci metin OFF'ta "Ingilizce" diye etiketli olabiliyor.
        # E kodlari her dilde tanindigi icin dilin okundugunu kanitlamaz.
        maddeler = [{"ad": "en:" + m, "taniniyor": False} for m in ("Woda", "cukier", "mleko")]
        maddeler += [{"ad": "en:e" + k, "taniniyor": True} for k in ("150d", "338", "950", "951")]
        self.assertEqual(self.analiz(urun(["Woda, cukier, mleko"], maddeler), "süt"), "BILINMIYOR")

    def test_bilmedigimiz_dilde_tek_madde_bile_yesili_engeller(self):
        maddeler = [{"ad": "en:" + m, "taniniyor": True} for m in ("sugar", "palm-oil", "cocoa")]
        self.assertEqual(self.analiz(urun(maddeler=maddeler), "süt"), "YESIL")
        maddeler.append({"ad": "it:latte in polvo", "taniniyor": False})
        self.assertEqual(self.analiz(urun(maddeler=maddeler), "süt"), "BILINMIYOR")

    def test_listede_olmayan_alerjen_asla_yesil_olmaz(self):
        self.assertEqual(self.analiz(urun(["su, zerdeçal tozu"]), "zerdeçal"), "KIRMIZI")
        self.assertEqual(self.analiz(urun(["su, şeker"]), "zerdeçal"), "BILINMIYOR")
        self.assertEqual(self.analiz(urun(["su, şeker"]), "süt zerdeçal"), "BILINMIYOR")

    def test_yazim_onerisi(self):
        for yazilan, beklenen in [
            ("domes", [("domes", "Domates")]), ("süt fındk", [("findk", "Fındık")]), ("kivi", []), ("zerdeçal", []),
        ]:
            with self.subTest(yazilan=yazilan):
                self.assertEqual(logic.yazim_onerileri(logic.alerjileri_coz([yazilan])[1]), beklenen)

    def test_yanlis_girilmis_kisa_listeye_guvenli_denmez(self):
        # Gercek kayitlar: findikli kremada besin tablosu, biskuvide tek kelime yaziyor.
        krema = urun(["yag doymus trans yag karbonhidrat protéines"]) | {"ad": "Peripella Kakaolu Fındıklı Krema"}
        self.assertEqual(self.analiz(krema, "fındık"), "BILINMIYOR")
        self.assertEqual(self.analiz(urun(["Sũ"]) | {"ad": "Mc vitie's"}, "süt"), "BILINMIYOR")
        self.assertEqual(self.analiz(urun(["Süzme çiçek balı"]) | {"ad": "Yayla Çiçek Balı"}, "süt"), "YESIL")

    def test_adinda_gecen_alerjene_guvenli_denmez(self):
        for ad, alerjen, beklenen in [
            ("Fındıklı Gofret", "fındık", "BILINMIYOR"), ("Glutensiz Bisküvi", "gluten", "YESIL"),
            ("Hindistan Cevizli Bar", "fındık", "YESIL"), ("Çilekli Bar", "fındık", "YESIL"),
        ]:
            with self.subTest(ad=ad):
                self.assertEqual(self.analiz(urun(["su, şeker, tuz"]) | {"ad": ad}, alerjen), beklenen)

    def test_cevrilemeyen_etiket_varsa_guvenli_denmez(self):
        self.assertEqual(self.analiz(urun(["su, şeker"], alerjenler=["es:lacteos"]), "süt"), "KIRMIZI")
        self.assertEqual(self.analiz(urun(["su, şeker"], alerjenler=["pl:mleko"]), "süt"), "BILINMIYOR")

    def test_bos_profil(self):
        self.assertEqual(self.analiz(urun(["su"])), "HATA")
        self.assertEqual(self.analiz(urun(["su"]), " , "), "HATA")

    def test_urun_yok_ile_baglanti_hatasi_ayri(self):
        with patch("logic.urun_getir", return_value=None):
            yok = logic.analiz_et(NUTELLA, ["süt"])
        with patch("logic.urun_getir", side_effect=logic.BaglantiHatasi):
            kopuk = logic.analiz_et(NUTELLA, ["süt"])
        self.assertEqual((yok["durum"], kopuk["durum"]), ("HATA", "HATA"))
        self.assertNotEqual(yok["baslik"], kopuk["baslik"])


class ApiTestleri(GeciciDepo):
    def cevap(self, kod=200, veri=None):
        hata = requests.HTTPError() if kod >= 400 else None
        return Mock(status_code=kod, json=Mock(return_value=veri), raise_for_status=Mock(side_effect=hata))

    def test_barkod_kontrolu(self):
        for gecerli in (NUTELLA, "5449000000996", "96385074"):
            self.assertTrue(logic.barkod_gecerli(gecerli), gecerli)
        # Son rakam kontrol basamagidir: tek rakam hatasi baska urunu getirmemeli.
        for hatali in ("", "abc/123", "123", "3017620422004", "٣٠١٧٦٢٠٤٢٢٠٠٣"):
            self.assertFalse(logic.barkod_gecerli(hatali), hatali)

    def test_hatali_barkod_istek_atmaz(self):
        with patch("logic.requests.get") as istek:
            self.assertEqual(logic.analiz_et("3017620422004", ["süt"])["durum"], "HATA")
            istek.assert_not_called()

    def test_urun_cekilir_ve_ikinci_seferde_kayittan_gelir(self):
        veri = {"product": {
            "product_name": "Nutella", "brands": None, "ingredients_text": "sugar", "ingredients_text_en": "sugar",
            "ingredients": [{"id": "en:emulsifier", "is_in_taxonomy": 1,
                             "ingredients": [{"id": "en:soya-lecithin", "is_in_taxonomy": 1}]}],
            "allergens_tags": ["en:milk"], "traces_tags": None,
        }}
        with patch("logic.requests.get", return_value=self.cevap(veri=veri)) as istek:
            ilk = logic.urun_getir(NUTELLA)
            self.assertEqual(logic.urun_getir(NUTELLA), ilk)
            istek.assert_called_once()
        self.assertEqual(ilk["metinler"], ["sugar"])
        self.assertIn("en:soya-lecithin", [m["ad"] for m in ilk["maddeler"]])

    def test_bulunamayan_urun_kaydedilmez(self):
        for c in (self.cevap(404), self.cevap(veri={"status": 0})):
            with patch("logic.requests.get", return_value=c):
                self.assertIsNone(logic.urun_getir(NUTELLA))
        self.assertIsNone(depo.oku("urun4:" + NUTELLA))

    def test_baglanti_ve_sunucu_hatasi(self):
        for ayar in ({"side_effect": requests.ConnectionError}, {"return_value": self.cevap(429)},
                     {"return_value": self.cevap(503)}):
            with patch("logic.requests.get", **ayar), self.assertRaises(logic.BaglantiHatasi):
                logic.urun_getir(NUTELLA)


def _sayfa(ad):
    import sayfalar

    getattr(sayfalar, ad)()


class ArayuzTestleri(GeciciDepo):
    ANA = str(Path(__file__).with_name("main.py"))
    SUT = next(a["ad"] for a in logic.ALERJENLER if a["id"] == "sut")

    def setUp(self):
        super().setUp()
        # AppTest kamera bilesenini calistiramiyor, okunan barkodu testte biz veriyoruz.
        self.kamera = SimpleNamespace(barkod=None, acildi=None)
        yama = patch("tarayici.barkod_tara", side_effect=lambda: self.kamera)
        yama.start()
        self.addCleanup(yama.stop)

    def ac(self, sayfa=None):
        test = AppTest.from_function(_sayfa, args=(sayfa,)) if sayfa else AppTest.from_file(self.ANA)
        test.default_timeout = 30
        ekran = test.run()
        self.assertFalse(ekran.exception)
        return ekran

    def profil_yaz(self, **degisen):
        depo.yaz("profil", {"ad": "Enes", "secili": [self.SUT], "diger": ""} | degisen)

    def kontrol_et(self, ekran, barkod, veri):
        with patch("logic.urun_getir", return_value=veri):
            ekran.text_input[0].set_value(barkod)
            next(b for b in ekran.button if b.label == "Kontrol et").click().run()
        self.assertFalse(ekran.exception)
        return ekran

    def test_karsilama_profili_kaydeder(self):
        ekran = self.ac()
        self.assertIn("hoş geldiniz", ekran.title[0].value)
        ekran.text_input(key="ad").set_value("Enes")
        ekran.button[0].click().run()
        self.assertEqual(ekran.error[0].value, "En az bir alerjen seçin.")
        ekran.checkbox(key="sut").check()
        ekran.text_input(key="diger").set_value("kivi")
        ekran.button[0].click().run()
        self.assertEqual(depo.oku("profil"), {"ad": "Enes", "secili": [self.SUT], "diger": "kivi"})
        self.assertEqual(self.ac().title[0].value, "Ürün kontrolü")

    def test_yazim_sorusu(self):
        self.profil_yaz(diger="Domes, zerdeçal")
        ekran = self.ac()
        ekran.button(key="yazim_evet:domes").click().run()
        self.assertFalse(ekran.exception)
        self.assertEqual(depo.oku("profil"), {"ad": "Enes", "secili": [self.SUT], "diger": "Domates, zerdeçal"})
        self.profil_yaz(diger="domes")
        ekran = self.ac("profil")
        ekran.button(key="yazim_hayir:domes").click().run()
        self.assertEqual(depo.oku("profil")["diger"], "domes")
        self.assertFalse([b for b in self.ac().button if (b.key or "").startswith("yazim")])

    def test_profilde_duzeltilen_yazim_alanda_da_gorunur(self):
        self.profil_yaz(diger="domes")
        ekran = self.ac("profil")
        ekran.button(key="yazim_evet:domes").click().run()
        self.assertFalse(ekran.exception)
        self.assertEqual(ekran.text_input(key="diger").value, "Domates")

    def test_gecmisi_sil(self):
        self.profil_yaz()
        logic.gecmise_ekle(NUTELLA, urun(["su"]))
        depo.yaz("favori:" + NUTELLA, True)
        ekran = self.ac("gecmis")
        ekran.button(key="gecmisi_sil").click().run()
        self.assertEqual(len(depo.listele("gecmis:") + depo.listele("favori:")), 0)
        self.assertTrue(depo.oku("profil"))

    def test_tum_verileri_sil(self):
        self.profil_yaz()
        logic.gecmise_ekle(NUTELLA, urun(["su"]))
        ekran = self.ac("profil")
        ekran.button(key="hepsini_sil").click().run()
        self.assertFalse(ekran.exception)
        self.assertEqual(depo.listele(""), [])
        self.assertIn("hoş geldiniz", self.ac().title[0].value)

    def test_eski_profil_kaybolmaz(self):
        depo.yaz("profil", {"secili": [self.SUT], "diger": "kivi"})
        ekran = self.ac()
        self.assertEqual([c.label for c in ekran.checkbox if c.value], [self.SUT])
        self.assertEqual(ekran.text_input(key="diger").value, "kivi")

    def test_profil_sayfasi_degisikligi_kaydeder(self):
        self.profil_yaz()
        ekran = self.ac("profil")
        ekran.checkbox(key="sut").uncheck().run()
        ekran.text_input(key="diger").set_value("kivi").run()
        ekran.text_input(key="ad").set_value(" ").run()
        self.assertEqual(depo.oku("profil"), {"ad": "Enes", "secili": [], "diger": "kivi"})

    def test_urun_sayfasi(self):
        self.profil_yaz(diger="kivi")
        veri = urun(["su, [kivi](http://kotu.site), <b>tuz</b>"]) | {"besinler": {"Kalori": "539 kcal", "Protein": "6,3 g"}}
        ekran = self.kontrol_et(self.ac(), NUTELLA, veri)
        self.assertEqual((len(ekran.error), len(ekran.success)), (1, 0))
        self.assertEqual([m.value for m in ekran.metric[:2]], ["539 kcal", "6,3 g"])
        self.assertEqual(len(ekran.metric), 8)
        self.assertFalse([m.value for m in ekran.markdown if "](http" in m.value or "<b>" in m.value])
        self.assertEqual(depo.oku("gecmis:" + NUTELLA)["ad"], "Test Urunu")

    def test_oneriler_yalnizca_riskli_urunde_gosterilir(self):
        self.profil_yaz(diger="zerdeçal")
        oneri = urun(["su, şeker, tuz"]) | {"ad": "Sütsüz Gofret", "barkod": "2", "besinler": {"Protein": "7 g"}}
        with patch("logic.oneriler", return_value=[oneri, oneri | {"ad": "İkinci"}]) as ara:
            ekran = self.kontrol_et(self.ac(), NUTELLA, urun(["su, süt tozu"]))
            yazilar = " ".join(m.value for m in [*ekran.markdown, *ekran.caption])
            for beklenen in ("Sütsüz Gofret", "İkinci", "su, şeker, tuz", "Protein 7 g", "zerdecal"):
                self.assertIn(beklenen, yazilar)
            ara.reset_mock()
            self.profil_yaz()
            self.kontrol_et(self.ac(), NUTELLA, urun(["su, şeker"]))
            ara.assert_not_called()

    def test_oneri_hatasi_sonucu_bozmaz(self):
        self.profil_yaz()
        with patch("logic.oneriler", side_effect=logic.BaglantiHatasi):
            ekran = self.kontrol_et(self.ac(), NUTELLA, urun(["su, süt tozu"]))
        self.assertEqual(len(ekran.error), 1)
        self.assertIn("şu an yüklenemedi", " ".join(c.value for c in ekran.caption))

    def test_icerik_degisti_uyarisi(self):
        self.profil_yaz()
        ekran = self.kontrol_et(self.ac(), NUTELLA, urun(["su, şeker"]))
        self.assertEqual(len(ekran.warning), 0)
        self.assertEqual(len(self.kontrol_et(ekran, NUTELLA, urun(["su, şeker, tuz"])).warning), 1)

    def test_kamera_okuyunca_kontrol_baslar_acilinca_eski_sonuc_silinir(self):
        self.profil_yaz()
        ekran = self.ac()
        with patch("logic.urun_getir", return_value=urun(["su, şeker"])):
            self.kamera = SimpleNamespace(barkod=NUTELLA, acildi=None)
            self.assertEqual(len(ekran.run().success), 1)
            self.kamera = SimpleNamespace(barkod=None, acildi=None)
            self.assertEqual(len(ekran.run().success), 1)
            self.kamera = SimpleNamespace(barkod=None, acildi=True)
            self.assertEqual(len(ekran.run().success), 0)
        self.assertFalse(ekran.exception)

    def test_hatali_barkod_gecmise_yazilmaz(self):
        self.profil_yaz()
        ekran = self.kontrol_et(self.ac(), "3017620422004", urun(["su"]))
        self.assertIn("Barkod hatalı", ekran.info[0].value)
        self.assertEqual(depo.listele("gecmis:"), [])

    def test_gecmis_ve_favori(self):
        self.assertEqual(len(self.ac("gecmis").info), 1)
        logic.gecmise_ekle(NUTELLA, urun(["su"]))
        logic.gecmise_ekle("5449000000996", urun(["su"]))
        ekran = self.ac("gecmis")
        ekran.button(key="gecmis:" + NUTELLA).click().run()
        self.assertTrue(depo.oku("favori:" + NUTELLA))
        ekran.toggle[0].set_value(True).run()
        self.assertEqual([b.key for b in ekran.button if b.key.startswith("kontrol:")], ["kontrol:" + NUTELLA])


class UrunSayfasiTestleri(GeciciDepo):
    def test_besin_degerleri(self):
        ham = {
            "energy-kcal_100g": 539, "proteins_100g": "6.3", "fat_100g": 30.94, "fiber_100g": 0,
            "sugars_100g": 24.7, "sugars_modifier": "~",  # API tahmini
            "salt_100g": 250, "carbohydrates_100g": None,  # imkansiz ve eksik
        }
        self.assertEqual(logic._besinleri_al(ham), {"Kalori": "539 kcal", "Protein": "6,3 g", "Yağ": "30,9 g", "Lif": "0 g"})

    def test_resim_yalnizca_open_food_facts(self):
        for adres, gecerli in [
            ("https://images.openfoodfacts.org/a.jpg", True), ("https://kotu.site/a.jpg", False),
            ("https://kotuopenfoodfacts.org/a.jpg", False), ("http://images.openfoodfacts.org/a.jpg", False),
            ("https://openfoodfacts.org@kotu.site/a.jpg", False), ("https://[kotu", False),
        ]:
            with self.subTest(adres=adres):
                resim = logic._urun_yap({"image_front_url": adres}, [], [], [])["resim"]
                self.assertEqual(resim, adres if gecerli else "")

    def test_icindekiler_isaretlenir(self):
        metin = "Şeker, _süt_ tozu (%5), kivi."
        parcalar = logic.isaretle(metin, ["süt", "kivi"])
        self.assertEqual("".join(p for p, _ in parcalar), metin)
        self.assertEqual([p.strip() for p, var in parcalar if var], ["_süt_ tozu", "kivi"])
        self.assertFalse(any(var for _, var in logic.isaretle(metin, [])))

    def test_icerik_degisince_haber_verir(self):
        self.assertFalse(logic.gecmise_ekle(NUTELLA, urun(["su, şeker"], alerjenler=["en:milk", "en:nuts"])))
        # Yazim ve siralama farki degisiklik sayilmaz.
        self.assertFalse(logic.gecmise_ekle(NUTELLA, urun(["Su,  ŞEKER"], alerjenler=["en:nuts", "en:milk"])))
        self.assertTrue(logic.gecmise_ekle(NUTELLA, urun(["su, şeker, fındık"], alerjenler=["en:nuts", "en:milk"])))
        self.assertFalse(logic.gecmise_ekle(NUTELLA, urun(["su, şeker, fındık"], alerjenler=["en:nuts", "en:milk"])))


class OneriTestleri(GeciciDepo):
    KAYNAK = urun(["şeker, süt tozu"]) | {"kategoriler": ["en:snacks", "en:bars", "en:wafers", "tr:gofret"]}

    def cevap(self, *hitler):
        return Mock(raise_for_status=Mock(), json=Mock(return_value={"hits": list(hitler)}))

    def hit(self, kod, ad, metin="şeker, su, tuz", kategoriler=("en:snacks", "en:bars", "en:wafers"), **ek):
        return {"code": kod, "product_name": ad, "ingredients_text": metin, "categories": list(kategoriler)} | ek

    def oner(self, hitler, *alerjiler, kaynak=None):
        with patch("logic.requests.get", return_value=self.cevap(*hitler)) as self.istek:
            return [o["ad"] for o in logic.oneriler("1", kaynak or self.KAYNAK, list(alerjiler))]

    def test_yalnizca_uygun_urunler_onerilir(self):
        adlar = self.oner([
            self.hit("1", "Aynı ürün"),
            self.hit("2", "Sütlü metin", "şeker, süt tozu, tuz"),
            self.hit("3", "Etiketli", allergens=["en:milk"]),
            self.hit("4", "Eserli", traces=["en:milk"]),
            self.hit("5", "Süt kreması"),
            self.hit("6", "Kısa liste", "şeker, su"),
            self.hit("7", "Okunamayan", "cukier, mleko, woda"),
            self.hit("8", "Uygun"),
        ], "süt")
        self.assertEqual(adlar, ["Uygun"])

    def test_en_benzer_once_tekrar_ve_uzak_turler_elenir(self):
        adlar = self.oner([
            self.hit("2", "Uzak", kategoriler=["en:meals"]),
            self.hit("3", "Yarı benzer", kategoriler=["en:snacks"]),
            self.hit("4", "Benzer"),
            self.hit("5", "Popüler", unique_scans_n=50),
            self.hit("6", "BENZER"),
        ], "süt")
        self.assertEqual(adlar, ["Popüler", "Benzer", "Yarı benzer"])

    def test_en_fazla_bes_oneri(self):
        self.assertEqual(len(self.oner([self.hit(str(i), f"Ürün {i}") for i in range(2, 12)], "süt")), 5)

    def test_listede_olmayan_alerjen(self):
        hitler = [self.hit("2", "Kivili", "şeker, kivi, tuz"), self.hit("3", "Sade")]
        self.assertEqual(self.oner(hitler, "kivi"), ["Sade"])
        self.assertEqual(self.oner(hitler, "zerdeçal"), ["Kivili", "Sade"])

    def test_alerjen_sunucuya_gonderilmez_ve_kayit_kullanilir(self):
        self.oner([self.hit("2", "A")], "süt")
        istek = str(self.istek.call_args)
        self.assertIn("en:wafers", istek)
        self.assertNotIn("milk", istek)
        self.oner([], "gluten")
        self.istek.assert_not_called()

    def test_turu_bilinmeyen_urun_ve_baglanti_hatasi(self):
        self.assertEqual(self.oner([self.hit("2", "A")], "süt", kaynak=urun(["süt"])), [])
        self.istek.assert_not_called()
        with patch("logic.requests.get", side_effect=requests.ConnectionError), self.assertRaises(logic.BaglantiHatasi):
            logic.oneriler("1", self.KAYNAK, ["süt"])


class DepoTestleri(GeciciDepo):
    def test_listele(self):
        with patch("depo.time.time", side_effect=[1, 2, 3]):
            for anahtar in ("gecmis:1", "gecmis:2", "favori:1"):
                depo.yaz(anahtar, True)
        self.assertEqual([k for k, _, _ in depo.listele("gecmis:")], ["gecmis:2", "gecmis:1"])

    def test_silinen_kayit_dosyada_kalmaz(self):
        depo.yaz("profil", {"diger": "gizlikelime"})
        depo.sil("")
        self.assertNotIn(b"gizlikelime", depo.DB.read_bytes())

    def test_yaz_oku_ve_sure(self):
        self.assertIsNone(depo.oku("profil"))
        depo.yaz("profil", ["Yumurta"])
        depo.yaz("profil", ["Süt", "kivi"])
        self.assertEqual(depo.oku("profil"), ["Süt", "kivi"])
        self.assertIsNone(depo.oku("profil", en_fazla_saniye=-1))


if __name__ == "__main__":
    unittest.main()
