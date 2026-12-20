import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../providers/snippet_provider.dart';
import '../widgets/stat_card.dart';
import 'snippet_detail_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final snippets = context.watch<SnippetProvider>();
    final profile = user.user;
    if (profile == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final name = profile.username.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                child: Text(
                  name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Modifier le profil',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editProfile(context, user),
                ),
              ],
            ),
            Text(
              profile.email ?? 'Session temporaire',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                StatCard(
                  value: '${snippets.snippets.length}',
                  label: 'Fragments',
                  icon: Icons.code,
                  color: colors.primary,
                ),
                const SizedBox(width: 12),
                StatCard(
                  value: '${snippets.favorites.length}',
                  label: 'Favoris',
                  icon: Icons.star,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.amber
                      : const Color(0xFF855000),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Consultations récentes',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (snippets.recentlyViewed.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Aucun fragment consulté récemment'),
              )
            else
              for (final id in snippets.recentlyViewed)
                if (snippets.findById(id) case final item?)
                  ListTile(
                    leading: Icon(Icons.code, color: colors.primary),
                    title: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('${item.language} · ${item.category}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => SnippetDetailScreen.open(context, id),
                  ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => confirmLogout(context),
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context, UserProvider user) async {
    var name = user.user!.username;
    final form = GlobalKey<FormState>();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le profil'),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: name,
            decoration: const InputDecoration(labelText: 'Nom d’utilisateur'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Indiquez votre nom' : null,
            onChanged: (v) => name = v,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(ctx, name);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (result != null &&
        context.mounted &&
        !await user.rename(result) &&
        context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Modification impossible')));
    }
  }
}

Future<void> confirmLogout(BuildContext context) async {
  final user = context.read<UserProvider>();
  if (user.user!.isGuest || context.read<SnippetProvider>().saveFailed) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter la session ?'),
        content: const Text(
          'Les modifications non enregistrées seront perdues. Vous pouvez d’abord exporter vos fragments dans Paramètres.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
  }
  user.logout();
}
