/// User data model.
/// Represents authenticated user information.
library;

class User {
  final int id;
  final String username;
  final String email;

  const User({
    required this.id,
    required this.username,
    required this.email,
  });

  factory User.fromJson(Map<String, Object?> json) => User(
        id: _parseInt(json['id']),
        username: json['username'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );

  static int _parseInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String get initial => username.isNotEmpty ? username[0].toUpperCase() : 'U';
}
