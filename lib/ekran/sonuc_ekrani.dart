import 'package:flutter/material.dart';

import '../degerlendirme/degerlendirici.dart';
import '../rapor/rapor.dart';
import 'ortak.dart';

String tarihYaz(DateTime d) {
  String iki(int n) => n.toString().padLeft(2, '0');
  return '${iki(d.day)}.${iki(d.month)}.${d.year} '
      '${iki(d.hour)}:${iki(d.minute)}:${iki(d.second)}';
}

class SonucEkrani extends StatelessWidget {
  const SonucEkrani({super.key, required this.rapor, this.saglam = true});
  final Rapor rapor;

  /// Kayıt zinciri denetiminden geçti mi?
  final bool saglam;

  @override
  Widget build(BuildContext context) {
    final yazi = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Test raporu')),
      body: Sayfa(children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: rapor.gecti ? gectiRengi : kaldiRengi,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: [
            Text(rapor.gecti ? 'GEÇTİ' : 'KALDI',
                style: yazi.displaySmall
                    ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            Text(rapor.gorev, style: const TextStyle(color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 16),
        if (!saglam)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('Bu kaydın içeriği sonradan değiştirilmiş; sonuç geçersiz.',
                style: TextStyle(color: kaldiRengi, fontWeight: FontWeight.bold)),
          ),
        for (final k in rapor.kontroller)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              k['gecti'] == true ? Icons.check_circle : Icons.cancel,
              color: k['gecti'] == true ? gectiRengi : kaldiRengi,
            ),
            title: Text(k['ad'] as String),
            trailing: Text(k['olculen'] as String),
          ),
        const Divider(),
        Text('Başlangıç: ${tarihYaz(rapor.baslangic)}'),
        Text('Süre: ${sayi(rapor.sure, 1)} sn'),
        Text('Zaman damgalı örnek: ${rapor.ornekSayisi}'),
        Text('Kaynak: ${rapor.kaynak}'),
        const SizedBox(height: 8),
        SelectableText('Kayıt özeti: ${rapor.ozet}', style: yazi.bodySmall),
      ]),
    );
  }
}
