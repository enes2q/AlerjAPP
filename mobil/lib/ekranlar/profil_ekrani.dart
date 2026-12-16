import 'dart:async';

import 'package:flutter/material.dart';

import '../alerjenler.dart';
import '../durum.dart';
import '../l10n/gen/app_localizations.dart';
import '../metin.dart';
import '../oneri.dart';
import '../ortak.dart';
import '../profil.dart';
import '../sozluk.dart';

/// Profil: ad, standart alerjenler, "Diğer". Sekmedeyken her değişiklik hemen kaydedilir;
/// ilk kurulumda (karşılamadan sonra) "Başla" ile kaydedilir.
class ProfilEkrani extends StatefulWidget {
  const ProfilEkrani({super.key, required this.durum, this.kurulum = false});

  final UygulamaDurumu durum;
  final bool kurulum;

  @override
  State<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<ProfilEkrani> {
  late final TextEditingController _ad;
  final _girdi = TextEditingController();
  late final Set<String> _secili;
  late final List<String> _diger;
  String? _hata;

  /// Ekle'ye basınca tam eşleşme yoksa gösterilen soru (öneriler ya da "tanımıyoruz").
  GirdiSonucu? _soru;
  String _yazilan = '';
  List<Oneri> _canliOneriler = const [];

  /// Öneriler ve soru kartı; çıktıklarında klavyenin altında kalmasınlar diye görünür alana kaydırılır.
  final _oneriAlani = GlobalKey();

  void _oneriyiGoster() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _oneriAlani.currentContext;
        if (!mounted || c == null) return;
        unawaited(Scrollable.ensureVisible(
          c,
          duration: const Duration(milliseconds: 200),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ));
      });

  @override
  void initState() {
    super.initState();
    final p = widget.durum.profil;
    _ad = TextEditingController(text: p?.ad ?? '');
    _secili = {...?p?.alerjenIdleri};
    _diger = [...?p?.digerleri];
  }

  @override
  void dispose() {
    _ad.dispose();
    _girdi.dispose();
    super.dispose();
  }

  Profil get _profil => Profil(
        ad: _ad.text.trim(),
        alerjenIdleri: [for (final a in alerjenler) if (_secili.contains(a.id)) a.id],
        digerleri: List.of(_diger),
      );

  bool get _bos => _secili.isEmpty && _diger.isEmpty;

  void _degisti() {
    setState(() {});
    if (!widget.kurulum) unawaited(widget.durum.profilKaydet(_profil));
  }

  void _bildir(String metin) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(metin), duration: const Duration(seconds: 2)));
  }

  void _girdiyiTemizle() {
    _girdi.clear();
    _soru = null;
    _hata = null;
    _canliOneriler = const [];
  }

  void _alerjenSec(List<Alerjen> liste) {
    final s = S.of(context);
    final dil = dilKodu(context);
    _secili.addAll(liste.map((a) => a.id));
    _girdiyiTemizle();
    _degisti();
    _bildir(s.listedenSecildi(liste.map((a) => a.ad(dil)).join(', ')));
  }

  void _digerEkle(String deger) {
    final s = S.of(context);
    final sade = sadelestir(deger);
    if (_diger.any((d) => d == deger || sadelestir(d) == sade)) {
      _bildir(s.zatenEkli(bulguAdi(deger, dilKodu(context))));
    } else {
      _diger.add(deger);
    }
    _girdiyiTemizle();
    _degisti();
  }

  void _oneriSec(Oneri o) {
    if (o.alerjen case final a?) {
      _alerjenSec([a]);
    } else {
      _digerEkle(o.besin!.id);
    }
  }

  void _ekle() {
    final s = S.of(context);
    final yazilan = _girdi.text.trim();
    switch (girdiCoz(yazilan, dilKodu(context))) {
      case Gecersiz():
        setState(() {
          _hata = s.gecersizGirdi;
          _soru = null;
        });
      case StandartAlerjen(:final alerjenler):
        _alerjenSec(alerjenler);
      case SozlukBesini(:final besin):
        _digerEkle(besin.id);
      case final soru:
        setState(() {
          _soru = soru;
          _yazilan = yazilan;
          _hata = null;
          _canliOneriler = const [];
        });
        _oneriyiGoster();
    }
  }

  void _yazildi(String metin) {
    setState(() {
      _hata = null;
      _soru = null;
      _canliOneriler = metin.trim().length < 2 ? const [] : oneriler(metin, dilKodu(context));
    });
    if (_canliOneriler.isNotEmpty) _oneriyiGoster();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final dil = dilKodu(context);
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.profilBaslik), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(
            controller: _ad,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: s.adin, border: const OutlineInputBorder(), counterText: ''),
            onChanged: (_) {
              if (!widget.kurulum) unawaited(widget.durum.profilKaydet(_profil));
            },
          ),
          const SizedBox(height: 20),
          Text(s.alerjenlerin, style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          Text(s.alerjenSecIpucu, style: tema.textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final a in alerjenler)
                FilterChip(
                  label: Text(a.ad(dil)),
                  selected: _secili.contains(a.id),
                  onSelected: (secildi) {
                    secildi ? _secili.add(a.id) : _secili.remove(a.id);
                    _degisti();
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(s.digerBaslik, style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _girdi,
                  maxLength: 40,
                  decoration: InputDecoration(
                    hintText: s.digerIpucu,
                    errorText: _hata,
                    border: const OutlineInputBorder(),
                    counterText: '',
                  ),
                  textInputAction: TextInputAction.done,
                  onChanged: _yazildi,
                  onSubmitted: (_) => _ekle(),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: FilledButton.tonal(onPressed: _ekle, child: Text(s.digerEkle)),
              ),
            ],
          ),
          KeyedSubtree(
            key: _oneriAlani,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_canliOneriler.isNotEmpty && _soru == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final o in _canliOneriler)
                          ActionChip(
                            avatar: const Icon(Icons.add, size: 18),
                            label: Text(o.ad(dil)),
                            onPressed: () => _oneriSec(o),
                          ),
                      ],
                    ),
                  ),
                if (_soru case final soru?) _SoruKarti(
                  soru: soru,
                  yazilan: _yazilan,
                  dil: dil,
                  secildi: _oneriSec,
                  yineDeEkle: () => _digerEkle(_yazilan),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final d in _diger)
                InputChip(
                  label: Text(bulguAdi(d, dil)),
                  avatar: besinler.any((b) => b.id == d) ? null : const Icon(Icons.edit_note, size: 18),
                  deleteButtonTooltipMessage: s.kaldir,
                  onDeleted: () {
                    _diger.remove(d);
                    _degisti();
                  },
                ),
            ],
          ),
          if (_bos)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(s.enAzBir, style: TextStyle(color: tema.colorScheme.error)),
            ),
          if (widget.kurulum) ...[
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _bos ? null : () => unawaited(widget.durum.profilKaydet(_profil)),
              child: Text(s.basla),
            ),
          ],
        ],
      ),
    );
  }
}

class _SoruKarti extends StatelessWidget {
  const _SoruKarti({
    required this.soru,
    required this.yazilan,
    required this.dil,
    required this.secildi,
    required this.yineDeEkle,
  });

  final GirdiSonucu soru;
  final String yazilan;
  final String dil;
  final void Function(Oneri) secildi;
  final VoidCallback yineDeEkle;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final oneriler = soru is Belirsiz ? (soru as Belirsiz).oneriler : const <Oneri>[];
    return Card(
      margin: const EdgeInsets.only(top: 8),
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(oneriler.isEmpty ? s.taninmayan(yazilan) : s.bunuMuDemek(yazilan)),
            if (oneriler.isNotEmpty)
              Wrap(
                spacing: 8,
                children: [
                  for (final o in oneriler) ActionChip(label: Text(o.ad(dil)), onPressed: () => secildi(o)),
                ],
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: yineDeEkle, child: Text(s.yineDeEkle)),
            ),
          ],
        ),
      ),
    );
  }
}
