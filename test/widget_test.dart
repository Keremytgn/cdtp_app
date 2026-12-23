import 'package:cdtp_app/kamera/sahte_kamera.dart';
import 'package:cdtp_app/main.dart';
import 'package:cdtp_app/oturum.dart';
import 'package:cdtp_app/rapor/rapor_deposu.dart';
import 'package:cdtp_app/robot/sahte_dunya.dart';
import 'package:cdtp_app/robot/sahte_robot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ana ekran dört görevi gösterir', (tester) async {
    final dunya = SahteDunya();
    final oturum = Oturum(
      robot: SahteRobot(dunya),
      kamera: SahteKamera(dunya),
      depo: RaporDeposu(),
      sahteDunya: dunya,
    );
    await tester.pumpWidget(CdtpUygulamasi(oturum: oturum));
    expect(find.text('Statik Denge'), findsOneWidget);
    expect(find.text('Robot Yönlendirmesi'), findsOneWidget);
    expect(find.text('Şarj Etme'), findsOneWidget);
    expect(find.text('Bütünleşik Görev'), findsOneWidget);
    oturum.dispose();
  });
}
