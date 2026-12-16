/// Uygulama içi gizlilik (KVKK aydınlatma) ve kullanım koşulları metinleri. Türkçe ve İngilizce;
/// diğer diller İngilizceyi gösterir. Aynı metinler docs/yayin/ altında web sayfası olarak da var.
/// Metin değişirse UygulamaDurumu.onaySurumu artırılmalı (kullanıcı yeniden onaylar).
library;

const _sonGuncelleme = '16.12.2026';
const iletisim = 'alerjapp@outlook.com';

String gizlilikMetni(String dil) => dil == 'tr' ? _gizlilikTr : _gizlilikEn;
String kosullarMetni(String dil) => dil == 'tr' ? _kosullarTr : _kosullarEn;

const _gizlilikTr = '''
Gizlilik Politikası ve KVKK Aydınlatma Metni
Son güncelleme: $_sonGuncelleme

Bu metin, 6698 sayılı Kişisel Verilerin Korunması Kanunu'nun (KVKK) 10. maddesi uyarınca AlerjApp'in kişisel verilerini nasıl işlediğini anlatır.

1. Veri sorumlusu
AlerjApp'i birlikte geliştiren Mert Can Yıldırım ve Enes Küçükşahin. E-posta: $iletisim

2. Hangi veriler, nerede?
• Profilin: isteğe bağlı adın ve seçtiğin alerjenler. Alerji bilgisi KVKK'ya göre özel nitelikli kişisel veridir (sağlık verisi).
• Tarama geçmişin: okuttuğun ürünlerin barkodu ve ürün bilgisi.
• Ayarların ve onay kaydın.
Bunların hepsi YALNIZCA telefonunda, uygulamanın kendi özel alanında saklanır. Sunucumuz yoktur; bu verileri biz göremeyiz, toplamayız, kimseyle paylaşmayız. Android yedeklemesi bu uygulama için kapalıdır.

3. Kamera
Kamera yalnızca barkod okumak için, uygulama açıkken kullanılır. Görüntü kaydedilmez, saklanmaz, hiçbir yere gönderilmez.

4. İnternete ne gider, kime?
• Open Food Facts: Bir ürünü kontrol ettiğinde yalnızca barkod numarası Open Food Facts'e (Fransa merkezli, kâr amacı gütmeyen açık gıda veritabanı) gönderilir ve ürün resmi onun sunucularından yüklenir. Profilin, alerjilerin ve adın hiçbir isteğe eklenmez. Her internet bağlantısında olduğu gibi IP adresin bu sunucularca görülebilir; Open Food Facts'in gizlilik politikası geçerlidir: https://world.openfoodfacts.org/privacy
• Google ML Kit: Barkodu, telefonun içinde çalışan Google ML Kit kütüphanesi okur; kamera görüntüsü Google'a gönderilmez. Ancak bu kütüphane, kendi çalışmasını izlemek için teknik tanılama verilerini (cihaz modeli ve Android sürümü, uygulama sürümü, kişiyi tanımlamaya yönelik olmayan kuruluma özgü bir kimlik, hız ve hata ölçümleri) şifreli olarak Google'a gönderir. Bu veriler alerjilerini, adını ya da okuttuğun ürünü içermez. Ayrıntı: https://developers.google.com/ml-kit/android-data-disclosure
Bu sunucular yurt dışındadır. Bunların dışında reklam, analiz, çökme raporu ya da takip aracı kullanılmaz.

5. Amaç ve hukuki sebep
Verilerin yalnızca okuttuğun ürünlerin alerjenlerini kontrol etmek için işlenir. Alerji bilgin (sağlık verisi) için hukuki sebep, uygulamanın ilk açılışında ayrıca verdiğin açık rızadır (KVKK md. 6). Barkodun Open Food Facts'e gönderilmesi, istediğin kontrolün yapılabilmesi için zorunludur.

6. Saklama süresi
Veriler sen silene kadar telefonunda kalır. Ürün bilgileri bir hafta sonra yenilenir; geçmişte en çok 50 ürün tutulur.

7. Hakların (KVKK md. 11)
Verilerin zaten senin elinde: profilini istediğin an düzenleyebilir, geçmişi silebilir, Ayarlar > Tüm verilerimi sil ile ya da uygulamayı kaldırarak her şeyi silebilirsin. Açık rızanı geri almak için verilerini silmen yeterlidir. Soruların için: $iletisim

8. Çocuklar
AlerjApp 13 yaşından küçük çocuklara yönelik değildir. Çocuğun için kullanıyorsan profili sen oluştur ve sen yönet.

9. Değişiklikler
Bu metin değişirse uygulama yeni metni gösterir ve onayını yeniden ister.
''';

