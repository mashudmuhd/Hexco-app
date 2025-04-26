// lib/core/services/auth_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _userIdKey = 'user_id';
  static const _isLoggedInKey = 'is_logged_in';

  final SharedPreferences _prefs;

  AuthService(this._prefs);

  // Save user login status
  Future<void> setLoggedIn(bool value) async {
    await _prefs.setBool(_isLoggedInKey, value);
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return _prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Save user ID
  Future<void> setUserId(String userId) async {
    await _prefs.setString(_userIdKey, userId);
  }

  // Get user ID
  String? getUserId() {
    return _prefs.getString(_userIdKey);
  }

  // Clear all auth data (logout)
  Future<void> clearAuthData() async {
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_isLoggedInKey);
  }
}