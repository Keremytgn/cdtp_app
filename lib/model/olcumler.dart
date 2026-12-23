import 'gorev.dart';

/// Robottan saniyede bir gelen bilgi.
class Telemetri {
  const Telemetri({
    required this.egim,
    required this.sarjOluyor,
    required this.pilYuzde,
    required this.mod,
  });

  /// Gövde eğimi, derece. Öne eğim artı.
  final double egim;
  final bool sarjOluyor;
  final int pilYuzde;
  final String mod;
}

/// Kameradan gelen ölçüm. Konum metre, açı derece.
class HareketOlcumu {
  const HareketOlcumu({
    required this.x,
    required this.y,
    required this.aci,
    required this.durum,
    required this.yon,
    required this.kutuUzerinde,
    required this.istasyonda,
  });

  final double x;
  final double y;
  final double aci;
  final HareketDurumu durum;
  final Yon yon;
  final bool kutuUzerinde;
  final bool istasyonda;
}
