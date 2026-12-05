import 'package:material_ui/material_ui.dart';

import 'favorite_button.dart';
import 'library.dart';
import 'period.dart';
import 'verse.dart';

const _periodNames = {
  Period.manha: 'manhã',
  Period.tarde: 'tarde',
  Period.noite: 'noite',
  Period.madrugada: 'madrugada',
};

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.verses, required this.library});

  final List<Verse> verses;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final v in verses) v.id: v};
    String two(int n) => n.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: ListenableBuilder(
        listenable: library,
        builder: (context, _) {
          final items = [
            for (final e in library.history(DateTime.now()))
              if (byId[e.verseId] case final verse?) (e, verse),
          ];
          if (items.isEmpty) {
            return const Center(child: Text('Nada por aqui ainda.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final (entry, verse) = items[i];
              final date = '${two(entry.date.day)}/${two(entry.date.month)}';
              return ListTile(
                title: Text(verse.text),
                subtitle: Text(
                  '${verse.reference} · BLIVRE\n'
                  '$date, ${_periodNames[entry.period]}',
                ),
                trailing: FavoriteButton(library: library, verseId: verse.id),
              );
            },
          );
        },
      ),
    );
  }
}
