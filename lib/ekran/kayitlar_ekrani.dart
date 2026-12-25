import 'package:flutter/cupertino.dart';

import '../rapor/rapor.dart';
import '../rapor/rapor_deposu.dart';
import 'ortak.dart';
import 'sonuc_ekrani.dart';

class KayitlarEkrani extends StatefulWidget {
  const KayitlarEkrani({super.key, required this.depo});
  final RaporDeposu depo;

  @override
  State<KayitlarEkrani> createState() => _KayitlarEkraniState();
}

class _KayitlarEkraniState extends State<KayitlarEkrani> {
  late Future<List<Rapor>> _kayitlar = widget.depo.hepsi();

  @override
  void initState() {
    super.initState();
    widget.depo.surum.addListener(_yenile);
  }

  @override
  void dispose() {
    widget.depo.surum.removeListener(_yenile);
    super.dispose();
  }

  void _yenile() {
    setState(() {
      _kayitlar = widget.depo.hepsi();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(slivers: [
        const CupertinoSliverNavigationBar(largeTitle: Text('Kayıtlar')),
        FutureBuilder<List<Rapor>>(
          future: _kayitlar,
          builder: (context, s) {
            final liste = s.data;
            if (s.hasError) return _mesaj('Kayıtlar okunamadı', '${s.error}');
            if (liste == null) {
              return const SliverFillRemaining(
                  hasScrollBody: false, child: Center(child: CupertinoActivityIndicator()));
            }
            if (liste.isEmpty) {
              return _mesaj('Henüz kayıt yok',
                  'Testler sekmesinden bir görev çalıştır. Sonucu burada görünür.');
            }
            return SliverToBoxAdapter(child: _liste(liste));
          },
        ),
        const SliverSafeArea(top: false, sliver: SliverToBoxAdapter(child: SizedBox(height: 16))),
      ]),
    );
  }

  Widget _mesaj(String baslik, String metin) => SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(baslik,
                textAlign: TextAlign.center,
                style: yaziStili(context, boyut: 22, kalinlik: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(metin,
                textAlign: TextAlign.center, style: yaziStili(context, renk: Renk.ikincil)),
          ]),
        ),
      );

  Widget _liste(List<Rapor> liste) {
    final saglam = Rapor.zinciriDenetle(liste);
    return CupertinoListSection.insetGrouped(
      children: [
        for (var i = liste.length - 1; i >= 0; i--)
          CupertinoListTile.notched(
            leading: Icon(
              liste[i].gecti && saglam[i]
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.xmark_circle_fill,
              color: Renk.bul(
                  context, liste[i].gecti && saglam[i] ? Renk.gecti : Renk.kaldi),
            ),
            title: Text(liste[i].gorev),
            subtitle: Text(tarihYaz(liste[i].baslangic),
                style: yaziStili(context, boyut: 13, renk: Renk.ikincil)),
            additionalInfo: Text(
                !saglam[i] ? 'Değiştirilmiş' : (liste[i].gecti ? 'Geçti' : 'Kaldı'),
                style: yaziStili(context, boyut: 15, renk: Renk.ikincil)),
            trailing: const CupertinoListTileChevron(),
            onTap: () => Navigator.of(context, rootNavigator: true).push(
              CupertinoPageRoute<void>(
                builder: (_) => SonucEkrani(rapor: liste[i], saglam: saglam[i]),
              ),
            ),
          ),
      ],
    );
  }
}
