import re
from datetime import datetime

import streamlit as st

import depo
import logic
import tarayici

KUTULAR = {
    "KIRMIZI": (st.error, "⛔"),
    "TURUNCU": (st.warning, "⚠️"),
    "BILINMIYOR": (st.warning, "❔"),
    "YESIL": (st.success, "✅"),
    "HATA": (st.info, "ℹ️"),
}


def duz_metin(metin):
    # Urun bilgisini herkes yazabiliyor: "_", "*", "[" gibi isaretler bicim veya baglanti olmasin.
    return re.sub(r"([\\`*_\[\]()#~$:<>!|])", r"\\\1", metin)


# --- Profil ---
# shortcut: bu bilgisayarda tek profil var, uygulama internete acilirsa kullanici girisi gerekir.


def profil_oku():
    return {"ad": "", "secili": [], "diger": ""} | (depo.oku("profil") or {})


def profil_alanlari(on_change=None):
    # Sayfa degisince Streamlit alanlarin degerini unutur, o yuzden her seferinde kayittan dolduruyoruz.
    kayitli = profil_oku()
    st.session_state.setdefault("ad", kayitli["ad"])
    st.session_state.setdefault("diger", kayitli["diger"])
    st.text_input("Adınız", key="ad", on_change=on_change, max_chars=40)
    # Bilerek ayri ayri onay kutulari: st.multiselect "kivi" yazilinca "Kükürt dioksit" seciyordu,
    # st.pills ise cok hizli iki tiklamadan birini kaybediyordu.
    st.write("Alerjenleriniz")
    sutunlar = st.columns(2)
    for i, a in enumerate(logic.ALERJENLER):
        st.session_state.setdefault(a["id"], a["ad"] in kayitli["secili"])
        sutunlar[i % 2].checkbox(a["ad"], key=a["id"], on_change=on_change)
    st.text_input(
        "Listede olmayan alerjenleriniz",
        key="diger",
        on_change=on_change,
        placeholder="Örn: kivi, çilek",
        help="Virgülle ayırın. Tanımadığımız bir kelimeyi yalnızca aynen yazıldığı yerde bulabiliriz.",
    )


def yazimi_duzelt(yazilan, dogrusu):
    kayitli = profil_oku()
    kayitli["diger"] = re.sub(
        r"\w+", lambda m: dogrusu if logic.metni_temizle(m[0]) == yazilan else m[0], kayitli["diger"]
    )
    depo.yaz("profil", kayitli)
    if "diger" in st.session_state:
        st.session_state.diger = kayitli["diger"]


def yazim_sorusu():
    """Elle yazilan alerjende yazim hatasi varsa dogrusunu sorar: "domes" -> Domates."""
    for yazilan, dogrusu in logic.yazim_onerileri(logic.alerjileri_coz([profil_oku()["diger"]])[1]):
        if depo.oku("yazim:" + yazilan):
            continue
        with st.container(border=True):
            st.write(f"Alerjenlerinize **{duz_metin(yazilan)}** yazdınız. **{dogrusu}** mi demek istediniz?")
            evet, hayir = st.columns(2)
            evet.button(
                f"Evet, {dogrusu}", key="yazim_evet:" + yazilan, type="primary", width="stretch",
                on_click=yazimi_duzelt, args=(yazilan, dogrusu),
            )
            hayir.button(
                "Hayır, böyle kalsın", key="yazim_hayir:" + yazilan, width="stretch",
                on_click=depo.yaz, args=("yazim:" + yazilan, True),
            )


def secilenler():
    return [a["ad"] for a in logic.ALERJENLER if st.session_state[a["id"]]]


def profili_kaydet():
    s = st.session_state
    depo.yaz("profil", {"ad": s.ad.strip() or profil_oku()["ad"], "secili": secilenler(), "diger": s.diger.strip()})


def karsilama():
    st.title("AlerjApp'e hoş geldiniz", anchor=False)
    st.write("Alerjenlerinizi bir kez seçin. Sonra ürünün barkodunu kameraya tutun, sizin için kontrol edelim.")
    with st.form("karsilama", border=False):
        profil_alanlari()
        basladi = st.form_submit_button("Başla", type="primary", width="stretch")
    st.caption("Bilgileriniz yalnızca bu bilgisayarda saklanır.")
    if basladi:
        if not st.session_state.ad.strip():
            st.error("Adınızı yazın.")
        elif not secilenler() and not st.session_state.diger.strip():
            st.error("En az bir alerjen seçin.")
        else:
            profili_kaydet()
            st.rerun()


