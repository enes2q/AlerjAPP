import 'package:flutter/material.dart';

import '../analiz.dart';
import '../depo.dart';
import '../tema.dart';
import 'sonuc_ekrani.dart';

/// Son taranan ürünler; renk her açılışta güncel profile göre yeniden hesaplanır.
class GecmisEkrani extends StatelessWidget {
  const GecmisEkrani({super.key, required this.depo});

  final Depo depo;

  @override
  Widget build(BuildContext context) {
    final profil = depo.profilOku();
    final urunler = [
      for (final b in depo.gecmis())
        if (depo.urunOku(b) case final u?) u,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Son taramalar')),
      body: profil == null || urunler.isEmpty
          ? const Center(child: Text('Henüz ürün taramadın.'))
          : ListView.separated(
              itemCount: urunler.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final u = urunler[i];
                final sonuc = analizEt(u, profil);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: durumRengi(sonuc.durum),
                    child: Icon(durumIkonu(sonuc.durum), color: durumYaziRengi(sonuc.durum)),
                  ),
                  title: Text(u.ad),
                  subtitle: Text(sonuc.baslik),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SonucEkrani(sonuc: sonuc, urun: u)),
                  ),
                );
              },
            ),
    );
  }
}
