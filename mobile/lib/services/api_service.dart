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
    required T Function(Map<String, dynamic>) fromJson,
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
          (data) => fromJson(data as Map<String, dynamic>),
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
