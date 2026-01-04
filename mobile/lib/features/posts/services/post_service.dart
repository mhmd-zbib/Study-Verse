/// Post service.
/// Handles post CRUD operations, comments, and voting.
library;

import '../../../core/network/api_client.dart';
import '../../../core/network/api_response.dart';
import '../../../core/config/app_config.dart';
import '../models/post.dart';
import '../models/post_list_response.dart';
import '../models/comment.dart';
import '../models/create_post_request.dart';
import '../models/vote_request.dart';
import '../models/create_comment_request.dart';
import '../models/post_type.dart';

class PostService {
  PostService._();
  static final PostService instance = PostService._();

  final _client = ApiClient.instance;

  Future<ApiResponse<PostListResponse>> getPosts({int page = 0, int size = 20, int? userId}) async {
    final params = {'page': '$page', 'size': '$size'};
    if (userId != null) params['user_id'] = '$userId';

    final query = Uri(queryParameters: params).query;
    return _client.get<PostListResponse>(
      '${AppConfig.postsEndpoint}?$query',
      parser: PostListResponse.fromJson,
      auth: true,
    );
  }

  Future<ApiResponse<PostListResponse>> getUserPosts(int userId, {int page = 0, int size = 20}) async {
    return getPosts(page: page, size: size, userId: userId);
  }

  Future<ApiResponse<Post>> getPost(int id) async {
    return _client.get<Post>(
      '${AppConfig.postsEndpoint}/$id',
      parser: Post.fromJson,
      auth: true,
    );
  }

  Future<ApiResponse<Post>> createPost({
    String? title,
    required String content,
    required PostType type,
    String? imageUrl,
  }) async {
    final request = CreatePostRequest(
      title: title,
      content: content,
      type: type,
      image: imageUrl,
    );
    return _client.post<Post>(
      AppConfig.postsEndpoint,
      body: request.toJson(),
      parser: Post.fromJson,
      auth: true,
      expectedStatus: 201,
    );
  }

  Future<ApiResponse<void>> upvotePost(int postId) async {
    final request = VoteRequest(type: VoteType.upvote);
    return _client.postVoid(
      '${AppConfig.postsEndpoint}/$postId/votes',
      body: request.toJson(),
      auth: true,
    );
  }

  Future<ApiResponse<void>> downvotePost(int postId) async {
    final request = VoteRequest(type: VoteType.downvote);
    return _client.postVoid(
      '${AppConfig.postsEndpoint}/$postId/votes',
      body: request.toJson(),
      auth: true,
    );
  }

  Future<ApiResponse<void>> deletePost(int postId) async {
    return _client.delete(
      '${AppConfig.postsEndpoint}/$postId',
      auth: true,
    );
  }

  Future<ApiResponse<List<Comment>>> getComments(int postId) async {
    return _client.getList<List<Comment>>(
      '${AppConfig.postsEndpoint}/$postId/comments',
      parser: (data) => data.map((e) => Comment.fromJson(e as Map<String, Object?>)).toList(),
      auth: true,
    );
  }

  Future<ApiResponse<Comment>> addComment(int postId, String content) async {
    final request = CreateCommentRequest(content: content);
    return _client.post<Comment>(
      '${AppConfig.postsEndpoint}/$postId/comments',
      body: request.toJson(),
      parser: Comment.fromJson,
      auth: true,
      expectedStatus: 201,
    );
  }

  String getShareUrl(int postId) => '${AppConfig.baseUrl}${AppConfig.postsEndpoint}/$postId';
}
