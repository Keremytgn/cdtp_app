import 'package:shared_preferences/shared_preferences.dart';

import 'rapor.dart';

/// Kayıtlara yalnızca ekleme yapılır; değiştirme ya da silme işlevi bilerek yok.
class RaporDeposu {
  static const _anahtar = 'raporlar';

  Future<List<Rapor>> hepsi() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList(_anahtar) ?? []).map(Rapor.oku).toList();
  }

  Future<Rapor> ekle(Map<String, Object?> icerik) async {
    final p = await SharedPreferences.getInstance();
    final satirlar = p.getStringList(_anahtar) ?? [];
    final onceki = satirlar.isEmpty ? Rapor.ilkOzet : Rapor.oku(satirlar.last).ozet;
    final rapor = Rapor.yeni(icerik, oncekiOzet: onceki);
    final yazildi = await p.setStringList(_anahtar, [...satirlar, rapor.yaz()]);
    if (!yazildi) throw StateError('Rapor cihaza yazılamadı');
    return rapor;
  }
}
