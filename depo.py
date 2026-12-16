import json
import sqlite3
import time
from contextlib import closing
from pathlib import Path

# Profil ve cekilen urunler bu dosyada durur. Saglik bilgisi icerdigi icin .gitignore'dadir.
DB = Path(__file__).with_name("alerjapp.db")


def _baglan():
    con = sqlite3.connect(DB)
    con.execute("CREATE TABLE IF NOT EXISTS kayit (anahtar TEXT PRIMARY KEY, deger TEXT NOT NULL, zaman REAL NOT NULL)")
    return con


def oku(anahtar, en_fazla_saniye=None):
    """Kaydi getirir. Kayit yoksa veya verilen sureden eskiyse None doner."""
    with closing(_baglan()) as con:
        satir = con.execute("SELECT deger, zaman FROM kayit WHERE anahtar = ?", (anahtar,)).fetchone()
    if not satir or (en_fazla_saniye is not None and time.time() - satir[1] > en_fazla_saniye):
        return None
    return json.loads(satir[0])


def listele(onek):
    """Anahtari verilen onekle baslayan kayitlari (anahtar, deger, zaman) olarak, en yenisi basta doner."""
    with closing(_baglan()) as con:
        satirlar = con.execute(
            "SELECT anahtar, deger, zaman FROM kayit WHERE anahtar LIKE ? || '%' ORDER BY zaman DESC", (onek,)
        ).fetchall()
    return [(anahtar, json.loads(deger), zaman) for anahtar, deger, zaman in satirlar]


def yaz(anahtar, deger):
    with closing(_baglan()) as con, con:
        con.execute("REPLACE INTO kayit VALUES (?, ?, ?)", (anahtar, json.dumps(deger, ensure_ascii=False), time.time()))


def sil(onek):
    """Anahtari verilen onekle baslayan kayitlari kalici olarak siler, bos onek hepsini siler."""
    with closing(_baglan()) as con:
        with con:
            con.execute("DELETE FROM kayit WHERE anahtar LIKE ? || '%'", (onek,))
        # Saglik bilgisi: silinen satirlar dosyanin bos sayfalarinda da kalmasin.
        con.execute("VACUUM")
