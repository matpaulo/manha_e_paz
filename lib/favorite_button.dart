import 'package:material_ui/material_ui.dart';

import 'library.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.library,
    required this.verseId,
    this.color,
  });

  final Library library;
  final String verseId;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: library,
        builder: (context, _) {
          final favorite = library.isFavorite(verseId);
          return IconButton(
            color: color,
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
            tooltip: favorite ? 'Remover dos favoritos' : 'Favoritar',
            onPressed: () {
              if (library.toggleFavorite(verseId)) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'O plano grátis guarda até $freeFavoritesLimit favoritos.',
                  ),
                ),
              );
            },
          );
        },
      );
}
