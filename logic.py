import difflib
import html
import json
import re
import unicodedata
from pathlib import Path
from urllib.parse import urlparse

import requests

import depo

# API'nin ana adresi. Adres degisirse tek yerden degistiririz.
BASE = "https://world.openfoodfacts.org/api/v2"
ARAMA = "https://search.openfoodfacts.org/search"

# Open Food Facts, istek atan uygulamanin kendini tanitmasini istiyor.
HEADERS = {"User-Agent": "AlerjApp/1.0 (https://github.com/enes2q/AlerjAPP)"}

# Sadece lazim olan alanlari istiyoruz, cevap kucuk ve hizli geliyor.
ALANLAR = (
    "product_name,product_name_tr,brands,ingredients,ingredients_text,"
    "ingredients_text_tr,ingredients_text_en,traces_tags,allergens_tags,categories_tags,image_front_url,nutriments"
)
# Arama servisi ayni bilgileri baska alan adlariyla veriyor.
ARAMA_ALANLARI = ALANLAR.replace("_tags", "") + ",code,unique_scans_n"

# Uretici tarifi degistirebilir, o yuzden kayitli urunu bir hafta sonra yeniden cekiyoruz.
KAYIT_SURESI = 7 * 24 * 60 * 60

_sozluk = json.loads(Path(__file__).with_name("alerjenler.json").read_text(encoding="utf-8"))
ALERJENLER = _sozluk["alerjenler"]
# Profilde kutusu olmayan, elle yazilabilen besinler (domates, kivi...).
DIGER_BESINLER = _sozluk["diger_besinler"]

# (gorunen ad, API alani, birim, 100 gramda olabilecek en yuksek deger)
BESINLER = [
    ("Kalori", "energy-kcal", "kcal", 900),
    ("Protein", "proteins", "g", 100),
    ("Yağ", "fat", "g", 100),
    ("Doymuş yağ", "saturated-fat", "g", 100),
    ("Karbonhidrat", "carbohydrates", "g", 100),
    ("Şeker", "sugars", "g", 100),
    ("Lif", "fiber", "g", 100),
    ("Tuz", "salt", "g", 100),
]

# "süt alerjisi", "süt ürünleri" gibi yazimlarda tek basina alerjen olmayan kelimeler.
DOLGU = {"alerjisi", "alerji", "alerjim", "urunleri", "urunu", "urun", "ve", "dahil"}


class BaglantiHatasi(Exception):
    """API'ye ulasilamadi. "Urun kayitli degil" durumundan farklidir."""


def _kalip(parcalar):
    # Kelime basinda ariyoruz: "nuts" "coconuts" icinde, "soy" "soyulmus" icinde bulunmasin.
    return re.compile(r"(?<![^\W\d_])(?:" + "|".join(parcalar) + ")") if parcalar else None


AYRAC = re.compile(r"[,;:.()\[\]]")
KALIPLAR = {a["id"]: (_kalip(a["kelimeler"]), _kalip(a["haric"])) for a in ALERJENLER + DIGER_BESINLER}
# Kendi kelimeleri yalnizca turu yazmayan yemislerdir ("kuruyemiş"); kutusu secilince hepsi aranir.
GENEL_YEMIS = KALIPLAR["kabuklu_yemis"]
KALIPLAR["kabuklu_yemis"] = (
    _kalip([k for a in ALERJENLER if a["id"] == "kabuklu_yemis" or a.get("genel") for k in a["kelimeler"]]), GENEL_YEMIS[1]
)
BILINEN = _kalip(_sozluk["bilinen_kelimeler"] + [k for a in ALERJENLER + DIGER_BESINLER for k in a["kelimeler"]])
# Kelimelerini bildigimiz diller. Baska dilde yazilmis bir madde alerjen olabilir, anlayamayiz.
DILLER = {"tr", "en", "es", "fr", "de", "ar"}
# NFKD'nin ayirmadigi harfler; Arapcada ayni kelimenin farkli yazilan son harfleri.
HARFLER = str.maketrans({"ı": "i", "ß": "ss", "æ": "ae", "œ": "oe", "ø": "o", "ł": "l", "ى": "ي", "ة": "ه", "ـ": ""})


