import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/snippet_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/stat_card.dart';
import 'snippet_list_screen.dart';
import 'favorites_screen.dart';
import 'quiz_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();
    final theme = context.watch<ThemeProvider>();
    final user = context.watch<UserProvider>();

    final languages = provider.languages;
    final categories = provider.categories;
    final light = Theme.of(context).brightness == Brightness.light;
    final green = light ? const Color(0xFF006439) : const Color(0xFF00E676);
    final amber = light ? const Color(0xFF855000) : Colors.amber;
    final blue = light ? const Color(0xFF005384) : const Color(0xFF00B0FF);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            Icon(Icons.code, color: green),
            const SizedBox(width: 8),
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('CodeLibrary'),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: theme.mode == ThemeMode.dark
                ? 'Thème clair'
                : 'Thème sombre',
            icon: Icon(
              theme.mode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: theme.toggle,
          ),
          IconButton(
            tooltip: 'Paramètres',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Salutation
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.waving_hand, color: Colors.black, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bonjour ${user.user?.username ?? "dev"}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          user.user!.isGuest
                              ? 'Session temporaire'
                              : 'Bibliothèque sur cet appareil',
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats
            Row(
              children: [
                StatCard(
                  value: '${provider.snippets.length}',
                  label: 'Fragments',
                  icon: Icons.code,
                  color: green,
                ),
                const SizedBox(width: 10),
                StatCard(
                  value: '${provider.favorites.length}',
                  label: 'Favoris',
                  icon: Icons.star,
                  color: amber,
                ),
                const SizedBox(width: 10),
                StatCard(
                  value: '${languages.length}',
                  label: 'Langages',
                  icon: Icons.language,
                  color: blue,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Langages
            if (languages.isNotEmpty) _sectionTitle('Langages'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: languages
                  .map(
                    (l) => ActionChip(
                      label: Text(l),
                      avatar: const Icon(Icons.code, size: 16),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SnippetListScreen(language: l),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),

            // Catégories
            if (categories.isNotEmpty) _sectionTitle('Catégories'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories
                  .map(
                    (c) => ActionChip(
                      label: Text(c),
                      avatar: const Icon(Icons.folder_outlined, size: 16),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SnippetListScreen(category: c),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),

            // Actions rapides
            _sectionTitle('Actions rapides'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisExtent: 84 + MediaQuery.textScalerOf(context).scale(16),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _quickAction(
                  context,
                  icon: Icons.list,
                  label: 'Fragments',
                  color: green,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SnippetListScreen(),
                    ),
                  ),
                ),
                _quickAction(
                  context,
                  icon: Icons.star,
                  label: 'Favoris',
                  color: amber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                  ),
                ),
                _quickAction(
                  context,
                  icon: Icons.quiz,
                  label: 'Quiz',
                  color: blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const QuizScreen()),
                  ),
                ),
                _quickAction(
                  context,
                  icon: Icons.person,
                  label: 'Profil',
                  color: light
                      ? const Color(0xFF74218D)
                      : const Color(0xFFD390FF),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  ),
                ),
              ],
            ),
          ],
        ),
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
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
