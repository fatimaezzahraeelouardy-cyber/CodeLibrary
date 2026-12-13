import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/snippet.dart';
import '../providers/snippet_provider.dart';

class SnippetFormScreen extends StatefulWidget {
  final Snippet? snippet;

  const SnippetFormScreen({super.key, this.snippet});

  @override
  State<SnippetFormScreen> createState() => _SnippetFormScreenState();
}

class _SnippetFormScreenState extends State<SnippetFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _codeController;
  late TextEditingController _tagsController;

  String _language = 'Dart';
  String _category = 'Algorithmes';

  final List<String> _languages = [
    'Dart',
    'Java',
    'Python',
    'JavaScript',
    'SQL',
    'C',
    'C++',
  ];

  final List<String> _categories = [
    'Algorithmes',
    'Base de données',
    'Utilitaires',
    'Web',
    'Autres',
  ];

  bool get isEditing => widget.snippet != null;

  @override
  void initState() {
    super.initState();

    final snippet = widget.snippet;

    _titleController = TextEditingController(text: snippet?.title ?? '');

    _descriptionController = TextEditingController(
      text: snippet?.description ?? '',
    );

    _codeController = TextEditingController(text: snippet?.code ?? '');

    _tagsController = TextEditingController(
      text: snippet?.tags.join(', ') ?? '',
    );

    if (snippet != null) {
      _language = snippet.language;
      _category = snippet.category;

      if (!_languages.contains(_language)) {
        _languages.add(_language);
      }

      if (!_categories.contains(_category)) {
        _categories.add(_category);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _saveSnippet() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<SnippetProvider>();

    final tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();

    final snippet = Snippet(
      id:
          widget.snippet?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      language: _language,
      category: _category,
      code: _codeController.text.trim(),
      tags: tags,
    );

    final success = isEditing
        ? provider.updateSnippet(snippet)
        : provider.addSnippet(snippet);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’enregistrer cet extrait.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Extrait modifié avec succès !'
              : 'Extrait ajouté avec succès !',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier un extrait' : 'Ajouter un extrait'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Titre',
                hintText: 'Exemple : Fonction factorielle',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le titre est obligatoire.';
                }
                return null;
              },
            ),

            const SizedBox(height: 18),

            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Décrivez votre extrait...',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              initialValue: _language,
              decoration: const InputDecoration(
                labelText: 'Langage de programmation',
                prefixIcon: Icon(Icons.code),
                border: OutlineInputBorder(),
              ),
              items: _languages.map((language) {
                return DropdownMenuItem<String>(
                  value: language,
                  child: Text(language),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _language = value;
                  });
                }
              },
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                prefixIcon: Icon(Icons.folder),
                border: OutlineInputBorder(),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _category = value;
                  });
                }
              },
            ),

            const SizedBox(height: 18),

            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Code source',
                hintText: 'Écrivez votre code ici...',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.terminal),
                border: OutlineInputBorder(),
              ),
              maxLines: 10,
              minLines: 6,
              style: const TextStyle(fontFamily: 'monospace'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le code source est obligatoire.';
                }
                return null;
              },
            ),

            const SizedBox(height: 18),

            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags',
                hintText: 'Exemple : liste, tri, fonction',
                prefixIcon: Icon(Icons.tag),
                border: OutlineInputBorder(),
                helperText: 'Séparez les tags par des virgules.',
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _saveSnippet,
                icon: const Icon(Icons.save),
                label: Text(
                  isEditing ? 'Enregistrer les modifications' : 'Ajouter',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