def metni_temizle(metin):
    """Kucuk harf, aksansiz, tek bosluklu metin: "_SÜT_  tozu" -> "sut tozu"."""
    ayrik = unicodedata.normalize("NFKD", (metin or "").lower().translate(HARFLER))
    sade = "".join(c for c in ayrik if not unicodedata.combining(c))
    return re.sub(r"[\s_\-]+", " ", sade).strip()


def barkod_gecerli(barkod):
    if not re.fullmatch(r"[0-9]{8}|[0-9]{12,14}", barkod):
        return False
    # 0 ile baslayan 8 haneli kodlar UPC-E olabilir, onlarin kontrol basamagi farkli hesaplanir.
    if len(barkod) == 8 and barkod[0] == "0":
        return True
    return sum(int(r) * (3 if i % 2 else 1) for i, r in enumerate(reversed(barkod))) % 10 == 0


def _maddeleri_ac(maddeler):
    # Alt maddeler ic ice geliyor: "emulgator (soya lesitini)".
    for m in maddeler or []:
        yield {"ad": m.get("id") or m.get("text") or "", "taniniyor": bool(m.get("is_in_taxonomy"))}
        yield from _maddeleri_ac(m.get("ingredients"))


def _besinleri_al(ham):
    """100 g/ml icin besin degerleri. Eksik, tahmini veya imkansiz degerler listeye girmez."""
    besinler = {}
    for ad, alan, birim, en_fazla in BESINLER:
        try:
            deger = float(ham.get(alan + "_100g"))
        except (TypeError, ValueError):
            continue
        # "~" API'nin tahminidir, pakette yazan deger degildir.
        if ham.get(alan + "_modifier") == "~" or not 0 <= deger <= en_fazla:
            continue
        besinler[ad] = f"{deger:.{0 if birim == 'kcal' else 1}f}".removesuffix(".0").replace(".", ",") + " " + birim
    return besinler


def _resim_adresi(adres):
    """Yalnizca Open Food Facts sunucusu: kaydi herkes degistirebiliyor, IP adresi baska siteye gitmesin."""
    try:
        u = urlparse(adres)
    except ValueError:
        return ""
    return adres if u.scheme == "https" and ("." + (u.hostname or "")).endswith(".openfoodfacts.org") else ""


def urun_getir(barkod):
    """Urunu once yerel kayittan, yoksa API'den getirir. Urun kayitli degilse None doner."""
    # Urun sozlugune alan eklenirse bu oneki degistir ki eski kayitlar yeniden cekilsin.
    kayit = "urun4:" + barkod
    kayitli = depo.oku(kayit, KAYIT_SURESI)
    if kayitli:
        return kayitli

    try:
        r = requests.get(f"{BASE}/product/{barkod}", params={"fields": ALANLAR}, headers=HEADERS, timeout=8)
        if r.status_code == 404:
            return None
        r.raise_for_status()
        p = r.json().get("product")
    except (requests.RequestException, ValueError) as hata:
        raise BaglantiHatasi from hata
    if not p:
        return None
    urun = _urun_yap(p, p.get("allergens_tags"), p.get("traces_tags"), p.get("categories_tags"))
    depo.yaz(kayit, urun)
    return urun


