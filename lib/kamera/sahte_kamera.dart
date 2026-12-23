import 'dart:async';

import '../model/olcumler.dart';
import '../robot/sahte_dunya.dart';
import 'hareket_kaynagi.dart';

class SahteKamera implements HareketKaynagi {
  SahteKamera(this._dunya);

  final SahteDunya _dunya;
  final _kanal = StreamController<HareketOlcumu>.broadcast();
  Timer? _zamanlayici;

  @override
  String get kaynakAdi => 'SAHTE KAMERA';

  @override
  Stream<HareketOlcumu> get akis => _kanal.stream;

  @override
  Future<void> baslat() async {
    _zamanlayici?.cancel();
    _zamanlayici = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => _kanal.add(_dunya.simdi.hareket),
    );
  }

  @override
  void kapat() {
    _zamanlayici?.cancel();
    _kanal.close();
  }
}
