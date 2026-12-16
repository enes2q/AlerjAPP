import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class SDe extends S {
  SDe([String locale = 'de']) : super(locale);

  @override
  String get navTara => 'Scannen';

  @override
  String get navGecmis => 'Verlauf';

  @override
  String get navProfil => 'Profil';

  @override
  String get navAyarlar => 'Einstellungen';

  @override
  String get taramaIpucu => 'Barcode in den Rahmen halten';

  @override
  String get elleGir => 'Barcode eingeben';

  @override
  String get fener => 'Taschenlampe';

  @override
  String get barkodNumarasi => 'Barcode-Nummer';

  @override
  String get barkodOrnek => 'z. B. 8690504012345';

  @override
  String get barkodHatali => 'Ungültiger Barcode. Prüfe die Ziffern (8, 12 oder 13).';

  @override
  String get kontrolEt => 'Prüfen';

  @override
  String get vazgec => 'Abbrechen';

  @override
  String get tekrarDene => 'Erneut versuchen';

  @override
  String get baglantiYokBaslik => 'Keine Verbindung';

  @override
  String get baglantiYokMetin => 'Produktinformationen konnten nicht geladen werden. Prüfe deine Internetverbindung und versuche es erneut.';

  @override
  String get kameraIzniYok => 'Kamerazugriff wurde nicht erlaubt. Zum Scannen in den Telefoneinstellungen > Apps > AlerjApp > Berechtigungen die Kamera aktivieren. Bis dahin kannst du den Barcode eintippen.';

  @override
  String get kameraAcilamadi => 'Kamera konnte nicht geöffnet werden.';

  @override
  String get araniyor => 'Produkt wird gesucht…';

  @override
  String get sonucKirmiziBaslik => 'ENTHALTEN — NICHT ESSEN';

  @override
  String get sonucKirmiziAlt => 'Mindestens eines deiner Allergene ist in diesem Produkt.';

  @override
  String get sonucTuruncuBaslik => 'VORSICHT — RISIKO';

  @override
  String get sonucTuruncuAlt => 'Kann Spuren deines Allergens oder ein nicht näher bezeichnetes enthalten.';

  @override
  String get sonucSariBaslik => 'PRÜFUNG NICHT MÖGLICH';

  @override
  String get sonucSariAlt => 'Angaben fehlen oder sind nicht lesbar. Lies die Zutatenliste auf der Packung.';

  @override
  String get sonucYesilBaslik => 'KEINE DEINER ALLERGENE GEFUNDEN';

  @override
  String get sonucYesilAlt => 'Die gespeicherten Angaben nennen deine Allergene nicht. Prüfe trotzdem die Packung.';

  @override
  String get urunYokBaslik => 'PRODUKT NICHT GEFUNDEN';

  @override
  String get urunYokAlt => 'Dieser Barcode ist nicht in der Datenbank von Open Food Facts. Lies die Liste auf der Packung.';

  @override
  String get profilBosAlt => 'Dein Profil enthält keine Allergene. Füge sie im Tab Profil hinzu.';

  @override
  String nedenIcindekilerde(String kanit) {
    return 'In den Zutaten: $kanit';
  }

  @override
  String get nedenEtikette => 'In den Allergenangaben des Produkts';

  @override
  String get nedenEserMiktar => 'Kann Spuren enthalten';

  @override
  String get nedenGenelYemis => 'Enthält Schalenfrüchte, Art nicht angegeben';

  @override
  String nedenGenelYemisKanit(String kanit) {
    return 'Nicht näher bezeichnete Nüsse: $kanit';
  }

  @override
  String get nedenAdindaVar => 'Im Produktnamen, aber nicht in den Zutaten; der Eintrag ist evtl. unvollständig';

  @override
  String get nedenOkunamadi => 'Zutatenangaben fehlen oder sind nicht lesbar';

  @override
  String get nedenSozlukteYok => 'Nicht gefunden, aber wir kennen dieses Wort in anderen Sprachen nicht';

  @override
  String get nedenEslesmeYok => 'Nicht gefunden';

  @override
  String get durumKirmizi => 'Ja';

  @override
  String get durumTuruncu => 'Risiko';

  @override
  String get durumSari => 'Unklar';

  @override
  String get durumYesil => 'Nein';

  @override
  String get bulgularBaslik => 'Deine Allergene';

  @override
  String get icindekilerBaslik => 'Zutaten';

  @override
  String get icindekilerYok => 'Keine Zutatenangaben für dieses Produkt.';

  @override
  String get besinBaslik => 'Nährwerte (pro 100 g)';

  @override
  String get besinKalori => 'Energie';

  @override
  String get besinProtein => 'Eiweiß';

  @override
  String get besinYag => 'Fett';

  @override
  String get besinDoymus => 'Gesättigte Fettsäuren';

  @override
  String get besinKarbonhidrat => 'Kohlenhydrate';

  @override
  String get besinSeker => 'Zucker';

  @override
  String get besinLif => 'Ballaststoffe';

  @override
  String get besinTuz => 'Salz';

  @override
  String get eskiVeri => 'Kein Internet: Ein über eine Woche alter Eintrag dieses Produkts wird angezeigt.';

  @override
  String get icerikDegisti => 'Die Zutatenangaben haben sich seit deiner letzten Prüfung geändert. Vielleicht wurde das Rezept geändert.';

  @override
  String get uyariAlt => 'AlerjApp ist eine Hilfe, kein medizinischer Rat. Angaben können unvollständig oder falsch sein; lies immer das Etikett auf der Packung.';

  @override
  String get veriKaynagi => 'Daten: Mitwirkende von Open Food Facts (ODbL-Lizenz)';

  @override
  String get offteGor => 'Auf Open Food Facts ansehen / korrigieren';

  @override
  String get offeEkle => 'Zu Open Food Facts hinzufügen';

  @override
  String get yeniTarama => 'Neuer Scan';

  @override
  String barkodEtiketi(String barkod) {
    return 'Barcode: $barkod';
  }

  @override
  String get isimsizUrun => 'Unbenanntes Produkt';

  @override
  String get baglantiAcilamadi => 'Link konnte nicht geöffnet werden.';

  @override
  String get gecmisBaslik => 'Letzte Scans';

  @override
  String get gecmisBos => 'Du hast noch nichts gescannt. Scanne einen Barcode im Tab Scannen.';

  @override
  String get gecmisTemizle => 'Verlauf löschen';

  @override
  String get gecmisTemizleSoru => 'Den gesamten Scan-Verlauf von diesem Telefon löschen?';

  @override
  String get sil => 'Löschen';

  @override
  String get gecmistenSilindi => 'Aus dem Verlauf entfernt';

  @override
  String get profilBaslik => 'Mein Profil';

  @override
  String get adin => 'Dein Name (optional)';

  @override
  String get alerjenlerin => 'Deine Allergene';

  @override
  String get alerjenSecIpucu => 'Wähle alles, worauf du allergisch oder empfindlich reagierst.';

  @override
  String get digerBaslik => 'Sonstige';

  @override
  String get digerIpucu => 'Nicht in der Liste? Eintippen: z. B. Tomate, Kiwi';

  @override
  String get digerEkle => 'Hinzufügen';

  @override
  String bunuMuDemek(String yazilan) {
    return 'Du hast \"$yazilan\" eingegeben. Meintest du:';
  }

  @override
  String taninmayan(String yazilan) {
    return 'Wir kennen \"$yazilan\" nicht. Du kannst es trotzdem hinzufügen: Es wird genau so gesucht; wird es nicht gefunden, ist das Ergebnis gelb.';
  }

  @override
  String get yineDeEkle => 'Trotzdem hinzufügen';

  @override
  String get gecersizGirdi => 'Gib mindestens 2 Buchstaben ein.';

  @override
  String listedenSecildi(String ad) {
    return '$ad aus der Liste ausgewählt.';
  }

  @override
  String zatenEkli(String ad) {
    return '$ad ist bereits hinzugefügt.';
  }

  @override
  String get kaydet => 'Speichern';

  @override
  String get kaydedildi => 'Profil gespeichert';

  @override
  String get enAzBir => 'Wähle mindestens ein Allergen.';

  @override
  String get kaldir => 'Entfernen';

  @override
  String get ayarDil => 'Sprache';

  @override
  String get ayarDilSistem => 'Telefonsprache';

  @override
  String get ayarTema => 'Darstellung';

  @override
  String get temaSistem => 'Wie Telefon';

  @override
  String get temaAcik => 'Hell';

  @override
  String get temaKoyu => 'Dunkel';

  @override
  String get ayarBesin => 'Nährwerte anzeigen';

  @override
  String get ayarBesinAlt => 'Kalorien und Nährstoffe auf dem Ergebnisbildschirm';

  @override
  String get ayarTitresim => 'Vibration';

  @override
  String get ayarTitresimAlt => 'Vibrieren, wenn ein Barcode gelesen wird';

  @override
  String get ayarGizlilik => 'Datenschutzerklärung';

  @override
  String get ayarKosullar => 'Nutzungsbedingungen und Haftungsausschluss';

  @override
  String get ayarKaynak => 'Datenquelle: Open Food Facts';

  @override
  String get ayarLisanslar => 'Open-Source-Lizenzen';

  @override
  String get ayarHepsiniSil => 'Alle meine Daten löschen';

  @override
  String get hepsiniSilSoru => 'Profil, Verlauf, Einstellungen und Einwilligungen werden von diesem Telefon gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String ayarSurum(String surum) {
    return 'Version $surum';
  }

  @override
  String get ayarHakkinda => 'Über';

  @override
  String get ayarVeri => 'Deine Daten';

  @override
  String get karsilamaBaslik => 'Willkommen bei AlerjApp';

  @override
  String get karsilamaMetin => 'Scanne den Barcode eines Produkts, und wir vergleichen die Zutaten mit deinen Allergenen.';

  @override
  String get karsilamaMadde1 => 'Wähle deine Allergene einmal aus. Deine Angaben bleiben nur auf diesem Telefon.';

  @override
  String get karsilamaMadde2 => 'Halte den Barcode vor die Kamera.';

  @override
  String get karsilamaMadde3 => 'Rot: enthalten. Orange: Risiko. Gelb: Prüfung nicht möglich. Grün: keine deiner Allergene gefunden.';

  @override
  String get onemliBaslik => 'Wichtig';

  @override
  String get onemliMetin => 'AlerjApp ist kein Medizinprodukt und kein medizinischer Rat. Die Produktdaten stammen aus der von Freiwilligen erstellten Datenbank Open Food Facts und können unvollständig, veraltet oder falsch sein. Bei einer schweren Allergie lies immer das Etikett auf der Packung und folge dem Rat deiner Ärztin oder deines Arztes.';

  @override
  String get onayKosullar => 'Ich habe die Nutzungsbedingungen und den Haftungsausschluss gelesen und akzeptiere sie.';

  @override
  String get onayKvkk => 'Ich willige ausdrücklich ein, dass meine Allergieangaben (Gesundheitsdaten) nur auf diesem Telefon gespeichert und zur Prüfung von Produkten verwendet werden.';

  @override
  String get metniOku => 'Lesen';

  @override
  String get devam => 'Weiter';

  @override
  String get basla => 'Los geht\'s';

  @override
  String get onayGerekli => 'Setze beide Häkchen, um fortzufahren.';
}
