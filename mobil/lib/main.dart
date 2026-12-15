import 'package:flutter/material.dart';

import 'depo.dart';
import 'ekranlar/profil_ekrani.dart';
import 'ekranlar/tarama_ekrani.dart';
import 'off_api.dart';
import 'tema.dart';
import 'urun_servisi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final depo = await Depo.ac();
  runApp(AlerjApp(depo: depo, servis: UrunServisi(depo, OffApi())));
}

class AlerjApp extends StatelessWidget {
  const AlerjApp({super.key, required this.depo, required this.servis});

  final Depo depo;
  final UrunServisi servis;

  @override
  Widget build(BuildContext context) {
    final tarama = TaramaEkrani(depo: depo, servis: servis);
    return MaterialApp(
      title: 'AlerjApp',
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      // Profil yoksa önce profil; kaydedince doğrudan kamera.
      home: depo.profilOku() == null ? ProfilEkrani(depo: depo, sonrakiEkran: tarama) : tarama,
    );
  }
}
