# Mevzuat notları

> **Ben hukukçu değilim.** Bu notlar, uygulamayı yayına hazırlarken araştırdıklarımın özetidir;
> hukuki görüş değildir. Yayından önce sondaki soruları bir avukata ya da KVKK danışmanına sor.

## Kısaca

Uygulamada kullanıcıya yasal olarak sunulması gereken iki metin ve bir onay var. Hepsi hazır:

| Ne | Nerede |
|---|---|
| Aydınlatma metni (KVKK md. 10) | İlk açılışta "Metni oku", sonra Ayarlar → Gizlilik politikası. Web: [gizlilik-politikasi.md](gizlilik-politikasi.md) |
| Sağlık verisi için açık rıza (KVKK md. 6) | İlk açılışta ayrı onay kutusu; metin onaydan ayrı duruyor |
| Kullanım koşulları ve sorumluluk reddi | İlk açılışta ayrı onay kutusu; Ayarlar → Kullanım koşulları. Web: [kullanim-kosullari.md](kullanim-kosullari.md) |

Metin değişirse uygulama yeni metni gösterip onayı yeniden ister (`UygulamaDurumu.onaySurumu`).

## 1. KVKK (6698 sayılı Kişisel Verilerin Korunması Kanunu)

- **Alerji bilgisi sağlık verisidir**, yani özel nitelikli kişisel veridir (md. 6). İşlemek için
  ilgili kişinin açık rızası ya da kanunda sayılan başka bir şart gerekir. Uygulama açık rızayı,
  koşulları kabulden ayrı bir kutuyla, metni okuma bağlantısıyla birlikte alıyor.
- **Aydınlatma yükümlülüğü** (md. 10): veri sorumlusu, amaç, kimlere aktarıldığı, toplama yöntemi
  ve hukuki sebep, md. 11'deki haklar. Gizlilik metni bu başlıkları kapsıyor.
- **Veri telefondan çıkmıyor.** Profil ve alerjiler yalnızca kullanıcının telefonunda, uygulamanın
  özel alanında duruyor. Android yedeklemesi ve yeni telefona aktarım kapalı. Geliştiricinin sunucusu yok,
  bu verilere erişemiyor. Bu, riskin çoğunu ortadan kaldırıyor; ama geliştirici uygulamayı tasarladığı
  için hâlâ "veri sorumlusu" sayılabilir. Metinler bu ihtimale göre yazıldı.
- **Yurt dışına giden veriler** (md. 9, 2024 değişikliğiyle):
  - Barkod numarası ve IP adresi → Open Food Facts (Fransa).
  - Google ML Kit'in teknik tanılama verisi (cihaz modeli, Android ve uygulama sürümü, kuruluma özgü
    bir kimlik, performans ölçümleri) → Google. Kapatmanın belgelenmiş yolu yok.
  - İkisi de gizlilik metninde açıkça yazıyor. Sağlık verisi bu aktarımların hiçbirinde yok.
- **Veri güvenliği** (md. 12): yalnızca HTTPS, şifresiz trafik kapalı, yedekleme kapalı,
  "Tüm verilerimi sil" düğmesi var, kamera görüntüsü kaydedilmiyor.
- **VERBİS:** Kişisel Verileri Koruma Kurulu'nun 2025/1572 sayılı kararıyla (Resmî Gazete 01.10.2025),
  ana faaliyeti özel nitelikli veri işlemek olan veri sorumluları için kayıt istisnası eşiği
  "10'dan az çalışan ve 10 milyon TL'den az bilanço" oldu. Geliştirici veriyi hiç almadığı için bu
  yükümlülüğün doğup doğmadığı belirsiz; avukata sor.

## 2. Tıbbi cihaz mevzuatı

Türkiye'de Tıbbi Cihaz Yönetmeliği, AB'nin 2017/745 sayılı tüzüğüyle (MDR) uyumlu. Teşhis, önleme,
izleme ya da tedavi amacıyla yazılan yazılımlar tıbbi cihaz sayılabilir.

AlerjApp bunların hiçbirini yapmıyor: gıda etiketindeki bilgiyi kullanıcının kendi seçtiği listeyle
karşılaştırıyor. Bunu korumak için:
- Uygulama hiçbir zaman "güvenli" demiyor; yeşil sonuç "alerjenin bulunamadı, yine de paketi oku".
- İlk açılışta ve koşullarda "tıbbi cihaz ya da tıbbi tavsiye değildir" yazıyor.
- Mağaza metinlerinde tıbbi iddia yok. Sonradan eklenecek metinlerde de "krizi önler", "teşhis",
  "doktor onaylı" gibi ifadeler kullanılmamalı.

