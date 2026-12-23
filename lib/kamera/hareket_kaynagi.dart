import '../model/olcumler.dart';

/// Kameradan robot takibinin tek giriş noktası.
/// Sonraki aşamada OpenCV + ArUco kullanan bir sınıf bunun yerine geçecek.
abstract class HareketKaynagi {
  String get kaynakAdi;
  Stream<HareketOlcumu> get akis;
  Future<void> baslat();
  void kapat();
}
