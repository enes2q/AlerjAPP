import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SEn extends S {
  SEn([String locale = 'en']) : super(locale);

  @override
  String get navTara => 'Scan';

  @override
  String get navGecmis => 'History';

  @override
  String get navProfil => 'Profile';

  @override
  String get navAyarlar => 'Settings';

  @override
  String get taramaIpucu => 'Hold the barcode inside the frame';

  @override
  String get elleGir => 'Enter barcode';

  @override
  String get fener => 'Flashlight';

  @override
  String get barkodNumarasi => 'Barcode number';

  @override
  String get barkodOrnek => 'e.g. 8690504012345';

  @override
  String get barkodHatali => 'Invalid barcode. Check the digits (8, 12 or 13 digits).';

  @override
  String get kontrolEt => 'Check';

  @override
  String get vazgec => 'Cancel';

  @override
  String get tekrarDene => 'Try again';

  @override
  String get baglantiYokBaslik => 'No connection';

  @override
  String get baglantiYokMetin => 'Couldn\'t get product information. Check your internet connection and try again.';

  @override
  String get kameraIzniYok => 'Camera permission was not granted. To scan barcodes, enable the camera in your phone\'s Settings > Apps > AlerjApp > Permissions. Meanwhile you can type the barcode.';

  @override
  String get kameraAcilamadi => 'Couldn\'t open the camera.';

  @override
  String get araniyor => 'Looking up product…';

  @override
  String get sonucKirmiziBaslik => 'CONTAINS — DO NOT EAT';

  @override
  String get sonucKirmiziAlt => 'At least one of your allergens is in this product.';

  @override
  String get sonucTuruncuBaslik => 'CAUTION — RISK';

  @override
  String get sonucTuruncuAlt => 'May contain traces of your allergen, or an unspecified one.';

  @override
  String get sonucSariBaslik => 'COULDN\'T CHECK';

  @override
  String get sonucSariAlt => 'Information is missing or unreadable. Read the ingredient list on the pack.';

  @override
  String get sonucYesilBaslik => 'NONE OF YOUR ALLERGENS FOUND';

  @override
  String get sonucYesilAlt => 'The recorded information doesn\'t list your allergens. Still, check the pack.';

  @override
  String get urunYokBaslik => 'PRODUCT NOT FOUND';

  @override
  String get urunYokAlt => 'This barcode isn\'t in the Open Food Facts database. Read the list on the pack.';

  @override
  String get profilBosAlt => 'Your profile has no allergens. Add them in the Profile tab.';

  @override
  String nedenIcindekilerde(String kanit) {
    return 'In ingredients: $kanit';
  }

  @override
  String get nedenEtikette => 'Listed in the product\'s allergen info';

  @override
  String get nedenEserMiktar => 'May contain traces';

  @override
  String get nedenGenelYemis => 'Contains tree nuts, type not specified';

  @override
  String nedenGenelYemisKanit(String kanit) {
    return 'Unspecified nuts: $kanit';
  }

  @override
  String get nedenAdindaVar => 'In the product name but not in the ingredients; the record may be incomplete';

  @override
  String get nedenOkunamadi => 'Ingredient information is missing or unreadable';

  @override
  String get nedenSozlukteYok => 'Not found, but we don\'t know this word in other languages';

  @override
  String get nedenEslesmeYok => 'Not found';

  @override
  String get durumKirmizi => 'Yes';

  @override
  String get durumTuruncu => 'Risk';

  @override
  String get durumSari => 'Unclear';

  @override
  String get durumYesil => 'No';

  @override
  String get bulgularBaslik => 'Your allergens';

  @override
  String get icindekilerBaslik => 'Ingredients';

  @override
  String get icindekilerYok => 'No ingredient information for this product.';

  @override
  String get besinBaslik => 'Nutrition facts (per 100 g)';

  @override
  String get besinKalori => 'Energy';

  @override
  String get besinProtein => 'Protein';

  @override
  String get besinYag => 'Fat';

  @override
  String get besinDoymus => 'Saturated fat';

  @override
  String get besinKarbonhidrat => 'Carbohydrates';

  @override
  String get besinSeker => 'Sugars';

  @override
  String get besinLif => 'Fiber';

  @override
  String get besinTuz => 'Salt';

  @override
  String get eskiVeri => 'No internet: showing a record of this product that is over a week old.';

  @override
  String get icerikDegisti => 'This product\'s ingredient info changed since you last checked. The recipe may have changed.';

  @override
  String get uyariAlt => 'AlerjApp is a helper, not medical advice. Information may be incomplete or wrong; always read the label on the pack.';

  @override
  String get veriKaynagi => 'Data: Open Food Facts contributors (ODbL license)';

  @override
  String get offteGor => 'View / fix on Open Food Facts';

  @override
  String get offeEkle => 'Add to Open Food Facts';

  @override
  String get yeniTarama => 'New scan';

  @override
  String barkodEtiketi(String barkod) {
    return 'Barcode: $barkod';
  }

  @override
  String get isimsizUrun => 'Unnamed product';

  @override
  String get baglantiAcilamadi => 'Couldn\'t open the link.';

  @override
  String get gecmisBaslik => 'Recent scans';

  @override
  String get gecmisBos => 'You haven\'t scanned anything yet. Scan a barcode in the Scan tab.';

  @override
  String get gecmisTemizle => 'Clear history';

  @override
  String get gecmisTemizleSoru => 'Delete all scan history from this phone?';

  @override
  String get sil => 'Delete';

  @override
  String get gecmistenSilindi => 'Removed from history';

  @override
  String get profilBaslik => 'My profile';

  @override
  String get adin => 'Your name (optional)';

  @override
  String get alerjenlerin => 'Your allergens';

  @override
  String get alerjenSecIpucu => 'Select everything you\'re allergic or sensitive to.';

  @override
  String get digerBaslik => 'Other';

  @override
  String get digerIpucu => 'Not in the list? Type it: e.g. tomato, kiwi';

  @override
  String get digerEkle => 'Add';

  @override
  String bunuMuDemek(String yazilan) {
    return 'You typed \"$yazilan\". Did you mean:';
  }

  @override
  String taninmayan(String yazilan) {
    return 'We don\'t recognize \"$yazilan\". You can still add it: it will be searched exactly as typed, and if it isn\'t found the result is yellow.';
  }

  @override
  String get yineDeEkle => 'Add anyway';

  @override
  String get gecersizGirdi => 'Type at least 2 letters.';

  @override
  String listedenSecildi(String ad) {
    return '$ad selected from the list.';
  }

  @override
  String zatenEkli(String ad) {
    return '$ad is already added.';
  }

  @override
  String get kaydet => 'Save';

  @override
  String get kaydedildi => 'Profile saved';

  @override
  String get enAzBir => 'Select at least one allergen.';

  @override
  String get kaldir => 'Remove';

  @override
  String get ayarDil => 'Language';

  @override
  String get ayarDilSistem => 'Phone language';

  @override
  String get ayarTema => 'Appearance';

  @override
  String get temaSistem => 'Follow phone';

  @override
  String get temaAcik => 'Light';

  @override
  String get temaKoyu => 'Dark';

  @override
  String get ayarBesin => 'Show nutrition facts';

  @override
  String get ayarBesinAlt => 'Calories and nutrients on the result screen';

  @override
  String get ayarTitresim => 'Vibration';

  @override
  String get ayarTitresimAlt => 'Vibrate when a barcode is read';

  @override
  String get ayarGizlilik => 'Privacy policy';

  @override
  String get ayarKosullar => 'Terms of use and disclaimer';

  @override
  String get ayarKaynak => 'Data source: Open Food Facts';

  @override
  String get ayarLisanslar => 'Open source licenses';

  @override
  String get ayarHepsiniSil => 'Delete all my data';

  @override
  String get hepsiniSilSoru => 'Your profile, history, settings and consents will be deleted from this phone. This can\'t be undone.';

  @override
  String ayarSurum(String surum) {
    return 'Version $surum';
  }

  @override
  String get ayarHakkinda => 'About';

  @override
  String get ayarVeri => 'Your data';

  @override
  String get karsilamaBaslik => 'Welcome to AlerjApp';

  @override
  String get karsilamaMetin => 'Scan a grocery product\'s barcode and we\'ll compare its ingredients with your allergens.';

  @override
  String get karsilamaMadde1 => 'Select your allergens once. Your information stays on this phone only.';

  @override
  String get karsilamaMadde2 => 'Show the barcode to the camera.';

  @override
  String get karsilamaMadde3 => 'Red: contains. Orange: risk. Yellow: couldn\'t check. Green: none of your allergens found.';

  @override
  String get onemliBaslik => 'Important';

  @override
  String get onemliMetin => 'AlerjApp is not a medical device or medical advice. Product data comes from the volunteer-built Open Food Facts database and may be incomplete, outdated or wrong. If you have a serious allergy, always read the label on the pack and follow your doctor\'s advice.';

  @override
  String get onayKosullar => 'I have read and accept the terms of use and disclaimer.';

  @override
  String get onayKvkk => 'I explicitly consent to my allergy information (health data) being stored only on this phone and used to check products.';

  @override
  String get metniOku => 'Read';

  @override
  String get devam => 'Continue';

  @override
  String get basla => 'Start';

  @override
  String get onayGerekli => 'Tick both boxes to continue.';
}
