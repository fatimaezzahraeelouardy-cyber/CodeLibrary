import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/snippet_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final snippets = context.watch<SnippetProvider>();
    final u = user.user;
    if (u == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E676).withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(4),
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: const Color(0xFF0A0E0C),
                    child: u.photoUrl != null
                        ? ClipOval(
                      child: Image.network(u.photoUrl!,
                          width: 92, height: 92, fit: BoxFit.cover),
                    )
                        : Text(
                      u.username[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00E676),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFF00E676),
                    radius: 18,
                    child: IconButton(
                      icon: const Icon(Icons.edit,
                          color: Colors.black, size: 18),
                      onPressed: () => _editProfile(context, user),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              u.username,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Center(
            child: Text(u.email, style: const TextStyle(color: Colors.grey)),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _statBox(context, '${snippets.snippets.length}', 'Fragments',
                  Icons.code, const Color(0xFF00E676)),
              const SizedBox(width: 10),
              _statBox(context, '${snippets.favorites.length}', 'Favoris',
                  Icons.star, Colors.amber),
            ],
          ),
          const SizedBox(height: 24),
          const Text('🕒 Historique des consultations',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          if (snippets.recentlyViewed.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aucun fragment consulté récemment',
                  style: TextStyle(color: Colors.grey)),
            )
          else
            ...snippets.recentlyViewed.map((id) {
              final s = snippets.findById(id);
              if (s == null) return const SizedBox();
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.code, color: Color(0xFF00E676)),
                  title: Text(s.title),
                  subtitle: Text(s.language),
                  trailing: Text(s.category),
                ),
              );
            }),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              user.logout();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }

  Widget _statBox(BuildContext context, String value, String label,
      IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.18), color.withOpacity(0.06)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _editProfile(BuildContext context, UserProvider user) {
    final ctrl = TextEditingController(text: user.user?.username ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier le profil'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Nom d\'utilisateur'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                user.updateProfile(username: ctrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}