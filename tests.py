"""AlerjApp testleri. Calistirmak icin: python -m unittest tests -v

Testler internete cikmaz, API'den gelen urun sahte veriyle degistirilir.
"""
import unittest
from unittest.mock import patch

import logic


def urun(icindekiler=None, alerjenler=None, eser_miktar=None):
    return {
        "ad": "Test Urunu",
        "marka": "Test",
        "icindekiler": icindekiler or [],
        "alerjenler": alerjenler or [],
        "eser_miktar": eser_miktar or [],
    }


class AnalizTestleri(unittest.TestCase):
    def analiz(self, veri, alerjen):
        with patch("logic.api_urun_bul", return_value=veri):
            return logic.analiz_et("123", alerjen)["durum"]

    def test_alerjen_etiketi(self):
        self.assertEqual(self.analiz(urun(alerjenler=["milk"]), "süt"), "KIRMIZI")

    def test_icindekiler_turkce_karakter(self):
        self.assertEqual(self.analiz(urun(icindekiler=["Fındık püresi"]), "findik"), "KIRMIZI")

    def test_eser_miktar(self):
        veri = urun(icindekiler=["şeker"], eser_miktar=["nuts"])
        self.assertEqual(self.analiz(veri, "badem"), "TURUNCU")

    def test_eslesme_yok(self):
        self.assertEqual(self.analiz(urun(icindekiler=["su", "şeker"]), "gluten"), "YESIL")

    def test_veri_yoksa_guvenli_denmez(self):
        self.assertEqual(self.analiz(urun(), "süt"), "BILINMIYOR")

    def test_sadece_baska_alerjen_etiketi_varsa_guvenli_denmez(self):
        self.assertEqual(self.analiz(urun(alerjenler=["soybeans"]), "süt"), "BILINMIYOR")

    def test_urun_bulunamadi(self):
        self.assertEqual(self.analiz(None, "süt"), "HATA")

    def test_gecersiz_barkod_istek_atmaz(self):
        with patch("logic.requests.get") as istek:
            self.assertIsNone(logic.api_urun_bul("abc/123"))
            istek.assert_not_called()


if __name__ == "__main__":
    unittest.main()
