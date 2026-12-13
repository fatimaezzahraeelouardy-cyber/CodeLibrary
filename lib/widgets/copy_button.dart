import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CopyButton extends StatelessWidget {
  final String code;

  const CopyButton({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: code));

        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Code copié dans le presse-papiers !')),
        );
      },
      icon: const Icon(Icons.copy),
      label: const Text('Copier le code'),
    );
  }
}
