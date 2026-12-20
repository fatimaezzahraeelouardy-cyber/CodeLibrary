class UserProfile {
  const UserProfile({required this.username, this.email});

  final String username;
  final String? email;
  bool get isGuest => email == null;
}
