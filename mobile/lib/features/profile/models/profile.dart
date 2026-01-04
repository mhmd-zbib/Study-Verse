/// User profile data model.
/// Contains user info and follower statistics.
library;

class Profile {
  final int id;
  final String username;
  final String email;
  final String bio;
  final String? avatarUrl;
  final int followersCount;
  final int followingCount;
  final bool isFollowing;
  final String createdAt;

  const Profile({
    required this.id,
    required this.username,
    required this.email,
    this.bio = '',
    this.avatarUrl,
    required this.followersCount,
    required this.followingCount,
    this.isFollowing = false,
    this.createdAt = '',
  });

  factory Profile.fromJson(Map<String, Object?> json) => Profile(
        id: _parseInt(json['id']),
        username: json['username'] as String? ?? 'Unknown',
        email: json['email'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        avatarUrl: json['avatar_url'] as String?,
        followersCount: _parseInt(json['followers_count']),
        followingCount: _parseInt(json['following_count']),
        isFollowing: json['is_following'] == true || json['is_following'] == 1,
        createdAt: json['created_at'] as String? ?? '',
      );

  static int _parseInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String get initial => username.isNotEmpty ? username[0].toUpperCase() : 'U';
}
