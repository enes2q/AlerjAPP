from pathlib import Path

import streamlit as st

_klasor = Path(__file__).with_name("tarayici_js")

HTML = """
<button type="button">Kamerayla tara</button>
<div class="goruntu" hidden><video muted playsinline aria-label="Kamera görüntüsü"></video><span></span></div>
<p class="durum" role="status"></p>
"""

# Goruntu ayna gibi ters gosterilir ki urunu hizalamak kolay olsun; okuma ters cevrilmemis kareden yapilir.
CSS = """
button { width: 100%; padding: .7rem; border: 0; border-radius: var(--st-button-radius, .5rem); cursor: pointer;
  background: var(--st-primary-color); color: #fff; font: 600 1rem var(--st-font); }
button:hover { filter: brightness(.93); }
button:focus-visible { outline: 3px solid var(--st-text-color); outline-offset: 2px; }
button:disabled { opacity: .6; cursor: wait; }
.goruntu { position: relative; margin-top: .75rem; border-radius: .75rem; overflow: hidden; background: #1F2D24; }
.goruntu[hidden] { display: none; }
video { display: block; width: 100%; transform: scaleX(-1); }
.goruntu span { position: absolute; left: 12%; right: 12%; top: 50%; border-top: 3px solid #fff; box-shadow: 0 0 0 1px #0006; }
.durum { margin: .5rem 0 0; font: .9rem var(--st-font); color: var(--st-text-color); }
.durum:empty { display: none; }
"""

_bilesen = st.components.v2.component(
    "barkod_tarayici",
    html=HTML,
    css=CSS,
    js="\n".join((_klasor / ad).read_text(encoding="utf-8") for ad in ("zxing.js", "tarayici.js")),
)


def barkod_tara():
    """Kamera dugmesini gosterir. Sonucun .barkod alani okunan kod, .acildi alani kamera yeni acildiysa True olur."""
    return _bilesen(key="tarayici", on_barkod_change=lambda: None, on_acildi_change=lambda: None)
