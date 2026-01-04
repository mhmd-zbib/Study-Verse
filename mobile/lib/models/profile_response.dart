class ProfileResponse {
  final int id;
  final String username;
  final String email;
  final String? bio;
  final String? avatarUrl;
  final int followersCount;
  final int followingCount;

  ProfileResponse({
    required this.id,
    required this.username,
    required this.email,
    this.bio,
    this.avatarUrl,
    required this.followersCount,
    required this.followingCount,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      id: int.parse(json['id'].toString()),
      username: json['username']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      bio: json['bio']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      followersCount: int.tryParse(json['followers_count']?.toString() ?? '0') ?? 0,
      followingCount: int.tryParse(json['following_count']?.toString() ?? '0') ?? 0,
    );
  }
}
