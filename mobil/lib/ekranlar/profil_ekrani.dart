import 'package:flutter/material.dart';

import '../alerjenler.dart';
import '../depo.dart';
import '../profil.dart';

/// Ad + alerjen seçimi. [sonrakiEkran] verilirse (ilk kurulum) kaydedince ona
/// geçilir, verilmezse geri dönülür.
class ProfilEkrani extends StatefulWidget {
  const ProfilEkrani({super.key, required this.depo, this.sonrakiEkran});

  final Depo depo;
  final Widget? sonrakiEkran;

  @override
  State<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<ProfilEkrani> {
  late final TextEditingController _ad;
  late final TextEditingController _diger;
  late final Set<String> _secili;

  @override
  void initState() {
    super.initState();
    final p = widget.depo.profilOku();
    _ad = TextEditingController(text: p?.ad ?? '');
    _diger = TextEditingController(text: p?.digerleri.join(', ') ?? '');
    _secili = {...?p?.alerjenIdleri};
  }

  @override
  void dispose() {
    _ad.dispose();
    _diger.dispose();
    super.dispose();
  }

  Profil get _profil => Profil(
        ad: _ad.text.trim(),
        alerjenIdleri: [for (final a in alerjenler) if (_secili.contains(a.id)) a.id],
        digerleri: digerAyristir(_diger.text),
      );

  Future<void> _kaydet() async {
    await widget.depo.profilYaz(_profil);
    if (!mounted) return;
    final sonraki = widget.sonrakiEkran;
    if (sonraki == null) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => sonraki));
    }
  }

  @override
  Widget build(BuildContext context) {
    final metin = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Alerji profilin')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextField(
              controller: _ad,
              decoration: const InputDecoration(labelText: 'Adın', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 24),
            Text('Alerjilerin', style: metin.titleMedium),
            const SizedBox(height: 4),
            Text('Dokunarak seç. Barkodu okutulan ürün bunlara göre kontrol edilir.', style: metin.bodySmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final a in alerjenler)
                  FilterChip(
                    label: Text(a.ad),
                    selected: _secili.contains(a.id),
                    onSelected: (s) => setState(() => s ? _secili.add(a.id) : _secili.remove(a.id)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _diger,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Diğer (virgülle ayır)',
                hintText: 'örn: kivi, çilek',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(onPressed: _profil.bos ? null : _kaydet, child: const Text('Kaydet')),
          ],
        ),
      ),
    );
  }
}
