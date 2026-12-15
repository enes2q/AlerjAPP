import 'package:flutter/material.dart';

import '../analiz.dart';
import '../tema.dart';
import '../urun.dart';

class SonucEkrani extends StatelessWidget {
  const SonucEkrani({super.key, required this.sonuc, this.urun});

  final Sonuc sonuc;
  final Urun? urun;

  @override
  Widget build(BuildContext context) {
    final renk = durumRengi(sonuc.durum);
    final yazi = durumYaziRengi(sonuc.durum);
    final metin = Theme.of(context).textTheme;
    final u = urun;

    return Scaffold(
      backgroundColor: renk,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Icon(durumIkonu(sonuc.durum), size: 88, color: yazi),
              const SizedBox(height: 12),
              Text(
                sonuc.baslik,
                textAlign: TextAlign.center,
                style: metin.headlineMedium?.copyWith(color: yazi, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(sonuc.aciklama, textAlign: TextAlign.center, style: metin.titleMedium?.copyWith(color: yazi)),
              const SizedBox(height: 20),
              Expanded(
                child: Card(
                  color: kirikBeyaz,
                  margin: EdgeInsets.zero,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (u != null) ...[
                        Text(u.ad, style: metin.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        if (u.marka.isNotEmpty) Text(u.marka, style: metin.bodyMedium),
                        const SizedBox(height: 12),
                      ],
                      for (final b in sonuc.bulgular)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.circle, size: 12, color: durumRengi(b.durum)),
                              const SizedBox(width: 8),
                              Expanded(child: Text('${b.alerjenAdi} — ${b.yer}', style: metin.bodyLarge)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        'Sonuçlar Open Food Facts verisine dayanır, paketteki listeyi kontrol edin.',
                        style: metin.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: kirikBeyaz, foregroundColor: koyuMetin),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Yeni tarama'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
