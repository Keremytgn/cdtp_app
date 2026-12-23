import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Kaydedilmiş test sonucu. İçerik (`govde`) düz metin olarak saklanır ve SHA-256
/// özeti alınır. Her kayıt bir öncekinin özetini de taşır; bir kaydın içeriği
/// sonradan değişirse `zinciriDenetle` onu gösterir.
class Rapor {
  Rapor._(this.govde, this.ozet)
      : icerik = jsonDecode(govde) as Map<String, dynamic>;

  factory Rapor.yeni(Map<String, Object?> icerik, {required String oncekiOzet}) {
    final govde = jsonEncode({...icerik, 'oncekiOzet': oncekiOzet});
    return Rapor._(govde, _ozetle(govde));
  }

  factory Rapor.oku(String satir) {
    final m = jsonDecode(satir) as Map<String, dynamic>;
    return Rapor._(m['govde'] as String, m['ozet'] as String);
  }

  static const ilkOzet = 'ILK';

  final String govde;
  final String ozet;
  final Map<String, dynamic> icerik;

  String yaz() => jsonEncode({'govde': govde, 'ozet': ozet});

  bool get gecti => icerik['gecti'] == true;
  String get gorev => icerik['gorev'] as String;
  String get kaynak => icerik['kaynak'] as String;
  DateTime get baslangic => DateTime.parse(icerik['baslangic'] as String);
  double get sure => (icerik['sure'] as num).toDouble();
  List<Map<String, dynamic>> get kontroller =>
      (icerik['kontroller'] as List).cast<Map<String, dynamic>>();
  int get ornekSayisi => (icerik['ornekler'] as List).length;

  static String _ozetle(String s) => sha256.convert(utf8.encode(s)).toString();

  /// Sıralı kayıtların her biri için: değiştirilmemiş mi?
  static List<bool> zinciriDenetle(List<Rapor> kayitlar) {
    var onceki = ilkOzet;
    final sonuc = <bool>[];
    for (final r in kayitlar) {
      sonuc.add(_ozetle(r.govde) == r.ozet && r.icerik['oncekiOzet'] == onceki);
      onceki = r.ozet;
    }
    return sonuc;
  }
}
