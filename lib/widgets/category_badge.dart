import 'package:flutter/material.dart';

class CategoryBadge extends StatelessWidget {
  final String category;

  const CategoryBadge({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.folder_outlined, size: 16),
      label: Text(category),
      backgroundColor: Colors.orange.shade50,
    );
  }
}
