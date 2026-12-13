import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/snippet_provider.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => SnippetProvider(),
      child: const CodeLibraryApp(),
    ),
  );
}

class CodeLibraryApp extends StatelessWidget {
  const CodeLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CodeLibrary',

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
      ),

      home: const MainScreen(),
    );
  }
}
