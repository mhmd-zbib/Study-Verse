import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/signup_request.dart';
import '../models/signup_response.dart';
import '../models/post_list_response.dart';
import '../models/post_create_request.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../models/comment_request.dart';
import '../models/vote_request.dart';
import '../models/profile_response.dart';
import '../models/follower.dart';
import '../models/follow_response.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _authToken;

  Future<File> _getTokenFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/${AppConstants.tokenKey}');
  }

  /// Save authentication token
  Future<void> saveAuthToken(String token) async {
    _authToken = token;
    final file = await _getTokenFile();
    await file.writeAsString(token);
    log('✅ Token saved to: ${file.path}', name: 'API');
    log('✅ Token value: ${token.substring(0, 20)}...', name: 'API');
  }

  /// Save username
  Future<void> saveUsername(String username) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/username.txt');
    await file.writeAsString(username);
  }

  /// Save user ID
  Future<void> saveUserId(int userId) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/user_id.txt');
    await file.writeAsString(userId.toString());
  }

  /// Load username
  Future<String> loadUsername() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/username.txt');
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (e) {
      log('Error loading username: $e', name: 'API');
    }
    return '';
  }

  /// Load user ID
  Future<int?> loadUserId() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/user_id.txt');
      if (await file.exists()) {
        final content = await file.readAsString();
        return int.tryParse(content);
      }
    } catch (e) {
      log('Error loading user ID: $e', name: 'API');
    }
    return null;
  }

  /// Load authentication token from storage
  Future<void> loadAuthToken() async {
    try {
      final file = await _getTokenFile();
      log('📂 Token file path: ${file.path}', name: 'API');
      if (await file.exists()) {
        _authToken = await file.readAsString();
        log('✅ Token loaded: ${_authToken?.substring(0, 20)}...', name: 'API');
      } else {
        log('⚠️ Token file does not exist', name: 'API');
      }
    } catch (e) {
      log('⚠️ Failed to load token: $e', name: 'API');
    }
  }

  /// Clear authentication token
  Future<void> clearAuthToken() async {
    _authToken = null;
    try {
      final file = await _getTokenFile();
      if (await file.exists()) {
        await file.delete();
      }
      // Also delete username and user ID
      final directory = await getApplicationDocumentsDirectory();
      final usernameFile = File('${directory.path}/username.txt');
      if (await usernameFile.exists()) {
        await usernameFile.delete();
      }
      final userIdFile = File('${directory.path}/user_id.txt');
      if (await userIdFile.exists()) {
        await userIdFile.delete();
      }
      log('✅ Token cleared', name: 'API');
    } catch (e) {
      log('⚠️ Failed to clear token: $e', name: 'API');
    }
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _authToken != null;

  String? get authToken => _authToken;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  /// Centralized API call method that handles all HTTP requests
  Future<ApiResponse<T>> _makeApiCall<T>({
    required String method,
    required String endpoint,
    required int expectedStatusCode,
    required T Function(dynamic) fromJson,
    Map<String, dynamic>? body,
    String? errorMessage,
    bool requiresAuth = false,
  }) async {
    final url = '${AppConstants.baseUrl}$endpoint';
    
    // Load token if needed and not already loaded
    if (requiresAuth && _authToken == null) {
      await loadAuthToken();
    }
    
    try {
      log('🌐 $method $url', name: 'API');
      if (requiresAuth) {
        log('🔐 Using Bearer token authentication', name: 'API');
        log('🔑 Token: ${_authToken?.substring(0, 20)}...', name: 'API');
        log('📋 Headers: $_headers', name: 'API');
      }
      if (body != null) {
        log('📤 Request: ${jsonEncode(body)}', name: 'API');
      }

      late http.Response response;

      // Make the HTTP request based on method
      switch (method.toUpperCase()) {
        case 'POST':
          response = await http.post(
            Uri.parse(url),
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('Request timeout after 15 seconds');
            },
          );
          break;
        case 'GET':
          response = await http.get(
            Uri.parse(url),
            headers: _headers,
          ).timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('Request timeout after 15 seconds');
            },
          );
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      log('📥 Status: ${response.statusCode}', name: 'API');
      log('📥 Response: ${response.body}', name: 'API');

      // Check if response body is empty
      if (response.body.isEmpty) {
        log('❌ Empty response from server', name: 'API');
        return ApiResponse(
          status: 'error',
          message: 'Server returned empty response. Is the server running on ${AppConstants.baseUrl}?',
          data: null,
        );
      }

      // Try to parse JSON
      Map<String, dynamic> jsonResponse;
      try {
        jsonResponse = jsonDecode(response.body);
      } catch (e) {
        log('❌ JSON parse error: $e', name: 'API');
        log('❌ Response body: ${response.body}', name: 'API');
        return ApiResponse(
          status: 'error',
          message: 'Invalid server response. Response: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}',
          data: null,
        );
      }

      // Check if status code matches expected
      if (response.statusCode == expectedStatusCode) {
        log('✅ Success: ${jsonResponse['message']}', name: 'API');
        return ApiResponse.fromJson(
          jsonResponse,
          (data) => fromJson(data),
        );
      } else {
        log('⚠️ Error response: ${jsonResponse['message']}', name: 'API');
        return ApiResponse(
          status: jsonResponse['status'] ?? 'error',
          message: jsonResponse['message'] ?? errorMessage ?? 'Request failed',
          data: null,
        );
      }
    } catch (e) {
      log('❌ Network error: $e', name: 'API');
      return ApiResponse(
        status: 'error',
        message: 'Network error: ${e.toString()}',
        data: null,
      );
    }
  }

  Future<ApiResponse<LoginResponse>> login(LoginRequest request) async {
    return _makeApiCall<LoginResponse>(
      method: 'POST',
      endpoint: AppConstants.loginEndpoint,
      expectedStatusCode: 200,
      fromJson: (data) => LoginResponse.fromJson(data),
      body: request.toJson(),
      errorMessage: 'Login failed',
    );
  }

  Future<ApiResponse<SignupResponse>> signup(SignupRequest request) async {
    return _makeApiCall<SignupResponse>(
      method: 'POST',
      endpoint: AppConstants.signupEndpoint,
      expectedStatusCode: 201,
      fromJson: (data) => SignupResponse.fromJson(data),
      body: request.toJson(),
      errorMessage: 'Signup failed',
    );
  }

  Future<ApiResponse<PostListResponse>> getPosts({
    int page = 0,
    int size = 10,
    String? type,
    int? userId,
  }) async {
    // Build query parameters
    final queryParams = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
      if (type != null) 'type': type,
      if (userId != null) 'user_id': userId.toString(),
    };

    final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.postsEndpoint}')
        .replace(queryParameters: queryParams);

    return _makeApiCall<PostListResponse>(
      method: 'GET',
      endpoint: uri.toString().replaceFirst(AppConstants.baseUrl, ''),
      expectedStatusCode: 200,
      fromJson: (data) => PostListResponse.fromJson(data),
      errorMessage: 'Failed to load posts',
      requiresAuth: true,
    );
  }

  Future<ApiResponse<Post>> createPost(PostCreateRequest request) async {
    return _makeApiCall<Post>(
      method: 'POST',
      endpoint: AppConstants.postsEndpoint,
      expectedStatusCode: 201,
      fromJson: (data) => Post.fromJson(data),
      body: request.toJson(),
      errorMessage: 'Failed to create post',
      requiresAuth: true,
    );
  }

  Future<ApiResponse<Post>> getPost(int id) async {
    return _makeApiCall<Post>(
      method: 'GET',
      endpoint: '${AppConstants.postsEndpoint}/$id',
      expectedStatusCode: 200,
      fromJson: (data) => Post.fromJson(data),
      errorMessage: 'Failed to load post',
      requiresAuth: true,
    );
  }

  Future<ApiResponse<dynamic>> voteOnPost(int postId, String voteType) async {
    return _makeApiCall<dynamic>(
      method: 'POST',
      endpoint: '${AppConstants.postsEndpoint}/$postId/votes',
      expectedStatusCode: 200,
      fromJson: (data) => data,
      body: VoteRequest(type: voteType).toJson(),
      errorMessage: 'Failed to vote',
      requiresAuth: true,
    );
  }

  Future<ApiResponse<List<Comment>>> getComments(int postId) async {
    log('📥 Fetching comments for post $postId', name: 'API');
    
    try {
      final url = '${AppConstants.baseUrl}${AppConstants.postsEndpoint}/$postId/comments';
      log('🌐 GET $url', name: 'API');
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      
      log('📥 Status: ${response.statusCode}', name: 'API');
      log('📥 Response: ${response.body}', name: 'API');
      
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        
        // ALWAYS get the 'data' field and ensure it's a List
        final data = jsonResponse['data'];
        if (data == null) {
          log('❌ No data field in response', name: 'API');
          return ApiResponse(
            status: 'error',
            message: 'No data in response',
            data: [],
          );
        }
        
        if (data is! List) {
          log('❌ data field is not a List, got: ${data.runtimeType}', name: 'API');
          return ApiResponse(
            status: 'error',
            message: 'Invalid response format: data is not a List',
            data: [],
          );
        }
        
        final commentsData = data as List;
        log('📦 Found ${commentsData.length} comments in data list', name: 'API');
        
        final comments = commentsData
            .map((json) => Comment.fromJson(json as Map<String, dynamic>))
            .toList();
        
        log('✅ Successfully parsed ${comments.length} comments', name: 'API');
        
        return ApiResponse(
          status: jsonResponse['status'] as String,
          message: jsonResponse['message'] as String,
          data: comments,
        );
      } else {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        return ApiResponse(
          status: 'error',
          message: jsonResponse['message'] ?? 'Failed to load comments',
          data: [],
        );
      }
    } catch (e, stackTrace) {
      log('❌ Error loading comments: $e', name: 'API');
      log('Stack trace: $stackTrace', name: 'API');
      return ApiResponse(
        status: 'error',
        message: 'Error loading comments: $e',
        data: [],
      );
    }
  }

  Future<ApiResponse<Comment>> createComment(int postId, CommentRequest request) async {
    log('📝 Creating comment on post $postId: ${request.content}', name: 'API');
    final response = await _makeApiCall<Comment>(
      method: 'POST',
      endpoint: '${AppConstants.postsEndpoint}/$postId/comments',
      expectedStatusCode: 201,
      fromJson: (data) => Comment.fromJson(data),
      body: request.toJson(),
      errorMessage: 'Failed to create comment',
      requiresAuth: true,
    );
    if (response.isSuccess) {
      log('✅ Comment created successfully', name: 'API');
    } else {
      log('❌ Failed to create comment: ${response.message}', name: 'API');
    }
    return response;
  }

  // Profile APIs
  Future<ApiResponse<ProfileResponse>> getUserProfile(int userId) async {
    return _makeApiCall<ProfileResponse>(
      method: 'GET',
      endpoint: '/api/users/$userId/profile',
      expectedStatusCode: 200,
      fromJson: (data) => ProfileResponse.fromJson(data as Map<String, dynamic>),
      errorMessage: 'Failed to load profile',
      requiresAuth: false,
    );
  }

  // Relationship APIs
  Future<ApiResponse<FollowResponse>> followUser(int userId) async {
    return _makeApiCall<FollowResponse>(
      method: 'POST',
      endpoint: '/api/users/$userId/follow',
      expectedStatusCode: 200,
      fromJson: (data) => FollowResponse.fromJson(data as Map<String, dynamic>),
      errorMessage: 'Failed to follow user',
      requiresAuth: true,
    );
  }

  Future<ApiResponse<dynamic>> unfollowUser(int userId) async {
    return _makeApiCall<dynamic>(
      method: 'POST',
      endpoint: '/api/users/$userId/unfollow',
      expectedStatusCode: 200,
      fromJson: (data) => data,
      errorMessage: 'Failed to unfollow user',
      requiresAuth: true,
    );
  }

  Future<ApiResponse<bool>> checkFollowing(int userId) async {
    final response = await _makeApiCall<dynamic>(
      method: 'GET',
      endpoint: '/api/users/$userId/following',
      expectedStatusCode: 200,
      fromJson: (data) => data,
      errorMessage: 'Failed to check following status',
      requiresAuth: true,
    );

    if (response.isSuccess && response.data != null) {
      final isFollowing = response.data['is_following'] as bool? ?? false;
      return ApiResponse(
        status: response.status,
        message: response.message,
        data: isFollowing,
      );
    }

    return ApiResponse(
      status: response.status,
      message: response.message,
      data: false,
    );
  }

  Future<ApiResponse<List<Follower>>> getFollowers(int userId) async {
    try {
      final url = '${AppConstants.baseUrl}/api/users/$userId/followers';
      log('🌐 GET $url', name: 'API');
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      
      log('📥 Status: ${response.statusCode}', name: 'API');
      
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        final data = jsonResponse['data'];
        
        if (data is! List) {
          return ApiResponse(
            status: 'error',
            message: 'Invalid response format',
            data: [],
          );
        }
        
        final followers = (data as List)
            .map((json) => Follower.fromJson(json as Map<String, dynamic>))
            .toList();
        
        return ApiResponse(
          status: jsonResponse['status'] as String,
          message: jsonResponse['message'] as String,
          data: followers,
        );
      } else {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        return ApiResponse(
          status: 'error',
          message: jsonResponse['message'] ?? 'Failed to load followers',
          data: [],
        );
      }
    } catch (e) {
      log('❌ Error loading followers: $e', name: 'API');
      return ApiResponse(
        status: 'error',
        message: 'Error loading followers: $e',
        data: [],
      );
    }
  }

  Future<ApiResponse<List<Follower>>> getFollowing(int userId) async {
    try {
      final url = '${AppConstants.baseUrl}/api/users/$userId/followings';
      log('🌐 GET $url', name: 'API');
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      
      log('📥 Status: ${response.statusCode}', name: 'API');
      
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        final data = jsonResponse['data'];
        
        if (data is! List) {
          return ApiResponse(
            status: 'error',
            message: 'Invalid response format',
            data: [],
          );
        }
        
        final following = (data as List)
            .map((json) => Follower.fromJson(json as Map<String, dynamic>))
            .toList();
        
        return ApiResponse(
          status: jsonResponse['status'] as String,
          message: jsonResponse['message'] as String,
          data: following,
        );
      } else {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        return ApiResponse(
          status: 'error',
          message: jsonResponse['message'] ?? 'Failed to load following',
          data: [],
        );
      }
    } catch (e) {
      log('❌ Error loading following: $e', name: 'API');
      return ApiResponse(
        status: 'error',
        message: 'Error loading following: $e',
        data: [],
      );
    }
  }

  // Helper method to handle HTTP errors
  String _handleHttpError(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 404:
        return 'Resource not found.';
      case 500:
        return 'Server error. Please try again later.';
      default:
        return 'An error occurred. Status code: $statusCode';
    }
  }
}