const _gizlilikEn = '''
Privacy Policy
Last updated: $_sonGuncelleme

This notice explains how AlerjApp handles personal data, including under Turkey's Personal Data Protection Law No. 6698 (KVKK).

1. Data controller
Mert Can Yıldırım and Enes Küçükşahin, who develop AlerjApp together. Email: $iletisim

2. What data, and where?
• Your profile: your optional name and the allergens you select. Allergy information is a special category of personal data (health data).
• Your scan history: barcodes and product information of products you scanned.
• Your settings and consent record.
All of this is stored ONLY on your phone, in the app's private storage. We have no server; we cannot see, collect or share this data. Android backup is disabled for this app.

3. Camera
The camera is used only to read barcodes while the app is open. Images are not recorded, stored or sent anywhere.

4. What goes over the internet, and to whom?
• Open Food Facts: When you check a product, only the barcode number is sent to Open Food Facts (a non-profit open food database based in France), and the product photo is loaded from its servers. Your profile, allergies and name are never included in any request. As with any internet connection, your IP address may be visible to these servers; Open Food Facts' privacy policy applies: https://world.openfoodfacts.org/privacy
• Google ML Kit: Barcodes are read on your phone by Google's ML Kit library; camera images are not sent to Google. However, the library sends technical diagnostic data (device model and Android version, app version, a per-installation identifier not intended to identify you, speed and error metrics) to Google over an encrypted connection to monitor its own operation. This data does not include your allergies, your name or the products you scan. Details: https://developers.google.com/ml-kit/android-data-disclosure
These servers are outside Turkey. Apart from this, no advertising, analytics, crash reporting or tracking tools are used.

5. Purpose and legal basis
Your data is processed only to check the products you scan against your allergens. For allergy (health) data the legal basis is the explicit consent you give separately when you first open the app. Sending the barcode to Open Food Facts is necessary to perform the check you ask for.

6. Retention
Data stays on your phone until you delete it. Product information is refreshed after a week; history keeps at most 50 products.

7. Your rights
Your data is already in your hands: edit your profile at any time, clear your history, or delete everything with Settings > Delete all my data or by uninstalling the app. Deleting your data withdraws your consent. Questions: $iletisim

8. Children
AlerjApp is not directed at children under 13. If you use it for your child, create and manage the profile yourself.

9. Changes
If this notice changes, the app will show the new text and ask for your consent again.
''';

const _kosullarTr = '''
Kullanım Koşulları ve Sorumluluk Reddi
Son güncelleme: $_sonGuncelleme

1. AlerjApp tıbbi cihaz değildir
AlerjApp, market ürünlerinin içindekiler bilgisini seçtiğin alerjenlerle karşılaştıran ücretsiz bir yardımcıdır. Tıbbi cihaz, teşhis ya da tedavi aracı değildir; tıbbi tavsiye vermez.

2. Veriler eksik ya da hatalı olabilir
Ürün bilgileri, gönüllülerin oluşturduğu Open Food Facts veritabanından gelir. Bu bilgiler eksik, eski ya da hatalı olabilir; üreticiler tarifleri değiştirebilir; aynı barkodlu ürün farklı ülkelerde farklı içerikte olabilir. Uygulama metni otomatik olarak tarar ve her yazımı tanıyamayabilir.

3. Sonuçların anlamı
Kırmızı: alerjenin bulundu. Turuncu: eser miktar ya da türü belirtilmemiş risk. Sarı: kontrol edilemedi. Yeşil: kayıtlı bilgide alerjenin bulunamadı. Yeşil, ürünün senin için zararsız olduğu anlamına GELMEZ.

4. Her zaman etiketi oku
Ciddi alerjin varsa ya da anafilaksi geçirdiysen her zaman paketteki etiketi oku, şüphedeysen tüketme ve doktorunun önerilerine uy. Acil durumda 112'yi ara.

5. Sorumluluk
Uygulama "olduğu gibi" sunulur. Yürürlükteki mevzuatın izin verdiği ölçüde, uygulamanın kullanımından ya da verilerdeki hatalardan doğan zararlardan geliştiriciler sorumlu tutulamaz.

6. Veri kaynağı ve lisanslar
Ürün verileri © Open Food Facts katkıcıları, Open Database License (ODbL) ile; ürün resimleri Creative Commons BY-SA ile lisanslıdır. Bir hata görürsen ürünü Open Food Facts'te düzeltebilirsin.

7. Değişiklikler
Koşullar değişirse uygulama yeni metni gösterir ve onayını yeniden ister.

8. İletişim
Soruların ve hata bildirimlerin için: $iletisim
''';

const _kosullarEn = '''
Terms of Use and Disclaimer
Last updated: $_sonGuncelleme

1. AlerjApp is not a medical device
AlerjApp is a free helper that compares grocery products' ingredient information with the allergens you select. It is not a medical device, nor a diagnostic or treatment tool, and it does not give medical advice.

2. Data may be incomplete or wrong
Product data comes from Open Food Facts, a database built by volunteers. It may be incomplete, outdated or wrong; manufacturers change recipes; a product with the same barcode may differ between countries. The app scans text automatically and may not recognise every spelling.

3. What the results mean
Red: your allergen was found. Orange: traces or an unspecified risk. Yellow: couldn't check. Green: none of your allergens found in the recorded information. Green does NOT mean the product is harmless for you.

4. Always read the label
If you have a serious allergy or have had anaphylaxis, always read the label on the pack, don't eat it when in doubt, and follow your doctor's advice. In an emergency call your local emergency number.

5. Liability
The app is provided "as is". To the extent permitted by applicable law, the developers are not liable for damages arising from the use of the app or from errors in the data.

6. Data source and licenses
Product data © Open Food Facts contributors, licensed under the Open Database License (ODbL); product images under Creative Commons BY-SA. If you see a mistake, you can fix the product on Open Food Facts.

7. Changes
If these terms change, the app will show the new text and ask for your consent again.

8. Contact
Questions and bug reports: $iletisim
''';