def profil():
    st.title("Profil", anchor=False)
    profil_alanlari(on_change=profili_kaydet)
    yazim_sorusu()
    taninmayan = logic.alerjileri_coz([profil_oku()["diger"]])[1]
    if taninmayan:
        st.caption(
            f"Tanımadığımız kelimeler: {duz_metin(', '.join(taninmayan))}. Başka dillerdeki karşılığını bilmediğimiz "
            "için bunlarda sonuç hiçbir zaman yeşil olmaz."
        )
    st.caption("Değişiklikler hemen kaydedilir ve yalnızca bu bilgisayarda saklanır.")
    with st.popover("Tüm verilerimi sil", icon=":material/delete:"):
        st.write("Profiliniz, geçmişiniz ve favorileriniz bu bilgisayardan silinecek. Geri alınamaz.")
        st.button("Evet, hepsini sil", key="hepsini_sil", type="primary", on_click=hepsini_sil)


def hepsini_sil():
    depo.sil("")
    st.session_state.clear()


# --- Kontrol ---


def kontrol_baslat(barkod):
    st.session_state.barkod = re.sub(r"\s", "", barkod)
    st.session_state.yeni_kontrol = True


def favori_dugmesi(barkod, anahtar):
    favori = bool(depo.oku("favori:" + barkod))
    st.button(
        "Favoriden çıkar" if favori else "Favoriye ekle",
        key=f"{anahtar}:{barkod}",
        icon="⭐" if favori else ":material/star:",
        on_click=depo.yaz,
        args=("favori:" + barkod, not favori),
    )


def kontrol():
    kisi = profil_oku()
    alerjiler = kisi["secili"] + [kisi["diger"]]

    st.title("Ürün kontrolü", anchor=False)
    yazim_sorusu()
    okunan = tarayici.barkod_tara()
    with st.form("elle"):
        yazi, dugme = st.columns([3, 1], vertical_alignment="bottom")
        yazilan = yazi.text_input("veya barkodu yazın", placeholder="Örn: 3017620422003")
        basildi = dugme.form_submit_button("Kontrol et", width="stretch")

    if okunan.acildi:
        st.session_state.pop("barkod", None)
    if okunan.barkod:
        kontrol_baslat(okunan.barkod)
    elif basildi:
        kontrol_baslat(yazilan)

    if "barkod" in st.session_state:
        sonucu_goster(st.session_state.barkod, alerjiler)
    else:
        aranan = ", ".join(filter(None, alerjiler))
        st.caption(f"{duz_metin(kisi['ad'])} için aranacaklar: {duz_metin(aranan) or 'alerjen seçilmemiş'}")


def sonucu_goster(barkod, alerjiler):
    with st.spinner("Ürün kontrol ediliyor..."):
        sonuc = logic.analiz_et(barkod, alerjiler)
    goster, ikon = KUTULAR[sonuc["durum"]]
    goster(f"### {ikon} {sonuc['baslik']}\n\n{sonuc['mesaj']}")
    urun = sonuc.get("urun")
    if not urun:
        return

    if st.session_state.pop("yeni_kontrol", False):
        st.session_state.degisti = logic.gecmise_ekle(barkod, urun)
    if st.session_state.get("degisti"):
        st.warning("Bu ürünün içindekiler bilgisi son baktığınızdan beri değişmiş. Paketi yeniden okuyun.", icon="🔄")

    foto, bilgi = st.columns([1, 2], gap="medium")
    with foto:
        if urun["resim"]:
            st.image(urun["resim"], width="stretch")
        else:
            st.caption("Fotoğraf yok")
    with bilgi:
        st.subheader(duz_metin(urun["ad"]), anchor=False)
        st.caption(f"{duz_metin(urun['marka'])} · {barkod}")
        for b in sonuc["bulgular"]:
            st.markdown(f"{KUTULAR[b['durum']][1]} **{duz_metin(b['alerjen'])}**: {duz_metin(b['aciklama'])}")
        favori_dugmesi(barkod, "urun")

    # Arama birkac saniye surebilir: yerini ayirip en son dolduruyoruz ki sayfanin kalani beklemesin.
    oneri_yeri = st.container()

    st.subheader("Besin değerleri", anchor=False)
    if urun["besinler"]:
        st.caption("100 g veya 100 ml için")
        adlar = [ad for ad, *_ in logic.BESINLER]
        for satir in (adlar[:4], adlar[4:]):
            for sutun, ad in zip(st.columns(4), satir):
                sutun.metric(ad, urun["besinler"].get(ad, "–"))
    else:
        st.caption("Bu ürün için kalori ve protein bilgisi girilmemiş.")

    st.subheader("İçindekiler", anchor=False)
    if urun["metinler"]:
        st.markdown("".join(
            f":red-background[**{duz_metin(parca.strip())}**] " if alerjen else duz_metin(parca)
            for parca, alerjen in logic.isaretle(urun["metinler"][0].replace("_", ""), alerjiler)
        ))
    else:
        st.caption("Bu ürün için içindekiler listesi girilmemiş.")

    if sonuc["durum"] in ("KIRMIZI", "TURUNCU"):
        with oneri_yeri:
            onerileri_goster(barkod, urun, alerjiler)


