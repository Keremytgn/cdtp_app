import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../degerlendirme/degerlendirici.dart';
import '../model/gorev.dart';
import '../model/olcumler.dart';
import '../oturum.dart';
import '../robot/sahte_dunya.dart';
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
    // Test sürerken geri çıkılırsa test biter ve o anki sonucuyla kaydedilir.
    if (_oturum.calisiyor) Future.microtask(_oturum.bitir);
    super.dispose();
  }

  Future<void> _baslat() async {
    try {
      final rapor = await _oturum.baslat(widget.gorev, _hedefYon);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => SonucEkrani(rapor: rapor)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Rapor kaydedilemedi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.gorev.ad)),
      body: ListenableBuilder(
        listenable: _oturum,
        builder: (context, _) {
          final o = _oturum;
          final v = o.telemetri;
          final yazi = Theme.of(context).textTheme;
          return Sayfa(children: [
            BaglantiSeridi(oturum: o),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomPaint(
                  painter: _IzCizici(List.of(o.iz), o.hareket, Theme.of(context).colorScheme),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text('Kuş bakışı konum (1 kare = 25 cm). Kamera görüntüsü sonra buraya gelecek.',
                style: yazi.bodySmall),
            const SizedBox(height: 12),
            Center(
              child: Text(
                '${sayi(o.sure, 1)} sn',
                style: yazi.displayMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _satir('Hareket', o.durum?.ad ?? '—'),
            _satir('Yön', o.hareket?.yon.ad ?? '—'),
            _satir('Mesafe', '${sayi(o.ilerleme.abs(), 2)} m'),
            _satir('Eğim', v == null ? '—' : '${sayi(v.egim, 1)}°'),
            _satir('Şarj', v == null ? '—' : (v.sarjOluyor ? 'Oluyor' : 'Yok')),
            _satir('Pil', v == null ? '—' : '%${v.pilYuzde}'),
            _satir('Robot modu', v?.mod ?? '—'),
            const SizedBox(height: 16),
            if (!o.calisiyor && widget.gorev == Gorev.yonlendirme) ...[
              const Text('Beklenen yön'),
              const SizedBox(height: 4),
              SegmentedButton<Yon>(
                segments: const [
                  ButtonSegment(value: Yon.ileri, label: Text('İleri')),
                  ButtonSegment(value: Yon.geri, label: Text('Geri')),
                ],
                selected: {_hedefYon},
                onSelectionChanged: (s) => setState(() => _hedefYon = s.first),
              ),
              const SizedBox(height: 16),
            ],
            if (!o.calisiyor && o.sahteDunya != null) ...[
              const Text('Sahte veri senaryosu'),
              DropdownButton<Senaryo>(
                isExpanded: true,
                value: o.sahteDunya!.senaryo,
                items: [
                  for (final s in Senaryo.values)
                    DropdownMenuItem(value: s, child: Text(s.ad)),
                ],
                onChanged: (s) => setState(() => o.sahteDunya!.senaryo = s!),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              height: 52,
              child: o.calisiyor
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: kaldiRengi,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: o.bitir,
                      icon: const Icon(Icons.stop),
                      label: const Text('Testi Bitir'),
                    )
                  : FilledButton.icon(
                      onPressed: o.bagli ? _baslat : null,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Testi Başlat'),
                    ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _satir(String ad, String deger) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(ad)),
          Text(deger, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );
}

/// Kamera takibi gelene kadar robotun yolunu yukarıdan çizer.
class _IzCizici extends CustomPainter {
  _IzCizici(this.iz, this.robot, this.renk);
  final List<HareketOlcumu> iz;
  final HareketOlcumu? robot;
  final ColorScheme renk;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = renk.secondaryContainer);
    final olcek = size.width / 3.2; // görünen alan 3,2 m
    final merkez = Offset(size.width / 2, size.height * 0.72);
    Offset nokta(double x, double y) => merkez + Offset(x * olcek, -y * olcek);

    final kare = Paint()
      ..color = renk.onSecondaryContainer.withAlpha(30)
      ..strokeWidth = 1;
    final adim = olcek / 4;
    for (var x = merkez.dx % adim; x < size.width; x += adim) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), kare);
    }
    for (var y = merkez.dy % adim; y < size.height; y += adim) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), kare);
    }

    final cizgi = Paint()
      ..color = renk.primary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < iz.length; i++) {
      canvas.drawLine(
          nokta(iz[i - 1].x, iz[i - 1].y), nokta(iz[i].x, iz[i].y), cizgi);
    }

    final r = robot;
    if (r == null) return;
    canvas.save();
    final n = nokta(r.x, r.y);
    canvas.translate(n.dx, n.dy);
    canvas.rotate(-r.aci * 3.14159265 / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 16, height: 26),
        const Radius.circular(4),
      ),
      Paint()..color = r.kutuUzerinde ? renk.primary : kaldiRengi,
    );
    // Robotun baktığı yön
    canvas.drawLine(const Offset(8, 0), const Offset(18, 0), cizgi);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IzCizici eski) => true;
}
