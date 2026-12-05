import 'package:material_ui/material_ui.dart';

import 'favorite_button.dart';
import 'library.dart';
import 'verse.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.verses,
    required this.library,
  });

  final List<Verse> verses;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final v in verses) v.id: v};
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: ListenableBuilder(
        listenable: library,
        builder: (context, _) {
          final items = [
            for (final id in library.favoriteIds)
              if (byId[id] case final verse?) verse,
          ];
          if (items.isEmpty) {
            return const Center(child: Text('Nenhum favorito ainda.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) => ListTile(
              title: Text(items[i].text),
              subtitle: Text('${items[i].reference} · BLIVRE'),
              trailing:
                  FavoriteButton(library: library, verseId: items[i].id),
            ),
          );
        },
      ),
    );
  }
}