def _urun_yap(p, alerjenler, eser_miktar, kategoriler):
    """Open Food Facts kaydini uygulamanin kullandigi urun sozlugune cevirir."""
    metinler = [html.unescape(p.get(a) or "") for a in ("ingredients_text_tr", "ingredients_text_en", "ingredients_text")]
    marka = p.get("brands") or "Marka Yok"
    if isinstance(marka, list):
        marka = ", ".join(m.split(":", 1)[-1] for m in marka)
    return {
        "ad": p.get("product_name_tr") or p.get("product_name") or "İsimsiz Ürün",
        "marka": marka,
        "metinler": list(dict.fromkeys(m for m in metinler if m)),
        "maddeler": list(_maddeleri_ac(p.get("ingredients"))),
        "alerjenler": alerjenler or [],
        "eser_miktar": eser_miktar or [],
        "kategoriler": kategoriler or [],
        "resim": _resim_adresi(p.get("image_front_url") or ""),
        "besinler": _besinleri_al(p.get("nutriments") or {}),
    }


def _bul(alerjen_id, metin):
    """Alerjen metinde geciyorsa gectigi maddeyi, gecmiyorsa None doner."""
    return _kalip_bul(*KALIPLAR[alerjen_id], metin)


def _kalip_bul(kalip, haric, metin):
    for parca in AYRAC.split(metin):
        sade = metni_temizle(parca)
        eslesme = kalip.search(haric.sub(lambda m: "#" * len(m[0]), sade) if haric else sade)
        if eslesme:
            # Kullanici yanlis alarmi ayirt edebilsin diye kelimeyi degil, gectigi maddeyi gosteriyoruz.
            parca = " ".join(parca.replace("_", " ").split())
            return parca if len(parca) <= 80 else "…" + parca[max(0, eslesme.start() - 30):][:80] + "…"
    return None


def alerjileri_coz(yazilanlar):
    """Profili (bilinen alerjenler, listede olmayan kelimeler) olarak ayirir."""
    bilinen, diger = {}, []
    adlar = {a["ad"]: a for a in ALERJENLER}
    # Once belirli olanlar: "fındık" yazan yalnizca findigi secsin, butun yemisleri degil.
    sirali = sorted(ALERJENLER, key=lambda a: a["id"] == "kabuklu_yemis") + DIGER_BESINLER
    for yazilan in yazilanlar:
        if yazilan in adlar:
            bilinen[adlar[yazilan]["id"]] = adlar[yazilan]
            continue
        for parca in re.split(r"[,;/&+]|\bve\b|\bveya\b", metni_temizle(yazilan)):
            kalan = parca
            for a in sirali:
                if _bul(a["id"], kalan if a["id"] == "kabuklu_yemis" or a in DIGER_BESINLER else parca):
                    bilinen[a["id"]] = a
                    kalan = re.sub(KALIPLAR[a["id"]][0].pattern + "[a-z]*", " ", kalan)
            # "süt kivi" yazildiysa sütü bulup kiviyi sessizce atlamayalim.
            kalan = " ".join(k for k in kalan.split() if k not in DOLGU)
            if kalan:
                diger.append(kalan)
    return list(bilinen.values()), list(dict.fromkeys(diger))


# Yazim onerisi icin alerjen ve besin adlarindaki kelimeler: "domates" -> "Domates".
KELIMELER = {
    metni_temizle(k): k
    for a in DIGER_BESINLER + ALERJENLER
    for k in re.findall(r"[^\W\d_]{3,}", a["ad"])
    if _bul(a["id"], k)
}


def yazim_onerileri(diger):
    """Taninmayan kelimeler icin [(yazilan, onerilen)]: "domes" -> "Domates"."""
    return [
        (k, KELIMELER[yakin[0]])
        for k in dict.fromkeys(k for ifade in diger for k in ifade.split())
        if (yakin := difflib.get_close_matches(k, KELIMELER, n=1, cutoff=0.75))
    ]


def isaretle(metin, alerjiler):
    """Icindekiler metnini (parca, alerjen_mi) ciftlerine boler, ekranda renklendirmek icin."""
    bilinen, diger = alerjileri_coz(alerjiler)
    kalip = _kalip([re.escape(k) for k in diger])
    return [
        (parca, any(_bul(a["id"], parca) or _genel_yemis(a, parca) for a in bilinen) or bool(kalip and kalip.search(metni_temizle(parca))))
        for parca in re.split(f"({AYRAC.pattern})", metin)
        if parca
    ]


