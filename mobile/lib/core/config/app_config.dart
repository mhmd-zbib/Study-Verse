/// Application configuration constants.
/// Contains base URL, API endpoints, and storage keys.
library;

class AppConfig {
  AppConfig._();

  static const String baseUrl = 'http://localhost:4000';

  static const String loginEndpoint = '/api/login';
  static const String signupEndpoint = '/api/signup';
  static const String usersEndpoint = '/api/users';
  static const String postsEndpoint = '/api/posts';

  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String usernameKey = 'username';

  static const Duration requestTimeout = Duration(seconds: 15);
}
