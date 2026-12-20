import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/quiz_provider.dart';
import 'providers/snippet_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Box<String>? box;
  try {
    await Hive.initFlutter();
    box = await Hive.openBox<String>('codelibrary');
  } catch (_) {
    // Garder la démonstration accessible sans écraser une base illisible.
    debugPrint('CodeLibrary : ouverture du stockage local impossible.');
  }
  runApp(CodeLibraryApp(storage: box));
}

class CodeLibraryApp extends StatelessWidget {
  const CodeLibraryApp({super.key, this.storage});

  final Box<String>? storage;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserProvider(storage),
      child: Consumer<UserProvider>(
        builder: (context, session, _) {
          final profile = session.user;
          // Le changement de session reconstruit aussi la pile de navigation.
          return MultiProvider(
            key: ValueKey(profile == null ? null : profile.email ?? 'guest'),
            providers: [
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
              ChangeNotifierProvider(create: (_) => session.createLibrary()),
              ChangeNotifierProvider(create: (_) => QuizProvider()),
            ],
            child: const _SessionApp(),
          );
        },
      ),
    );
  }
}

class _SessionApp extends StatelessWidget {
  const _SessionApp();

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<UserProvider>().user != null;
    return MaterialApp(
      title: 'CodeLibrary',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('fr')],
      themeMode: context.watch<ThemeProvider>().mode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      builder: (context, child) {
        final failed = context.select<SnippetProvider, bool>(
          (p) => p.saveFailed,
        );
        return Column(
          children: [
            if (failed)
              Material(
                child: SafeArea(
                  bottom: false,
                  child: ListTile(
                    title: const Text('Modifications non enregistrées'),
                    trailing: TextButton(
                      onPressed: context.read<SnippetProvider>().save,
                      child: const Text('Réessayer'),
                    ),
                  ),
                ),
              ),
            Expanded(child: child!),
          ],
        );
      },
      home: loggedIn ? const HomeScreen() : const AuthScreen(),
    );
  }
}
