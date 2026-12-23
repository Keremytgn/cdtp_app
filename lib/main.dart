import 'package:flutter/material.dart';

import 'ekran/ana_ekran.dart';
import 'kamera/sahte_kamera.dart';
import 'oturum.dart';
import 'rapor/rapor_deposu.dart';
import 'robot/sahte_dunya.dart';
import 'robot/sahte_robot.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Gerçek robota geçerken: SahteRobot -> BleRobot, SahteKamera -> ArUco takibi.
  final dunya = SahteDunya();
  final oturum = Oturum(
    robot: SahteRobot(dunya),
    kamera: SahteKamera(dunya),
    depo: RaporDeposu(),
    sahteDunya: dunya,
  );
  oturum.hazirla();
  runApp(CdtpUygulamasi(oturum: oturum));
}

class CdtpUygulamasi extends StatelessWidget {
  const CdtpUygulamasi({super.key, required this.oturum});
  final Oturum oturum;

  @override
  Widget build(BuildContext context) {
    ThemeData tema(Brightness b) => ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1F6F6B),
            brightness: b,
          ),
        );
    return MaterialApp(
      title: 'ÇDTP Değerlendirme',
      debugShowCheckedModeBanner: false,
      theme: tema(Brightness.light),
      darkTheme: tema(Brightness.dark),
      home: AnaEkran(oturum: oturum),
    );
  }
}
