import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/library_data.dart';
import '../providers/snippet_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final user = context.watch<UserProvider>().user;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: SafeArea(
        child: ListView(
          children: [
            SwitchListTile(
              title: const Text('Thème sombre'),
              secondary: Icon(
                theme.mode == ThemeMode.dark
                    ? Icons.dark_mode
                    : Icons.light_mode,
              ),
              value: theme.mode == ThemeMode.dark,
              onChanged: (_) => theme.toggle(),
            ),
            ListTile(
              leading: const Icon(Icons.person_outlined),
              title: Text(user?.email ?? 'Mode invité'),
              subtitle: Text(
                user?.isGuest == true
                    ? 'Modifications temporaires'
                    : 'Sauvegarde sur cet appareil',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: const Text('Exporter la bibliothèque'),
              subtitle: const Text(
                'Fichier JSON non chiffré avec les fragments et favoris',
              ),
              onTap: () => _transfer(context, importing: false),
            ),
            ListTile(
              leading: const Icon(Icons.file_upload_outlined),
              title: const Text('Restaurer une sauvegarde'),
              subtitle: const Text(
                'Remplace la bibliothèque après confirmation',
              ),
              onTap: () => _transfer(context, importing: true),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('À propos'),
              subtitle: const Text('CodeLibrary v1.0.0'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'CodeLibrary',
                applicationVersion: '1.0.0',
                applicationLegalese: 'ENIAD Berkane · Mini-projet 06 — GINF',
              ),
            ),
            ListTile(
              leading: Icon(Icons.logout, color: colors.error),
              title: Text(
                'Se déconnecter',
                style: TextStyle(color: colors.error),
              ),
              onTap: () => confirmLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _transfer(
    BuildContext context, {
    required bool importing,
  }) async {
    final provider = context.read<SnippetProvider>();
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      if (importing) {
        final file = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
        if (file == null || !context.mounted) return;
        final text = utf8.decode(await file.readAsBytes());
        final data = LibraryData.decode(text);
        if (!context.mounted) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Remplacer la bibliothèque ?'),
            content: Text(
              'La sauvegarde contient ${data.snippets.length} fragment(s) et ${data.favorites.length} favori(s). Les données actuelles et l’historique seront remplacés.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Restaurer'),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
        provider.restore(data);
        message = 'Bibliothèque restaurée';
      } else {
        final location = await FilePicker.saveFile(
          fileName: 'CodeLibrary.json',
          mimeType: 'application/json',
          bytes: utf8.encode(provider.exportLibrary()),
        );
        if (location == null) return;
        message = 'Bibliothèque exportée';
      }
    } on FormatException {
      message = 'Sauvegarde invalide. La bibliothèque reste inchangée.';
    } catch (_) {
      message = 'Impossible de lire ou d’écrire ce fichier.';
    }
    if (context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
