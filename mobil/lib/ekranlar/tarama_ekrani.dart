import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../analiz.dart';
import '../depo.dart';
import '../off_api.dart';
import '../tema.dart';
import '../urun.dart';
import '../urun_servisi.dart';
import 'gecmis_ekrani.dart';
import 'profil_ekrani.dart';
import 'sonuc_ekrani.dart';

/// Kameranın bildirdiği değerlerden ilk geçerli barkod.
String? gecerliBarkod(Iterable<String?> hamDegerler) {
  for (final d in hamDegerler) {
    final b = d == null ? null : barkodTemizle(d);
    if (b != null) return b;
  }
  return null;
}

/// Ana ekran: tam ekran kamera. İlk okumada durur, sonucu gösterir, dönünce yeniden başlar.
class TaramaEkrani extends StatefulWidget {
  const TaramaEkrani({super.key, required this.depo, required this.servis});

  final Depo depo;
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
    unawaited(HapticFeedback.heavyImpact());
    await _kamera.stop();
    try {
      final (bulundu, urun) = await _getirTekrarla(barkod);
      if (!bulundu || !mounted) return;
      final profil = widget.depo.profilOku();
      if (profil == null) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => SonucEkrani(sonuc: analizEt(urun, profil), urun: urun),
      ));
    } finally {
      if (mounted) {
        setState(() => _isleniyor = false);
        unawaited(_kamera.start());
      }
    }
  }

  /// (false, null): kullanıcı bağlantı hatasında vazgeçti. (true, null): ürün yok.
  Future<(bool, Urun?)> _getirTekrarla(String barkod) async {
    while (true) {
      setState(() => _sorguluyor = true);
      try {
        return (true, await widget.servis.getir(barkod));
      } on BaglantiHatasi {
        if (!mounted || !await _baglantiYokSor()) return (false, null);
      } finally {
        if (mounted) setState(() => _sorguluyor = false);
      }
    }
  }

  Future<bool> _baglantiYokSor() async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Bağlantı yok'),
          content: const Text('Ürün bilgisi alınamadı. İnternet bağlantını kontrol edip tekrar dene.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Tekrar dene')),
          ],
        ),
      ) ??
      false;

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

  Future<void> _ac(Widget ekran) async {
    _duraklatildi = true;
    await _kamera.stop();
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ekran));
    _duraklatildi = false;
    if (mounted && !_isleniyor) unawaited(_kamera.start());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _kamera, errorBuilder: _kameraHatasi),
          const _Cerceve(),
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Text('AlerjApp',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Son taramalar',
                      icon: const Icon(Icons.history, color: Colors.white),
                      onPressed: () => _ac(GecmisEkrani(depo: widget.depo)),
                    ),
                    IconButton(
                      tooltip: 'Profil',
                      icon: const Icon(Icons.person_outline, color: Colors.white),
                      onPressed: () => _ac(ProfilEkrani(depo: widget.depo)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: kirikBeyaz, foregroundColor: koyuMetin),
                  onPressed: _isleniyor ? null : _elleGir,
                  icon: const Icon(Icons.keyboard),
                  label: const Text('Elle barkod gir'),
                ),
              ),
            ),
          ),
          if (_sorguluyor)
            const ColoredBox(
              color: Color(0x88000000),
              child: Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  Widget _kameraHatasi(BuildContext context, MobileScannerException hata, Widget? _) {
    final izinYok = hata.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: kirikBeyaz,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_outlined, size: 64, color: anaYesil),
              const SizedBox(height: 16),
              Text(
                izinYok
                    ? 'Kamera izni verilmedi. Ayarlar > Uygulamalar > AlerjApp > İzinler\'den açabilirsin.'
                    : 'Kamera açılamadı.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: () => unawaited(_kamera.start()), child: const Text('Tekrar dene')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cerceve extends StatelessWidget {
  const _Cerceve();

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
          const Text('Barkodu çerçeveye tut', style: TextStyle(color: Colors.white, fontSize: 16)),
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
      setState(() => _hata = 'Geçersiz barkod (8–14 rakam)');
    } else {
      Navigator.pop(context, b);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Barkod numarası'),
      content: TextField(
        controller: _metin,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: 'örn: 8690504012345', errorText: _hata),
        onSubmitted: (_) => _gonder(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
        FilledButton(onPressed: _gonder, child: const Text('Kontrol et')),
      ],
    );
  }
}