def onerileri_goster(barkod, urun, alerjiler):
    st.subheader("Bunun yerine", anchor=False)
    try:
        with st.spinner("Benzer ürünler aranıyor..."):
            bulunan = logic.oneriler(barkod, urun, alerjiler)
    except logic.BaglantiHatasi:
        st.caption("Öneriler şu an yüklenemedi.")
        return
    if not bulunan:
        st.caption("Size uygun benzer bir ürün bulamadık.")
        return
    uyari = "Kayıtlarında alerjenleriniz görünmeyen benzer ürünler. Almadan önce paketi okuyun."
    diger = logic.alerjileri_coz(alerjiler)[1]
    if diger:
        uyari += f" Şunları mutlaka paketten kontrol edin: {', '.join(diger)}."
    st.caption(duz_metin(uyari))
    for o in bulunan:
        with st.container(border=True):
            foto, bilgi = st.columns([1, 4], gap="medium")
            if o["resim"]:
                foto.image(o["resim"], width="stretch")
            besinler = [f"{ad} {o['besinler'][ad]}" for ad in ("Kalori", "Protein", "Şeker") if ad in o["besinler"]]
            bilgi.markdown(f"**{duz_metin(o['ad'])}**  \n{duz_metin(o['marka'])}")
            if besinler:
                bilgi.caption(f"100 g/ml: {' · '.join(besinler)}")
            bilgi.markdown(f"**İçindekiler:** {duz_metin(o['metinler'][0].replace('_', ''))}")


# --- Gecmis ---


def gecmis():
    st.title("Geçmiş", anchor=False)
    kayitlar = depo.listele("gecmis:")
    if not kayitlar:
        st.info("Henüz ürün kontrol etmediniz.")
        return
    # Eski sonucu gostermiyoruz: profil veya urun degismis olabilir, yeniden kontrol edilmeli.
    favoriler = {anahtar.split(":", 1)[1] for anahtar, secili, _ in depo.listele("favori:") if secili}
    yalniz_favori = st.toggle("Yalnızca favoriler")
    for anahtar, urun, zaman in kayitlar:
        barkod = anahtar.split(":", 1)[1]
        if yalniz_favori and barkod not in favoriler:
            continue
        with st.container(border=True):
            bilgi, favori, dugme = st.columns([5, 3, 3], vertical_alignment="center")
            bilgi.markdown(f"**{duz_metin(urun['ad'])}**  \n{duz_metin(urun['marka'])} · {datetime.fromtimestamp(zaman):%d.%m.%Y}")
            with favori:
                favori_dugmesi(barkod, "gecmis")
            if dugme.button("Yeniden kontrol et", key="kontrol:" + barkod, type="primary"):
                kontrol_baslat(barkod)
                st.switch_page(menu()[0])
    with st.popover("Geçmişi sil", icon=":material/delete:"):
        st.write("Baktığınız ürünler ve favorileriniz silinecek. Geri alınamaz.")
        st.button("Evet, geçmişi sil", key="gecmisi_sil", type="primary", on_click=gecmisi_sil)


def gecmisi_sil():
    for onek in ("gecmis:", "favori:", "urun", "benzer"):
        depo.sil(onek)


def menu():
    return [
        st.Page(kontrol, title="Ürün kontrolü", icon=":material/barcode_scanner:", default=True),
        st.Page(gecmis, title="Geçmiş", icon=":material/history:"),
        st.Page(profil, title="Profil", icon=":material/person:"),
    ]
