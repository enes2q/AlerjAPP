import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('tr')
  ];

  /// No description provided for @navTara.
  ///
  /// In tr, this message translates to:
  /// **'Tara'**
  String get navTara;

  /// No description provided for @navGecmis.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get navGecmis;

  /// No description provided for @navProfil.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get navProfil;

  /// No description provided for @navAyarlar.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get navAyarlar;

  /// No description provided for @taramaIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Barkodu çerçeveye tut'**
  String get taramaIpucu;

  /// No description provided for @elleGir.
  ///
  /// In tr, this message translates to:
  /// **'Elle barkod gir'**
  String get elleGir;

  /// No description provided for @fener.
  ///
  /// In tr, this message translates to:
  /// **'Fener'**
  String get fener;

  /// No description provided for @barkodNumarasi.
  ///
  /// In tr, this message translates to:
  /// **'Barkod numarası'**
  String get barkodNumarasi;

  /// No description provided for @barkodOrnek.
  ///
  /// In tr, this message translates to:
  /// **'örn: 8690504012345'**
  String get barkodOrnek;

  /// No description provided for @barkodHatali.
  ///
  /// In tr, this message translates to:
  /// **'Barkod hatalı. Rakamları kontrol et (8, 12 ya da 13 hane).'**
  String get barkodHatali;

  /// No description provided for @kontrolEt.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol et'**
  String get kontrolEt;

  /// No description provided for @vazgec.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get vazgec;

  /// No description provided for @tekrarDene.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get tekrarDene;

  /// No description provided for @baglantiYokBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı yok'**
  String get baglantiYokBaslik;

  /// No description provided for @baglantiYokMetin.
  ///
  /// In tr, this message translates to:
  /// **'Ürün bilgisi alınamadı. İnternet bağlantını kontrol edip tekrar dene.'**
  String get baglantiYokMetin;

  /// No description provided for @kameraIzniYok.
  ///
  /// In tr, this message translates to:
  /// **'Kamera izni verilmedi. Barkod okumak için telefonun Ayarlar > Uygulamalar > AlerjApp > İzinler bölümünden kamerayı aç. Bu arada barkodu elle de girebilirsin.'**
  String get kameraIzniYok;

  /// No description provided for @kameraAcilamadi.
  ///
  /// In tr, this message translates to:
  /// **'Kamera açılamadı.'**
  String get kameraAcilamadi;

  /// No description provided for @araniyor.
  ///
  /// In tr, this message translates to:
  /// **'Ürün aranıyor…'**
  String get araniyor;

  /// No description provided for @sonucKirmiziBaslik.
  ///
  /// In tr, this message translates to:
  /// **'İÇERİYOR — TÜKETME'**
  String get sonucKirmiziBaslik;

  /// No description provided for @sonucKirmiziAlt.
  ///
  /// In tr, this message translates to:
  /// **'Alerjenlerinden en az biri bu üründe var.'**
  String get sonucKirmiziAlt;

  /// No description provided for @sonucTuruncuBaslik.
  ///
  /// In tr, this message translates to:
  /// **'DİKKAT — RİSKLİ'**
  String get sonucTuruncuBaslik;

  /// No description provided for @sonucTuruncuAlt.
  ///
  /// In tr, this message translates to:
  /// **'Eser miktarda ya da türü belirtilmeden alerjenin olabilir.'**
  String get sonucTuruncuAlt;

  /// No description provided for @sonucSariBaslik.
  ///
  /// In tr, this message translates to:
  /// **'KONTROL EDİLEMEDİ'**
  String get sonucSariBaslik;

  /// No description provided for @sonucSariAlt.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi eksik ya da okunamadı. Paketteki içindekiler listesini oku.'**
  String get sonucSariAlt;

  /// No description provided for @sonucYesilBaslik.
  ///
  /// In tr, this message translates to:
  /// **'ALERJENLERİN BULUNAMADI'**
  String get sonucYesilBaslik;

  /// No description provided for @sonucYesilAlt.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı bilgide alerjenlerin yok. Yine de paketi kontrol et.'**
  String get sonucYesilAlt;

  /// No description provided for @urunYokBaslik.
  ///
  /// In tr, this message translates to:
  /// **'ÜRÜN BULUNAMADI'**
  String get urunYokBaslik;

  /// No description provided for @urunYokAlt.
  ///
  /// In tr, this message translates to:
  /// **'Bu barkod Open Food Facts veritabanında yok. Paketteki listeyi oku.'**
  String get urunYokAlt;

  /// No description provided for @profilBosAlt.
  ///
  /// In tr, this message translates to:
  /// **'Profilinde alerjen yok. Profil sekmesinden ekle.'**
  String get profilBosAlt;

  /// No description provided for @nedenIcindekilerde.
  ///
  /// In tr, this message translates to:
  /// **'İçindekilerde: {kanit}'**
  String nedenIcindekilerde(String kanit);

  /// No description provided for @nedenEtikette.
  ///
  /// In tr, this message translates to:
  /// **'Ürünün alerjen bilgisinde var'**
  String get nedenEtikette;

  /// No description provided for @nedenEserMiktar.
  ///
  /// In tr, this message translates to:
  /// **'Eser miktarda bulunabilir'**
  String get nedenEserMiktar;

  /// No description provided for @nedenGenelYemis.
  ///
  /// In tr, this message translates to:
  /// **'Sert kabuklu yemiş içeriyor, türü belirtilmemiş'**
  String get nedenGenelYemis;

  /// No description provided for @nedenGenelYemisKanit.
  ///
  /// In tr, this message translates to:
  /// **'Türü belirtilmemiş yemiş: {kanit}'**
  String nedenGenelYemisKanit(String kanit);

  /// No description provided for @nedenAdindaVar.
  ///
  /// In tr, this message translates to:
  /// **'Ürün adında geçiyor ama içindekilerde yok; kayıt eksik olabilir'**
  String get nedenAdindaVar;

  /// No description provided for @nedenOkunamadi.
  ///
  /// In tr, this message translates to:
  /// **'İçindekiler bilgisi eksik ya da okunamadı'**
  String get nedenOkunamadi;

  /// No description provided for @nedenSozlukteYok.
  ///
  /// In tr, this message translates to:
  /// **'Bulunamadı; ama bu kelimenin başka dillerdeki karşılığını bilmiyoruz'**
  String get nedenSozlukteYok;

  /// No description provided for @nedenEslesmeYok.
  ///
  /// In tr, this message translates to:
  /// **'Bulunamadı'**
  String get nedenEslesmeYok;

  /// No description provided for @durumKirmizi.
  ///
  /// In tr, this message translates to:
  /// **'Var'**
  String get durumKirmizi;

  /// No description provided for @durumTuruncu.
  ///
  /// In tr, this message translates to:
  /// **'Risk'**
  String get durumTuruncu;

  /// No description provided for @durumSari.
  ///
  /// In tr, this message translates to:
  /// **'Belirsiz'**
  String get durumSari;

  /// No description provided for @durumYesil.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get durumYesil;

  /// No description provided for @bulgularBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Alerjenlerin'**
  String get bulgularBaslik;

  /// No description provided for @icindekilerBaslik.
  ///
  /// In tr, this message translates to:
  /// **'İçindekiler'**
  String get icindekilerBaslik;

  /// No description provided for @icindekilerYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu ürün için içindekiler bilgisi yok.'**
  String get icindekilerYok;

  /// No description provided for @besinBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Besin değerleri (100 g)'**
  String get besinBaslik;

  /// No description provided for @besinKalori.
  ///
  /// In tr, this message translates to:
  /// **'Enerji'**
  String get besinKalori;

  /// No description provided for @besinProtein.
  ///
  /// In tr, this message translates to:
  /// **'Protein'**
  String get besinProtein;

  /// No description provided for @besinYag.
  ///
  /// In tr, this message translates to:
  /// **'Yağ'**
  String get besinYag;

  /// No description provided for @besinDoymus.
  ///
  /// In tr, this message translates to:
  /// **'Doymuş yağ'**
  String get besinDoymus;

  /// No description provided for @besinKarbonhidrat.
  ///
  /// In tr, this message translates to:
  /// **'Karbonhidrat'**
  String get besinKarbonhidrat;

  /// No description provided for @besinSeker.
  ///
  /// In tr, this message translates to:
  /// **'Şeker'**
  String get besinSeker;

  /// No description provided for @besinLif.
  ///
  /// In tr, this message translates to:
  /// **'Lif'**
  String get besinLif;

  /// No description provided for @besinTuz.
  ///
  /// In tr, this message translates to:
  /// **'Tuz'**
  String get besinTuz;

  /// No description provided for @eskiVeri.
  ///
  /// In tr, this message translates to:
  /// **'İnternet yok: bu ürünün bir haftadan eski kaydı gösteriliyor.'**
  String get eskiVeri;

  /// No description provided for @icerikDegisti.
  ///
  /// In tr, this message translates to:
  /// **'Bu ürünün içerik bilgisi son baktığından beri değişmiş. Tarif değişmiş olabilir.'**
  String get icerikDegisti;

  /// No description provided for @uyariAlt.
  ///
  /// In tr, this message translates to:
  /// **'AlerjApp bir yardımcıdır, tıbbi tavsiye değildir. Bilgi eksik ya da hatalı olabilir; her zaman paketteki etiketi oku.'**
  String get uyariAlt;

  /// No description provided for @veriKaynagi.
  ///
  /// In tr, this message translates to:
  /// **'Veriler: Open Food Facts katkıcıları (ODbL lisansı)'**
  String get veriKaynagi;

  /// No description provided for @offteGor.
  ///
  /// In tr, this message translates to:
  /// **'Open Food Facts\'te gör / düzelt'**
  String get offteGor;

  /// No description provided for @offeEkle.
  ///
  /// In tr, this message translates to:
  /// **'Open Food Facts\'e ekle'**
  String get offeEkle;

  /// No description provided for @yeniTarama.
  ///
  /// In tr, this message translates to:
  /// **'Yeni tarama'**
  String get yeniTarama;

  /// No description provided for @barkodEtiketi.
  ///
  /// In tr, this message translates to:
  /// **'Barkod: {barkod}'**
  String barkodEtiketi(String barkod);

  /// No description provided for @isimsizUrun.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz ürün'**
  String get isimsizUrun;

  /// No description provided for @baglantiAcilamadi.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı açılamadı.'**
  String get baglantiAcilamadi;

  /// No description provided for @gecmisBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Son taramalar'**
  String get gecmisBaslik;

  /// No description provided for @gecmisBos.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ürün taramadın. Tara sekmesinden barkod okut.'**
  String get gecmisBos;

  /// No description provided for @gecmisTemizle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişi temizle'**
  String get gecmisTemizle;

  /// No description provided for @gecmisTemizleSoru.
  ///
  /// In tr, this message translates to:
  /// **'Tüm tarama geçmişi bu telefondan silinsin mi?'**
  String get gecmisTemizleSoru;

  /// No description provided for @sil.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get sil;

  /// No description provided for @gecmistenSilindi.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişten silindi'**
  String get gecmistenSilindi;

  /// No description provided for @profilBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Profilim'**
  String get profilBaslik;

  /// No description provided for @adin.
  ///
  /// In tr, this message translates to:
  /// **'Adın (isteğe bağlı)'**
  String get adin;

  /// No description provided for @alerjenlerin.
  ///
  /// In tr, this message translates to:
  /// **'Alerjenlerin'**
  String get alerjenlerin;

  /// No description provided for @alerjenSecIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Alerjin ya da hassasiyetin olan her şeyi seç.'**
  String get alerjenSecIpucu;

  /// No description provided for @digerBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get digerBaslik;

  /// No description provided for @digerIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Listede yoksa yaz: ör. domates, kivi'**
  String get digerIpucu;

  /// No description provided for @digerEkle.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get digerEkle;

  /// No description provided for @bunuMuDemek.
  ///
  /// In tr, this message translates to:
  /// **'\"{yazilan}\" yazdın. Şunu mu demek istedin?'**
  String bunuMuDemek(String yazilan);

  /// No description provided for @taninmayan.
  ///
  /// In tr, this message translates to:
  /// **'\"{yazilan}\" kelimesini tanımıyoruz. Yine de ekleyebilirsin: ürünlerde aynen aranır, bulunamazsa sonuç sarı olur.'**
  String taninmayan(String yazilan);

  /// No description provided for @yineDeEkle.
  ///
  /// In tr, this message translates to:
  /// **'Yine de ekle'**
  String get yineDeEkle;

  /// No description provided for @gecersizGirdi.
  ///
  /// In tr, this message translates to:
  /// **'En az 2 harf yaz.'**
  String get gecersizGirdi;

  /// No description provided for @listedenSecildi.
  ///
  /// In tr, this message translates to:
  /// **'{ad} listeden seçildi.'**
  String listedenSecildi(String ad);

  /// No description provided for @zatenEkli.
  ///
  /// In tr, this message translates to:
  /// **'{ad} zaten ekli.'**
  String zatenEkli(String ad);

  /// No description provided for @kaydet.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get kaydet;

  /// No description provided for @kaydedildi.
  ///
  /// In tr, this message translates to:
  /// **'Profil kaydedildi'**
  String get kaydedildi;

  /// No description provided for @enAzBir.
  ///
  /// In tr, this message translates to:
  /// **'En az bir alerjen seç.'**
  String get enAzBir;

  /// No description provided for @kaldir.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get kaldir;

  /// No description provided for @ayarDil.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get ayarDil;

  /// No description provided for @ayarDilSistem.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun dili'**
  String get ayarDilSistem;

  /// No description provided for @ayarTema.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get ayarTema;

  /// No description provided for @temaSistem.
  ///
  /// In tr, this message translates to:
  /// **'Telefona göre'**
  String get temaSistem;

  /// No description provided for @temaAcik.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get temaAcik;

  /// No description provided for @temaKoyu.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get temaKoyu;

  /// No description provided for @ayarBesin.
  ///
  /// In tr, this message translates to:
  /// **'Besin değerlerini göster'**
  String get ayarBesin;

  /// No description provided for @ayarBesinAlt.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç ekranında kalori ve besin değerleri'**
  String get ayarBesinAlt;

  /// No description provided for @ayarTitresim.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get ayarTitresim;

  /// No description provided for @ayarTitresimAlt.
  ///
  /// In tr, this message translates to:
  /// **'Barkod okununca telefon titrer'**
  String get ayarTitresimAlt;

  /// No description provided for @ayarGizlilik.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik ve KVKK aydınlatma metni'**
  String get ayarGizlilik;

  /// No description provided for @ayarKosullar.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım koşulları ve sorumluluk reddi'**
  String get ayarKosullar;

  /// No description provided for @ayarKaynak.
  ///
  /// In tr, this message translates to:
  /// **'Veri kaynağı: Open Food Facts'**
  String get ayarKaynak;

  /// No description provided for @ayarLisanslar.
  ///
  /// In tr, this message translates to:
  /// **'Açık kaynak lisansları'**
  String get ayarLisanslar;

  /// No description provided for @ayarHepsiniSil.
  ///
  /// In tr, this message translates to:
  /// **'Tüm verilerimi sil'**
  String get ayarHepsiniSil;

  /// No description provided for @hepsiniSilSoru.
  ///
  /// In tr, this message translates to:
  /// **'Profilin, geçmişin, ayarların ve onayların bu telefondan silinecek. Geri alınamaz.'**
  String get hepsiniSilSoru;

  /// No description provided for @ayarSurum.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {surum}'**
  String ayarSurum(String surum);

  /// No description provided for @ayarHakkinda.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get ayarHakkinda;

  /// No description provided for @ayarVeri.
  ///
  /// In tr, this message translates to:
  /// **'Verilerin'**
  String get ayarVeri;

  /// No description provided for @karsilamaBaslik.
  ///
  /// In tr, this message translates to:
  /// **'AlerjApp\'e hoş geldin'**
  String get karsilamaBaslik;

  /// No description provided for @karsilamaMetin.
  ///
  /// In tr, this message translates to:
  /// **'Market ürününün barkodunu okut; içindekiler listesini senin alerjenlerinle karşılaştıralım.'**
  String get karsilamaMetin;

  /// No description provided for @karsilamaMadde1.
  ///
  /// In tr, this message translates to:
  /// **'Alerjenlerini bir kez seç. Bilgilerin yalnızca bu telefonda kalır.'**
  String get karsilamaMadde1;

  /// No description provided for @karsilamaMadde2.
  ///
  /// In tr, this message translates to:
  /// **'Barkodu kameraya göster.'**
  String get karsilamaMadde2;

  /// No description provided for @karsilamaMadde3.
  ///
  /// In tr, this message translates to:
  /// **'Kırmızı: içeriyor. Turuncu: risk. Sarı: kontrol edilemedi. Yeşil: alerjenlerin bulunamadı.'**
  String get karsilamaMadde3;

  /// No description provided for @onemliBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Önemli'**
  String get onemliBaslik;

  /// No description provided for @onemliMetin.
  ///
  /// In tr, this message translates to:
  /// **'AlerjApp tıbbi bir cihaz ya da tıbbi tavsiye değildir. Ürün bilgileri gönüllülerin girdiği Open Food Facts veritabanından gelir; eksik, eski ya da hatalı olabilir. Ciddi alerjin varsa her zaman paketteki etiketi oku ve doktorunun önerilerine uy.'**
  String get onemliMetin;

  /// No description provided for @onayKosullar.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım koşullarını ve sorumluluk reddini okudum, kabul ediyorum.'**
  String get onayKosullar;

  /// No description provided for @onayKvkk.
  ///
  /// In tr, this message translates to:
  /// **'Alerji bilgilerimin (sağlık verisi) yalnızca bu telefonda saklanmasına ve ürünleri kontrol etmek için kullanılmasına açık rıza veriyorum.'**
  String get onayKvkk;

  /// No description provided for @metniOku.
  ///
  /// In tr, this message translates to:
  /// **'Metni oku'**
  String get metniOku;

  /// No description provided for @devam.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get devam;

  /// No description provided for @basla.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get basla;

  /// No description provided for @onayGerekli.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için iki kutuyu da işaretle.'**
  String get onayGerekli;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'de', 'en', 'es', 'fr', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return SAr();
    case 'de': return SDe();
    case 'en': return SEn();
    case 'es': return SEs();
    case 'fr': return SFr();
    case 'tr': return STr();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
