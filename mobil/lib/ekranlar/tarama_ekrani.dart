import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../analiz.dart';
import '../durum.dart';
import '../l10n/gen/app_localizations.dart';
import '../off_api.dart';
import '../profil.dart';
import '../tema.dart';
import '../urun_servisi.dart';
import 'sonuc_ekrani.dart';

/// Kameranın bildirdiği değerlerden kontrol hanesi doğru olan ilk barkod.
String? gecerliBarkod(Iterable<String?> hamDegerler) {
  for (final d in hamDegerler) {
    final b = d == null ? null : barkodTemizle(d);
    if (b != null) return b;
  }
  return null;
}

/// Tara sekmesi: tam ekran kamera. İlk okumada durur, sonucu gösterir, dönünce yeniden başlar.
class TaramaEkrani extends StatefulWidget {
  const TaramaEkrani({super.key, required this.durum, required this.servis});

  final UygulamaDurumu durum;
  final UrunServisi servis;

  @override
  State<TaramaEkrani> createState() => _TaramaEkraniState();
}

class _TaramaEkraniState extends State<TaramaEkrani> with WidgetsBindingObserver {
  final _kamera = MobileScannerController(
    autoStart: false,
    formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE],
  );
  StreamSubscription<BarcodeCapture>? _abonelik;

  /// Kamera aynı barkodu saniyede onlarca kez bildirir: tek sorgu, tek sonuç ekranı.
  bool _isleniyor = false;
  bool _sorguluyor = false;

  /// Üstte başka ekran ya da pencere var: arka plandan dönünce kamera açılmasın.
  bool _duraklatildi = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _abonelik = _kamera.barcodes.listen(_okundu);
    unawaited(_kamera.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // İzin penceresi de yaşam döngüsünü tetikler; izin yokken dokunma.
    if (!_kamera.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_isleniyor && !_duraklatildi) unawaited(_kamera.start());
      case AppLifecycleState.inactive:
        unawaited(_kamera.stop());
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_abonelik?.cancel());
    unawaited(_kamera.dispose());
    super.dispose();
  }

  void _okundu(BarcodeCapture yakalanan) {
    if (_isleniyor || _duraklatildi) return;
    final barkod = gecerliBarkod(yakalanan.barcodes.map((b) => b.rawValue));
    if (barkod != null) unawaited(_isle(barkod));
  }

  Future<void> _isle(String barkod) async {
    if (_isleniyor) return;
    setState(() => _isleniyor = true);
    if (widget.durum.ayarlar.titresim) unawaited(HapticFeedback.heavyImpact());
    await _kamera.stop();
    try {
      final getirilen = await _getirTekrarla(barkod);
      if (getirilen == null || !mounted) return;
      final profil = widget.durum.profil ?? const Profil(ad: '', alerjenIdleri: [], digerleri: []);
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => SonucEkrani(
          barkod: barkod,
          urun: getirilen.urun,
          sonuc: analizEt(getirilen.urun, profil),
          profil: profil,
          besinGoster: widget.durum.ayarlar.besinGoster,
          eski: getirilen.eski,
          degisti: getirilen.degisti,
        ),
      ));
    } finally {
      if (mounted) {
        setState(() => _isleniyor = false);
        if (!_duraklatildi) unawaited(_kamera.start());
      }
    }
  }

  /// null: kullanıcı bağlantı hatasında vazgeçti.
  Future<Getirilen?> _getirTekrarla(String barkod) async {
    while (true) {
      setState(() => _sorguluyor = true);
      try {
        return await widget.servis.getir(barkod);
      } on BaglantiHatasi {
        if (!mounted || !await _baglantiYokSor()) return null;
      } finally {
        if (mounted) setState(() => _sorguluyor = false);
      }
    }
  }

  Future<bool> _baglantiYokSor() async {
    final s = S.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(s.baglantiYokBaslik),
            content: Text(s.baglantiYokMetin),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.vazgec)),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.tekrarDene)),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _elleGir() async {
    _duraklatildi = true;
    await _kamera.stop();
    if (!mounted) return;
    final barkod = await showDialog<String>(context: context, builder: (_) => const _ElleBarkodDiyalogu());
    _duraklatildi = false;
    if (barkod != null) {
      await _isle(barkod);
    } else if (mounted) {
      unawaited(_kamera.start());
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _kamera, errorBuilder: _kameraHatasi),
          _Cerceve(ipucu: s.taramaIpucu),
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsetsDirectional.only(start: 8),
                      child: Text('AlerjApp',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                    ),
                    const Spacer(),
                    ValueListenableBuilder(
                      valueListenable: _kamera,
                      builder: (context, durum, _) => durum.torchState == TorchState.unavailable
                          ? const SizedBox.shrink()
                          : IconButton(
                              tooltip: s.fener,
                              icon: Icon(durum.torchState == TorchState.on ? Icons.flash_on : Icons.flash_off,
                                  color: Colors.white),
                              onPressed: () => unawaited(_kamera.toggleTorch()),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: kirikBeyaz, foregroundColor: koyuMetin),
                onPressed: _isleniyor ? null : _elleGir,
                icon: const Icon(Icons.keyboard),
                label: Text(s.elleGir),
              ),
            ),
          ),
          if (_sorguluyor)
            ColoredBox(
              color: const Color(0x99000000),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(s.araniyor, style: const TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _kameraHatasi(BuildContext context, MobileScannerException hata, Widget? _) {
    final s = S.of(context);
    final izinYok = hata.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.no_photography_outlined, size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(izinYok ? s.kameraIzniYok : s.kameraAcilamadi,
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: () => unawaited(_kamera.start()), child: Text(s.tekrarDene)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cerceve extends StatelessWidget {
  const _Cerceve({required this.ipucu});

  final String ipucu;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 280,
            height: 170,
            decoration: BoxDecoration(
              border: Border.all(color: anaYesil, width: 4),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 16),
          Text(ipucu, style: const TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }
}

class _ElleBarkodDiyalogu extends StatefulWidget {
  const _ElleBarkodDiyalogu();

  @override
  State<_ElleBarkodDiyalogu> createState() => _ElleBarkodDiyaloguState();
}

class _ElleBarkodDiyaloguState extends State<_ElleBarkodDiyalogu> {
  final _metin = TextEditingController();
  String? _hata;

  @override
  void dispose() {
    _metin.dispose();
    super.dispose();
  }

  void _gonder() {
    final b = barkodTemizle(_metin.text);
    if (b == null) {
      setState(() => _hata = S.of(context).barkodHatali);
    } else {
      Navigator.pop(context, b);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(s.barkodNumarasi),
      content: TextField(
        controller: _metin,
        autofocus: true,
        keyboardType: TextInputType.number,
        maxLength: 20,
        decoration: InputDecoration(hintText: s.barkodOrnek, errorText: _hata, errorMaxLines: 3, counterText: ''),
        onSubmitted: (_) => _gonder(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(s.vazgec)),
        FilledButton(onPressed: _gonder, child: Text(s.kontrolEt)),
      ],
    );
  }
}