def gecmise_ekle(barkod, urun):
    """Urunu gecmise yazar. Icerik bilgisi son bakilandan farkliysa True doner."""
    icerik = [metni_temizle(m) for m in urun["metinler"]] + sorted(urun["alerjenler"]) + sorted(urun["eser_miktar"])
    eski = depo.oku("gecmis:" + barkod)
    depo.yaz("gecmis:" + barkod, {"ad": urun["ad"], "marka": urun["marka"], "icerik": icerik})
    return bool(eski) and eski["icerik"] != icerik


def _genel_yemis(alerjen, metin):
    """Tek tek secilen yemis icin, turu yazmayan yemis ("kuruyemiş") geciyorsa gectigi madde."""
    return _kalip_bul(*GENEL_YEMIS, metin) if alerjen.get("genel") else None


def _madde_say(urun):
    """Icindekiler listesindeki (taninan, toplam) madde sayisi."""
    # API'nin dil bilgisine guvenmiyoruz: Ispanyolca metin "Ingilizce" diye gelebiliyor.
    maddeler = urun["maddeler"] or [
        {"ad": parca, "taniniyor": False} for m in urun["metinler"] for parca in AYRAC.split(m)
    ]
    taninan = toplam = 0
    for m in maddeler:
        ad = metni_temizle(re.sub(r"^[a-z]{2}:", "", m["ad"]))
        # E kodlari ve sayilar her dilde aynidir, metnin dilini anladigimizi gostermez.
        if not re.search(r"[^\W\d_]", ad) or re.fullmatch(r"e ?\d+[a-z]*", ad):
            continue
        toplam += 1
        taninan += m["taniniyor"] or bool(BILINEN.search(ad))
    return taninan, toplam


def _okunabildi(urun):
    """Icindekiler listesini gercekten anlayabildik mi? Anlamadiysak "eslesme yok" diyemeyiz."""
    taninan, toplam = _madde_say(urun)
    # OFF'un tanimadigi Italyanca "it:latte in polvo" sut olabilir; cogunlugu tanimak yetmez.
    for m in urun["maddeler"]:
        dil = re.match(r"([a-z]{2}):", m["ad"])
        if not m["taniniyor"] and dil and dil[1] not in DILLER:
            return False
    # Tek maddelik liste cogu zaman yanlis girilmis metindir (bisküvi icin "Sũ" gibi).
    # Urun adiyla ortak kelimesi varsa gercektir: "Çiçek Balı" icin "süzme çiçek balı".
    if toplam == 1:
        yazi = " ".join(urun["metinler"] + [m["ad"].split(":", 1)[-1] for m in urun["maddeler"]])
        if not set(re.findall(r"\w+", metni_temizle(yazi))) & set(re.findall(r"\w+", metni_temizle(urun["ad"]))):
            return False
    # shortcut: maddelerin yarisini tanimak yeterli sayiliyor, kalan yaridaki yabanci kelime kacabilir;
    # yanlis yesil gorulurse bu orani yukselt.
    return toplam > 0 and taninan * 2 >= toplam


def _adinda_geciyor(alerjen_id, ad):
    # "Glutensiz Bisküvi" gibi adlar alerjen icermedigini soyler, onlari saymiyoruz.
    haric = KALIPLAR[alerjen_id][1]
    return bool(_bul(alerjen_id, ad)) and not (haric and haric.search(metni_temizle(ad)))


