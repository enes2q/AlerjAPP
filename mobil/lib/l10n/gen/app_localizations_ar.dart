import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class SAr extends S {
  SAr([String locale = 'ar']) : super(locale);

  @override
  String get navTara => 'مسح';

  @override
  String get navGecmis => 'السجل';

  @override
  String get navProfil => 'الملف الشخصي';

  @override
  String get navAyarlar => 'الإعدادات';

  @override
  String get taramaIpucu => 'ضع الباركود داخل الإطار';

  @override
  String get elleGir => 'إدخال الباركود يدويًا';

  @override
  String get fener => 'المصباح';

  @override
  String get barkodNumarasi => 'رقم الباركود';

  @override
  String get barkodOrnek => 'مثال: 8690504012345';

  @override
  String get barkodHatali => 'الباركود غير صحيح. تحقق من الأرقام (8 أو 12 أو 13 رقمًا).';

  @override
  String get kontrolEt => 'تحقق';

  @override
  String get vazgec => 'إلغاء';

  @override
  String get tekrarDene => 'حاول مرة أخرى';

  @override
  String get baglantiYokBaslik => 'لا يوجد اتصال';

  @override
  String get baglantiYokMetin => 'تعذر الحصول على معلومات المنتج. تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get kameraIzniYok => 'لم يتم منح إذن الكاميرا. لمسح الباركود، فعّل الكاميرا من إعدادات الهاتف > التطبيقات > AlerjApp > الأذونات. ويمكنك إدخال الباركود يدويًا في الأثناء.';

  @override
  String get kameraAcilamadi => 'تعذر فتح الكاميرا.';

  @override
  String get araniyor => 'جارٍ البحث عن المنتج…';

  @override
  String get sonucKirmiziBaslik => 'يحتوي — لا تتناوله';

  @override
  String get sonucKirmiziAlt => 'يوجد في هذا المنتج واحد على الأقل من مسببات الحساسية لديك.';

  @override
  String get sonucTuruncuBaslik => 'انتبه — يوجد خطر';

  @override
  String get sonucTuruncuAlt => 'قد يحتوي على آثار من مسبب الحساسية لديك أو على نوع غير محدد.';

  @override
  String get sonucSariBaslik => 'تعذر التحقق';

  @override
  String get sonucSariAlt => 'المعلومات ناقصة أو غير مقروءة. اقرأ قائمة المكونات على العبوة.';

  @override
  String get sonucYesilBaslik => 'لم يُعثر على مسببات الحساسية لديك';

  @override
  String get sonucYesilAlt => 'المعلومات المسجلة لا تذكر مسببات الحساسية لديك. مع ذلك، تحقق من العبوة.';

  @override
  String get urunYokBaslik => 'المنتج غير موجود';

  @override
  String get urunYokAlt => 'هذا الباركود غير موجود في قاعدة بيانات Open Food Facts. اقرأ القائمة على العبوة.';

  @override
  String get profilBosAlt => 'لا توجد مسببات حساسية في ملفك. أضفها من تبويب الملف الشخصي.';

  @override
  String nedenIcindekilerde(String kanit) {
    return 'في المكونات: $kanit';
  }

  @override
  String get nedenEtikette => 'مذكور في معلومات الحساسية للمنتج';

  @override
  String get nedenEserMiktar => 'قد يحتوي على آثار';

  @override
  String get nedenGenelYemis => 'يحتوي على مكسرات غير محددة النوع';

  @override
  String nedenGenelYemisKanit(String kanit) {
    return 'مكسرات غير محددة: $kanit';
  }

  @override
  String get nedenAdindaVar => 'مذكور في اسم المنتج وليس في المكونات؛ قد يكون السجل ناقصًا';

  @override
  String get nedenOkunamadi => 'معلومات المكونات ناقصة أو غير مقروءة';

  @override
  String get nedenSozlukteYok => 'لم يُعثر عليه، لكننا لا نعرف هذه الكلمة بلغات أخرى';

  @override
  String get nedenEslesmeYok => 'لم يُعثر عليه';

  @override
  String get durumKirmizi => 'موجود';

  @override
  String get durumTuruncu => 'خطر';

  @override
  String get durumSari => 'غير واضح';

  @override
  String get durumYesil => 'غير موجود';

  @override
  String get bulgularBaslik => 'مسببات الحساسية لديك';

  @override
  String get icindekilerBaslik => 'المكونات';

  @override
  String get icindekilerYok => 'لا توجد معلومات عن مكونات هذا المنتج.';

  @override
  String get besinBaslik => 'القيم الغذائية (لكل 100 غ)';

  @override
  String get besinKalori => 'الطاقة';

  @override
  String get besinProtein => 'البروتين';

  @override
  String get besinYag => 'الدهون';

  @override
  String get besinDoymus => 'الدهون المشبعة';

  @override
  String get besinKarbonhidrat => 'الكربوهيدرات';

  @override
  String get besinSeker => 'السكريات';

  @override
  String get besinLif => 'الألياف';

  @override
  String get besinTuz => 'الملح';

  @override
  String get eskiVeri => 'لا يوجد إنترنت: يُعرض سجل لهذا المنتج عمره أكثر من أسبوع.';

  @override
  String get icerikDegisti => 'تغيرت معلومات مكونات هذا المنتج منذ آخر مرة فحصته. ربما تغيرت الوصفة.';

  @override
  String get uyariAlt => 'AlerjApp أداة مساعدة وليست نصيحة طبية. قد تكون المعلومات ناقصة أو خاطئة؛ اقرأ دائمًا الملصق على العبوة.';

  @override
  String get veriKaynagi => 'البيانات: المساهمون في Open Food Facts (ترخيص ODbL)';

  @override
  String get offteGor => 'عرض / تصحيح في Open Food Facts';

  @override
  String get offeEkle => 'أضف إلى Open Food Facts';

  @override
  String get yeniTarama => 'مسح جديد';

  @override
  String barkodEtiketi(String barkod) {
    return 'الباركود: $barkod';
  }

  @override
  String get isimsizUrun => 'منتج بلا اسم';

  @override
  String get baglantiAcilamadi => 'تعذر فتح الرابط.';

  @override
  String get gecmisBaslik => 'آخر عمليات المسح';

  @override
  String get gecmisBos => 'لم تمسح أي منتج بعد. امسح باركودًا من تبويب المسح.';

  @override
  String get gecmisTemizle => 'مسح السجل';

  @override
  String get gecmisTemizleSoru => 'هل تريد حذف كل سجل المسح من هذا الهاتف؟';

  @override
  String get sil => 'حذف';

  @override
  String get gecmistenSilindi => 'حُذف من السجل';

  @override
  String get profilBaslik => 'ملفي';

  @override
  String get adin => 'اسمك (اختياري)';

  @override
  String get alerjenlerin => 'مسببات الحساسية لديك';

  @override
  String get alerjenSecIpucu => 'اختر كل ما لديك حساسية أو تحسس منه.';

  @override
  String get digerBaslik => 'أخرى';

  @override
  String get digerIpucu => 'غير موجود في القائمة؟ اكتبه: مثل طماطم، كيوي';

  @override
  String get digerEkle => 'إضافة';

  @override
  String bunuMuDemek(String yazilan) {
    return 'كتبت \"$yazilan\". هل تقصد:';
  }

  @override
  String taninmayan(String yazilan) {
    return 'لا نعرف الكلمة \"$yazilan\". يمكنك إضافتها رغم ذلك: سيُبحث عنها كما هي، وإن لم توجد تكون النتيجة صفراء.';
  }

  @override
  String get yineDeEkle => 'أضف رغم ذلك';

  @override
  String get gecersizGirdi => 'اكتب حرفين على الأقل.';

  @override
  String listedenSecildi(String ad) {
    return 'تم اختيار $ad من القائمة.';
  }

  @override
  String zatenEkli(String ad) {
    return '$ad مضاف بالفعل.';
  }

  @override
  String get kaydet => 'حفظ';

  @override
  String get kaydedildi => 'تم حفظ الملف الشخصي';

  @override
  String get enAzBir => 'اختر مسبب حساسية واحدًا على الأقل.';

  @override
  String get kaldir => 'إزالة';

  @override
  String get ayarDil => 'اللغة';

  @override
  String get ayarDilSistem => 'لغة الهاتف';

  @override
  String get ayarTema => 'المظهر';

  @override
  String get temaSistem => 'حسب الهاتف';

  @override
  String get temaAcik => 'فاتح';

  @override
  String get temaKoyu => 'داكن';

  @override
  String get ayarBesin => 'إظهار القيم الغذائية';

  @override
  String get ayarBesinAlt => 'السعرات والعناصر الغذائية في شاشة النتيجة';

  @override
  String get ayarTitresim => 'الاهتزاز';

  @override
  String get ayarTitresimAlt => 'يهتز الهاتف عند قراءة الباركود';

  @override
  String get ayarGizlilik => 'سياسة الخصوصية';

  @override
  String get ayarKosullar => 'شروط الاستخدام وإخلاء المسؤولية';

  @override
  String get ayarKaynak => 'مصدر البيانات: Open Food Facts';

  @override
  String get ayarLisanslar => 'تراخيص المصادر المفتوحة';

  @override
  String get ayarHepsiniSil => 'حذف كل بياناتي';

  @override
  String get hepsiniSilSoru => 'سيُحذف ملفك الشخصي وسجلك وإعداداتك وموافقاتك من هذا الهاتف. لا يمكن التراجع عن ذلك.';

  @override
  String ayarSurum(String surum) {
    return 'الإصدار $surum';
  }

  @override
  String get ayarHakkinda => 'حول التطبيق';

  @override
  String get ayarVeri => 'بياناتك';

  @override
  String get karsilamaBaslik => 'مرحبًا بك في AlerjApp';

  @override
  String get karsilamaMetin => 'امسح باركود منتج البقالة وسنقارن مكوناته بمسببات الحساسية لديك.';

  @override
  String get karsilamaMadde1 => 'اختر مسببات الحساسية مرة واحدة. تبقى معلوماتك على هذا الهاتف فقط.';

  @override
  String get karsilamaMadde2 => 'وجّه الكاميرا نحو الباركود.';

  @override
  String get karsilamaMadde3 => 'أحمر: يحتوي. برتقالي: خطر. أصفر: تعذر التحقق. أخضر: لم يُعثر على مسببات الحساسية لديك.';

  @override
  String get onemliBaslik => 'مهم';

  @override
  String get onemliMetin => 'AlerjApp ليس جهازًا طبيًا ولا نصيحة طبية. تأتي بيانات المنتجات من قاعدة بيانات Open Food Facts التي يبنيها متطوعون، وقد تكون ناقصة أو قديمة أو خاطئة. إن كانت لديك حساسية شديدة فاقرأ دائمًا الملصق على العبوة واتبع نصيحة طبيبك.';

  @override
  String get onayKosullar => 'قرأت شروط الاستخدام وإخلاء المسؤولية وأوافق عليها.';

  @override
  String get onayKvkk => 'أوافق صراحةً على حفظ معلومات الحساسية لدي (بيانات صحية) على هذا الهاتف فقط واستخدامها لفحص المنتجات.';

  @override
  String get metniOku => 'اقرأ';

  @override
  String get devam => 'متابعة';

  @override
  String get basla => 'ابدأ';

  @override
  String get onayGerekli => 'ضع علامة في المربعين للمتابعة.';
}
