import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/library_data.dart';
import '../models/user_profile.dart';
import 'snippet_provider.dart';

String _hashPassword(String password) => argon2id(
  utf8.encode(password),
  randomBytes(16),
  security: Argon2Security.owasp2,
).encoded();

bool _verifyPassword((String, String) input) => argon2Verify(
  input.$1,
  utf8.encode(input.$2),
  maxMemoryKB: 65536,
  maxIterations: 3,
  maxParallelism: 4,
);

class UserProvider extends ChangeNotifier {
  UserProvider(this._box);

  final Box<String>? _box;
  UserProfile? _user;
  LibraryData? _library;
  bool _busy = false;

  UserProfile? get user => _user;
  bool get canSignIn => _box != null;

  static bool validEmail(String email) =>
      utf8.encode(email.trim()).length <= 240 &&
      RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$').hasMatch(email.trim());

  void startGuest() {
    if (_busy || _user != null) return;
    _user = const UserProfile(username: 'Invité');
    notifyListeners();
  }

  Future<String?> register(String username, String email, String password) =>
      _authenticate(email, password, newName: username.trim());

  Future<String?> login(String email, String password) =>
      _authenticate(email, password);

  Future<String?> _authenticate(
    String input,
    String password, {
    String? newName,
  }) async {
    final email = input.trim().toLowerCase();
    final box = _box;
    if (box == null) return 'Stockage local indisponible.';
    if (_busy || _user != null) return 'Une session est déjà en cours.';
    if (!validEmail(email)) return 'Adresse e-mail invalide.';
    if (newName != null && newName.isEmpty) return 'Indiquez votre nom.';
    if (password.trim().length < 8) return 'Utilisez au moins 8 caractères.';

    _busy = true;
    try {
      final key = 'account:$email';
      final stored = box.get(key);
      String name;
      if (newName != null) {
        if (stored != null) return 'Ce compte existe déjà sur cet appareil.';
        final hash = await compute(_hashPassword, password);
        await box.put(key, jsonEncode({'name': newName, 'hash': hash}));
        name = newName;
      } else {
        const error = 'Adresse ou mot de passe incorrect.';
        if (stored == null) return error;
        final account = jsonDecode(stored) as Map<String, dynamic>;
        if (!await compute(_verifyPassword, (
          account['hash'] as String,
          password,
        ))) {
          return error;
        }
        name = account['name'] as String;
      }
      final saved = box.get('library:$email');
      _library = saved == null
          ? null
          : LibraryData.decode(saved, includeHistory: true);
      _user = UserProfile(username: name, email: email);
      notifyListeners();
      return null;
    } catch (_) {
      return 'Impossible d’ouvrir ce compte sur cet appareil.';
    } finally {
      _busy = false;
    }
  }

  SnippetProvider createLibrary() {
    // Capturer la clé de cette session, même si une écriture finit après la sortie.
    final email = _user?.email;
    return SnippetProvider(
      initial: _library,
      onSave: email == null
          ? null
          : (data) => _box!.put('library:$email', data),
    );
  }

  Future<bool> rename(String input) async {
    final name = input.trim();
    final current = _user;
    if (name.isEmpty || current == null) return false;
    final email = current.email;
    if (email != null) {
      try {
        final key = 'account:$email';
        final account = jsonDecode(_box!.get(key)!) as Map<String, dynamic>;
        account['name'] = name;
        await _box.put(key, jsonEncode(account));
      } catch (_) {
        return false;
      }
    }
    if (_user != current) return false;
    _user = UserProfile(username: name, email: email);
    notifyListeners();
    return true;
  }

  void logout() {
    _user = null;
    _library = null;
    notifyListeners();
  }
}
