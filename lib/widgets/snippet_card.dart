import 'package:flutter/material.dart';

import '../models/snippet.dart';

class SnippetCard extends StatelessWidget {
  final Snippet snippet;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  const SnippetCard({
    super.key,
    required this.snippet,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple.shade100,
          child: const Icon(Icons.code, color: Colors.deepPurple),
        ),
        title: Text(
          snippet.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(snippet.description),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  Chip(
                    label: Text(snippet.language),
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text(snippet.category),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : Colors.grey,
          ),
          onPressed: onFavorite,
        ),
        onTap: onTap,
      ),
    );
  }
}
