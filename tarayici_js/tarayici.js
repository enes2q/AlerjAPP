// zxing.js bu dosyanin onune eklenir ve ZXingWASM degiskenini tanimlar (bkz. tarayici.py).
let modul;
function moduluHazirla() {
  modul ??= fetch("app/static/zxing_reader.wasm")
    .then((r) => (r.ok ? r.arrayBuffer() : Promise.reject(new Error("wasm " + r.status))))
    .then((wasmBinary) => ZXingWASM.prepareZXingModule({ overrides: { wasmBinary }, fireImmediately: true }))
    .catch((hata) => {
      modul = undefined;
      throw hata;
    });
  return modul;
}

const HATALAR = {
  NotAllowedError: "Kamera izni verilmedi. Adres çubuğundaki kamera simgesinden izin verin.",
  NotFoundError: "Kamera bulunamadı. Barkodu elle yazabilirsiniz.",
  NotReadableError: "Kamera başka bir uygulamada açık. O uygulamayı kapatıp tekrar deneyin.",
};

const ekranlar = new WeakMap();

export default function ({ parentElement, setTriggerValue }) {
  const bul = (secici) => parentElement.querySelector(secici);
  const dugme = bul("button");
  const video = bul("video");
  const durum = bul(".durum");
  const ekran = ekranlar.get(parentElement) ?? { akis: null, acilis: 0 };
  ekranlar.set(parentElement, ekran);
  ekran.gonder = setTriggerValue;

  function goster(acik, mesaj) {
    bul(".goruntu").hidden = !acik;
    dugme.textContent = acik ? "Kamerayı kapat" : "Kamerayla tara";
    durum.textContent = mesaj;
  }

  function kapat(mesaj = "") {
    ekran.acilis++;
    ekran.akis?.getTracks().forEach((iz) => iz.stop());
    ekran.akis = null;
    video.srcObject = null;
    goster(false, mesaj);
  }

  async function tara(acilis) {
    const tuval = document.createElement("canvas");
    const cizim = tuval.getContext("2d", { willReadFrequently: true });
    let onceki = "";
    while (ekran.acilis === acilis) {
      if (video.readyState >= 2) {
        tuval.width = video.videoWidth;
        tuval.height = video.videoHeight;
        cizim.drawImage(video, 0, 0);
        const [sonuc] = await ZXingWASM.readBarcodes(cizim.getImageData(0, 0, tuval.width, tuval.height), {
          formats: ["EAN13", "EAN8", "UPCA"],
          tryHarder: true,
          maxNumberOfSymbols: 1,
        });
        if (ekran.acilis !== acilis) return;
        // Yanlis okunan barkod baska urunu getirir: ayni kodu iki kez gormeden kabul etmiyoruz.
        if (sonuc?.isValid && sonuc.text === onceki) {
          kapat("Okundu: " + sonuc.text);
          ekran.gonder("barkod", sonuc.text);
          return;
        }
        if (sonuc?.isValid) onceki = sonuc.text;
      }
      await new Promise((devam) => setTimeout(devam, 60));
    }
  }

  async function ac() {
    const acilis = ++ekran.acilis;
    dugme.disabled = true;
    durum.textContent = "Kamera açılıyor...";
    // Yeni urun okutulurken onceki urunun sonucu ekranda kalmasin.
    ekran.gonder("acildi", true);
    try {
      const [akis] = await Promise.all([
        navigator.mediaDevices.getUserMedia({ video: { width: { ideal: 1920 }, height: { ideal: 1080 } } }),
        moduluHazirla(),
      ]);
      if (ekran.acilis !== acilis) {
        akis.getTracks().forEach((iz) => iz.stop());
        return;
      }
      ekran.akis = akis;
      video.srcObject = akis;
      await video.play();
      goster(true, "Barkodu çizgiye getirin. Bulanıksa ürünü biraz uzaklaştırın.");
      dugme.disabled = false;
      await tara(acilis);
    } catch (hata) {
      if (ekran.acilis === acilis) kapat(HATALAR[hata.name] ?? "Kamera açılamadı. Barkodu elle yazabilirsiniz.");
    } finally {
      dugme.disabled = false;
    }
  }

  dugme.onclick = () => (ekran.akis ? kapat() : ac());
  return () => kapat();
}
