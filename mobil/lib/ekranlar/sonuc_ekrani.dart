import 'package:flutter/material.dart';

import '../analiz.dart';
import '../l10n/gen/app_localizations.dart';
import '../ortak.dart';
import '../profil.dart';
import '../tema.dart';
import '../urun.dart';

/// Tam ekran renkli sonuç. Hiçbir zaman "güvenli" demez.
class SonucEkrani extends StatelessWidget {
  const SonucEkrani({
    super.key,
    required this.barkod,
    required this.urun,
    required this.sonuc,
    required this.profil,
    required this.besinGoster,
    this.eski = false,
    this.degisti = false,
  });

  final String barkod;
  final Urun? urun;
  final Sonuc sonuc;
  final Profil profil;
  final bool besinGoster;
  final bool eski;
  final bool degisti;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final dil = dilKodu(context);
    final u = urun;
    final renk = durumRengi(sonuc.durum);
    final yazi = durumYaziRengi(sonuc.durum);
    final (baslik, alt) = sonuc.urunYok
        ? (s.urunYokBaslik, s.urunYokAlt)
        : sonuc.bulgular.isEmpty
            ? (durumBasligi(s, sonuc.durum), s.profilBosAlt)
            : (durumBasligi(s, sonuc.durum), durumAlti(s, sonuc.durum));

    return Scaffold(
      // Üst çubuk durum renginde kalır: aşağı kaydırınca da sonuç rengi görünür.
      appBar: AppBar(backgroundColor: renk, foregroundColor: yazi, scrolledUnderElevation: 0),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            color: renk,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(durumIkonu(sonuc.durum), color: yazi, size: 48),
                  const SizedBox(height: 8),
                  Text(baslik, style: TextStyle(color: yazi, fontSize: 26, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(alt, style: TextStyle(color: yazi, fontSize: 15)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (eski) _Not(ikon: Icons.cloud_off, metin: s.eskiVeri),
                if (degisti) _Not(ikon: Icons.update, metin: s.icerikDegisti),
                _UrunKarti(barkod: barkod, urun: u),
                if (sonuc.bulgular.isNotEmpty) ...[
                  _Baslik(s.bulgularBaslik),
                  for (final b in sonuc.bulgular) _BulguSatiri(bulgu: b, dil: dil),
                ],
                if (u != null) ...[
                  _Baslik(s.icindekilerBaslik),
                  _Icindekiler(urun: u, profil: profil),
                  if (besinGoster && u.besinler.isNotEmpty) ...[
                    _Baslik(s.besinBaslik),
                    _Besinler(besinler: u.besinler, dil: dil),
                  ],
                ],
                const SizedBox(height: 20),
                Text(s.uyariAlt, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                Text(s.veriKaynagi, style: Theme.of(context).textTheme.bodySmall),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => baglantiAc(context, offUrunAdresi(barkod)),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(u == null ? s.offeEkle : s.offteGor),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.photo_camera),
                  label: Text(s.yeniTarama),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Baslik extends StatelessWidget {
  const _Baslik(this.metin);
  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(metin, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _Not extends StatelessWidget {
  const _Not({required this.ikon, required this.metin});
  final IconData ikon;
  final String metin;

  @override
  Widget build(BuildContext context) => Card(
        color: Theme.of(context).colorScheme.secondaryContainer,
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(leading: Icon(ikon), title: Text(metin)),
      );
}

class _UrunKarti extends StatelessWidget {
  const _UrunKarti({required this.barkod, required this.urun});
  final String barkod;
  final Urun? urun;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final u = urun;
    final ad = u?.ad(dilKodu(context)) ?? '';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 72,
                height: 72,
                child: u == null || u.resim.isEmpty
                    ? const Icon(Icons.shopping_basket_outlined, size: 40)
                    : Image.network(u.resim,
                        fit: BoxFit.cover,
                        cacheWidth: 216,
                        errorBuilder: (_, __, ___) => const Icon(Icons.shopping_basket_outlined, size: 40)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ad.isEmpty ? s.isimsizUrun : ad,
                      style: Theme.of(context).textTheme.titleMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
                  if (u != null && u.marka.isNotEmpty) Text(u.marka, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(s.barkodEtiketi(barkod), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BulguSatiri extends StatelessWidget {
  const _BulguSatiri({required this.bulgu, required this.dil});
  final Bulgu bulgu;
  final String dil;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final renk = durumRengi(bulgu.durum);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: renk.withValues(alpha: 0.6)),
      ),
      child: ListTile(
        leading: Icon(durumIkonu(bulgu.durum), color: renk),
        title: Text(bulguAdi(bulgu.ad, dil), style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(nedenMetni(s, bulgu)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: renk, borderRadius: BorderRadius.circular(12)),
          child: Text(durumKisa(s, bulgu.durum),
              style: TextStyle(color: durumYaziRengi(bulgu.durum), fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _Icindekiler extends StatelessWidget {
  const _Icindekiler({required this.urun, required this.profil});
  final Urun urun;
  final Profil profil;

  @override
  Widget build(BuildContext context) {
    if (urun.metinler.isEmpty) return Text(S.of(context).icindekilerYok);
    final vurgu = durumRengi(Durum.kirmizi);
    final temel = Theme.of(context).textTheme.bodyMedium;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text.rich(
            textDirection: metinYonu(urun.metinler.first),
            TextSpan(
              style: temel,
              children: [
                for (final (parca, var_) in bosluklariAyir(isaretle(urun.metinler.first, profil)))
                  TextSpan(
                    text: parca,
                    style: var_
                        ? TextStyle(
                            fontWeight: FontWeight.w800,
                            color: vurgu,
                            decoration: TextDecoration.underline,
                            decorationColor: vurgu)
                        : null,
                  ),
              ],
            )),
      ),
    );
  }
}

class _Besinler extends StatelessWidget {
  const _Besinler({required this.besinler, required this.dil});
  final Map<String, double> besinler;
  final String dil;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (final anahtar in besinAnahtarlari.keys)
            if (besinler[anahtar] case final deger?)
              // Dokunulmayan satırlar: ListTile'ın 48dp yüksekliği yerine sıkı bir satır.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                child: Row(
                  children: [
                    Expanded(child: Text(besinEtiketi(s, anahtar).$1)),
                    Text(besinDegeri(deger, besinEtiketi(s, anahtar).$2, dil),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
