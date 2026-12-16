# Veri ihlali planı

> **Ben hukukçu değilim.** Bu plan, bir ihlal olduğunda neyi hangi sırayla yapacağınızı yazar.
> Bildirimin gerekip gerekmediğine avukatla birlikte karar verin. Ama karar beklerken süreyi
> kaçırmayın: Kurul'un 2019/10 sayılı kararına göre süre, ihlali **öğrendiğiniz andan** başlar ve
> en geç **72 saattir**.

Veri sorumluları: Mert Can Yıldırım ve Enes Küçükşahin. Ortak adres: `alerjapp@outlook.com`.

## Bu uygulamada ihlal nereden gelebilir?

Profil ve alerjiler yalnızca kullanıcının telefonunda duruyor; geliştiricinin sunucusu yok. Bu
yüzden en olası yollar bizim hesaplarımız ve anahtarımız:

| Ne olur | Sonucu |
|---|---|
| Play Console ya da Google hesabı ele geçirilir | Biri zararlı bir sürüm yayınlayıp telefondaki profili dışarı gönderebilir |
| Yükleme anahtarı (`.jks`) ve şifresi çalınır | Aynı risk; anahtarla Play'e sürüm yüklenebilir |
| GitHub hesabı ya da depo ele geçirilir | Koda zararlı bir değişiklik sızar, sonraki sürüme girer |
| `alerjapp@outlook.com` ele geçirilir | Kullanıcıların bize yazdıkları okunur; hesap şifreleri sıfırlanabilir |
| Bir kütüphanede güvenlik açığı çıkar | Telefondaki veri başka bir uygulamaya açılabilir |
| Open Food Facts ya da Google tarafında ihlal olur | Bizim kontrolümüzde değil; onların duyurusunu takip edin |

## Şimdiden yapılacaklar (bir kez)

- [ ] Google (Play Console), GitHub ve `alerjapp@outlook.com` hesaplarında **iki adımlı doğrulama**
      açık olsun. İkinizde de.
- [ ] Play Console'da **Play Uygulama İmzalama** açık olsun. Yükleme anahtarı çalınırsa Google
      destekten sıfırlatılabilir.
- [ ] Yükleme anahtarının (`.jks`) ve `key.properties` dosyasının birer yedeği iki ayrı yerde dursun:
      örneğin şifreli bir USB bellek ve bir şifre yöneticisi. Hiçbiri git'e, buluta açık klasöre ya
      da sohbete girmesin.
- [ ] GitHub deposunda **Dependabot uyarıları** ve **gizli anahtar taraması (secret scanning)** açık
      olsun (Settings → Code security).
- [ ] Play Console ve GitHub e-posta bildirimleri ikinizin de gördüğü bir adrese gelsin.
- [ ] Birbirinizin telefon numarası kayıtlı olsun. **Numaraları bu dosyaya yazmayın**, depo herkese açık.

## Bir şey fark ettiğinizde

**Hemen (ilk saat)**
1. Fark eden diğerini arar. Mesaj atıp beklemeyin.
2. Aşağıdaki **olay kaydını** açın ve ilk satıra ihlali öğrendiğiniz tarih ve saati yazın.
   72 saat buradan sayılır.

**İlk 24 saat: durdurun**
3. Etkilenen hesabın şifresini değiştirin, açık oturumları kapatın, iki adımlı doğrulamayı yeniden kurun.
4. Zararlı bir sürüm söz konusuysa Play Console'da yayını durdurun (Halt rollout).
5. Anahtar çalındıysa Play Console'dan yükleme anahtarının sıfırlanmasını isteyin.
6. GitHub'da yetkisiz değişiklikleri geri alın, erişim anahtarlarını (token) iptal edin.
7. Kanıtları silmeyin: ekran görüntüsü, e-posta, log. Olay kaydına ekleyin.

**72 saat dolmadan: değerlendirin ve bildirin**
8. Hangi veri etkilendi, kaç kişi, hangi tarihten beri? Bilmediğiniz yere "bilinmiyor" yazın.
9. Kişisel veri etkilendiyse ya da emin değilseniz Kurul'a bildirin. Form ve yöntem için:
   [KVKK: Veri ihlali bildirimi](https://www.kvkk.gov.tr/Icerik/5362/Veri-Ihlali-Bildirimi).
   Formdaki soruların çoğunun cevabı olay kaydında olur.
10. 72 saat geçtiyse yine bildirin ve gecikmenin nedenini yazın.

**Sonra: kullanıcılara haber verin**
11. Kullanıcıların e-posta adresi elimizde yok. Haber verme yolları: düzeltilmiş bir sürüm
    yayınlayıp "Yenilikler" notuna yazmak, mağaza açıklamasına bir uyarı eklemek ve GitHub'daki
    README'ye yazmak. Ne olduğunu, hangi verinin etkilendiğini, kullanıcının ne yapması gerektiğini
    (güncelle, gerekirse "Tüm verilerimi sil") ve `alerjapp@outlook.com` adresini yazın.

**Kapanış**
12. Nedeni bulun ve düzeltin. Olay kaydını ve yazışmaları saklayın. Bu planı gerekiyorsa güncelleyin.

## Olay kaydı (her olay için kopyalayın)

Kaydı depoya değil, ikinizin erişebildiği özel bir yere (ör. paylaşılan bir not) yazın.

| Alan | Değer |
|---|---|
| İhlali öğrendiğimiz tarih ve saat | |
| Kim fark etti, nasıl | |
| Ne oldu (kısaca) | |
| Etkilenen hesaplar ve sistemler | |
| Etkilenen veri ve yaklaşık kişi sayısı | |
| İhlalin başladığı tarih (biliniyorsa) | |
| Alınan önlemler ve saatleri | |
| Kurul'a bildirim tarihi ve saati | |
| Kullanıcılara duyuru tarihi ve yolu | |
| Kök neden ve kalıcı düzeltme | |
