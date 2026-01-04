/// Login request model.
/// Contains credentials for user authentication.
library;

class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, Object> toJson() => {
        'email': email,
        'password': password,
      };
}
