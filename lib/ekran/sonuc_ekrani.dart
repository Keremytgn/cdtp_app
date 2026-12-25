import 'package:flutter/cupertino.dart';

import '../degerlendirme/degerlendirici.dart';
import '../rapor/rapor.dart';
import 'ortak.dart';

String tarihYaz(DateTime d) {
  String iki(int n) => n.toString().padLeft(2, '0');
  return '${iki(d.day)}.${iki(d.month)}.${d.year} ${iki(d.hour)}:${iki(d.minute)}';
}

class SonucEkrani extends StatelessWidget {
  const SonucEkrani({super.key, required this.rapor, this.saglam = true});
  final Rapor rapor;

  /// Kayıt zinciri denetiminden geçti mi?
  final bool saglam;

  @override
  Widget build(BuildContext context) {
    final gecti = rapor.gecti && saglam;
    final renk = Renk.bul(context, gecti ? Renk.gecti : Renk.kaldi);
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Test raporu')),
      child: SafeArea(
        child: ListView(padding: const EdgeInsets.only(top: 24), children: [
          Icon(
            gecti ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.xmark_circle_fill,
            color: renk,
            size: 72,
          ),
          const SizedBox(height: 8),
          Text(
            !saglam ? 'Geçersiz' : (gecti ? 'Geçti' : 'Kaldı'),
            textAlign: TextAlign.center,
            style: yaziStili(context, boyut: 34, kalinlik: FontWeight.w700, renk: renk),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Text(
              saglam
                  ? '${rapor.gorev}, ${sayi(rapor.sure, 1)} sn'
                  : 'Bu kaydın içeriği sonradan değiştirilmiş.',
              textAlign: TextAlign.center,
              style: yaziStili(context, renk: Renk.ikincil),
            ),
          ),
          Kart(
            child: Column(children: [
              for (final k in rapor.kontroller)
                KosulSatiri(
                  ad: k['ad'] as String,
                  hal: k['gecti'] == true ? KosulHali.tamam : KosulHali.olmadi,
                  olculen: k['olculen'] as String,
                ),
            ]),
          ),
          Kart(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _bilgi(context, 'Başlangıç', tarihYaz(rapor.baslangic)),
              _bilgi(context, 'Kaynak', rapor.kaynak),
              _bilgi(context, 'Kayıtlı ölçüm', '${rapor.ornekSayisi}'),
              const SizedBox(height: 8),
              Text('Değişmezlik özeti: ${rapor.ozet}',
                  style: yaziStili(context, boyut: 12, renk: Renk.ikincil)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _bilgi(BuildContext context, String ad, String deger) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: Text(ad, style: yaziStili(context, boyut: 16))),
          Expanded(
            flex: 3,
            child: Text(deger,
                textAlign: TextAlign.end,
                style: yaziStili(context, boyut: 15, renk: Renk.ikincil)),
          ),
        ]),
      );
}
