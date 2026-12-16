import 'package:flutter/material.dart';

import '../durum.dart';
import '../l10n/gen/app_localizations.dart';
import '../tema.dart';
import '../urun_servisi.dart';
import 'ayarlar_ekrani.dart';
import 'gecmis_ekrani.dart';
import 'profil_ekrani.dart';
import 'tarama_ekrani.dart';

/// Alt menülü ana ekran. Yalnızca görünen sekme kurulur: kamera, Tara sekmesinden çıkınca kapanır.
class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key, required this.durum, required this.servis});

  final UygulamaDurumu durum;
  final UrunServisi servis;

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int _sekme = 0;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return PopScope(
      // Başka sekmedeyken geri tuşu önce kameraya döner, sonra uygulamadan çıkar.
      canPop: _sekme == 0,
      onPopInvokedWithResult: (cikti, _) {
        if (!cikti) setState(() => _sekme = 0);
      },
      child: Scaffold(
        body: switch (_sekme) {
          0 => TaramaEkrani(durum: widget.durum, servis: widget.servis),
          1 => GecmisEkrani(durum: widget.durum),
          2 => ProfilEkrani(durum: widget.durum),
          _ => AyarlarEkrani(durum: widget.durum),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _sekme,
          onDestinationSelected: (i) => setState(() => _sekme = i),
          destinations: [
            NavigationDestination(icon: const _KameraIkonu(), label: s.navTara),
            NavigationDestination(
                icon: const Icon(Icons.history_outlined), selectedIcon: const Icon(Icons.history), label: s.navGecmis),
            NavigationDestination(
                icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: s.navProfil),
            NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: s.navAyarlar),
          ],
        ),
      ),
    );
  }
}

/// Her zaman yeşil, yuvarlak kamera düğmesi.
class _KameraIkonu extends StatelessWidget {
  const _KameraIkonu();

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 32,
        decoration: BoxDecoration(color: anaYesil, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.photo_camera, color: Colors.white, size: 22),
      );
}
