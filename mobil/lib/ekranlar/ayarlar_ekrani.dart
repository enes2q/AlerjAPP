import 'dart:async';

import 'package:flutter/material.dart';

import '../analiz.dart';
import '../ayarlar.dart';
import '../durum.dart';
import '../l10n/gen/app_localizations.dart';
import '../ortak.dart';
import '../tema.dart';
import '../yasal.dart';
import 'metin_ekrani.dart';

/// Dillerin kendi adlarıyla.
const dilAdlari = {
  'tr': 'Türkçe',
  'en': 'English',
  'ar': 'العربية',
  'es': 'Español',
  'de': 'Deutsch',
  'fr': 'Français',
};

Future<void> dilSec(BuildContext context, UygulamaDurumu durum) async {
  final s = S.of(context);
  final secilen = await showDialog<String>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text(s.ayarDil),
      children: [
        for (final (kod, ad) in [('', s.ayarDilSistem), for (final d in Ayarlar.diller) (d, dilAdlari[d]!)])
          ListTile(
            title: Text(ad),
            trailing: (durum.ayarlar.dil ?? '') == kod ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(c, kod),
          ),
      ],
    ),
  );
  if (secilen == null) return;
  await durum.ayarla(durum.ayarlar.copyWith(dil: () => secilen.isEmpty ? null : secilen));
}

void metinAc(BuildContext context, String baslik, String metin) => unawaited(Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => MetinEkrani(baslik: baslik, metin: metin))));

class AyarlarEkrani extends StatelessWidget {
  const AyarlarEkrani({super.key, required this.durum});

  final UygulamaDurumu durum;

  Future<void> _hepsiniSil(BuildContext context) async {
    final s = S.of(context);
    final evet = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.ayarHepsiniSil),
        content: Text(s.hepsiniSilSoru),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.vazgec)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: durumRengi(Durum.kirmizi), minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(s.sil),
          ),
        ],
      ),
    );
    if (evet == true) await durum.hepsiniSil();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final dil = dilKodu(context);
    final a = durum.ayarlar;
    final baslikStili = Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary);
    Widget bolum(String metin) =>
        Padding(padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4), child: Text(metin, style: baslikStili));

    return Scaffold(
      appBar: AppBar(title: Text(s.navAyarlar), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(s.ayarDil),
            subtitle: Text(a.dil == null ? s.ayarDilSistem : dilAdlari[a.dil]!),
            onTap: () => dilSec(context, durum),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(s.ayarTema),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(s.temaSistem)),
                  ButtonSegment(value: ThemeMode.light, label: Text(s.temaAcik)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(s.temaKoyu)),
                ],
                selected: {a.tema},
                showSelectedIcon: false,
                onSelectionChanged: (t) => unawaited(durum.ayarla(a.copyWith(tema: t.first))),
              ),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.local_dining_outlined),
            title: Text(s.ayarBesin),
            subtitle: Text(s.ayarBesinAlt),
            value: a.besinGoster,
            onChanged: (v) => unawaited(durum.ayarla(a.copyWith(besinGoster: v))),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: Text(s.ayarTitresim),
            subtitle: Text(s.ayarTitresimAlt),
            value: a.titresim,
            onChanged: (v) => unawaited(durum.ayarla(a.copyWith(titresim: v))),
          ),
          bolum(s.ayarHakkinda),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(s.ayarGizlilik),
            onTap: () => metinAc(context, s.ayarGizlilik, gizlilikMetni(dil)),
          ),
          ListTile(
            leading: const Icon(Icons.gavel_outlined),
            title: Text(s.ayarKosullar),
            onTap: () => metinAc(context, s.ayarKosullar, kosullarMetni(dil)),
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: Text(s.ayarKaynak),
            subtitle: Text(s.veriKaynagi),
            onTap: () => baglantiAc(context, 'https://world.openfoodfacts.org'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(s.ayarLisanslar),
            onTap: () => showLicensePage(context: context, applicationName: 'AlerjApp', applicationVersion: surum),
          ),
          ListTile(leading: const Icon(Icons.info_outline), title: Text(s.ayarSurum(surum))),
          bolum(s.ayarVeri),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: durumRengi(Durum.kirmizi)),
            title: Text(s.ayarHepsiniSil, style: TextStyle(color: durumRengi(Durum.kirmizi))),
            onTap: () => _hepsiniSil(context),
          ),
        ],
      ),
    );
  }
}
