class FollowResponse {
  final int followerId;
  final int followingId;
  final String createdAt;

  FollowResponse({
    required this.followerId,
    required this.followingId,
    required this.createdAt,
  });

  factory FollowResponse.fromJson(Map<String, dynamic> json) {
    return FollowResponse(
      followerId: int.parse(json['follower_id'].toString()),
      followingId: int.parse(json['following_id'].toString()),
      createdAt: json['created_at'] as String,
    );
  }
}
