import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

import 'ekran/ana_ekran.dart';
import 'ekran/kayitlar_ekrani.dart';
import 'ekran/ortak.dart';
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
    // Açık/koyu görünüm telefonun ayarını izler.
    return CupertinoApp(
      title: 'ÇDTP Değerlendirme',
      debugShowCheckedModeBanner: false,
      theme: const CupertinoThemeData(
        primaryColor: Renk.vurgu,
        primaryContrastingColor: Renk.vurguUstu,
        scaffoldBackgroundColor: CupertinoColors.systemGroupedBackground,
      ),
      builder: _telefonGenisligi,
      home: CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          items: const [
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.scope), label: 'Testler'),
            BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.list_bullet), label: 'Kayıtlar'),
          ],
        ),
        tabBuilder: (context, i) => CupertinoTabView(
          builder: (_) =>
              i == 0 ? AnaEkran(oturum: oturum) : KayitlarEkrani(depo: oturum.depo),
        ),
      ),
    );
  }

  /// Chrome'da denerken ekranı telefon genişliğinde tutar; iPhone'da etkisizdir.
  static Widget _telefonGenisligi(BuildContext context, Widget? child) {
    final icerik = child ?? const SizedBox.shrink();
    if (!kIsWeb) return icerik;
    final mq = MediaQuery.of(context);
    final en = math.min(mq.size.width, 430.0);
    return ColoredBox(
      color: Renk.bul(context, CupertinoColors.systemGrey5),
      child: Center(
        child: SizedBox(
          width: en,
          child: MediaQuery(
            data: mq.copyWith(size: Size(en, mq.size.height)),
            child: ClipRect(child: icerik),
          ),
        ),
      ),
    );
  }
}
