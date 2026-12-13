import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/snippet_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SnippetProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CodeLibrary',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bienvenue dans CodeLibrary 👋',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Organisez et retrouvez facilement vos extraits de code.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: _statCard(
                    'Extraits',
                    provider.totalSnippets.toString(),
                    Icons.code,
                    Colors.deepPurple,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _statCard(
                    'Favoris',
                    provider.totalFavorites.toString(),
                    Icons.favorite,
                    Colors.pink,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              'Langages disponibles',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Wrap(
              spacing: 10,
              runSpacing: 10,

              children: provider.availableLanguages.map((language) {
                return Chip(
                  avatar: const Icon(Icons.code, size: 18),
                  label: Text(language),
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            const Text(
              'Catégories',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            ...provider.availableCategories.map((category) {
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.folder_outlined),
                  ),
                  title: Text(category),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),

            const SizedBox(height: 12),

            Text(
              value,
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),

            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
