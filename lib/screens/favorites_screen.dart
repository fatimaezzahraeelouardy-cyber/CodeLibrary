import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/snippet_provider.dart';
import '../widgets/snippet_card.dart';
import '../widgets/empty_state.dart';
import 'snippet_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final favorites = provider.favorites;

    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),

      body: favorites.isEmpty
          ? const EmptyState(
              message: 'Vous n’avez pas encore de favoris.',
              icon: Icons.favorite_border,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final snippet = favorites[index];

                return SnippetCard(
                  snippet: snippet,
                  isFavorite: true,

                  onFavorite: () {
                    provider.toggleFavorite(snippet.id);
                  },

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SnippetDetailScreen(snippetId: snippet.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
