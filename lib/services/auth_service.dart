import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _usersKey = 'registered_kids_users_v1';
  static const _currentUserKey = 'current_logged_in_user_v1';
  static const _keyGrade = 'user_grade';
  static const _avatarPrefix = 'user_avatar_';
  static const defaultAvatar = '🦁';

  Future<Map<String, String>> _getUsersMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k.toLowerCase(), v.toString()));
  }

  Future<void> saveGrade(String grade) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGrade, grade);
  }

  Future<String?> getSavedGrade() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyGrade);
  }

  Future<void> setAvatar(String username, String avatar) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_avatarPrefix${username.trim().toLowerCase()}', avatar);
  }

  Future<String> getAvatar(String username) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_avatarPrefix${username.trim().toLowerCase()}') ??
        defaultAvatar;
  }

  Future<String?> registerUser({
    required String username,
    required String password,
    String avatar = defaultAvatar,
  }) async {
    final cleanUser = username.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanUser.length < 3) {
      return 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';
    }
    if (cleanPass.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }

    final users = await _getUsersMap();
    if (users.containsKey(cleanUser)) {
      return 'هذا الحساب مسجل بالفعل، جرّب تسجيل الدخول';
    }

    users[cleanUser] = cleanPass;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_currentUserKey, username.trim());
    await setAvatar(username, avatar);
    return null;
  }

  Future<String?> loginUser({
    required String username,
    required String password,
  }) async {
    final cleanUser = username.trim().toLowerCase();
    final cleanPass = password.trim();

    if (cleanUser.isEmpty || cleanPass.isEmpty) {
      return 'يرجى إدخال اسم المستخدم وكلمة المرور';
    }

    final users = await _getUsersMap();
    final savedPass = users[cleanUser];
    if (savedPass == null || savedPass != cleanPass) {
      return 'اسم المستخدم أو كلمة المرور غير صحيحة';
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, username.trim());
    return null;
  }

  Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }
}
