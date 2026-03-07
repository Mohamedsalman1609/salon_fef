import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _passwordKey = 'admin_password';
  static const String _defaultPassword = 'admin123';
  static const String _defaultUsername = 'admin';

  // Check if credentials are valid
  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedPassword = prefs.getString(_passwordKey) ?? _defaultPassword;
    
    return username == _defaultUsername && password == storedPassword;
  }

  // Change admin password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    final storedPassword = prefs.getString(_passwordKey) ?? _defaultPassword;
    
    if (currentPassword != storedPassword) {
      return false;
    }
    
    if (newPassword.length < 6) {
      return false;
    }
    
    await prefs.setString(_passwordKey, newPassword);
    return true;
  }

  // Get current password (for demo purposes only - not secure in production)
  Future<String> getCurrentPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_passwordKey) ?? _defaultPassword;
  }

  // Reset password to default
  Future<void> resetPassword() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_passwordKey, _defaultPassword);
  }
}
