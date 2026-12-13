import 'package:flutter/material.dart';

class LanguageBadge extends StatelessWidget {
  final String language;

  const LanguageBadge({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.code, size: 16),
      label: Text(language),
      backgroundColor: Colors.deepPurple.shade50,
    );
  }
}
