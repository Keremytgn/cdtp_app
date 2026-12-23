/// Şartname 5.2: test edilecek dört görev.
enum Gorev {
  statikDenge('Statik Denge', 'Modül A', '30 sn dengede kalma'),
  yonlendirme('Robot Yönlendirmesi', 'Modül B', 'Doğru yön ve 0,8–1,2 m mesafe'),
  sarj('Şarj Etme', 'Modül C', 'Şarjın 5 sn içinde başlaması'),
  butunlesik('Bütünleşik Görev', 'Modül E', 'İlaç kutusunun taşınması ve şarj');

  const Gorev(this.ad, this.modul, this.olcut);
  final String ad;
  final String modul;
  final String olcut;
}

enum Yon {
  yok('—'),
  ileri('İleri'),
  geri('Geri'),
  sol('Sol'),
  sag('Sağ');

  const Yon(this.ad);
  final String ad;
}

enum HareketDurumu {
  duruyor('Statik denge'),
  ilerliyor('Hareket ediyor'),
  donuyor('Dönüyor'),
  toparlaniyor('Toparlanıyor');

  const HareketDurumu(this.ad);
  final String ad;
}
