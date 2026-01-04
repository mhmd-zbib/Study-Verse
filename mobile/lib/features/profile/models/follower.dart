/// Follower data model.
/// Represents a user in follower/following lists.
library;

class Follower {
  final int id;
  final String username;
  final String email;
  final String followedAt;

  const Follower({
    required this.id,
    required this.username,
    required this.email,
    required this.followedAt,
  });

  factory Follower.fromJson(Map<String, Object?> json) => Follower(
        id: _parseInt(json['user_id'] ?? json['id']),
        username: json['username'] as String? ?? 'Unknown',
        email: json['email'] as String? ?? '',
        followedAt: json['followed_at'] as String? ?? '',
      );

  static int _parseInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String get initial => username.isNotEmpty ? username[0].toUpperCase() : 'U';
}
