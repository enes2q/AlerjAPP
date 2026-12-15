import 'package:alerjapp/depo.dart';
import 'package:alerjapp/ekranlar/tarama_ekrani.dart';
import 'package:alerjapp/off_api.dart';
import 'package:alerjapp/tema.dart';
import 'package:alerjapp/urun_servisi.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('üst çubuk (başlık ve ikonlar) ekranın tepesinde durur', (t) async {
    // Kamera eklentisi testte yok: kanalı sessizce yanıtla.
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.steenbakker.mobile_scanner/scanner/method'),
      (_) async => null,
    );
    SharedPreferences.setMockInitialValues({});
    final depo = await Depo.ac();
    await t.pumpWidget(MaterialApp(
      theme: uygulamaTemasi(),
      home: TaramaEkrani(depo: depo, servis: UrunServisi(depo, OffApi())),
    ));
    await t.pump();

    expect(t.getTopLeft(find.text('AlerjApp')).dy, lessThan(120));
    expect(t.getTopLeft(find.byTooltip('Profil')).dy, lessThan(120));
  });
}
