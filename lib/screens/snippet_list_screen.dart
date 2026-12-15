import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/snippet_provider.dart';
import '../widgets/snippet_card.dart';
import 'snippet_detail_screen.dart';
import 'snippet_form_screen.dart';

class SnippetListScreen extends StatefulWidget {
  final String initialQuery;
  const SnippetListScreen({super.key, this.initialQuery = ''});

  @override
  State<SnippetListScreen> createState() => _SnippetListScreenState();
}

class _SnippetListScreenState extends State<SnippetListScreen> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery.isNotEmpty) {
        context.read<SnippetProvider>().setQuery(widget.initialQuery);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final list = provider.filteredSnippets;

    return Scaffold(
      appBar: AppBar(title: const Text('Fragments')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Rechercher par titre, langage ou tag...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    provider.setQuery('');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: provider.setQuery,
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('Aucun fragment trouvé'),
                  if (provider.query.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _controller.clear();
                        provider.setQuery('');
                      },
                      child: const Text('Réinitialiser la recherche'),
                    ),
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
                    context.read<SnippetProvider>().recordView(s.id);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SnippetDetailScreen(snippetId: s.id),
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
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SnippetFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau'),
      ),
    );
  }
}