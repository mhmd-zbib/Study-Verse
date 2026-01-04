class AppConstants {
  // TODO: Replace with your actual server URL
  // For local development:
  // - Android emulator: use 10.0.2.2
  // - iOS simulator: use localhost or 127.0.0.1
  // - Physical device: use your computer's IP address
  static const String baseUrl = 'http://localhost:4000'; // Change this based on your setup
  
  // API Endpoints
  static const String loginEndpoint = '/api/login';
  static const String signupEndpoint = '/api/signup';
  static const String profileEndpoint = '/api/users';
  static const String postsEndpoint = '/api/posts';
  
  // Shared Preferences Keys
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String usernameKey = 'username';
  static const String emailKey = 'email';
}
