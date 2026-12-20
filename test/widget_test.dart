import 'package:codelibrary/main.dart';
import 'package:codelibrary/screens/quiz_screen.dart';
import 'package:codelibrary/screens/snippet_form_screen.dart';
import 'package:codelibrary/widgets/snippet_card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> startGuest(WidgetTester tester) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const CodeLibraryApp());
  await tester.pumpAndSettle();
  await tap(tester, find.text('Continuer en invité'));
}

void main() {
  testWidgets('Une adresse sans nom est refusée', (tester) async {
    final box = await Hive.openBox<String>('ui', bytes: Uint8List(0));
    addTearDown(box.close);
    await tester.pumpWidget(CodeLibraryApp(storage: box));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('email')),
      '@example.test',
    );
    await tester.enterText(find.byKey(const ValueKey('password')), 'password');
    await tap(tester, find.text('Se connecter'));
    expect(find.text('Adresse e-mail invalide'), findsOneWidget);
  });

  testWidgets('Catégorie, combinaison et réouverture sans filtre caché', (
    tester,
  ) async {
    await startGuest(tester);
    await tap(tester, find.text('Algorithmes'));
    expect(find.byType(SnippetCard), findsNWidgets(2));
    expect(find.text('Tri de liste'), findsOneWidget);
    expect(find.text('FizzBuzz'), findsOneWidget);
    await tap(tester, find.text('Tous').first);
    await tap(tester, find.text('Python').last);
    expect(find.text('Aucun fragment trouvé'), findsOneWidget);
    await tap(tester, find.byTooltip('Réinitialiser les filtres'));
    await tester.enterText(find.byType(TextField), 'inconnu');
    await tester.pumpAndSettle();
    expect(find.text('Aucun fragment trouvé'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Fragments').last);
    expect(find.text('Tri de liste'), findsOneWidget);
    expect(find.text('Debounce function'), findsOneWidget);
    expect(find.text('Aucun fragment trouvé'), findsNothing);
  });

  testWidgets('Création, édition, copie et suppression depuis le détail', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await startGuest(tester);
    await tap(tester, find.text('Fragments').last);
    await tap(tester, find.text('Nouveau'));
    await tap(tester, find.text('Créer'));
    expect(find.text('Le titre est obligatoire'), findsOneWidget);
    expect(find.text('Le code est obligatoire'), findsOneWidget);
    final fields = find.descendant(
      of: find.byType(SnippetFormScreen),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), 'Exemple test');
    await tester.enterText(fields.at(4), '  return 42;');
    await tap(tester, find.text('Créer'));
    await tap(tester, find.text('Exemple test'));
    await tap(tester, find.byTooltip('Ajouter aux favoris'));
    await tap(tester, find.text('Copier'));
    expect(copied, '  return 42;');
    await tap(tester, find.byTooltip('Modifier'));
    await tester.enterText(fields.at(0), 'Exemple édité');
    await tap(tester, find.text('Enregistrer'));
    expect(find.text('Exemple édité'), findsOneWidget);
    await tap(tester, find.byTooltip('Supprimer'));
    await tap(tester, find.text('Supprimer'));
    expect(find.text('Exemple édité'), findsNothing);
  });

  testWidgets('Consultation depuis les favoris puis sortie de la session', (
    tester,
  ) async {
    await startGuest(tester);
    await tap(tester, find.text('Python'));
    await tap(tester, find.byTooltip('Ajouter aux favoris'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Favoris').last);
    await tap(tester, find.text('Requête HTTP GET'));
    for (var i = 0; i < 2; i++) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    await tap(tester, find.byTooltip('Profil'));
    expect(find.text('Requête HTTP GET'), findsOneWidget);
    await tap(tester, find.text('Se déconnecter'));
    await tap(tester, find.text('Quitter'));
    await tap(tester, find.text('Continuer en invité'));
    await tap(tester, find.text('Favoris').last);
    expect(find.text('Aucun favori pour le moment'), findsOneWidget);
  });

  testWidgets('Quiz défilable en paysage et contraste des statistiques', (
    tester,
  ) async {
    await startGuest(tester);
    await tap(tester, find.byTooltip('Thème clair'));
    final label = find.text('Langages').first;
    final color = tester.widget<Text>(label).style!.color!;
    expect(color.computeLuminance(), lessThan(0.3));
    await tap(tester, find.text('Quiz'));
    tester.view.physicalSize = const Size(915, 412);
    await tester.pumpAndSettle();
    expect(find.byType(QuizScreen), findsOneWidget);
    await tap(tester, find.text('final'));
    await tap(tester, find.text('Question suivante'));
    expect(find.text('Question 2 / 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
