import 'package:flutter/material.dart';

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
  late final Future<List<Rapor>> _kayitlar = widget.depo.hepsi();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kayıtlar')),
      body: FutureBuilder<List<Rapor>>(
        future: _kayitlar,
        builder: (context, s) {
          if (s.hasError) return Center(child: Text('Kayıtlar okunamadı: ${s.error}'));
          final liste = s.data;
          if (liste == null) return const Center(child: CircularProgressIndicator());
          if (liste.isEmpty) return const Center(child: Text('Henüz test kaydı yok.'));
          final saglam = Rapor.zinciriDenetle(liste);
          return Sayfa(children: [
            for (var i = liste.length - 1; i >= 0; i--)
              Card(
                child: ListTile(
                  leading: Icon(
                    liste[i].gecti && saglam[i] ? Icons.check_circle : Icons.cancel,
                    color: liste[i].gecti && saglam[i] ? gectiRengi : kaldiRengi,
                  ),
                  title: Text(liste[i].gorev),
                  subtitle: Text(saglam[i]
                      ? '${tarihYaz(liste[i].baslangic)} · ${liste[i].gecti ? 'Geçti' : 'Kaldı'}'
                      : 'Kayıt değiştirilmiş'),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => SonucEkrani(rapor: liste[i], saglam: saglam[i]),
                  )),
                ),
              ),
          ]);
        },
      ),
    );
  }
}
