import 'package:flutter/cupertino.dart';

import '../degerlendirme/degerlendirici.dart';
import '../model/gorev.dart';
import '../oturum.dart';
import '../robot/sahte_dunya.dart';
import 'cizimler.dart';
import 'ortak.dart';
import 'sonuc_ekrani.dart';

class TestEkrani extends StatefulWidget {
  const TestEkrani({super.key, required this.oturum, required this.gorev});
  final Oturum oturum;
  final Gorev gorev;

  @override
  State<TestEkrani> createState() => _TestEkraniState();
}

class _TestEkraniState extends State<TestEkrani> {
  Yon _hedefYon = Yon.ileri;

  Oturum get _oturum => widget.oturum;

  @override
  void initState() {
    super.initState();
    _oturum.iz.clear();
  }

  @override
  void dispose() {
    // Ekran başka bir yolla kapanırsa test açık kalmasın.
    if (_oturum.calisiyor) Future.microtask(_oturum.bitir);
    super.dispose();
  }

  Future<void> _baslat() async {
    try {
      final rapor = await _oturum.baslat(widget.gorev, _hedefYon);
      if (!mounted) return;
      await Navigator.of(context).push(
        CupertinoPageRoute<void>(builder: (_) => SonucEkrani(rapor: rapor)),
      );
    } catch (e) {
      if (!mounted) return;
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Rapor kaydedilemedi'),
          content: Text('Testi yeniden çalıştır.\n$e'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Kapat'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _cikisSor() async {
    final bitsin = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Test sürüyor'),
        content: const Text('Şimdi bitirirsen o anki sonuçla kaydedilir.'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Teste Dön'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Testi Bitir'),
          ),
        ],
      ),
    );
    if (bitsin == true) await _oturum.bitir();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _oturum,
      builder: (context, _) {
        final o = _oturum;
        return PopScope<Object?>(
          canPop: !o.calisiyor,
          onPopInvokedWithResult: (cikti, _) {
            if (!cikti) _cikisSor();
          },
          child: CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(
              middle: Text(widget.gorev.ad),
              previousPageTitle: 'Testler',
            ),
            child: SafeArea(
              child: Column(children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(top: 16),
                    children: [
                      _sahne(o),
                      if (!o.calisiyor) ..._ayarlar(o),
                      _kosullar(o),
                      _canliDegerler(o),
                    ],
                  ),
                ),
                _altDugme(o),
              ]),
            ),
          ),
        );
      },
    );
  }

  /// Görevin en önemli bilgisi üstte: dengede robotun eğimi, diğerlerinde yolu.
  Widget _sahne(Oturum o) {
    final denge = widget.gorev == Gorev.statikDenge;
    return Kart(
      dolgu: EdgeInsets.zero,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: BaglantiDurumu(oturum: o),
        ),
        SizedBox(
          height: 210,
          child: denge
              ? EgimGostergesi(
                  egim: o.telemetri?.egim,
                  kutuVar: o.hareket?.kutuUzerinde ?? true,
                )
              : KonumGorunumu(iz: List.of(o.iz), robot: o.hareket),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: _buyuk('Süre', '${sayi(o.calisiyor ? o.sure : 0, 1)} sn'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: denge
                  ? _buyuk('Eğim', o.telemetri == null ? '—' : egimYaz(o.telemetri!.egim))
                  : _buyuk('Mesafe',
                      '${sayi(o.calisiyor ? o.ilerleme.abs() : 0, 2)} m'),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buyuk(String ad, String deger) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ad, style: yaziStili(context, boyut: 13, renk: Renk.ikincil)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(deger,
                style: yaziStili(context,
                    boyut: 34, kalinlik: FontWeight.w700, sabitRakam: true)),
          ),
        ],
      );

  List<Widget> _ayarlar(Oturum o) => [
        if (widget.gorev == Gorev.yonlendirme)
          _secim<Yon>(
            'Beklenen yön',
            const {Yon.ileri: 'İleri', Yon.geri: 'Geri'},
            _hedefYon,
            (y) => setState(() => _hedefYon = y),
          ),
        if (o.sahteDunya != null)
          _secim<Senaryo>(
            'Sahte veri senaryosu',
            {for (final s in Senaryo.values) s: s.ad},
            o.sahteDunya!.senaryo,
            (s) => setState(() => o.sahteDunya!.senaryo = s),
          ),
      ];

  Widget _secim<T extends Object>(
      String baslik, Map<T, String> secenekler, T secili, ValueChanged<T> degisti) {
    return Kart(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(baslik, style: yaziStili(context, boyut: 15, renk: Renk.ikincil)),
        const SizedBox(height: 10),
        CupertinoSlidingSegmentedControl<T>(
          groupValue: secili,
          children: {
            for (final e in secenekler.entries)
              e.key: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(e.value,
                    textAlign: TextAlign.center, style: yaziStili(context, boyut: 14)),
              ),
          },
          onValueChanged: (v) {
            if (v != null) degisti(v);
          },
        ),
      ]),
    );
  }

  Widget _kosullar(Oturum o) {
    // Test başlamadan koşullar boş daire olarak görünür: neyin ölçüleceği baştan belli.
    final liste =
        o.calisiyor ? o.kosullar : Degerlendirici(widget.gorev, hedefYon: _hedefYon).sonuc(0);
    return Kart(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Geçme koşulları',
            style: yaziStili(context, boyut: 17, kalinlik: FontWeight.w600)),
        const SizedBox(height: 4),
        for (final k in liste)
          KosulSatiri(
            ad: k.ad,
            hal: o.calisiyor && k.gecti ? KosulHali.tamam : KosulHali.bekliyor,
            olculen: o.calisiyor ? k.olculen : null,
          ),
      ]),
    );
  }

  Widget _canliDegerler(Oturum o) {
    final v = o.telemetri;
    final satirlar = {
      'Hareket': o.durum?.ad ?? '—',
      'Yön': o.hareket?.yon.ad ?? '—',
      'Eğim': v == null ? '—' : egimYaz(v.egim),
      'Şarj': v == null ? '—' : (v.sarjOluyor ? 'Oluyor' : 'Yok'),
      'Pil': v == null ? '—' : '%${v.pilYuzde}',
    };
    return Kart(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Robot', style: yaziStili(context, boyut: 17, kalinlik: FontWeight.w600)),
        const SizedBox(height: 4),
        for (final s in satirlar.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              Expanded(child: Text(s.key, style: yaziStili(context, boyut: 16))),
              Flexible(
                child: Text(s.value,
                    textAlign: TextAlign.end,
                    style: yaziStili(context,
                        boyut: 16, renk: Renk.ikincil, sabitRakam: true)),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _altDugme(Oturum o) {
    final bekliyor = !o.calisiyor && !o.bagli;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (bekliyor)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('Robot bağlanınca testi başlatabilirsin.',
                textAlign: TextAlign.center,
                style: yaziStili(context, boyut: 13, renk: Renk.ikincil)),
          ),
        CupertinoButton.filled(
          color: Renk.bul(context, o.calisiyor ? Renk.kaldi : Renk.vurgu),
          foregroundColor:
              Renk.bul(context, o.calisiyor ? Renk.kaldiUstu : Renk.vurguUstu),
          onPressed: o.calisiyor ? o.bitir : (o.bagli ? _baslat : null),
          child: Text(o.calisiyor ? 'Testi Bitir' : 'Testi Başlat'),
        ),
      ]),
    );
  }
}
