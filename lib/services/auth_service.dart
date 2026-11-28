import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _usersKey = 'registered_kids_users_v1';
  static const _userProfilesKey = 'registered_kids_profiles_v1';
  static const _currentUserKey = 'current_logged_in_user_v1';
  static const _keyGrade = 'user_grade';
  static const _avatarPrefix = 'user_avatar_';
  static const defaultAvatar = '🦁';
  static const defaultGrade = 'الصف الأول الابتدائي';

  String _gradeKeyForUser(String? username) {
    final clean = (username ?? '').trim().toLowerCase();
    return clean.isEmpty ? _keyGrade : '${_keyGrade}_$clean';
  }

  Future<Map<String, String>> _getUsersMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k.toLowerCase(), v.toString()));
  }

  Future<Map<String, Map<String, String>>> _getProfilesMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userProfilesKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) {
      final map = Map<String, dynamic>.from(v as Map);
      return MapEntry(
        k.toLowerCase(),
        map.map((mk, mv) => MapEntry(mk, mv.toString())),
      );
    });
  }

  Future<void> _saveProfilesMap(Map<String, Map<String, String>> profiles) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userProfilesKey, jsonEncode(profiles));
  }

  Future<void> saveGrade(String grade, {String? username}) async {
    final prefs = await SharedPreferences.getInstance();
    final activeUser = username ?? await getCurrentUser();
    await prefs.setString(_gradeKeyForUser(activeUser), grade);
    await prefs.setString(_keyGrade, grade);

    if (activeUser != null && activeUser.trim().isNotEmpty) {
      final key = activeUser.trim().toLowerCase();
      final profiles = await _getProfilesMap();
      final profile = profiles[key] ?? <String, String>{};
      profile['grade'] = grade;
      profiles[key] = profile;
      await _saveProfilesMap(profiles);
    }
  }

  Future<String?> getSavedGrade({String? username}) async {
    final prefs = await SharedPreferences.getInstance();
    final activeUser = username ?? await getCurrentUser();
    if (activeUser != null && activeUser.trim().isNotEmpty) {
      final userGrade = prefs.getString(_gradeKeyForUser(activeUser));
      if (userGrade != null && userGrade.isNotEmpty) return userGrade;

      final profiles = await _getProfilesMap();
      final profileGrade = profiles[activeUser.trim().toLowerCase()]?['grade'];
      if (profileGrade != null && profileGrade.isNotEmpty) return profileGrade;
    }
    return prefs.getString(_keyGrade) ?? defaultGrade;
  }

  Future<String?> getEmail(String username) async {
    final profiles = await _getProfilesMap();
    return profiles[username.trim().toLowerCase()]?['email'];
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

  bool _isValidEmail(String email) {
    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return re.hasMatch(email.trim());
  }

  Future<String?> registerUser({
    required String username,
    required String password,
    required String email,
    String grade = defaultGrade,
    String avatar = defaultAvatar,
  }) async {
    final cleanUser = username.trim().toLowerCase();
    final cleanPass = password.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanUser.length < 3) {
      return 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل';
    }
    if (!_isValidEmail(cleanEmail)) {
      return 'يرجى إدخال بريد إلكتروني صحيح لاستعادة كلمة المرور';
    }
    if (cleanPass.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }

    final users = await _getUsersMap();
    if (users.containsKey(cleanUser)) {
      return 'هذا الحساب مسجل بالفعل، جرّب تسجيل الدخول';
    }

    users[cleanUser] = cleanPass;
    final profiles = await _getProfilesMap();
    profiles[cleanUser] = {
      'email': cleanEmail,
      'grade': grade,
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_currentUserKey, username.trim());
    await _saveProfilesMap(profiles);
    await saveGrade(grade, username: username.trim());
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

  Future<String?> resetPassword({
    required String username,
    required String email,
    required String newPassword,
  }) async {
    final cleanUser = username.trim().toLowerCase();
    final cleanEmail = email.trim().toLowerCase();
    final cleanNewPass = newPassword.trim();

    if (cleanUser.isEmpty || cleanEmail.isEmpty) {
      return 'يرجى إدخال اسم المستخدم والبريد الإلكتروني المسجل';
    }
    if (!_isValidEmail(cleanEmail)) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    if (cleanNewPass.length < 6) {
      return 'كلمة المرور الجديدة يجب أن تكون 6 أحرف على الأقل';
    }

    final users = await _getUsersMap();
    if (!users.containsKey(cleanUser)) {
      return 'اسم المستخدم غير موجود';
    }

    final profiles = await _getProfilesMap();
    final savedEmail = profiles[cleanUser]?['email']?.trim().toLowerCase();
    if (savedEmail == null || savedEmail.isEmpty) {
      return 'هذا الحساب لا يحتوي على بريد إلكتروني مسجل مسبقاً';
    }
    if (savedEmail != cleanEmail) {
      return 'البريد الإلكتروني لا يطابق البريد المسجل لهذا الحساب';
    }

    users[cleanUser] = cleanNewPass;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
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