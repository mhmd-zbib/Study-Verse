/// Authentication service.
/// Handles login, signup, and session management.
library;

import '../../../core/network/api_client.dart';
import '../../../core/network/api_response.dart';
import '../../../core/config/app_config.dart';
import '../../../core/storage/local_storage.dart';
import '../models/login_response.dart';
import '../models/signup_response.dart';
import '../models/login_request.dart';
import '../models/signup_request.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _client = ApiClient.instance;
  final _storage = LocalStorage.instance;

  Future<ApiResponse<LoginResponse>> login(String email, String password) async {
    final request = LoginRequest(email: email, password: password);
    final result = await _client.post<LoginResponse>(
      AppConfig.loginEndpoint,
      body: request.toJson(),
      parser: LoginResponse.fromJson,
    );

    if (result.isSuccess && result.data != null) {
      await _saveSession(result.data!.token, result.data!.user.id, result.data!.user.username);
    }

    return result;
  }

  Future<ApiResponse<SignupResponse>> signup(String username, String email, String password) async {
    final request = SignupRequest(username: username, email: email, password: password);
    final result = await _client.post<SignupResponse>(
      AppConfig.signupEndpoint,
      body: request.toJson(),
      parser: SignupResponse.fromJson,
      expectedStatus: 201,
    );

    return result;
  }

  Future<void> _saveSession(String token, int userId, String username) async {
    await _client.setToken(token);
    await _storage.saveUserId(userId);
    await _storage.saveUsername(username);
  }

  Future<void> logout() async {
    await _client.clearToken();
  }

  Future<bool> isLoggedIn() async {
    await _client.loadToken();
    return _client.isAuthenticated;
  }

  Future<String?> getUsername() => _storage.loadUsername();
  Future<int?> getUserId() => _storage.loadUserId();
}
