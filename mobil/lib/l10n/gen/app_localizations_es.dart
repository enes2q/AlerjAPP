import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class SEs extends S {
  SEs([String locale = 'es']) : super(locale);

  @override
  String get navTara => 'Escanear';

  @override
  String get navGecmis => 'Historial';

  @override
  String get navProfil => 'Perfil';

  @override
  String get navAyarlar => 'Ajustes';

  @override
  String get taramaIpucu => 'Coloca el código de barras dentro del marco';

  @override
  String get elleGir => 'Introducir código';

  @override
  String get fener => 'Linterna';

  @override
  String get barkodNumarasi => 'Número del código de barras';

  @override
  String get barkodOrnek => 'p. ej. 8690504012345';

  @override
  String get barkodHatali => 'Código no válido. Revisa los dígitos (8, 12 o 13).';

  @override
  String get kontrolEt => 'Comprobar';

  @override
  String get vazgec => 'Cancelar';

  @override
  String get tekrarDene => 'Reintentar';

  @override
  String get baglantiYokBaslik => 'Sin conexión';

  @override
  String get baglantiYokMetin => 'No se pudo obtener la información del producto. Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get kameraIzniYok => 'No se concedió el permiso de cámara. Para escanear, actívalo en Ajustes del teléfono > Aplicaciones > AlerjApp > Permisos. Mientras tanto puedes escribir el código.';

  @override
  String get kameraAcilamadi => 'No se pudo abrir la cámara.';

  @override
  String get araniyor => 'Buscando el producto…';

  @override
  String get sonucKirmiziBaslik => 'CONTIENE — NO CONSUMIR';

  @override
  String get sonucKirmiziAlt => 'Al menos uno de tus alérgenos está en este producto.';

  @override
  String get sonucTuruncuBaslik => 'CUIDADO — RIESGO';

  @override
  String get sonucTuruncuAlt => 'Puede contener trazas de tu alérgeno o uno no especificado.';

  @override
  String get sonucSariBaslik => 'NO SE PUDO COMPROBAR';

  @override
  String get sonucSariAlt => 'Falta información o no se puede leer. Lee la lista de ingredientes del envase.';

  @override
  String get sonucYesilBaslik => 'NO SE ENCONTRARON TUS ALÉRGENOS';

  @override
  String get sonucYesilAlt => 'La información registrada no incluye tus alérgenos. Aun así, revisa el envase.';

  @override
  String get urunYokBaslik => 'PRODUCTO NO ENCONTRADO';

  @override
  String get urunYokAlt => 'Este código no está en la base de datos de Open Food Facts. Lee la lista del envase.';

  @override
  String get profilBosAlt => 'Tu perfil no tiene alérgenos. Añádelos en la pestaña Perfil.';

  @override
  String nedenIcindekilerde(String kanit) {
    return 'En los ingredientes: $kanit';
  }

  @override
  String get nedenEtikette => 'Indicado en la información de alérgenos';

  @override
  String get nedenEserMiktar => 'Puede contener trazas';

  @override
  String get nedenGenelYemis => 'Contiene frutos de cáscara sin especificar';

  @override
  String nedenGenelYemisKanit(String kanit) {
    return 'Frutos de cáscara sin especificar: $kanit';
  }

  @override
  String get nedenAdindaVar => 'Aparece en el nombre pero no en los ingredientes; el registro puede estar incompleto';

  @override
  String get nedenOkunamadi => 'La información de ingredientes falta o no se puede leer';

  @override
  String get nedenSozlukteYok => 'No encontrado, pero no conocemos esta palabra en otros idiomas';

  @override
  String get nedenEslesmeYok => 'No encontrado';

  @override
  String get durumKirmizi => 'Sí';

  @override
  String get durumTuruncu => 'Riesgo';

  @override
  String get durumSari => 'Dudoso';

  @override
  String get durumYesil => 'No';

  @override
  String get bulgularBaslik => 'Tus alérgenos';

  @override
  String get icindekilerBaslik => 'Ingredientes';

  @override
  String get icindekilerYok => 'No hay información de ingredientes para este producto.';

  @override
  String get besinBaslik => 'Información nutricional (por 100 g)';

  @override
  String get besinKalori => 'Energía';

  @override
  String get besinProtein => 'Proteínas';

  @override
  String get besinYag => 'Grasas';

  @override
  String get besinDoymus => 'Grasas saturadas';

  @override
  String get besinKarbonhidrat => 'Hidratos de carbono';

  @override
  String get besinSeker => 'Azúcares';

  @override
  String get besinLif => 'Fibra';

  @override
  String get besinTuz => 'Sal';

  @override
  String get eskiVeri => 'Sin internet: se muestra un registro de este producto de hace más de una semana.';

  @override
  String get icerikDegisti => 'La información de ingredientes cambió desde tu última consulta. Puede que la receta haya cambiado.';

  @override
  String get uyariAlt => 'AlerjApp es una ayuda, no un consejo médico. La información puede estar incompleta o ser incorrecta; lee siempre la etiqueta del envase.';

  @override
  String get veriKaynagi => 'Datos: colaboradores de Open Food Facts (licencia ODbL)';

  @override
  String get offteGor => 'Ver / corregir en Open Food Facts';

  @override
  String get offeEkle => 'Añadir a Open Food Facts';

  @override
  String get yeniTarama => 'Nuevo escaneo';

  @override
  String barkodEtiketi(String barkod) {
    return 'Código: $barkod';
  }

  @override
  String get isimsizUrun => 'Producto sin nombre';

  @override
  String get baglantiAcilamadi => 'No se pudo abrir el enlace.';

  @override
  String get gecmisBaslik => 'Escaneos recientes';

  @override
  String get gecmisBos => 'Aún no has escaneado nada. Escanea un código en la pestaña Escanear.';

  @override
  String get gecmisTemizle => 'Borrar historial';

  @override
  String get gecmisTemizleSoru => '¿Borrar todo el historial de este teléfono?';

  @override
  String get sil => 'Borrar';

  @override
  String get gecmistenSilindi => 'Eliminado del historial';

  @override
  String get profilBaslik => 'Mi perfil';

  @override
  String get adin => 'Tu nombre (opcional)';

  @override
  String get alerjenlerin => 'Tus alérgenos';

  @override
  String get alerjenSecIpucu => 'Selecciona todo aquello a lo que tengas alergia o intolerancia.';

  @override
  String get digerBaslik => 'Otros';

  @override
  String get digerIpucu => '¿No está en la lista? Escríbelo: p. ej. tomate, kiwi';

  @override
  String get digerEkle => 'Añadir';

  @override
  String bunuMuDemek(String yazilan) {
    return 'Escribiste \"$yazilan\". ¿Quisiste decir:';
  }

  @override
  String taninmayan(String yazilan) {
    return 'No reconocemos \"$yazilan\". Puedes añadirlo igualmente: se buscará tal cual y, si no aparece, el resultado será amarillo.';
  }

  @override
  String get yineDeEkle => 'Añadir igualmente';

  @override
  String get gecersizGirdi => 'Escribe al menos 2 letras.';

  @override
  String listedenSecildi(String ad) {
    return '$ad seleccionado de la lista.';
  }

  @override
  String zatenEkli(String ad) {
    return '$ad ya está añadido.';
  }

  @override
  String get kaydet => 'Guardar';

  @override
  String get kaydedildi => 'Perfil guardado';

  @override
  String get enAzBir => 'Selecciona al menos un alérgeno.';

  @override
  String get kaldir => 'Quitar';

  @override
  String get ayarDil => 'Idioma';

  @override
  String get ayarDilSistem => 'Idioma del teléfono';

  @override
  String get ayarTema => 'Apariencia';

  @override
  String get temaSistem => 'Según el teléfono';

  @override
  String get temaAcik => 'Claro';

  @override
  String get temaKoyu => 'Oscuro';

  @override
  String get ayarBesin => 'Mostrar información nutricional';

  @override
  String get ayarBesinAlt => 'Calorías y nutrientes en la pantalla de resultado';

  @override
  String get ayarTitresim => 'Vibración';

  @override
  String get ayarTitresimAlt => 'Vibrar al leer un código';

  @override
  String get ayarGizlilik => 'Política de privacidad';

  @override
  String get ayarKosullar => 'Condiciones de uso y exención de responsabilidad';

  @override
  String get ayarKaynak => 'Fuente de datos: Open Food Facts';

  @override
  String get ayarLisanslar => 'Licencias de código abierto';

  @override
  String get ayarHepsiniSil => 'Borrar todos mis datos';

  @override
  String get hepsiniSilSoru => 'Se borrarán de este teléfono tu perfil, historial, ajustes y consentimientos. No se puede deshacer.';

  @override
  String ayarSurum(String surum) {
    return 'Versión $surum';
  }

  @override
  String get ayarHakkinda => 'Acerca de';

  @override
  String get ayarVeri => 'Tus datos';

  @override
  String get karsilamaBaslik => 'Bienvenido a AlerjApp';

  @override
  String get karsilamaMetin => 'Escanea el código de un producto y compararemos sus ingredientes con tus alérgenos.';

  @override
  String get karsilamaMadde1 => 'Elige tus alérgenos una vez. Tu información se queda solo en este teléfono.';

  @override
  String get karsilamaMadde2 => 'Muestra el código de barras a la cámara.';

  @override
  String get karsilamaMadde3 => 'Rojo: contiene. Naranja: riesgo. Amarillo: no se pudo comprobar. Verde: no se encontraron tus alérgenos.';

  @override
  String get onemliBaslik => 'Importante';

  @override
  String get onemliMetin => 'AlerjApp no es un dispositivo médico ni un consejo médico. Los datos proceden de Open Food Facts, una base de datos creada por voluntarios, y pueden estar incompletos, desactualizados o ser erróneos. Si tienes una alergia grave, lee siempre la etiqueta del envase y sigue las indicaciones de tu médico.';

  @override
  String get onayKosullar => 'He leído y acepto las condiciones de uso y la exención de responsabilidad.';

  @override
  String get onayKvkk => 'Doy mi consentimiento explícito para que mi información de alergias (datos de salud) se guarde solo en este teléfono y se use para comprobar productos.';

  @override
  String get metniOku => 'Leer';

  @override
  String get devam => 'Continuar';

  @override
  String get basla => 'Empezar';

  @override
  String get onayGerekli => 'Marca las dos casillas para continuar.';
}
