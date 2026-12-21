import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../providers/snippet_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final user = context.watch<UserProvider>();
    final snippets = context.read<SnippetProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          _section('Apparence'),
          SwitchListTile(
            title: const Text('Thème sombre'),
            subtitle: const Text('Basculer entre clair et sombre'),
            secondary: Icon(theme.mode == ThemeMode.dark
                ? Icons.dark_mode
                : Icons.light_mode),
            value: theme.mode == ThemeMode.dark,
            onChanged: (_) => theme.toggle(),
          ),
          const Divider(),
          _section('Données'),
          ListTile(
            leading: const Icon(Icons.file_download_outlined,
                color: Color(0xFF00B0FF)),
            title: const Text('Importer des fragments'),
            subtitle: const Text('Depuis un fichier .txt'),
            onTap: () async {
              final count = await snippets.importFromFile();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(count == 0
                        ? 'Aucun fragment importé'
                        : '$count fragment(s) importé(s)'),
                  ),
                );
              }
            },
          ),
          const Divider(),
          _section('Compte'),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Compte'),
            subtitle: Text(user.user?.email ?? 'Non connecté'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('À propos'),
            subtitle: const Text('CodeLibrary v1.0.0'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'CodeLibrary',
              applicationVersion: '1.0.0',
              applicationLegalese: 'Mini-projet 06 — GINF',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Se déconnecter',
                style: TextStyle(color: Colors.red)),
            onTap: () {
              user.logout();
              Navigator.popUntil(context, (r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
        letterSpacing: 1.2,
      ),
    ),
  );
}