import 'package:flutter/material.dart';

/// Kullanıcının uygulama tercihleri. Telefonda saklanır.
class Ayarlar {
  const Ayarlar({this.dil, this.tema = ThemeMode.system, this.besinGoster = true, this.titresim = true});

  /// null: telefonun dili (desteklenmiyorsa İngilizce).
  final String? dil;
  final ThemeMode tema;

  /// Sonuç ekranında kalori ve besin değerleri.
  final bool besinGoster;

  /// Barkod okununca titreşim.
  final bool titresim;

  static const diller = ['tr', 'en', 'ar', 'es', 'de', 'fr'];

  Ayarlar copyWith({String? Function()? dil, ThemeMode? tema, bool? besinGoster, bool? titresim}) => Ayarlar(
        dil: dil != null ? dil() : this.dil,
        tema: tema ?? this.tema,
        besinGoster: besinGoster ?? this.besinGoster,
        titresim: titresim ?? this.titresim,
      );

  Map<String, dynamic> toJson() => {'dil': dil, 'tema': tema.name, 'besinGoster': besinGoster, 'titresim': titresim};

  /// Bilinmeyen ya da bozuk değerler varsayılana döner.
  factory Ayarlar.fromJson(Map<String, dynamic> j) {
    final dil = j['dil'];
    final tema = ThemeMode.values.where((t) => t.name == j['tema']).firstOrNull;
    final besin = j['besinGoster'];
    final titresim = j['titresim'];
    return Ayarlar(
      dil: dil is String && diller.contains(dil) ? dil : null,
      tema: tema ?? ThemeMode.system,
      besinGoster: besin is bool ? besin : true,
      titresim: titresim is bool ? titresim : true,
    );
  }
}