def _degerlendir(urun, bilinen, diger):
    """Her alerjen icin bir bulgu doner, en kotusu basta."""
    # shortcut: metindeki "eser miktarda fındık içerebilir" de kirmizi sayilir, cunku cumlenin
    # nerede basladigi guvenilir degil; API'nin eser etiketi olanlar turuncu gorunur.
    icerik = urun["metinler"] + [re.sub(r"^[a-z]{2}:", "", m["ad"]) for m in urun["maddeler"]]
    cevrilemeyen_etiket = any(not e.startswith("en:") for e in urun["alerjenler"] + urun["eser_miktar"])
    okunabildi = _okunabildi(urun) and not cevrilemeyen_etiket

    bulgular = []
    for a in bilinen:
        # Tek tek secilen yemisin kendi etiketi yok, yalnizca "en:nuts" var: turu belli degil.
        genel = "en:nuts" if a.get("genel") else None

        def etikette(etiketler):
            return any(e == f"en:{a['etiket']}" or _bul(a["id"], e.split(":", 1)[-1]) for e in etiketler)

        kanit = next(filter(None, (_bul(a["id"], m) for m in icerik)), None)
        if kanit:
            bulgular.append({"alerjen": a["ad"], "durum": "KIRMIZI", "aciklama": f"İçindekilerde: {kanit}"})
        elif etikette(urun["alerjenler"]):
            bulgular.append({"alerjen": a["ad"], "durum": "KIRMIZI", "aciklama": "Alerjen etiketinde var"})
        elif genel in urun["alerjenler"] or any(_genel_yemis(a, m) for m in icerik):
            bulgular.append({"alerjen": a["ad"], "durum": "TURUNCU", "aciklama": "Kabuklu yemiş var, sizinki olabilir"})
        elif etikette(urun["eser_miktar"]) or genel in urun["eser_miktar"]:
            bulgular.append({"alerjen": a["ad"], "durum": "TURUNCU", "aciklama": "Eser miktarda bulunabilir"})
        elif _adinda_geciyor(a["id"], urun["ad"]):
            bulgular.append({"alerjen": a["ad"], "durum": "BILINMIYOR", "aciklama": "Ürün adında geçiyor ama içindekilerde yok, kayıt eksik olabilir"})
        elif not okunabildi:
            bulgular.append({"alerjen": a["ad"], "durum": "BILINMIYOR", "aciklama": "İçindekiler bilgisi eksik veya okunamadı"})
        else:
            bulgular.append({"alerjen": a["ad"], "durum": "YESIL", "aciklama": "Eşleşme bulunamadı"})

    # Listede olmayan alerjenin diger dillerdeki karsiligini bilmiyoruz, bulamazsak yesil diyemeyiz.
    for kelime in diger:
        kalip = _kalip([re.escape(kelime)])
        if any(kalip.search(metni_temizle(m)) for m in icerik + urun["alerjenler"]):
            bulgular.append({"alerjen": kelime, "durum": "KIRMIZI", "aciklama": "İçindekilerde geçiyor"})
        elif any(kalip.search(metni_temizle(m)) for m in urun["eser_miktar"]):
            bulgular.append({"alerjen": kelime, "durum": "TURUNCU", "aciklama": "Eser miktarda bulunabilir"})
        else:
            bulgular.append({"alerjen": kelime, "durum": "BILINMIYOR", "aciklama": "Listede olmayan alerjen, paketten kontrol edin"})

    oncelik = ["KIRMIZI", "TURUNCU", "BILINMIYOR", "YESIL"]
    bulgular.sort(key=lambda b: oncelik.index(b["durum"]))
    return bulgular


def _hata(baslik, mesaj):
    return {"durum": "HATA", "baslik": baslik, "mesaj": mesaj}


