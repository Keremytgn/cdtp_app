import 'package:cdtp_app/degerlendirme/degerlendirici.dart';
import 'package:cdtp_app/model/gorev.dart';
import 'package:cdtp_app/rapor/rapor.dart';
import 'package:cdtp_app/robot/sahte_dunya.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sahte dünyayı hızlandırılmış zamanda oynatır.
({double t, List<Kontrol> kontroller}) oynat(Gorev g, Senaryo s, {Yon yon = Yon.ileri}) {
  final d = Degerlendirici(g, hedefYon: yon);
  for (var i = 0;; i++) {
    final t = i / 10;
    final v = SahteDunya.hesapla(g, s, yon, t);
    d.hareketEkle(t, v.hareket);
    if (i % 10 == 0 && v.baglantiVar) d.telemetriEkle(t, v.telemetri);
    if (d.bittiMi(t)) return (t: t, kontroller: d.sonuc(t));
  }
}

List<String> kalanlar(List<Kontrol> k) =>
    [for (final x in k) if (!x.gecti) x.ad];

void main() {
  for (final g in Gorev.values) {
    test('${g.ad}: başarılı senaryo geçer', () {
      expect(kalanlar(oynat(g, Senaryo.basarili).kontroller), isEmpty);
    });
    test('${g.ad}: bağlantı kopunca kalır', () {
      expect(kalanlar(oynat(g, Senaryo.baglantiKopar).kontroller),
          contains('Bağlantı 2 sn’den fazla kopmadı'));
    });
  }

  test('geri yön de geçer', () {
    expect(kalanlar(oynat(Gorev.yonlendirme, Senaryo.basarili, yon: Yon.geri).kontroller),
        isEmpty);
  });

  test('başarısız senaryolar doğru nedenle kalır', () {
    expect(kalanlar(oynat(Gorev.statikDenge, Senaryo.basarisiz).kontroller),
        contains('Robot düşmedi'));
    expect(kalanlar(oynat(Gorev.yonlendirme, Senaryo.basarisiz).kontroller),
        ['Mesafe 0,8–1,2 m']);
    expect(kalanlar(oynat(Gorev.sarj, Senaryo.basarisiz).kontroller),
        ['Şarj 5 sn içinde başladı']);
    expect(kalanlar(oynat(Gorev.butunlesik, Senaryo.basarisiz).kontroller),
        contains('Kutu robotun üzerinde'));
  });

  test('değiştirilen kayıt yakalanır', () {
    final ornek = {'gorev': 'Statik Denge', 'gecti': false};
    final a = Rapor.yeni(ornek, oncekiOzet: Rapor.ilkOzet);
    final b = Rapor.yeni(ornek, oncekiOzet: a.ozet);
    expect(Rapor.zinciriDenetle([a, b]), [true, true]);

    // Kayıtlı metinde sonucu "geçti" yapmayı dene.
    final sahte = Rapor.oku(a.yaz().replaceAll('false', 'true'));
    expect(sahte.gecti, isTrue);
    expect(Rapor.zinciriDenetle([sahte, b]).first, isFalse);
  });
}
