import re

import streamlit as st

import depo
import logic

st.set_page_config(page_title="AlerjApp", page_icon="🌿", layout="centered")


def duz_metin(metin):
    # Urun adlarini herkes yazabiliyor: "_", "*", "[" gibi isaretler bicim veya baglanti olmasin.
    return re.sub(r"([\\`*_\[\]()#~$:<>!|])", r"\\\1", metin)


def profili_kaydet():
    depo.yaz("profil", {"secili": st.session_state.secili, "diger": st.session_state.diger})


st.title("AlerjApp")
st.write("Barkodu girin, ürünü alerjenlerinize göre kontrol edelim.")

# shortcut: bu bilgisayarda tek profil var, uygulama internete acilirsa kullanici girisi gerekir.
if "secili" not in st.session_state:
    profil = depo.oku("profil") or {"secili": [], "diger": ""}
    st.session_state.secili = profil["secili"]
    st.session_state.diger = profil["diger"]

# Aramali liste kullanmiyoruz: bulanik arama "kivi" yazani "Kükürt dioksit" secmis gibi gosteriyordu.
st.pills(
    "Alerjenlerim",
    options=[a["ad"] for a in logic.ALERJENLER],
    selection_mode="multi",
    key="secili",
    on_change=profili_kaydet,
    help="Seçiminiz bu bilgisayarda saklanır.",
)
st.text_input(
    "Listede olmayan alerjenlerim",
    key="diger",
    on_change=profili_kaydet,
    placeholder="Örn: kivi, çilek",
    help="Virgülle ayırın. Bunlar yalnızca içindekiler metninde aranır.",
)

# Form sayesinde Enter tusu ve USB barkod okuyucu da kontrolu baslatir.
with st.form("kontrol"):
    barkod = st.text_input("Barkod", placeholder="Örn: 3017620422003")
    basildi = st.form_submit_button("Kontrol et", type="primary", width="stretch")

if basildi:
    with st.spinner("Ürün kontrol ediliyor..."):
        sonuc = logic.analiz_et(barkod, st.session_state.secili + [st.session_state.diger])

    kutu = {
        "KIRMIZI": (st.error, "⛔"),
        "TURUNCU": (st.warning, "⚠️"),
        "BILINMIYOR": (st.warning, "❔"),
        "YESIL": (st.success, "✅"),
        "HATA": (st.info, "ℹ️"),
    }
    goster, ikon = kutu[sonuc["durum"]]

    if "urun" in sonuc:
        st.subheader(duz_metin(sonuc["urun"]), anchor=False)
    goster(f"**{sonuc['baslik']}**\n\n{sonuc['mesaj']}", icon=ikon)
    for b in sonuc.get("bulgular", []):
        st.markdown(f"{kutu[b['durum']][1]} **{duz_metin(b['alerjen'])}**: {duz_metin(b['aciklama'])}")
