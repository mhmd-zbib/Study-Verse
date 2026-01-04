import 'user.dart';

class LoginResponse {
  final User user;
  final String token;

  LoginResponse({
    required this.user,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    // Server returns flat structure: {id, username, email, token}
    // We need to extract user fields and token separately
    return LoginResponse(
      user: User(
        id: int.parse(json['id'].toString()),
        username: json['username'] as String,
        email: json['email'] as String,
      ),
      token: json['token'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'token': token,
    };
  }
}
