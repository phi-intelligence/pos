/// Static credentials for POC login.
class AuthService {
  static const String validUsername = 'admin';
  static const String validPassword = 'admin123';

  static bool login(String username, String password) {
    return username == validUsername && password == validPassword;
  }
}
