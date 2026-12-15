class UserProfile {
  final String id;
  String username;
  String email;
  String? photoUrl;
  DateTime joinedAt;

  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.photoUrl,
    required this.joinedAt,
  });
}