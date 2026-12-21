import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/snippet_provider.dart';
import '../widgets/snippet_card.dart';
import 'snippet_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final list = provider.favorites;

    return Scaffold(
      appBar: AppBar(title: const Text('Favoris')),
      body: list.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_border, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Aucun favori pour le moment'),
          ],
        ),
      )
          : ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, i) {
          final s = list[i];
          return SnippetCard(
            snippet: s,
            onTap: () {
              provider.recordView(s.id);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SnippetDetailScreen(snippetId: s.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}