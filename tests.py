"""AlerjApp testleri. Calistirmak icin: python -m unittest tests -v

Testler internete cikmaz, API cevaplari sahte veriyle degistirilir.
"""
import tempfile
import unittest
from pathlib import Path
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
                veri = urun(["sugar"], alerjenler=["en:" + a["etiket"]])
                self.assertEqual(self.analiz(veri, a["ad"]), "KIRMIZI")

    def test_serbest_yazim_dogru_alerjene_baglanir(self):
        for yazilan, etiket in [
            ("susam", "sesame-seeds"), ("fıstık", "peanuts"), ("fıstık", "nuts"),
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
            ("balık", "balığı"), ("yumurta", "pastörize yumurta sarısı"),
        ]:
            with self.subTest(metin=metin):
                self.assertEqual(self.analiz(urun([metin]), alerjen), "KIRMIZI")

    def test_benzer_kelimeler_alarm_vermez(self):
        for alerjen, metin in [
            ("gluten", "glutensiz, mısır nişastası, maltodekstrin"), ("gluten", "rice flour, salt"),
            ("gluten", "karabuğday, tuz"), ("süt", "kakao yağı, şeker"), ("süt", "cocoa butter, sugar"),
            ("fındık", "hindistan cevizi, şeker"), ("fındık", "yer fıstığı, tuz"), ("soya", "soyulmuş domates, tuz"),
            ("yer fıstığı", "antep fıstığı, şeker"), ("yer fıstığı", "water, arachidic acid"),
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

    def test_okunamayan_metne_guvenli_denmez(self):
        # Gercek Coca-Cola kaydi: Ispanyolca metin OFF'ta "Ingilizce" diye etiketli.
        # E kodlari her dilde tanindigi icin dilin okundugunu kanitlamaz.
        maddeler = [{"ad": "en:" + m, "taniniyor": False} for m in ("Agua carbonatada", "azúcar", "leche")]
        maddeler += [{"ad": "en:e" + k, "taniniyor": True} for k in ("150d", "338", "950", "951")]
        self.assertEqual(self.analiz(urun(["Agua carbonatada, azúcar, leche"], maddeler), "süt"), "BILINMIYOR")

    def test_listede_olmayan_alerjen_asla_yesil_olmaz(self):
        self.assertEqual(self.analiz(urun(["su, kivi püresi"]), "kivi"), "KIRMIZI")
        self.assertEqual(self.analiz(urun(["su, şeker"]), "kivi"), "BILINMIYOR")
        self.assertEqual(self.analiz(urun(["su, şeker"]), "süt kivi"), "BILINMIYOR")

    def test_cevrilemeyen_etiket_varsa_guvenli_denmez(self):
        self.assertEqual(self.analiz(urun(["su, şeker"], alerjenler=["es:lacteos"]), "süt"), "BILINMIYOR")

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
        self.assertIsNone(depo.oku("urun:" + NUTELLA))

    def test_baglanti_ve_sunucu_hatasi(self):
        for ayar in ({"side_effect": requests.ConnectionError}, {"return_value": self.cevap(429)},
                     {"return_value": self.cevap(503)}):
            with patch("logic.requests.get", **ayar), self.assertRaises(logic.BaglantiHatasi):
                logic.urun_getir(NUTELLA)


class ArayuzTestleri(GeciciDepo):
    def test_profil_saklanir_ve_kontrolde_kullanilir(self):
        ana = str(Path(__file__).with_name("main.py"))
        sut = next(a["ad"] for a in logic.ALERJENLER if a["id"] == "sut")
        ekran = AppTest.from_file(ana, default_timeout=30).run()
        ekran.button_group(key="secili").set_value([sut]).run()
        ekran.text_input(key="diger").set_value("kivi").run()

        yeni = AppTest.from_file(ana, default_timeout=30).run()
        self.assertEqual(yeni.session_state.secili, [sut])
        with patch("logic.urun_getir", return_value=urun(["su, şeker, kivi"])):
            yeni.text_input[1].set_value(NUTELLA)
            yeni.button[0].click().run()
        self.assertFalse(yeni.exception)
        self.assertEqual(len(yeni.error), 1)
        self.assertEqual(len(yeni.success), 0)


class DepoTestleri(GeciciDepo):
    def test_yaz_oku_ve_sure(self):
        self.assertIsNone(depo.oku("profil"))
        depo.yaz("profil", ["Yumurta"])
        depo.yaz("profil", ["Süt", "kivi"])
        self.assertEqual(depo.oku("profil"), ["Süt", "kivi"])
        self.assertIsNone(depo.oku("profil", en_fazla_saniye=-1))


if __name__ == "__main__":
    unittest.main()
