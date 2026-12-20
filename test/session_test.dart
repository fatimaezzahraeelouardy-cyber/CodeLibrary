import 'dart:io';

import 'package:codelibrary/providers/user_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

void main() {
  test('Le mode invité ne réutilise ni fragments ni favoris ni historique', () {
    final session = UserProvider(null)..startGuest();
    final library = session.createLibrary();
    library.toggleFavorite('1');
    library.recordView('2');
    library.deleteSnippet('5');
    session.logout();
    session.startGuest();
    final next = session.createLibrary();
    expect(next.snippets.length, 5);
    expect(next.favoriteIds, isEmpty);
    expect(next.recentlyViewed, isEmpty);
  });

  test('Le profil et les données survivent à la réouverture de la base et restent séparés', () async {
    final dir = await Directory.systemTemp.createTemp('codelibrary_test_');
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    Hive.init(dir.path);
    var box = await Hive.openBox<String>('sessions');
    var session = UserProvider(box);
    const password = 'exemple-é123';
    const email = 'alice@example.test';
    expect(await session.login('@example.test', password), isNotNull);
    expect(await session.login(email, password), isNotNull);
    expect(await session.register(' ', email, password), isNotNull);
    expect(await session.register('Alice', email, password), isNull);
    expect(box.values.join(), isNot(contains(password)));
    expect(await session.rename('Alicia'), isTrue);
    final alice = session.createLibrary();
    alice.toggleFavorite('2');
    alice.recordView('1');
    alice.deleteSnippet('5');
    await box.flush();
    session.logout();
    expect(
      await session.register('Copie', email.toUpperCase(), password),
      isNotNull,
    );
    expect(await session.register('Bob', 'bob@example.test', password), isNull);
    final bob = session.createLibrary();
    expect(bob.favoriteIds, isEmpty);
    expect(bob.recentlyViewed, isEmpty);
    expect(bob.snippets.length, 5);
    session.logout();
    await box.close();
    box = await Hive.openBox<String>('sessions');
    session = UserProvider(box);
    expect(await session.login(email, 'incorrect'), isNotNull);
    expect(session.user, isNull);
    expect(await session.login(email.toUpperCase(), password), isNull);
    expect(session.user!.username, 'Alicia');
    final restored = session.createLibrary();
    expect(restored.favoriteIds, {'2'});
    expect(restored.recentlyViewed, ['1']);
    expect(restored.snippets.length, 4);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
