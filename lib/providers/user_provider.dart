import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class UserProvider extends ChangeNotifier {
  UserProfile? _user;
  final List<String> _history = [];

  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;
  List<String> get history => List.unmodifiable(_history);

  void register(String username, String email, String password) {
    _user = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      email: email,
      joinedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void login(String email, String password) {
    _user = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: email.split('@').first,
      email: email,
      joinedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void logout() {
    _user = null;
    _history.clear();
    notifyListeners();
  }

  void updateProfile({String? username, String? photoUrl}) {
    if (_user == null) return;
    if (username != null) _user!.username = username;
    if (photoUrl != null) _user!.photoUrl = photoUrl;
    notifyListeners();
  }

  void addToHistory(String snippetId) {
    _history.remove(snippetId);
    _history.insert(0, snippetId);
    if (_history.length > 20) _history.removeLast();
    notifyListeners();
  }
}