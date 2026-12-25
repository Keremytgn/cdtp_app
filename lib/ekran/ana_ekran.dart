import 'package:flutter/cupertino.dart';

import '../model/gorev.dart';
import '../oturum.dart';
import 'ortak.dart';
import 'test_ekrani.dart';

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key, required this.oturum});
  final Oturum oturum;

  static const _simgeler = {
    Gorev.statikDenge: CupertinoIcons.gauge,
    Gorev.yonlendirme: CupertinoIcons.arrow_up_down,
    Gorev.sarj: CupertinoIcons.bolt_fill,
    Gorev.butunlesik: CupertinoIcons.cube_box,
  };

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(slivers: [
        const CupertinoSliverNavigationBar(largeTitle: Text('Testler')),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Kart(
              child: ListenableBuilder(
                listenable: oturum,
                builder: (context, _) => _RobotOzeti(oturum: oturum),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: CupertinoListSection.insetGrouped(
            header: Text('Görev seç', style: yaziStili(context, boyut: 20, kalinlik: FontWeight.w600)),
            children: [
              for (final g in Gorev.values)
                CupertinoListTile.notched(
                  leading: Icon(_simgeler[g], color: Renk.bul(context, Renk.vurgu)),
                  title: Text(g.ad),
                  subtitle: Text(g.olcut,
                      style: yaziStili(context, boyut: 13, renk: Renk.ikincil)),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    CupertinoPageRoute<void>(
                      builder: (_) => TestEkrani(oturum: oturum, gorev: g),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SliverSafeArea(top: false, sliver: SliverToBoxAdapter(child: SizedBox(height: 16))),
      ]),
    );
  }
}

class _RobotOzeti extends StatelessWidget {
  const _RobotOzeti({required this.oturum});
  final Oturum oturum;

  @override
  Widget build(BuildContext context) {
    final v = oturum.telemetri;
    return Column(children: [
      BaglantiDurumu(oturum: oturum),
      const SizedBox(height: 14),
      Row(children: [
        _deger(context, 'Eğim', v == null ? '—' : egimYaz(v.egim)),
        _deger(context, 'Pil', v == null ? '—' : '%${v.pilYuzde}'),
        _deger(context, 'Şarj', v == null ? '—' : (v.sarjOluyor ? 'Oluyor' : 'Yok')),
      ]),
    ]);
  }

  Widget _deger(BuildContext context, String ad, String deger) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ad, style: yaziStili(context, boyut: 13, renk: Renk.ikincil)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(deger,
                style: yaziStili(context,
                    boyut: 22, kalinlik: FontWeight.w600, sabitRakam: true)),
          ),
        ]),
      );
}
