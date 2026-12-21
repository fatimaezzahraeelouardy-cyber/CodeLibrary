import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/snippet_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/stat_card.dart';
import 'snippet_list_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final theme = context.watch<ThemeProvider>();
    final user = context.watch<UserProvider>();

    final languages = <String>{};
    final categories = <String>{};
    for (final s in provider.snippets) {
      languages.add(s.language);
      categories.add(s.category);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.code, color: Color(0xFF00E676)),
            SizedBox(width: 8),
            Text('CodeLibrary'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(theme.mode == ThemeMode.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: theme.toggle,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00E676).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.waving_hand, color: Colors.black, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Bonjour ${user.user?.username ?? "dev"}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const Text(
                        'Prêt à coder aujourd\'hui ?',
                        style: TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              StatCard(
                value: '${provider.snippets.length}',
                label: 'Fragments',
                icon: Icons.code,
                color: const Color(0xFF00E676),
              ),
              const SizedBox(width: 10),
              StatCard(
                value: '${provider.favorites.length}',
                label: 'Favoris',
                icon: Icons.star,
                color: Colors.amber,
              ),
              const SizedBox(width: 10),
              StatCard(
                value: '${languages.length}',
                label: 'Langages',
                icon: Icons.language,
                color: const Color(0xFF00B0FF),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionTitle('🌐 Langages'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: languages
                .map((l) => ActionChip(
              label: Text(l),
              avatar: const Icon(Icons.code, size: 16),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SnippetListScreen(initialQuery: l),
                ),
              ),
            ))
                .toList(),
          ),
          const SizedBox(height: 24),
          _sectionTitle('📂 Catégories'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories
                .map((c) => ActionChip(
              label: Text(c),
              avatar: const Icon(Icons.folder_outlined, size: 16),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SnippetListScreen(initialQuery: c),
                ),
              ),
            ))
                .toList(),
          ),
          const SizedBox(height: 24),
          _sectionTitle('⚡ Actions rapides'),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _quickAction(
                      context,
                      icon: Icons.list,
                      label: 'Fragments',
                      color: const Color(0xFF00E676),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SnippetListScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _quickAction(
                      context,
                      icon: Icons.star,
                      label: 'Favoris',
                      color: Colors.amber,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const FavoritesScreen()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _quickAction(
                      context,
                      icon: Icons.person,
                      label: 'Profil',
                      color: const Color(0xFF9C27B0),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _quickAction(
                      context,
                      icon: Icons.settings,
                      label: 'Paramètres',
                      color: const Color(0xFF00B0FF),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );

  Widget _quickAction(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}