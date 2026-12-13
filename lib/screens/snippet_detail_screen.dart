import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/snippet_provider.dart';
import '../widgets/snippet_code_view.dart';
import '../widgets/copy_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/language_badge.dart';
import '../widgets/category_badge.dart';
import 'snippet_form_screen.dart';

class SnippetDetailScreen extends StatelessWidget {
  final String snippetId;

  const SnippetDetailScreen({super.key, required this.snippetId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final snippet = provider.getSnippetById(snippetId);

    if (snippet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détails')),
        body: const Center(child: Text('Cet extrait n’existe plus.')),
      );
    }

    final isFavorite = provider.isFavorite(snippet.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de l’extrait'),
        actions: [
          FavoriteButton(
            isFavorite: isFavorite,
            onPressed: () {
              provider.toggleFavorite(snippet.id);
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              snippet.title,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Text(snippet.description),

            const SizedBox(height: 15),

            Wrap(
              spacing: 8,
              children: [
                LanguageBadge(language: snippet.language),
                CategoryBadge(category: snippet.category),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'Code source',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            SnippetCodeView(code: snippet.code),

            const SizedBox(height: 15),

            CopyButton(code: snippet.code),

            const SizedBox(height: 25),

            if (snippet.tags.isNotEmpty) ...[
              const Text(
                'Tags',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: snippet.tags.map((tag) {
                  return Chip(label: Text('#$tag'));
                }).toList(),
              ),
            ],

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('Modifier'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SnippetFormScreen(snippet: snippet),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text(
                  'Supprimer',
                  style: TextStyle(color: Colors.red),
                ),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Confirmation'),
                        content: const Text(
                          'Voulez-vous vraiment supprimer cet extrait ?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext, false);
                            },
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext, true);
                            },
                            child: const Text(
                              'Supprimer',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmed == true && context.mounted) {
                    provider.deleteSnippet(snippet.id);
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
