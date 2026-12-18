import 'package:shared_preferences/shared_preferences.dart';

import 'package:dr_pro/data/doctor_repository.dart';

/// Persists authentication status and patient profile across app restarts
/// until the user explicitly logs out.
class AuthSessionService {
  AuthSessionService._internal();

  static final AuthSessionService instance = AuthSessionService._internal();

  static const String _keyLoggedIn = 'drpro_is_logged_in';
  static const String _keyName = 'drpro_user_name';
  static const String _keyAge = 'drpro_user_age';
  static const String _keyGender = 'drpro_user_gender';
  static const String _keyPhone = 'drpro_user_phone';
  static const String _keyEmail = 'drpro_user_email';
  static const String _keyAvatarId = 'drpro_user_avatar_id';

  bool _isLoggedIn = false;
  UserProfile? _savedProfile;
  bool _loaded = false;

  bool get isLoggedIn => _isLoggedIn;
  UserProfile? get savedProfile => _savedProfile;

  /// Loads persisted login session from SharedPreferences (safe no-op if unavailable).
  Future<void> loadSession({bool forceReload = false}) async {
    if (_loaded && !forceReload) {
      return;
    }
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool loggedIn = prefs.getBool(_keyLoggedIn) ?? false;
      _isLoggedIn = loggedIn;
      if (loggedIn) {
        final UserProfile profile = UserProfile(
          name: prefs.getString(_keyName) ?? 'Julfikar',
          age: prefs.getInt(_keyAge) ?? 26,
          gender: prefs.getString(_keyGender) ?? 'Male',
          phone: prefs.getString(_keyPhone) ?? '+91 98300 11223',
          email: prefs.getString(_keyEmail) ?? '',
          avatarId: prefs.getString(_keyAvatarId) ?? '',
        );
        _savedProfile = profile;
        DoctorStore.instance.updateUserProfile(profile);
      } else {
        _savedProfile = null;
      }
      _loaded = true;
    } catch (_) {
      // Keep in-memory session state when platform storage is unavailable.
      _loaded = true;
    }
  }

  /// Marks user as logged in and persists profile details locally.
  Future<void> saveLoginSession(UserProfile profile) async {
    _isLoggedIn = true;
    _savedProfile = profile;
    _loaded = true;
    DoctorStore.instance.updateUserProfile(profile);

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyName, profile.name);
      await prefs.setInt(_keyAge, profile.age);
      await prefs.setString(_keyGender, profile.gender);
      await prefs.setString(_keyPhone, profile.phone);
      await prefs.setString(_keyEmail, profile.email);
      await prefs.setString(_keyAvatarId, profile.avatarId);
    } catch (_) {
      // In-memory state remains active even if storage write fails.
    }
  }

  /// Clears saved login state so the user returns to onboarding/login on next launch.
  Future<void> logout() async {
    _isLoggedIn = false;
    _savedProfile = null;
    _loaded = true;

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, false);
      await prefs.remove(_keyName);
      await prefs.remove(_keyAge);
      await prefs.remove(_keyGender);
      await prefs.remove(_keyPhone);
      await prefs.remove(_keyEmail);
      await prefs.remove(_keyAvatarId);
    } catch (_) {
      // In-memory logout still succeeds.
    }
  }

  /// Resets cached session flags between unit/widget tests.
  void resetForTest() {
    _isLoggedIn = false;
    _savedProfile = null;
    _loaded = false;
  }
}
