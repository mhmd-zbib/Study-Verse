/// Signup request model.
/// Contains data for new user registration.
library;

class SignupRequest {
  final String username;
  final String email;
  final String password;

  const SignupRequest({
    required this.username,
    required this.email,
    required this.password,
  });

  Map<String, Object> toJson() => {
        'username': username,
        'email': email,
        'password': password,
      };
}
