/// Profile and relationship service.
/// Handles user profiles, following, and followers.
library;

import '../../../core/network/api_client.dart';
import '../../../core/network/api_response.dart';
import '../../../core/config/app_config.dart';
import '../models/profile.dart';
import '../models/follower.dart';
import '../models/follow_status.dart';

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  final _client = ApiClient.instance;

  Future<ApiResponse<Profile>> getProfile(int userId) async {
    return _client.get<Profile>(
      '${AppConfig.usersEndpoint}/$userId/profile',
      parser: Profile.fromJson,
    );
  }

  Future<ApiResponse<FollowStatus>> checkFollowing(int userId) async {
    return _client.get<FollowStatus>(
      '${AppConfig.usersEndpoint}/$userId/following',
      parser: FollowStatus.fromJson,
      auth: true,
    );
  }

  Future<ApiResponse<void>> follow(int userId) async {
    return _client.postVoid(
      '${AppConfig.usersEndpoint}/$userId/follow',
      auth: true,
    );
  }

  Future<ApiResponse<void>> unfollow(int userId) async {
    return _client.postVoid(
      '${AppConfig.usersEndpoint}/$userId/unfollow',
      auth: true,
    );
  }

  Future<ApiResponse<List<Follower>>> getFollowers(int userId) async {
    return _client.getList<List<Follower>>(
      '${AppConfig.usersEndpoint}/$userId/followers',
      parser: (data) => data.map((e) => Follower.fromJson(e as Map<String, Object?>)).toList(),
    );
  }

  Future<ApiResponse<List<Follower>>> getFollowing(int userId) async {
    return _client.getList<List<Follower>>(
      '${AppConfig.usersEndpoint}/$userId/followings',
      parser: (data) => data.map((e) => Follower.fromJson(e as Map<String, Object?>)).toList(),
    );
  }
}
