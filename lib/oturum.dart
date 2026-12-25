import 'dart:async';

import 'package:flutter/foundation.dart';

import 'degerlendirme/degerlendirici.dart';
import 'kamera/hareket_kaynagi.dart';
import 'model/gorev.dart';
import 'model/olcumler.dart';
import 'rapor/rapor.dart';
import 'rapor/rapor_deposu.dart';
import 'robot/robot_kaynagi.dart';
import 'robot/sahte_dunya.dart';

/// Robotu, kamerayı, değerlendirmeyi ve kaydı birbirine bağlar.
class Oturum extends ChangeNotifier {
  Oturum({
    required this.robot,
    required this.kamera,
    required this.depo,
    this.sahteDunya,
  });

  final RobotKaynagi robot;
  final HareketKaynagi kamera;
  final RaporDeposu depo;

  /// Yalnızca sahte veriyle çalışırken dolu; senaryo seçimi için.
  final SahteDunya? sahteDunya;

  Telemetri? telemetri;
  HareketOlcumu? hareket;
  String? hata;
  bool calisiyor = false;
  final List<HareketOlcumu> iz = [];

  final Stopwatch _saat = Stopwatch();
  final Stopwatch _sonVeri = Stopwatch();
  final List<StreamSubscription<Object>> _abonelikler = [];
  final List<Map<String, Object>> _ornekler = [];
  Timer? _tik;
  Degerlendirici? _deger;
  DateTime? _baslangic;
  Completer<Rapor>? _bitis;
  bool _kapandi = false;

  double get sure => _saat.elapsedMilliseconds / 1000;
  double get ilerleme => _deger?.ilerleme ?? 0;

  /// Koşulların şu anki hâli; test sürerken ekranda canlı gösterilir.
  List<Kontrol> get kosullar => _deger?.sonuc(sure) ?? const [];

  bool get bagli =>
      telemetri != null &&
      _sonVeri.elapsedMilliseconds <= Sinirlar.enUzunKopma * 1000;

  /// Kamera robotun durduğunu, eğim ise sallandığını söylüyorsa: toparlanıyor.
  HareketDurumu? get durum {
    final h = hareket;
    if (h == null) return null;
    final egik = (telemetri?.egim.abs() ?? 0) > 5;
    if (h.durum == HareketDurumu.duruyor && egik && !h.istasyonda) {
      return HareketDurumu.toparlaniyor;
    }
    return h.durum;
  }

  Future<void> hazirla() async {
    _abonelikler
      ..add(robot.akis.listen(_telemetriGeldi))
      ..add(kamera.akis.listen(_hareketGeldi));
    _tik = Timer.periodic(const Duration(milliseconds: 100), (_) => _denetle());
    try {
      await robot.baglan();
      await kamera.baslat();
    } catch (e) {
      hata = 'Bağlantı kurulamadı: $e';
      notifyListeners();
    }
  }

  void _telemetriGeldi(Telemetri v) {
    telemetri = v;
    _sonVeri
      ..reset()
      ..start();
    if (!calisiyor) return;
    _deger?.telemetriEkle(sure, v);
    _ornekler.add({
      't': sure,
      'egim': v.egim,
      'sarj': v.sarjOluyor,
      'pil': v.pilYuzde,
      'mod': v.mod,
      'durum': durum?.ad ?? '',
      'yon': hareket?.yon.ad ?? '',
      'x': hareket?.x ?? 0,
      'y': hareket?.y ?? 0,
    });
  }

  void _hareketGeldi(HareketOlcumu o) {
    hareket = o;
    if (!calisiyor) return;
    iz.add(o);
    _deger?.hareketEkle(sure, o);
  }

  void _denetle() {
    if (calisiyor && _deger!.bittiMi(sure)) unawaited(bitir());
    notifyListeners();
  }

  /// Testi başlatır; test bitip rapor kaydedilince tamamlanır.
  Future<Rapor> baslat(Gorev gorev, Yon hedefYon) {
    if (calisiyor) throw StateError('Zaten bir test sürüyor');
    final bitis = _bitis = Completer<Rapor>();
    _deger = Degerlendirici(gorev, hedefYon: hedefYon);
    _baslangic = DateTime.now();
    iz.clear();
    _ornekler.clear();
    unawaited(robot.gorevBaslat(gorev, hedefYon));
    _saat
      ..reset()
      ..start();
    calisiyor = true;
    notifyListeners();
    return bitis.future;
  }

  Future<void> bitir() async {
    if (!calisiyor) return;
    calisiyor = false;
    _saat.stop();
    final t = sure;
    final deger = _deger!;
    final kontroller = deger.sonuc(t);
    unawaited(robot.gorevBitir());
    try {
      final rapor = await depo.ekle({
        'gorev': deger.gorev.ad,
        'hedefYon': deger.gorev == Gorev.yonlendirme ? deger.hedefYon.ad : null,
        'kaynak': '${robot.kaynakAdi} / ${kamera.kaynakAdi}',
        'baslangic': _baslangic!.toIso8601String(),
        'sure': t,
        'gecti': kontroller.every((k) => k.gecti),
        'kontroller': [for (final k in kontroller) k.toJson()],
        'ornekler': List.of(_ornekler),
      });
      _bitis!.complete(rapor);
    } catch (e) {
      _bitis!.completeError(e);
    }
    if (!_kapandi) notifyListeners();
  }

  @override
  void dispose() {
    _kapandi = true;
    _tik?.cancel();
    for (final a in _abonelikler) {
      a.cancel();
    }
    robot.kapat();
    kamera.kapat();
    super.dispose();
  }
}
