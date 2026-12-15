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


def yaz(anahtar, deger):
    with closing(_baglan()) as con, con:
        con.execute("REPLACE INTO kayit VALUES (?, ?, ?)", (anahtar, json.dumps(deger, ensure_ascii=False), time.time()))
