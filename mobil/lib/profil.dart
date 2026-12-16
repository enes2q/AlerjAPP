/// Telefonda saklanan tek kullanıcı profili.
class Profil {
  final String ad;
  final List<String> alerjenIdleri;
  final List<String> digerleri;

  const Profil({required this.ad, required this.alerjenIdleri, required this.digerleri});

  bool get bos => alerjenIdleri.isEmpty && digerleri.isEmpty;

  Map<String, dynamic> toJson() => {'ad': ad, 'alerjenIdleri': alerjenIdleri, 'digerleri': digerleri};

  factory Profil.fromJson(Map<String, dynamic> j) => Profil(
        ad: j['ad'] as String? ?? '',
        alerjenIdleri: List<String>.from(j['alerjenIdleri'] as List? ?? const []),
        digerleri: List<String>.from(j['digerleri'] as List? ?? const []),
      );
}

/// "Diğer" kutusu: virgülle ayrılmış, boş parçalar atılır.
List<String> digerAyristir(String girdi) =>
    [for (final p in girdi.split(',')) if (p.trim().isNotEmpty) p.trim()];
