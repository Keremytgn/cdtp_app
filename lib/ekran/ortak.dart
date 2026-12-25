import 'package:flutter/cupertino.dart';

import '../degerlendirme/degerlendirici.dart';
import '../oturum.dart';

/// Uygulamanın renkleri. Her renk tek bir anlam taşır ve açık/koyu karşılığı vardır.
/// Metin karşıtlıkları zeminlerine karşı en az 4,5:1 olacak şekilde seçildi.
abstract final class Renk {
  static const vurgu = CupertinoDynamicColor.withBrightness(
      color: Color(0xFF0B6B63), darkColor: Color(0xFF5CCBBF));
  static const vurguUstu = CupertinoDynamicColor.withBrightness(
      color: Color(0xFFFFFFFF), darkColor: Color(0xFF06302C));
  static const gecti = CupertinoDynamicColor.withBrightness(
      color: Color(0xFF1B7A43), darkColor: Color(0xFF55C98A));
  static const kaldi = CupertinoDynamicColor.withBrightness(
      color: Color(0xFFC02A2A), darkColor: Color(0xFFFF7A70));
  static const kaldiUstu = CupertinoDynamicColor.withBrightness(
      color: Color(0xFFFFFFFF), darkColor: Color(0xFF3A0A06));
  static const ikincil = CupertinoDynamicColor.withBrightness(
      color: Color(0xFF62626A), darkColor: Color(0xFFA5A5AD));
  static const hucre = CupertinoColors.secondarySystemGroupedBackground;

  /// Rengin o anki görünüme (açık/koyu) uygun hâli.
  static Color bul(BuildContext context, Color c) =>
      CupertinoDynamicColor.resolve(c, context);
}

/// iOS yazı ölçeği: 17 gövde, 15 yardımcı, 13 dipnot.
TextStyle yaziStili(
  BuildContext context, {
  double boyut = 17,
  FontWeight kalinlik = FontWeight.w400,
  Color renk = CupertinoColors.label,
  bool sabitRakam = false,
}) {
  return CupertinoTheme.of(context).textTheme.textStyle.copyWith(
        fontSize: boyut,
        fontWeight: kalinlik,
        color: Renk.bul(context, renk),
        fontFeatures: sabitRakam ? const [FontFeature.tabularFigures()] : null,
      );
}

/// Yuvarlak köşeli içerik kartı.
class Kart extends StatelessWidget {
  const Kart({super.key, required this.child, this.dolgu = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets dolgu;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: dolgu,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Renk.bul(context, Renk.hucre),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

/// Bağlantı bilgisi: renk + simge + yazı birlikte; anlam yalnız renge kalmaz.
class BaglantiDurumu extends StatelessWidget {
  const BaglantiDurumu({super.key, required this.oturum});
  final Oturum oturum;

  @override
  Widget build(BuildContext context) {
    final bagli = oturum.bagli;
    final renk = Renk.bul(context, bagli ? Renk.gecti : Renk.kaldi);
    final metin = oturum.hata ??
        (bagli
            ? 'Robota bağlı'
            : oturum.telemetri == null
                ? 'Robot bekleniyor…'
                : 'Bağlantı koptu');
    return Row(children: [
      Icon(bagli ? CupertinoIcons.wifi : CupertinoIcons.wifi_slash, color: renk, size: 20),
      const SizedBox(width: 8),
      Expanded(
        child: Text(metin,
            style: yaziStili(context, boyut: 15, kalinlik: FontWeight.w600, renk: renk)),
      ),
      if (oturum.sahteDunya != null)
        Text('Sahte veri', style: yaziStili(context, boyut: 13, renk: Renk.ikincil)),
    ]);
  }
}

enum KosulHali { bekliyor, tamam, olmadi }

/// Geçti/kaldı koşulu. Test sırasında ve raporda aynı satır kullanılır.
class KosulSatiri extends StatelessWidget {
  const KosulSatiri({super.key, required this.ad, required this.hal, this.olculen});
  final String ad;
  final KosulHali hal;
  final String? olculen;

  @override
  Widget build(BuildContext context) {
    final (simge, renk, anlam) = switch (hal) {
      KosulHali.tamam => (CupertinoIcons.checkmark_circle_fill, Renk.gecti, 'Sağlandı'),
      KosulHali.olmadi => (CupertinoIcons.xmark_circle_fill, Renk.kaldi, 'Sağlanmadı'),
      KosulHali.bekliyor => (CupertinoIcons.circle, Renk.ikincil, 'Bekliyor'),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        Icon(simge, color: Renk.bul(context, renk), size: 22, semanticLabel: anlam),
        const SizedBox(width: 12),
        Expanded(flex: 3, child: Text(ad, style: yaziStili(context, boyut: 16))),
        if (olculen != null) ...[
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Text(olculen!,
                textAlign: TextAlign.end,
                style: yaziStili(context,
                    boyut: 15, renk: Renk.ikincil, sabitRakam: true)),
          ),
        ],
      ]),
    );
  }
}

String egimYaz(double v) => '${sayi(v, 1)}°';
