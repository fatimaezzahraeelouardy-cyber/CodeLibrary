import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/snippet.dart';
import '../providers/snippet_provider.dart';

class SnippetFormScreen extends StatefulWidget {
  final Snippet? existing;
  const SnippetFormScreen({super.key, this.existing});

  @override
  State<SnippetFormScreen> createState() => _SnippetFormScreenState();
}

class _SnippetFormScreenState extends State<SnippetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  late TextEditingController _language;
  late TextEditingController _category;
  late TextEditingController _code;
  late TextEditingController _description;
  late TextEditingController _tags;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _language = TextEditingController(text: e?.language ?? 'Dart');
    _category = TextEditingController(text: e?.category ?? 'Général');
    _code = TextEditingController(text: e?.code ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _tags = TextEditingController(text: e?.tags.join(', ') ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _language.dispose();
    _category.dispose();
    _code.dispose();
    _description.dispose();
    _tags.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<SnippetProvider>();

    final tags = _tags.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (widget.existing == null) {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      provider.addSnippet(Snippet(
        id: id,
        title: _title.text.trim(),
        language: _language.text.trim(),
        category: _category.text.trim(),
        code: _code.text,
        description: _description.text.trim(),
        tags: tags,
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fragment créé')),
      );
    } else {
      provider.updateSnippet(widget.existing!.copyWith(
        title: _title.text.trim(),
        language: _language.text.trim(),
        category: _category.text.trim(),
        code: _code.text,
        description: _description.text.trim(),
        tags: tags,
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fragment modifié')),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier le fragment' : 'Nouveau fragment'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Titre *',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Le titre est obligatoire'
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _language,
                    decoration: const InputDecoration(
                      labelText: 'Langage *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Langage requis'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _category,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Catégorie requise'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _code,
              maxLines: 10,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Code *',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Le code est obligatoire'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tags,
              decoration: const InputDecoration(
                labelText: 'Tags (séparés par des virgules)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(isEdit ? 'Enregistrer' : 'Créer'),
            ),
          ],
        ),
      ),
    );
  }
}