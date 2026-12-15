import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final user = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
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
}