import 'dart:math' as math;

import '../model/gorev.dart';
import '../model/olcumler.dart';

/// Geçti/kaldı sınırları. Şartname değerleri ile bizim seçtiklerimiz ayrı.
class Sinirlar {
  // Şartnameden
  static const dengeSuresi = 30.0;
  static const enAzMesafe = 0.8;
  static const enCokMesafe = 1.2;
  static const sarjSuresi = 5.0;
  static const hedefteBekleme = 5.0;
  static const enUzunKopma = 2.0;

  // Bizim seçimimiz; robotla denerken gözden geçirin.
  static const dusmeEgimi = 40.0;
  static const durmaSuresi = 3.0;
  static const hareketEsigi = 0.3;
  static const zamanAsimi = {
    Gorev.statikDenge: 32.0,
    Gorev.yonlendirme: 30.0,
    Gorev.sarj: 60.0,
    Gorev.butunlesik: 180.0,
  };
}

class Kontrol {
  const Kontrol(this.ad, this.gecti, this.olculen);
  final String ad;
  final bool gecti;
  final String olculen;

  Map<String, Object> toJson() => {'ad': ad, 'gecti': gecti, 'olculen': olculen};
}

/// Seçilen görevin kararını verir. Ekrandan, saatten ve bağlantıdan bağımsızdır;
/// zaman (t) testin başından beri geçen saniyedir ve dışarıdan verilir.
class Degerlendirici {
  Degerlendirici(this.gorev, {this.hedefYon = Yon.ileri});

  final Gorev gorev;
  final Yon hedefYon;

  bool _dustu = false;
  bool _kutuDustu = false;
  bool _koptu = false;
  bool _kameraVar = false;
  double _sonTelemetri = 0;
  HareketOlcumu? _ilk;
  double _ilerleme = 0;
  double _enUzak = 0;
  double? _durmaBasi;
  double _enUzunBekleme = 0;
  double? _yerlesme;
  double? _sarjBasi;

  /// Başlangıç yönünde alınan yol, metre. Geri gidişte eksi.
  double get ilerleme => _ilerleme;

  void telemetriEkle(double t, Telemetri v) {
    if (t - _sonTelemetri > Sinirlar.enUzunKopma) _koptu = true;
    _sonTelemetri = t;
    if (v.egim.abs() > Sinirlar.dusmeEgimi) _dustu = true;
    if (v.sarjOluyor) _sarjBasi ??= t;
  }

  void hareketEkle(double t, HareketOlcumu o) {
    _kameraVar = true;
    final ilk = _ilk ??= o;
    final dx = o.x - ilk.x;
    final dy = o.y - ilk.y;
    final a = ilk.aci * math.pi / 180;
    _ilerleme = dx * math.cos(a) + dy * math.sin(a);
    _enUzak = math.max(_enUzak, math.sqrt(dx * dx + dy * dy));
    if (!o.kutuUzerinde) _kutuDustu = true;
    if (o.istasyonda) _yerlesme ??= t;

    if (o.durum == HareketDurumu.duruyor) {
      final bas = _durmaBasi ??= t;
      if (_enUzak >= Sinirlar.enAzMesafe && _yerlesme == null) {
        _enUzunBekleme = math.max(_enUzunBekleme, t - bas);
      }
    } else {
      _durmaBasi = null;
    }
  }

  /// Test kendiliğinden bitmeli mi?
  bool bittiMi(double t) {
    if (t - _sonTelemetri > Sinirlar.enUzunKopma) _koptu = true;
    if (_dustu || _kutuDustu || _koptu) return true;
    if (t >= Sinirlar.zamanAsimi[gorev]!) return true;
    switch (gorev) {
      case Gorev.statikDenge:
        return t >= Sinirlar.dengeSuresi;
      case Gorev.yonlendirme:
        final bas = _durmaBasi;
        return _enUzak >= Sinirlar.hareketEsigi &&
            bas != null &&
            t - bas >= Sinirlar.durmaSuresi;
      case Gorev.sarj:
      case Gorev.butunlesik:
        final yer = _yerlesme;
        if (yer == null) return false;
        return _sarjBasi != null || t - yer > Sinirlar.sarjSuresi;
    }
  }

  List<Kontrol> sonuc(double t) {
    return [
      Kontrol('Robot düşmedi', !_dustu, _dustu ? 'Düştü' : 'Dengede'),
      Kontrol('Kutu robotun üzerinde', _kameraVar && !_kutuDustu,
          !_kameraVar ? 'Kamera verisi yok' : (_kutuDustu ? 'Düştü' : 'Yerinde')),
      Kontrol('Bağlantı 2 sn’den fazla kopmadı', !_koptu, _koptu ? 'Koptu' : 'Sürekli'),
      ...switch (gorev) {
        Gorev.statikDenge => [
            Kontrol('30 sn dengede kaldı', !_dustu && t >= Sinirlar.dengeSuresi,
                '${sayi(t, 1)} sn'),
          ],
        Gorev.yonlendirme => [
            Kontrol('Yön doğru', _yonDogru, _olculenYon),
            Kontrol(
                'Mesafe 0,8–1,2 m',
                _ilerleme.abs() >= Sinirlar.enAzMesafe &&
                    _ilerleme.abs() <= Sinirlar.enCokMesafe,
                '${sayi(_ilerleme.abs(), 2)} m'),
          ],
        Gorev.sarj => _sarjKontrolleri,
        Gorev.butunlesik => [
            Kontrol('Hedefe gitti (en az 0,8 m)', _enUzak >= Sinirlar.enAzMesafe,
                '${sayi(_enUzak, 2)} m'),
            Kontrol('Hedefte 5 sn bekledi', _enUzunBekleme >= Sinirlar.hedefteBekleme,
                '${sayi(_enUzunBekleme, 1)} sn'),
            ..._sarjKontrolleri,
          ],
      },
    ];
  }

  bool get _yonDogru =>
      _ilerleme.abs() >= Sinirlar.hareketEsigi &&
      (hedefYon == Yon.geri ? _ilerleme < 0 : _ilerleme > 0);

  String get _olculenYon {
    if (_ilerleme.abs() < Sinirlar.hareketEsigi) return 'Hareket yok';
    return _ilerleme > 0 ? 'İleri' : 'Geri';
  }

  List<Kontrol> get _sarjKontrolleri {
    final yer = _yerlesme;
    final sarj = _sarjBasi;
    // Telemetri 1 Hz olduğundan bu süre en fazla 1 sn uzun ölçülebilir.
    final gecen = yer == null || sarj == null ? null : math.max(0.0, sarj - yer);
    return [
      Kontrol('İstasyona yerleşti', yer != null,
          yer == null ? 'Yerleşmedi' : '${sayi(yer, 1)}. saniyede'),
      Kontrol('Şarj 5 sn içinde başladı', gecen != null && gecen <= Sinirlar.sarjSuresi,
          gecen == null ? 'Başlamadı' : '${sayi(gecen, 1)} sn'),
    ];
  }
}

/// Türkçe ondalık yazım: 1.25 -> 1,25
String sayi(double v, int basamak) => v.toStringAsFixed(basamak).replaceAll('.', ',');
