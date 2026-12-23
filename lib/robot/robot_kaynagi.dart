import '../model/gorev.dart';
import '../model/olcumler.dart';

/// Uygulamanın robotla konuştuğu tek yer.
///
/// Robotun ESP32 kodu belli olunca bu sınıftan türeyen bir `BleRobot` yazılacak
/// ve lib/main.dart içinde `SahteRobot` yerine o verilecek. Başka dosya değişmez.
abstract class RobotKaynagi {
  /// Rapora yazılır; sahte veriyle alınan sonuç gerçek sanılmasın diye.
  String get kaynakAdi;

  Stream<Telemetri> get akis;
  Future<void> baglan();
  Future<void> gorevBaslat(Gorev gorev, Yon hedefYon);
  Future<void> gorevBitir();
  void kapat();
}
