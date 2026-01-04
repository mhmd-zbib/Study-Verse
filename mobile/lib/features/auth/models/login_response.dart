/// Login response model.
/// Contains user data and authentication token.
library;

import 'user.dart';

class LoginResponse {
  final User user;
  final String token;

  const LoginResponse({required this.user, required this.token});

  factory LoginResponse.fromJson(Map<String, Object?> json) {
    // Server returns user fields at root level with token
    return LoginResponse(
      user: User.fromJson(json),
      token: json['token'] as String? ?? '',
    );
  }
}
