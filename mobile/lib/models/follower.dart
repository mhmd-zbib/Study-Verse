class Follower {
  final int userId;
  final String username;
  final String email;
  final String followedAt;

  Follower({
    required this.userId,
    required this.username,
    required this.email,
    required this.followedAt,
  });

  factory Follower.fromJson(Map<String, dynamic> json) {
    return Follower(
      userId: int.parse(json['user_id'].toString()),
      username: json['username']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      followedAt: json['followed_at']?.toString() ?? '',
    );
  }
}
