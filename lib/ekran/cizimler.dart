import 'dart:math' as math;

import 'package:flutter/cupertino.dart';

import '../degerlendirme/degerlendirici.dart';
import '../model/olcumler.dart';
import 'ortak.dart';

/// Uygulamanın simge ögesi: robotun yandan görünüşü, gerçek eğimiyle birlikte yatar.
/// Yaydaki kırmızı uçlar düşme sınırını (40°) gösterir.
class EgimGostergesi extends StatelessWidget {
  const EgimGostergesi({super.key, required this.egim, this.kutuVar = true});
  final double? egim;
  final bool kutuVar;

  @override
  Widget build(BuildContext context) {
    final azHareket = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: egim == null ? 'Eğim verisi yok' : 'Gövde eğimi ${egimYaz(egim!)}',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: egim ?? 0),
        duration: azHareket ? Duration.zero : const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        builder: (context, v, _) => CustomPaint(
          size: Size.infinite,
          painter: _EgimCizici(
            egim: v,
            kutuVar: kutuVar,
            govde: Renk.bul(context, CupertinoColors.label),
            vurgu: Renk.bul(context, Renk.vurgu),
            tehlike: Renk.bul(context, Renk.kaldi),
            soluk: Renk.bul(context, CupertinoColors.systemGrey4),
          ),
        ),
      ),
    );
  }
}

class _EgimCizici extends CustomPainter {
  _EgimCizici({
    required this.egim,
    required this.kutuVar,
    required this.govde,
    required this.vurgu,
    required this.tehlike,
    required this.soluk,
  });

  final double egim;
  final bool kutuVar;
  final Color govde, vurgu, tehlike, soluk;

  static double _rad(double derece) => derece * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    // 200 x 170 birimlik sahne; aks (100, 142) noktasında.
    final o = math.min(size.width / 200, size.height / 170);
    canvas.translate((size.width - 200 * o) / 2, (size.height - 170 * o) / 2);
    canvas.scale(o);
    const aks = Offset(100, 142);

    final kalem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Eğim yayı: ortası güvenli, uçları düşme sınırı.
    final yay = Rect.fromCircle(center: aks, radius: 128);
    const sinir = Sinirlar.dusmeEgimi;
    canvas.drawArc(yay, _rad(-90 - sinir), _rad(2 * sinir), false,
        kalem..color = soluk..strokeWidth = 5);
    for (final yon in [-1, 1]) {
      canvas.drawArc(yay, _rad(-90 + yon * sinir), _rad(-yon * 7.0), false,
          kalem..color = tehlike);
    }
    final a = _rad(-90 + egim.clamp(-sinir, sinir).toDouble());
    final uc = aks + Offset(math.cos(a), math.sin(a)) * 128;
    canvas.drawCircle(uc, 7, Paint()..color = egim.abs() > sinir ? tehlike : vurgu);

    // Zemin
    canvas.drawLine(const Offset(30, 158), const Offset(170, 158),
        kalem..color = soluk..strokeWidth = 2);

    // Gövde aks etrafında yatar.
    canvas.save();
    canvas.translate(aks.dx, aks.dy);
    canvas.rotate(_rad(egim.clamp(-80.0, 80.0).toDouble()));
    final dolu = Paint()..color = govde;
    RRect kutu(double x, double y, double g, double y2, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, g, y2), Radius.circular(r));
    canvas.drawRRect(kutu(-24, -24, 48, 6, 2), dolu); // alt plaka
    canvas.drawRRect(kutu(-15, -38, 30, 14, 3), dolu); // batarya
    canvas.drawRect(const Rect.fromLTWH(-21, -86, 4, 62), dolu);
    canvas.drawRect(const Rect.fromLTWH(17, -86, 4, 62), dolu);
    canvas.drawRRect(kutu(-26, -90, 52, 6, 2), dolu); // üst plaka
    if (kutuVar) {
      canvas.drawRRect(kutu(-17, -104, 34, 13, 2), Paint()..color = vurgu); // ilaç
    }
    canvas.restore();

    // Teker
    canvas.drawCircle(aks, 16, dolu);
    canvas.drawCircle(aks, 6, Paint()..color = soluk);
  }

  @override
  bool shouldRepaint(_EgimCizici e) =>
      e.egim != egim || e.kutuVar != kutuVar || e.govde != govde || e.vurgu != vurgu;
}

/// Robotun yolunun kuş bakışı çizimi. Kamera takibi gelince görüntü buraya konacak.
class KonumGorunumu extends StatelessWidget {
  const KonumGorunumu({super.key, required this.iz, required this.robot});
  final List<HareketOlcumu> iz;
  final HareketOlcumu? robot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Robotun yolunun kuş bakışı görünümü',
      child: CustomPaint(
        size: Size.infinite,
        painter: _KonumCizici(
          iz: iz,
          robot: robot,
          cizgi: Renk.bul(context, CupertinoColors.systemGrey5),
          yol: Renk.bul(context, Renk.vurgu),
          govde: Renk.bul(context, CupertinoColors.label),
          tehlike: Renk.bul(context, Renk.kaldi),
        ),
      ),
    );
  }
}

class _KonumCizici extends CustomPainter {
  _KonumCizici({
    required this.iz,
    required this.robot,
    required this.cizgi,
    required this.yol,
    required this.govde,
    required this.tehlike,
  });

  final List<HareketOlcumu> iz;
  final HareketOlcumu? robot;
  final Color cizgi, yol, govde, tehlike;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final olcek = size.width / 3.0; // görünen genişlik 3 m
    final merkez = Offset(size.width / 2, size.height * 0.7);
    Offset nokta(double x, double y) => merkez + Offset(x * olcek, -y * olcek);

    // Kareler 25 cm
    final kare = Paint()
      ..color = cizgi
      ..strokeWidth = 1;
    final adim = olcek / 4;
    for (var x = merkez.dx % adim; x < size.width; x += adim) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), kare);
    }
    for (var y = merkez.dy % adim; y < size.height; y += adim) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), kare);
    }

    if (iz.length > 1) {
      final p = Path()..moveTo(nokta(iz.first.x, iz.first.y).dx, nokta(iz.first.x, iz.first.y).dy);
      for (final n in iz.skip(1)) {
        final q = nokta(n.x, n.y);
        p.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(
        p,
        Paint()
          ..color = yol
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    final r = robot;
    if (r == null) return;
    final n = nokta(r.x, r.y);
    canvas.save();
    canvas.translate(n.dx, n.dy);
    canvas.rotate(-r.aci * math.pi / 180);
    // Ok biçimi robotun baktığı yönü gösterir.
    canvas.drawPath(
      Path()
        ..moveTo(16, 0)
        ..lineTo(-10, -11)
        ..lineTo(-5, 0)
        ..lineTo(-10, 11)
        ..close(),
      Paint()..color = r.kutuUzerinde ? govde : tehlike,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KonumCizici eski) => true;
}
