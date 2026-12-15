import 'dart:async';

import 'package:flutter/material.dart';

import '../analiz.dart';
import '../durum.dart';
import '../l10n/gen/app_localizations.dart';
import '../ortak.dart';
import '../profil.dart';
import '../tema.dart';
import '../urun.dart';
import 'sonuc_ekrani.dart';

/// Son taranan ürünler. Renk her açılışta güncel profile göre yeniden hesaplanır; internet gerekmez.
class GecmisEkrani extends StatefulWidget {
  const GecmisEkrani({super.key, required this.durum});

  final UygulamaDurumu durum;

  @override
  State<GecmisEkrani> createState() => _GecmisEkraniState();
}

class _GecmisEkraniState extends State<GecmisEkrani> {
  late List<Urun> _urunler;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  void _yukle() {
    final depo = widget.durum.depo;
    _urunler = [
      for (final b in depo.gecmis())
        if (depo.urunOku(b) case (final u, _)) u,
    ];
  }

  Profil get _profil => widget.durum.profil ?? const Profil(ad: '', alerjenIdleri: [], digerleri: []);

  Future<void> _temizle() async {
    final s = S.of(context);
    final evet = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(s.gecmisTemizleSoru),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.vazgec)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.sil)),
        ],
      ),
    );
    if (evet != true) return;
    await widget.durum.depo.gecmisiTemizle();
    if (mounted) setState(_yukle);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final dil = dilKodu(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.gecmisBaslik),
        actions: [
          if (_urunler.isNotEmpty)
            IconButton(tooltip: s.gecmisTemizle, icon: const Icon(Icons.delete_sweep_outlined), onPressed: _temizle),
        ],
      ),
      body: _urunler.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(s.gecmisBos, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              ),
            )
          : ListView.builder(
              itemCount: _urunler.length,
              itemBuilder: (context, i) {
                final u = _urunler[i];
                final sonuc = analizEt(u, _profil);
                final ad = u.ad(dil);
                return Dismissible(
                  key: ValueKey(u.barkod),
                  background: ColoredBox(color: durumRengi(Durum.kirmizi)),
                  onDismissed: (_) {
                    setState(() => _urunler.removeAt(i));
                    unawaited(widget.durum.depo.gecmistenSil(u.barkod));
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.gecmistenSilindi)));
                  },
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: durumRengi(sonuc.durum),
                      child: Icon(durumIkonu(sonuc.durum), color: durumYaziRengi(sonuc.durum)),
                    ),
                    title: Text(ad.isEmpty ? s.isimsizUrun : ad, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      [if (u.marka.isNotEmpty) u.marka, durumKisa(s, sonuc.durum)].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => SonucEkrani(
                        barkod: u.barkod,
                        urun: u,
                        sonuc: sonuc,
                        profil: _profil,
                        besinGoster: widget.durum.ayarlar.besinGoster,
                      ),
                    )),
                  ),
                );
              },
            ),
    );
  }
}
