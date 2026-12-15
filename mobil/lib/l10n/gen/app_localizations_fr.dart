import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class SFr extends S {
  SFr([String locale = 'fr']) : super(locale);

  @override
  String get navTara => 'Scanner';

  @override
  String get navGecmis => 'Historique';

  @override
  String get navProfil => 'Profil';

  @override
  String get navAyarlar => 'Réglages';

  @override
  String get taramaIpucu => 'Placez le code-barres dans le cadre';

  @override
  String get elleGir => 'Saisir le code';

  @override
  String get fener => 'Lampe';

  @override
  String get barkodNumarasi => 'Numéro du code-barres';

  @override
  String get barkodOrnek => 'ex. 8690504012345';

  @override
  String get barkodHatali => 'Code-barres invalide. Vérifiez les chiffres (8, 12 ou 13).';

  @override
  String get kontrolEt => 'Vérifier';

  @override
  String get vazgec => 'Annuler';

  @override
  String get tekrarDene => 'Réessayer';

  @override
  String get baglantiYokBaslik => 'Pas de connexion';

  @override
  String get baglantiYokMetin => 'Impossible d\'obtenir les informations du produit. Vérifiez votre connexion internet et réessayez.';

  @override
  String get kameraIzniYok => 'L\'accès à la caméra n\'a pas été autorisé. Pour scanner, activez la caméra dans Paramètres du téléphone > Applications > AlerjApp > Autorisations. En attendant, vous pouvez saisir le code.';

  @override
  String get kameraAcilamadi => 'Impossible d\'ouvrir la caméra.';

  @override
  String get araniyor => 'Recherche du produit…';

  @override
  String get sonucKirmiziBaslik => 'CONTIENT — NE PAS CONSOMMER';

  @override
  String get sonucKirmiziAlt => 'Au moins un de vos allergènes est présent dans ce produit.';

  @override
  String get sonucTuruncuBaslik => 'ATTENTION — RISQUE';

  @override
  String get sonucTuruncuAlt => 'Peut contenir des traces de votre allergène, ou un allergène non précisé.';

  @override
  String get sonucSariBaslik => 'VÉRIFICATION IMPOSSIBLE';

  @override
  String get sonucSariAlt => 'Informations manquantes ou illisibles. Lisez la liste d\'ingrédients sur l\'emballage.';

  @override
  String get sonucYesilBaslik => 'AUCUN DE VOS ALLERGÈNES TROUVÉ';

  @override
  String get sonucYesilAlt => 'Les informations enregistrées ne mentionnent pas vos allergènes. Vérifiez tout de même l\'emballage.';

  @override
  String get urunYokBaslik => 'PRODUIT INTROUVABLE';

  @override
  String get urunYokAlt => 'Ce code-barres n\'est pas dans la base Open Food Facts. Lisez la liste sur l\'emballage.';

  @override
  String get profilBosAlt => 'Votre profil ne contient aucun allergène. Ajoutez-en dans l\'onglet Profil.';

  @override
  String nedenIcindekilerde(String kanit) {
    return 'Dans les ingrédients : $kanit';
  }

  @override
  String get nedenEtikette => 'Indiqué dans les informations allergènes du produit';

  @override
  String get nedenEserMiktar => 'Peut contenir des traces';

  @override
  String get nedenGenelYemis => 'Contient des fruits à coque non précisés';

  @override
  String nedenGenelYemisKanit(String kanit) {
    return 'Fruits à coque non précisés : $kanit';
  }

  @override
  String get nedenAdindaVar => 'Dans le nom du produit mais pas dans les ingrédients ; la fiche est peut-être incomplète';

  @override
  String get nedenOkunamadi => 'Ingrédients manquants ou illisibles';

  @override
  String get nedenSozlukteYok => 'Introuvable, mais nous ne connaissons pas ce mot dans d\'autres langues';

  @override
  String get nedenEslesmeYok => 'Introuvable';

  @override
  String get durumKirmizi => 'Oui';

  @override
  String get durumTuruncu => 'Risque';

  @override
  String get durumSari => 'Incertain';

  @override
  String get durumYesil => 'Non';

  @override
  String get bulgularBaslik => 'Vos allergènes';

  @override
  String get icindekilerBaslik => 'Ingrédients';

  @override
  String get icindekilerYok => 'Aucune information sur les ingrédients de ce produit.';

  @override
  String get besinBaslik => 'Valeurs nutritionnelles (pour 100 g)';

  @override
  String get besinKalori => 'Énergie';

  @override
  String get besinProtein => 'Protéines';

  @override
  String get besinYag => 'Matières grasses';

  @override
  String get besinDoymus => 'Acides gras saturés';

  @override
  String get besinKarbonhidrat => 'Glucides';

  @override
  String get besinSeker => 'Sucres';

  @override
  String get besinLif => 'Fibres';

  @override
  String get besinTuz => 'Sel';

  @override
  String get eskiVeri => 'Pas d\'internet : une fiche de plus d\'une semaine est affichée.';

  @override
  String get icerikDegisti => 'Les ingrédients de ce produit ont changé depuis votre dernière vérification. La recette a peut-être changé.';

  @override
  String get uyariAlt => 'AlerjApp est une aide, pas un avis médical. Les informations peuvent être incomplètes ou erronées ; lisez toujours l\'étiquette de l\'emballage.';

  @override
  String get veriKaynagi => 'Données : contributeurs d\'Open Food Facts (licence ODbL)';

  @override
  String get offteGor => 'Voir / corriger sur Open Food Facts';

  @override
  String get offeEkle => 'Ajouter à Open Food Facts';

  @override
  String get yeniTarama => 'Nouveau scan';

  @override
  String barkodEtiketi(String barkod) {
    return 'Code-barres : $barkod';
  }

  @override
  String get isimsizUrun => 'Produit sans nom';

  @override
  String get baglantiAcilamadi => 'Impossible d\'ouvrir le lien.';

  @override
  String get gecmisBaslik => 'Scans récents';

  @override
  String get gecmisBos => 'Vous n\'avez encore rien scanné. Scannez un code-barres dans l\'onglet Scanner.';

  @override
  String get gecmisTemizle => 'Effacer l\'historique';

  @override
  String get gecmisTemizleSoru => 'Effacer tout l\'historique de ce téléphone ?';

  @override
  String get sil => 'Supprimer';

  @override
  String get gecmistenSilindi => 'Retiré de l\'historique';

  @override
  String get profilBaslik => 'Mon profil';

  @override
  String get adin => 'Votre prénom (facultatif)';

  @override
  String get alerjenlerin => 'Vos allergènes';

  @override
  String get alerjenSecIpucu => 'Sélectionnez tout ce à quoi vous êtes allergique ou sensible.';

  @override
  String get digerBaslik => 'Autres';

  @override
  String get digerIpucu => 'Absent de la liste ? Saisissez-le : ex. tomate, kiwi';

  @override
  String get digerEkle => 'Ajouter';

  @override
  String bunuMuDemek(String yazilan) {
    return 'Vous avez saisi « $yazilan ». Vouliez-vous dire :';
  }

  @override
  String taninmayan(String yazilan) {
    return 'Nous ne reconnaissons pas « $yazilan ». Vous pouvez l\'ajouter quand même : il sera recherché tel quel et, s\'il est introuvable, le résultat sera jaune.';
  }

  @override
  String get yineDeEkle => 'Ajouter quand même';

  @override
  String get gecersizGirdi => 'Saisissez au moins 2 lettres.';

  @override
  String listedenSecildi(String ad) {
    return '$ad sélectionné dans la liste.';
  }

  @override
  String zatenEkli(String ad) {
    return '$ad est déjà ajouté.';
  }

  @override
  String get kaydet => 'Enregistrer';

  @override
  String get kaydedildi => 'Profil enregistré';

  @override
  String get enAzBir => 'Sélectionnez au moins un allergène.';

  @override
  String get kaldir => 'Retirer';

  @override
  String get ayarDil => 'Langue';

  @override
  String get ayarDilSistem => 'Langue du téléphone';

  @override
  String get ayarTema => 'Apparence';

  @override
  String get temaSistem => 'Comme le téléphone';

  @override
  String get temaAcik => 'Clair';

  @override
  String get temaKoyu => 'Sombre';

  @override
  String get ayarBesin => 'Afficher les valeurs nutritionnelles';

  @override
  String get ayarBesinAlt => 'Calories et nutriments sur l\'écran de résultat';

  @override
  String get ayarTitresim => 'Vibration';

  @override
  String get ayarTitresimAlt => 'Vibrer à la lecture d\'un code-barres';

  @override
  String get ayarGizlilik => 'Politique de confidentialité';

  @override
  String get ayarKosullar => 'Conditions d\'utilisation et avertissement';

  @override
  String get ayarKaynak => 'Source des données : Open Food Facts';

  @override
  String get ayarLisanslar => 'Licences open source';

  @override
  String get ayarHepsiniSil => 'Supprimer toutes mes données';

  @override
  String get hepsiniSilSoru => 'Votre profil, votre historique, vos réglages et vos consentements seront supprimés de ce téléphone. C\'est irréversible.';

  @override
  String ayarSurum(String surum) {
    return 'Version $surum';
  }

  @override
  String get ayarHakkinda => 'À propos';

  @override
  String get ayarVeri => 'Vos données';

  @override
  String get karsilamaBaslik => 'Bienvenue dans AlerjApp';

  @override
  String get karsilamaMetin => 'Scannez le code-barres d\'un produit et nous comparerons ses ingrédients à vos allergènes.';

  @override
  String get karsilamaMadde1 => 'Choisissez vos allergènes une fois. Vos informations restent uniquement sur ce téléphone.';

  @override
  String get karsilamaMadde2 => 'Montrez le code-barres à la caméra.';

  @override
  String get karsilamaMadde3 => 'Rouge : contient. Orange : risque. Jaune : vérification impossible. Vert : aucun de vos allergènes trouvé.';

  @override
  String get onemliBaslik => 'Important';

  @override
  String get onemliMetin => 'AlerjApp n\'est ni un dispositif médical ni un avis médical. Les données proviennent d\'Open Food Facts, une base construite par des bénévoles, et peuvent être incomplètes, anciennes ou erronées. En cas d\'allergie grave, lisez toujours l\'étiquette de l\'emballage et suivez l\'avis de votre médecin.';

  @override
  String get onayKosullar => 'J\'ai lu et j\'accepte les conditions d\'utilisation et l\'avertissement.';

  @override
  String get onayKvkk => 'Je consens explicitement à ce que mes informations d\'allergie (données de santé) soient conservées uniquement sur ce téléphone et utilisées pour vérifier les produits.';

  @override
  String get metniOku => 'Lire';

  @override
  String get devam => 'Continuer';

  @override
  String get basla => 'Commencer';

  @override
  String get onayGerekli => 'Cochez les deux cases pour continuer.';
}
