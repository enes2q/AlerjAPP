import streamlit as st

import sayfalar

st.set_page_config(page_title="AlerjApp", page_icon="🌿", layout="centered")
st.logo("static/logo.svg", size="large")

if sayfalar.profil_oku()["ad"]:
    st.navigation(sayfalar.menu()).run()
else:
    st.navigation([st.Page(sayfalar.karsilama, title="Hoş geldiniz")], position="hidden").run()
