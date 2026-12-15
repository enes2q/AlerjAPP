import 'package:flutter/material.dart';

/// Gizlilik ve koşullar gibi uzun metinler.
class MetinEkrani extends StatelessWidget {
  const MetinEkrani({super.key, required this.baslik, required this.metin});

  final String baslik;
  final String metin;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(baslik)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: SelectableText(metin.trim(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5)),
        ),
      );
}
