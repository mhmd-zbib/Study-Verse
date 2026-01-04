/// Follow status response model.
/// Contains whether user is following another user.
library;

class FollowStatus {
  final bool isFollowing;

  const FollowStatus({required this.isFollowing});

  factory FollowStatus.fromJson(Map<String, Object?> json) => FollowStatus(
        isFollowing: json['is_following'] == true || json['is_following'] == 1,
      );
}
