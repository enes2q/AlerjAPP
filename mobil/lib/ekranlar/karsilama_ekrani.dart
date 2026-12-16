import 'dart:async';

import 'package:flutter/material.dart';

import '../analiz.dart';
import '../durum.dart';
import '../l10n/gen/app_localizations.dart';
import '../ortak.dart';
import '../tema.dart';
import '../yasal.dart';
import 'ayarlar_ekrani.dart';
import 'profil_ekrani.dart';

/// İlk açılış: tanıtım, sorumluluk reddi ve iki ayrı onay (koşullar; sağlık verisi için açık rıza).
/// Onaydan sonra profil kurulumu. Metin sürümü değişirse yeniden gösterilir.
class KarsilamaEkrani extends StatefulWidget {
  const KarsilamaEkrani({super.key, required this.durum});

  final UygulamaDurumu durum;

  @override
  State<KarsilamaEkrani> createState() => _KarsilamaEkraniState();
}

class _KarsilamaEkraniState extends State<KarsilamaEkrani> {
  bool _kosullar = false;
  bool _riza = false;

  @override
  Widget build(BuildContext context) {
    if (widget.durum.onayVar) return ProfilEkrani(durum: widget.durum, kurulum: true);

    final s = S.of(context);
    final dil = dilKodu(context);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: s.ayarDil,
            icon: const Icon(Icons.language),
            onPressed: () => dilSec(context, widget.durum),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: CircleAvatar(
                radius: 32,
                backgroundColor: anaYesil,
                child: Icon(Icons.shield_outlined, color: Colors.white, size: 36),
              ),
            ),
            const SizedBox(height: 16),
            Text(s.karsilamaBaslik, style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(s.karsilamaMetin, style: tema.textTheme.bodyLarge),
            const SizedBox(height: 16),
            for (final (ikon, metin) in [
              (Icons.checklist, s.karsilamaMadde1),
              (Icons.qr_code_scanner, s.karsilamaMadde2),
              (Icons.palette_outlined, s.karsilamaMadde3),
            ])
              ListTile(contentPadding: EdgeInsets.zero, leading: Icon(ikon, color: tema.colorScheme.primary), title: Text(metin)),
            const SizedBox(height: 8),
            Card(
              // Saydam renk gölgenin üstünde çamurlu görünüyordu: zeminle karıştırıp opak yap.
              elevation: 0,
              color: Color.alphaBlend(durumRengi(Durum.sari).withValues(alpha: 0.22), tema.colorScheme.surface),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.warning_amber_rounded),
                      const SizedBox(width: 8),
                      Text(s.onemliBaslik, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 8),
                    Text(s.onemliMetin),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            _OnayKutusu(
              deger: _kosullar,
              metin: s.onayKosullar,
              degisti: (v) => setState(() => _kosullar = v),
              oku: () => metinAc(context, s.ayarKosullar, kosullarMetni(dil)),
            ),
            _OnayKutusu(
              deger: _riza,
              metin: s.onayKvkk,
              degisti: (v) => setState(() => _riza = v),
              oku: () => metinAc(context, s.ayarGizlilik, gizlilikMetni(dil)),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _kosullar && _riza ? () => unawaited(widget.durum.onayla()) : null,
              child: Text(s.devam),
            ),
            if (!(_kosullar && _riza))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(s.onayGerekli, textAlign: TextAlign.center, style: tema.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

class _OnayKutusu extends StatelessWidget {
  const _OnayKutusu({required this.deger, required this.metin, required this.degisti, required this.oku});

  final bool deger;
  final String metin;
  final ValueChanged<bool> degisti;
  final VoidCallback oku;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: deger,
            onChanged: (v) => degisti(v ?? false),
            title: Text(metin),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 40),
            child: TextButton(onPressed: oku, child: Text(S.of(context).metniOku)),
          ),
        ],
      );
}
