import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/snippet_provider.dart';
import '../widgets/snippet_card.dart';
import '../widgets/search_bar.dart';
import '../widgets/empty_state.dart';
import 'snippet_detail_screen.dart';
import 'snippet_form_screen.dart';

class SnippetsScreen extends StatelessWidget {
  const SnippetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final snippets = provider.filteredSnippets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes extraits de code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_off),
            tooltip: 'Effacer les filtres',
            onPressed: provider.clearFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SnippetSearchBar(onChanged: provider.searchSnippets),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: provider.selectedLanguage,
                    decoration: const InputDecoration(
                      labelText: 'Langage',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Tous'),
                      ),
                      ...provider.availableLanguages.map(
                        (language) => DropdownMenuItem<String>(
                          value: language,
                          child: Text(language),
                        ),
                      ),
                    ],
                    onChanged: provider.filterByLanguage,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: provider.selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Toutes'),
                      ),
                      ...provider.availableCategories.map(
                        (category) => DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        ),
                      ),
                    ],
                    onChanged: provider.filterByCategory,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: snippets.isEmpty
                ? const EmptyState(
                    message: 'Aucun extrait trouvé.',
                    icon: Icons.search_off,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: snippets.length,
                    itemBuilder: (context, index) {
                      final snippet = snippets[index];

                      return SnippetCard(
                        snippet: snippet,
                        isFavorite: provider.isFavorite(snippet.id),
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
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SnippetFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }
}
