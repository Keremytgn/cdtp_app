import 'dart:math' as math;

import '../model/gorev.dart';
import '../model/olcumler.dart';

enum Senaryo {
  basarili('Başarılı'),
  basarisiz('Başarısız'),
  baglantiKopar('Bağlantı kopar');

  const Senaryo(this.ad);
  final String ad;
}

class SahteDurum {
  const SahteDurum(this.telemetri, this.hareket, {this.baglantiVar = true});
  final Telemetri telemetri;
  final HareketOlcumu hareket;
  final bool baglantiVar;
}

/// Sahte robot ile sahte kameranın ortak dünyası. İkisi aynı olayı anlatsın diye
/// her şey tek bir zaman fonksiyonundan (`hesapla`) üretilir.
class SahteDunya {
  Senaryo senaryo = Senaryo.basarili;
  Gorev? _gorev;
  Yon _hedefYon = Yon.ileri;
  final Stopwatch _saat = Stopwatch();

  void baslat(Gorev gorev, Yon hedefYon) {
    _gorev = gorev;
    _hedefYon = hedefYon;
    _saat
      ..reset()
      ..start();
  }

  void bitir() {
    _gorev = null;
    _saat.stop();
  }

  SahteDurum get simdi {
    final g = _gorev;
    if (g == null) return _kur();
    return hesapla(g, senaryo, _hedefYon, _saat.elapsedMilliseconds / 1000);
  }

  static SahteDurum _kur({
    double egim = 0.4,
    bool sarj = false,
    String mod = 'DENGE',
    double x = 0,
    double y = 0,
    double aci = 0,
    HareketDurumu durum = HareketDurumu.duruyor,
    Yon yon = Yon.yok,
    bool kutu = true,
    bool istasyonda = false,
    bool baglanti = true,
  }) {
    return SahteDurum(
      Telemetri(egim: egim, sarjOluyor: sarj, pilYuzde: 78, mod: mod),
      HareketOlcumu(
        x: x,
        y: y,
        aci: aci,
        durum: durum,
        yon: yon,
        kutuUzerinde: kutu,
        istasyonda: istasyonda,
      ),
      baglantiVar: baglanti,
    );
  }

  /// t0 ile t1 arasında 0'dan 1'e giden oran.
  static double _oran(double t, double t0, double t1) =>
      ((t - t0) / (t1 - t0)).clamp(0.0, 1.0).toDouble();

  static SahteDurum hesapla(Gorev gorev, Senaryo senaryo, Yon hedefYon, double t) {
    final kotu = senaryo == Senaryo.basarisiz;
    final baglanti = !(senaryo == Senaryo.baglantiKopar && t > 3);
    final salinim = 0.8 * math.sin(2 * t) + 0.3 * math.sin(5.3 * t);

    switch (gorev) {
      case Gorev.statikDenge:
        // Kötü senaryo: 12. saniyede düşer.
        final dusme = kotu ? 60 * _oran(t, 12, 13) : 0.0;
        return _kur(egim: salinim + dusme, baglanti: baglanti);

      case Gorev.yonlendirme:
        // 0,2 m/sn. İyi senaryo 1,0 m, kötü senaryo 0,6 m gider.
        final bitis = kotu ? 5.0 : 7.0;
        final yol = 0.2 * (t.clamp(2.0, bitis) - 2.0);
        final isaret = hedefYon == Yon.geri ? -1.0 : 1.0;
        final gidiyor = t >= 2 && t < bitis;
        return _kur(
          egim: salinim + (gidiyor ? isaret * 2.5 : 0),
          mod: 'ELDİVEN SÜRÜŞÜ',
          x: isaret * yol,
          durum: gidiyor ? HareketDurumu.ilerliyor : HareketDurumu.duruyor,
          yon: gidiyor ? hedefYon : Yon.yok,
          baglanti: baglanti,
        );

      case Gorev.sarj:
        // İstasyona 30 cm kala başlar. Kötü senaryoda şarj hiç başlamaz.
        final yerlesti = t >= 5;
        final sarj = !kotu && t >= 5.5;
        return _kur(
          egim: yerlesti ? -8 : salinim,
          sarj: sarj,
          mod: sarj ? 'ŞARJ' : 'OTONOM YANAŞMA',
          x: 0.30 * _oran(t, 1, 4.75),
          durum: t >= 1 && t < 4.75 ? HareketDurumu.ilerliyor : HareketDurumu.duruyor,
          yon: t >= 1 && t < 4.75 ? Yon.ileri : Yon.yok,
          istasyonda: yerlesti,
          baglanti: baglanti,
        );

      case Gorev.butunlesik:
        // 5 sn bekle, 1 m git, sola dön, 5,5 sn bekle, istasyona git, şarj ol.
        // Kötü senaryoda kutu 14. saniyede düşer.
        final yerlesti = t >= 24;
        final sarj = t >= 24.5;
        var durum = HareketDurumu.duruyor;
        var yon = Yon.yok;
        if ((t >= 5 && t < 10) || (t >= 17 && t < 23.9)) {
          durum = HareketDurumu.ilerliyor;
          yon = Yon.ileri;
        } else if (t >= 10 && t < 11.5) {
          durum = HareketDurumu.donuyor;
          yon = Yon.sol;
        }
        return _kur(
          egim: yerlesti ? -8 : salinim,
          sarj: sarj,
          mod: sarj ? 'ŞARJ' : (t > 20.75 ? 'OTONOM YANAŞMA' : 'ELDİVEN SÜRÜŞÜ'),
          x: _oran(t, 5, 10),
          y: 0.75 * _oran(t, 17, 20.75) + 0.25 * _oran(t, 20.75, 23.9),
          aci: 90 * _oran(t, 10, 11.5),
          durum: durum,
          yon: yon,
          kutu: !(kotu && t >= 14),
          istasyonda: yerlesti,
          baglanti: baglanti,
        );
    }
  }
}
