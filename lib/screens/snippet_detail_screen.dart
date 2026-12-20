import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/snippet_provider.dart';
import '../widgets/code_viewer.dart';
import 'snippet_form_screen.dart';

class SnippetDetailScreen extends StatelessWidget {
  final String snippetId;
  const SnippetDetailScreen({super.key, required this.snippetId});

  static void open(BuildContext context, String id) {
    context.read<SnippetProvider>().recordView(id);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SnippetDetailScreen(snippetId: id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final snippet = provider.findById(snippetId);

    if (snippet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail')),
        body: const Center(child: Text('Fragment supprimé')),
      );
    }

    final isFav = provider.isFavorite(snippet.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(snippet.title),
        actions: [
          IconButton(
            tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(
              isFav ? Icons.star : Icons.star_border,
              color: isFav ? Colors.amber : null,
            ),
            onPressed: () => provider.toggleFavorite(snippet.id),
          ),
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SnippetFormScreen(existing: snippet),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, provider),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.code, size: 16),
                label: Text(snippet.language),
              ),
              Chip(
                avatar: const Icon(Icons.folder_outlined, size: 16),
                label: Text(snippet.category),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (snippet.description.isNotEmpty) ...[
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(snippet.description),
            const SizedBox(height: 16),
          ],
          if (snippet.tags.isNotEmpty) ...[
            const Text('Tags', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: snippet.tags
                  .map((t) => Chip(label: Text('#$t')))
                  .toList(),
            ),
            const SizedBox(height: 16),
          ],
          const Text('Code', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          CodeViewer(code: snippet.code, language: snippet.language),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await Clipboard.setData(
                        ClipboardData(text: snippet.code),
                      );
                      if (context.mounted) {
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Code copié')),
                        );
                      }
                    } on PlatformException {
                      if (context.mounted) {
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Copie impossible')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copier'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final box = context.findRenderObject() as RenderBox;
                    try {
                      await SharePlus.instance.share(
                        ShareParams(
                          text:
                              '${snippet.title} (${snippet.language})\n\n${snippet.code}',
                          subject: snippet.title,
                          sharePositionOrigin:
                              box.localToGlobal(Offset.zero) & box.size,
                        ),
                      );
                    } catch (_) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Partage indisponible')),
                      );
                    }
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Partager'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, SnippetProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: const Text('Supprimer ce fragment et son favori ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              provider.deleteSnippet(snippetId);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
