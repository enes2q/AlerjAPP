import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class STr extends S {
  STr([String locale = 'tr']) : super(locale);

  @override
  String get navTara => 'Tara';

  @override
  String get navGecmis => 'Geçmiş';

  @override
  String get navProfil => 'Profil';

  @override
  String get navAyarlar => 'Ayarlar';

  @override
  String get taramaIpucu => 'Barkodu çerçeveye tut';

  @override
  String get elleGir => 'Elle barkod gir';

  @override
  String get fener => 'Fener';

  @override
  String get barkodNumarasi => 'Barkod numarası';

  @override
  String get barkodOrnek => 'örn: 8690504012345';

  @override
  String get barkodHatali => 'Barkod hatalı. Rakamları kontrol et (8, 12 ya da 13 hane).';

  @override
  String get kontrolEt => 'Kontrol et';

  @override
  String get vazgec => 'Vazgeç';

  @override
  String get tekrarDene => 'Tekrar dene';

  @override
  String get baglantiYokBaslik => 'Bağlantı yok';

  @override
  String get baglantiYokMetin => 'Ürün bilgisi alınamadı. İnternet bağlantını kontrol edip tekrar dene.';

  @override
  String get kameraIzniYok => 'Kamera izni verilmedi. Barkod okumak için telefonun Ayarlar > Uygulamalar > AlerjApp > İzinler bölümünden kamerayı aç. Bu arada barkodu elle de girebilirsin.';

  @override
  String get kameraAcilamadi => 'Kamera açılamadı.';

  @override
  String get araniyor => 'Ürün aranıyor…';

  @override
  String get sonucKirmiziBaslik => 'İÇERİYOR — TÜKETME';

  @override
  String get sonucKirmiziAlt => 'Alerjenlerinden en az biri bu üründe var.';

  @override
  String get sonucTuruncuBaslik => 'DİKKAT — RİSKLİ';

  @override
  String get sonucTuruncuAlt => 'Eser miktarda ya da türü belirtilmeden alerjenin olabilir.';

  @override
  String get sonucSariBaslik => 'KONTROL EDİLEMEDİ';

  @override
  String get sonucSariAlt => 'Bilgi eksik ya da okunamadı. Paketteki içindekiler listesini oku.';

  @override
  String get sonucYesilBaslik => 'ALERJENLERİN BULUNAMADI';

  @override
  String get sonucYesilAlt => 'Kayıtlı bilgide alerjenlerin yok. Yine de paketi kontrol et.';

  @override
  String get urunYokBaslik => 'ÜRÜN BULUNAMADI';

  @override
  String get urunYokAlt => 'Bu barkod Open Food Facts veritabanında yok. Paketteki listeyi oku.';

  @override
  String get profilBosAlt => 'Profilinde alerjen yok. Profil sekmesinden ekle.';

  @override
  String nedenIcindekilerde(String kanit) {
    return 'İçindekilerde: $kanit';
  }

  @override
  String get nedenEtikette => 'Ürünün alerjen bilgisinde var';

  @override
  String get nedenEserMiktar => 'Eser miktarda bulunabilir';

  @override
  String get nedenGenelYemis => 'Sert kabuklu yemiş içeriyor, türü belirtilmemiş';

  @override
  String nedenGenelYemisKanit(String kanit) {
    return 'Türü belirtilmemiş yemiş: $kanit';
  }

  @override
  String get nedenAdindaVar => 'Ürün adında geçiyor ama içindekilerde yok; kayıt eksik olabilir';

  @override
  String get nedenOkunamadi => 'İçindekiler bilgisi eksik ya da okunamadı';

  @override
  String get nedenSozlukteYok => 'Bulunamadı; ama bu kelimenin başka dillerdeki karşılığını bilmiyoruz';

  @override
  String get nedenEslesmeYok => 'Bulunamadı';

  @override
  String get durumKirmizi => 'Var';

  @override
  String get durumTuruncu => 'Risk';

  @override
  String get durumSari => 'Belirsiz';

  @override
  String get durumYesil => 'Yok';

  @override
  String get bulgularBaslik => 'Alerjenlerin';

  @override
  String get icindekilerBaslik => 'İçindekiler';

  @override
  String get icindekilerYok => 'Bu ürün için içindekiler bilgisi yok.';

  @override
  String get besinBaslik => 'Besin değerleri (100 g)';

  @override
  String get besinKalori => 'Enerji';

  @override
  String get besinProtein => 'Protein';

  @override
  String get besinYag => 'Yağ';

  @override
  String get besinDoymus => 'Doymuş yağ';

  @override
  String get besinKarbonhidrat => 'Karbonhidrat';

  @override
  String get besinSeker => 'Şeker';

  @override
  String get besinLif => 'Lif';

  @override
  String get besinTuz => 'Tuz';

  @override
  String get eskiVeri => 'İnternet yok: bu ürünün bir haftadan eski kaydı gösteriliyor.';

  @override
  String get icerikDegisti => 'Bu ürünün içerik bilgisi son baktığından beri değişmiş. Tarif değişmiş olabilir.';

  @override
  String get uyariAlt => 'AlerjApp bir yardımcıdır, tıbbi tavsiye değildir. Bilgi eksik ya da hatalı olabilir; her zaman paketteki etiketi oku.';

  @override
  String get veriKaynagi => 'Veriler: Open Food Facts katkıcıları (ODbL lisansı)';

  @override
  String get offteGor => 'Open Food Facts\'te gör / düzelt';

  @override
  String get offeEkle => 'Open Food Facts\'e ekle';

  @override
  String get yeniTarama => 'Yeni tarama';

  @override
  String barkodEtiketi(String barkod) {
    return 'Barkod: $barkod';
  }

  @override
  String get isimsizUrun => 'İsimsiz ürün';

  @override
  String get baglantiAcilamadi => 'Bağlantı açılamadı.';

  @override
  String get gecmisBaslik => 'Son taramalar';

  @override
  String get gecmisBos => 'Henüz ürün taramadın. Tara sekmesinden barkod okut.';

  @override
  String get gecmisTemizle => 'Geçmişi temizle';

  @override
  String get gecmisTemizleSoru => 'Tüm tarama geçmişi bu telefondan silinsin mi?';

  @override
  String get sil => 'Sil';

  @override
  String get gecmistenSilindi => 'Geçmişten silindi';

  @override
  String get profilBaslik => 'Profilim';

  @override
  String get adin => 'Adın (isteğe bağlı)';

  @override
  String get alerjenlerin => 'Alerjenlerin';

  @override
  String get alerjenSecIpucu => 'Alerjin ya da hassasiyetin olan her şeyi seç.';

  @override
  String get digerBaslik => 'Diğer';

  @override
  String get digerIpucu => 'Listede yoksa yaz: ör. domates, kivi';

  @override
  String get digerEkle => 'Ekle';

  @override
  String bunuMuDemek(String yazilan) {
    return '\"$yazilan\" yazdın. Şunu mu demek istedin?';
  }

  @override
  String taninmayan(String yazilan) {
    return '\"$yazilan\" kelimesini tanımıyoruz. Yine de ekleyebilirsin: ürünlerde aynen aranır, bulunamazsa sonuç sarı olur.';
  }

  @override
  String get yineDeEkle => 'Yine de ekle';

  @override
  String get gecersizGirdi => 'En az 2 harf yaz.';

  @override
  String listedenSecildi(String ad) {
    return '$ad listeden seçildi.';
  }

  @override
  String zatenEkli(String ad) {
    return '$ad zaten ekli.';
  }

  @override
  String get kaydet => 'Kaydet';

  @override
  String get kaydedildi => 'Profil kaydedildi';

  @override
  String get enAzBir => 'En az bir alerjen seç.';

  @override
  String get kaldir => 'Kaldır';

  @override
  String get ayarDil => 'Dil';

  @override
  String get ayarDilSistem => 'Telefonun dili';

  @override
  String get ayarTema => 'Görünüm';

  @override
  String get temaSistem => 'Telefona göre';

  @override
  String get temaAcik => 'Açık';

  @override
  String get temaKoyu => 'Koyu';

  @override
  String get ayarBesin => 'Besin değerlerini göster';

  @override
  String get ayarBesinAlt => 'Sonuç ekranında kalori ve besin değerleri';

  @override
  String get ayarTitresim => 'Titreşim';

  @override
  String get ayarTitresimAlt => 'Barkod okununca telefon titrer';

  @override
  String get ayarGizlilik => 'Gizlilik ve KVKK aydınlatma metni';

  @override
  String get ayarKosullar => 'Kullanım koşulları ve sorumluluk reddi';

  @override
  String get ayarKaynak => 'Veri kaynağı: Open Food Facts';

  @override
  String get ayarLisanslar => 'Açık kaynak lisansları';

  @override
  String get ayarHepsiniSil => 'Tüm verilerimi sil';

  @override
  String get hepsiniSilSoru => 'Profilin, geçmişin, ayarların ve onayların bu telefondan silinecek. Geri alınamaz.';

  @override
  String ayarSurum(String surum) {
    return 'Sürüm $surum';
  }

  @override
  String get ayarHakkinda => 'Hakkında';

  @override
  String get ayarVeri => 'Verilerin';

  @override
  String get karsilamaBaslik => 'AlerjApp\'e hoş geldin';

  @override
  String get karsilamaMetin => 'Market ürününün barkodunu okut; içindekiler listesini senin alerjenlerinle karşılaştıralım.';

  @override
  String get karsilamaMadde1 => 'Alerjenlerini bir kez seç. Bilgilerin yalnızca bu telefonda kalır.';

  @override
  String get karsilamaMadde2 => 'Barkodu kameraya göster.';

  @override
  String get karsilamaMadde3 => 'Kırmızı: içeriyor. Turuncu: risk. Sarı: kontrol edilemedi. Yeşil: alerjenlerin bulunamadı.';

  @override
  String get onemliBaslik => 'Önemli';

  @override
  String get onemliMetin => 'AlerjApp tıbbi bir cihaz ya da tıbbi tavsiye değildir. Ürün bilgileri gönüllülerin girdiği Open Food Facts veritabanından gelir; eksik, eski ya da hatalı olabilir. Ciddi alerjin varsa her zaman paketteki etiketi oku ve doktorunun önerilerine uy.';

  @override
  String get onayKosullar => 'Kullanım koşullarını ve sorumluluk reddini okudum, kabul ediyorum.';

  @override
  String get onayKvkk => 'Alerji bilgilerimin (sağlık verisi) yalnızca bu telefonda saklanmasına ve ürünleri kontrol etmek için kullanılmasına açık rıza veriyorum.';

  @override
  String get metniOku => 'Metni oku';

  @override
  String get devam => 'Devam';

  @override
  String get basla => 'Başla';

  @override
  String get onayGerekli => 'Devam etmek için iki kutuyu da işaretle.';
}
