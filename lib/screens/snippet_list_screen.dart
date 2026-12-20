import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/snippet_provider.dart';
import '../widgets/snippet_card.dart';
import 'snippet_detail_screen.dart';
import 'snippet_form_screen.dart';

class SnippetListScreen extends StatefulWidget {
  final String? language;
  final String? category;
  const SnippetListScreen({super.key, this.language, this.category});

  @override
  State<SnippetListScreen> createState() => _SnippetListScreenState();
}

class _SnippetListScreenState extends State<SnippetListScreen> {
  final _query = TextEditingController();
  late String? _language = widget.language;
  late String? _category = widget.category;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _query.clear();
      _language = null;
      _category = null;
    });
  }

  Widget _filter(
    String label,
    String? value,
    List<String> values,
    ValueChanged<String?> onChanged,
  ) {
    return Expanded(
      child: DropdownButtonFormField<String>(
        key: ValueKey((label, value)),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, isDense: true),
        items: [
          DropdownMenuItem(
            value: null,
            child: Text(label == 'Langage' ? 'Tous' : 'Toutes'),
          ),
          for (final option in values)
            DropdownMenuItem(
              value: option,
              child: Text(option, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final languages = provider.languages;
    final categories = provider.categories;
    // Un changement de catégorie ou la suppression du dernier élément peut retirer un choix.
    final language = languages.contains(_language) ? _language : null;
    final category = categories.contains(_category) ? _category : null;
    final list = provider.search(
      query: _query.text,
      language: language,
      category: category,
    );
    final filtered =
        _query.text.isNotEmpty || language != null || category != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fragments'),
        actions: [
          if (filtered)
            IconButton(
              tooltip: 'Réinitialiser les filtres',
              onPressed: _reset,
              icon: const Icon(Icons.filter_alt_off_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _query,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Titre, langage, catégorie ou tag',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Effacer la recherche',
                                icon: const Icon(Icons.clear),
                                onPressed: () => setState(_query.clear),
                              ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _filter(
                          'Langage',
                          language,
                          languages,
                          (value) => setState(() => _language = value),
                        ),
                        const SizedBox(width: 12),
                        _filter(
                          'Catégorie',
                          category,
                          categories,
                          (value) => setState(() => _category = value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (list.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 56,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        filtered
                            ? 'Aucun fragment trouvé'
                            : 'Votre bibliothèque est vide',
                      ),
                      if (filtered)
                        TextButton(
                          onPressed: _reset,
                          child: const Text('Réinitialiser la recherche'),
                        ),
                    ],
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: list.length,
                itemBuilder: (context, i) => SnippetCard(
                  snippet: list[i],
                  onTap: () => SnippetDetailScreen.open(context, list[i].id),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const SnippetFormScreen()),
          );
          if (created == true && mounted) _reset();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouveau'),
      ),
    );
  }
}
