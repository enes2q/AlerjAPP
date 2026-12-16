import 'package:flutter/material.dart';

import 'depo.dart';
import 'durum.dart';
import 'ekranlar/ana_ekran.dart';
import 'ekranlar/karsilama_ekrani.dart';
import 'l10n/gen/app_localizations.dart';
import 'off_api.dart';
import 'tema.dart';
import 'urun_servisi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final depo = await Depo.ac();
  runApp(AlerjApp(durum: UygulamaDurumu(depo), servis: UrunServisi(depo, OffApi())));
}

class AlerjApp extends StatelessWidget {
  const AlerjApp({super.key, required this.durum, required this.servis});

  final UygulamaDurumu durum;
  final UrunServisi servis;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: durum,
      builder: (context, _) => MaterialApp(
        title: 'AlerjApp',
        debugShowCheckedModeBanner: false,
        theme: acikTema(),
        darkTheme: koyuTema(),
        themeMode: durum.ayarlar.tema,
        locale: durum.ayarlar.dil == null ? null : Locale(durum.ayarlar.dil!),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        // Telefonun dili desteklenmiyorsa İngilizce.
        localeResolutionCallback: (yerel, desteklenen) =>
            desteklenen.where((l) => l.languageCode == yerel?.languageCode).firstOrNull ?? const Locale('en'),
        // Onay ve profil yoksa önce karşılama; bitince doğrudan kamera.
        home: durum.hazir ? AnaEkran(durum: durum, servis: servis) : KarsilamaEkrani(durum: durum),
      ),
    );
  }
}
