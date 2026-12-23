import 'package:flutter/material.dart';

import '../degerlendirme/degerlendirici.dart';
import '../model/gorev.dart';
import '../oturum.dart';
import 'kayitlar_ekrani.dart';
import 'ortak.dart';
import 'test_ekrani.dart';

class AnaEkran extends StatelessWidget {
  const AnaEkran({super.key, required this.oturum});
  final Oturum oturum;

  static const _simgeler = {
    Gorev.statikDenge: Icons.balance,
    Gorev.yonlendirme: Icons.open_with,
    Gorev.sarj: Icons.battery_charging_full,
    Gorev.butunlesik: Icons.medication_outlined,
  };

  @override
  Widget build(BuildContext context) {
    void ac(Widget sayfa) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => sayfa));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasta Destek Robotu'),
        actions: [
          IconButton(
            tooltip: 'Kayıtlar',
            icon: const Icon(Icons.history),
            onPressed: () => ac(KayitlarEkrani(depo: oturum.depo)),
          ),
        ],
      ),
      body: Sayfa(children: [
        ListenableBuilder(
          listenable: oturum,
          builder: (context, _) {
            final v = oturum.telemetri;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaglantiSeridi(oturum: oturum),
                const SizedBox(height: 8),
                Text(v == null
                    ? 'Henüz veri yok'
                    : 'Eğim ${sayi(v.egim, 1)}°  ·  Pil %${v.pilYuzde}  ·  '
                        '${v.sarjOluyor ? 'Şarj oluyor' : 'Şarjda değil'}'),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Text('Test edilecek görevi seç', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final g in Gorev.values)
          Card(
            child: ListTile(
              leading: Icon(_simgeler[g]),
              title: Text(g.ad),
              subtitle: Text('${g.modul} · ${g.olcut}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => ac(TestEkrani(oturum: oturum, gorev: g)),
            ),
          ),
      ]),
    );
  }
}
