import 'package:flutter/material.dart';

import '../oturum.dart';

const gectiRengi = Color(0xFF2E7D4F);
const kaldiRengi = Color(0xFFC0392B);

/// Geniş pencerede içeriği telefon genişliğinde ortalar.
class Sayfa extends StatelessWidget {
  const Sayfa({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(padding: const EdgeInsets.all(16), children: children),
        ),
      ),
    );
  }
}

class BaglantiSeridi extends StatelessWidget {
  const BaglantiSeridi({super.key, required this.oturum});
  final Oturum oturum;

  @override
  Widget build(BuildContext context) {
    final bagli = oturum.bagli;
    final renk = bagli ? gectiRengi : kaldiRengi;
    final metin = oturum.hata ??
        (bagli
            ? 'Robota bağlı'
            : oturum.telemetri == null
                ? 'Robot bekleniyor…'
                : 'Bağlantı koptu');
    return Row(children: [
      Icon(bagli ? Icons.link : Icons.link_off, color: renk, size: 20),
      const SizedBox(width: 8),
      Expanded(
        child: Text(metin, style: TextStyle(color: renk, fontWeight: FontWeight.w600)),
      ),
      if (oturum.sahteDunya != null)
        const Text('SAHTE VERİ', style: TextStyle(fontWeight: FontWeight.w600)),
    ]);
  }
}