def analiz_et(barkod, alerjiler):
    """Urunu profildeki tum alerjenlere gore kontrol eder, en kotu sonucu "durum" olarak doner."""
    barkod = re.sub(r"\s", "", barkod or "")
    if not barkod_gecerli(barkod):
        return _hata("Barkod hatalı", "Barkodun altındaki rakamları eksiksiz yazın.")
    bilinen, diger = alerjileri_coz(alerjiler)
    if not bilinen and not diger:
        return _hata("Profil boş", "Önce alerjenlerinizi seçin.")

    try:
        urun = urun_getir(barkod)
    except BaglantiHatasi:
        return _hata("Bağlantı kurulamadı", "Ürün kontrol edilemedi. İnternetinizi kontrol edip biraz sonra tekrar deneyin.")
    if not urun:
        return _hata("Ürün kayıtlı değil", "Bu barkod veritabanında yok. Paketin üzerindeki listeyi kontrol edin.")

    bulgular = _degerlendir(urun, bilinen, diger)
    durum = bulgular[0]["durum"]
    basliklar = {
        "KIRMIZI": "Tüketmeyin: alerjen bulundu",
        "TURUNCU": "Riskli: alerjen olabilir",
        "BILINMIYOR": "Kontrol edilemedi",
        "YESIL": "Eşleşme bulunamadı",
    }
    return {
        "durum": durum,
        "baslik": basliklar[durum],
        "mesaj": "Veritabanı eksik veya hatalı olabilir. Her zaman paketin üzerindeki listeyi kontrol edin.",
        "urun": urun,
        "bulgular": bulgular,
    }


def _benzerleri_ara(kategoriler):
    """Ayni turden, Turkiye'de satilan ve icindekileri girilmis urunleri getirir."""
    kayit = "benzer2:" + ",".join(kategoriler)
    kayitli = depo.oku(kayit, KAYIT_SURESI)
    if kayitli is not None:
        return kayitli
    # Alerjenleri aramaya yazmiyoruz: saglik bilgisi bilgisayardan cikmasin, elemeyi biz yapariz.
    sorgu = "(" + " OR ".join(f'categories:"{k}"' for k in kategoriler) + ")"
    sorgu += ' AND countries:"en:turkey" AND states:"en:ingredients-completed"'
    try:
        r = requests.get(
            ARAMA, params={"q": sorgu, "page_size": 100, "fields": ARAMA_ALANLARI}, headers=HEADERS, timeout=15
        )
        r.raise_for_status()
        bulunan = r.json()["hits"]
    except (requests.RequestException, ValueError, KeyError) as hata:
        raise BaglantiHatasi from hata
    benzerler = [
        _urun_yap(p, p.get("allergens"), p.get("traces"), p.get("categories"))
        | {"barkod": p["code"], "okutma": p.get("unique_scans_n") or 0}
        for p in bulunan
    ]
    depo.yaz(kayit, benzerler)
    return benzerler


def oneriler(barkod, urun, alerjiler, en_fazla=5):
    """Ayni turden, profildeki alerjenlerin gorunmedigi urunler; en benzeri basta."""
    kategoriler = sorted(k for k in set(urun["kategoriler"]) if re.fullmatch(r"en:[a-z0-9-]+", k))
    if not kategoriler:
        return []
    bilinen, diger = alerjileri_coz(alerjiler)

    def uygun(aday):
        # Oneri, kullanicinin sordugu urunden daha siki denetlenir: kisa listeler genelde eksik kayittir.
        if aday["barkod"] == barkod or not _okunabildi(aday) or _madde_say(aday)[1] < 3:
            return False
        # Listede olmayan alerjen hicbir zaman yesil olamaz, metinde gorulmemesi yeterli; ekranda ayrica uyariyoruz.
        return all(
            b["durum"] == "YESIL" or (b["durum"] == "BILINMIYOR" and b["alerjen"] in diger)
            for b in _degerlendir(aday, bilinen, diger)
        )

    def ortak(aday):
        return len(set(aday["kategoriler"]) & set(kategoriler))

    secilen = {}
    for aday in sorted(_benzerleri_ara(kategoriler), key=lambda a: (-ortak(a), -a["okutma"])):
        # Yalnizca "atistirmalik" gibi genel bir turu paylasan urun benzer sayilmaz.
        if ortak(aday) * 3 >= len(kategoriler) and uygun(aday):
            secilen.setdefault((metni_temizle(aday["ad"]), metni_temizle(aday["marka"])), aday)
    return list(secilen.values())[:en_fazla]
