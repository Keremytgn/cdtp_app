import 'dart:async';

import '../model/gorev.dart';
import '../model/olcumler.dart';
import 'robot_kaynagi.dart';
import 'sahte_dunya.dart';

class SahteRobot implements RobotKaynagi {
  SahteRobot(this._dunya);

  final SahteDunya _dunya;
  final _kanal = StreamController<Telemetri>.broadcast();
  Timer? _zamanlayici;

  @override
  String get kaynakAdi => 'SAHTE VERİ';

  @override
  Stream<Telemetri> get akis => _kanal.stream;

  @override
  Future<void> baglan() async {
    _zamanlayici?.cancel();
    _yayinla();
    _zamanlayici = Timer.periodic(const Duration(seconds: 1), (_) => _yayinla());
  }

  void _yayinla() {
    final d = _dunya.simdi;
    if (d.baglantiVar) _kanal.add(d.telemetri);
  }

  @override
  Future<void> gorevBaslat(Gorev gorev, Yon hedefYon) async =>
      _dunya.baslat(gorev, hedefYon);

  @override
  Future<void> gorevBitir() async => _dunya.bitir();

  @override
  void kapat() {
    _zamanlayici?.cancel();
    _kanal.close();
  }
}