## 3. Tüketici ve ticaret mevzuatı

Uygulama ücretsiz, reklamsız ve içinde satış yok. Bu yüzden mesafeli satış, ön bilgilendirme ya da
ticari elektronik ileti (İYS) kuralları şu an uygulanmıyor. Reklam, abonelik ya da bildirim yoluyla
tanıtım eklenirse bu durum değişir.

## 4. Veri kaynağı lisansı

- Open Food Facts verileri **ODbL**, ürün resimleri **CC BY-SA** lisanslı. Uygulama her sonuçta
  "Veriler: Open Food Facts katkıcıları (ODbL lisansı)" yazıyor ve ürünün sayfasına bağlantı veriyor.
- Open Food Facts API kurallarına uyuluyor: uygulamayı tanıtan bir `User-Agent` gönderiliyor,
  ürünler telefonda 7 gün saklanıp tekrar istenmiyor (dakikada 100 ürün isteği sınırının çok altında).

## 5. Google Play politikaları

Ayrıntılar [play-store-rehberi.md](play-store-rehberi.md) içinde:
- Gizlilik politikası adresi, Veri güvenliği formu, Sağlık uygulamaları beyanı zorunlu.
- 31 Ağustos 2026'dan sonra yeni uygulamalar Android 16'yı (API 36) hedeflemeli. Uygulama zaten 36'yı hedefliyor.
- Yeni kişisel hesaplarda üretime geçmeden önce 12 kişiyle 14 günlük kapalı test zorunlu.

## 6. Veri ihlali

Kurul'un 2019/10 sayılı kararına göre veri sorumlusu bir ihlali öğrendiğinde Kurul'a gecikmeden
ve en geç 72 saat içinde bildirir; etkilenen kişilere de makul en kısa sürede haber verir.
Uygulamanın sunucusu ve kullanıcı kaydı olmadığı için ihlal en çok geliştirici hesaplarından
(Play Console, GitHub, e-posta) ya da yükleme anahtarından gelebilir. Ne yapılacağı adım adım
[ihlal-plani.md](ihlal-plani.md) dosyasında.

## Avukata sorulacaklar

1. Veri hiç bize gelmediği hâlde "veri sorumlusu" sayılır mıyız? VERBİS kaydı gerekir mi?
2. Uygulama alerji bilgisi olmadan çalışamıyor. Açık rızayı uygulamayı kullanmanın şartı yapmak
   ("rızanın hizmet şartına bağlanması") sorun olur mu? Olursa rıza vermeyen kullanıcıya ne sunmalıyız?
3. Barkod + IP'nin Open Food Facts'e (Fransa), ML Kit tanılama verisinin Google'a gitmesi KVKK md. 9
   kapsamında yurt dışına aktarım sayılır mı? Sayılırsa hangi aktarım yolu uygun?
4. Gizlilik metni yalnızca Türkçe ve İngilizce. Arapça, İspanyolca, Almanca, Fransızca kullanan
   kullanıcılar için İngilizce metin yeterli mi?
5. Sorumluluk reddi maddesi Türk tüketici hukukuna göre geçerli mi, nasıl yazılmalı?
6. Gizlilik metninde veri sorumlusu olarak iki kişi (Mert Can Yıldırım ve Enes Küçükşahin) yazıyor.
   Play Console hesabı ise tek kişi adına açılacak. Bu doğru mu, ikimizin arasında yazılı bir
   anlaşma gerekir mi?
7. Telefonda kalan veri için de ihlal bildirimi gerekir mi? Hangi durumda Kurul'a bildiririz?

## Kaynaklar

- [Google ML Kit veri açıklaması](https://developers.google.com/ml-kit/android-data-disclosure)
- [Google Play: yeni kişisel hesaplar için test şartı](https://support.google.com/googleplay/android-developer/answer/14151465)
- [VERBİS istisna kararı özeti (Cottgroup)](https://cottgroup.com/tr/blog/kvkk-gdpr/item/verbise-kayit-yukumlulugu-istisnasina-iliskin-uygulama-esaslari-netlestirildi)
- [Open Food Facts gizlilik politikası](https://world.openfoodfacts.org/privacy)
- [KVKK: Veri ihlali bildirimi](https://www.kvkk.gov.tr/Icerik/5362/Veri-Ihlali-Bildirimi)
