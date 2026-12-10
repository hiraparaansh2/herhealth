import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyUid = 'uid';
  static const String keyFullName = 'fullName';
  static const String keyEmail = 'email';
  static const String keyPhone = 'phone';
  static const String keyRole = 'role';

  static Future<void> saveUserSession({
    required String uid,
    required String email,
    String? fullName,
    String? phone,
    String role = 'patient',
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyUid, uid);
    await prefs.setString(keyEmail, email);
    await prefs.setString(keyRole, role);

    if (fullName != null) {
      await prefs.setString(keyFullName, fullName);
    }
    if (phone != null) {
      await prefs.setString(keyPhone, phone);
    }
  }

  /// Marks the session as logged in with [role] ('patient' | 'doctor' | 'admin'), keeping other saved fields.
  static Future<void> saveRole(String role) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyRole, role);
  }

  static Future<void> clearSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clears all saved data
  }

  static Future<bool> isLoggedIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsLoggedIn) ?? false;
  }

  // --- GETTER METHODS ---
  static Future<String?> getUid() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUid);
  }

  static Future<String?> getFullName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyFullName);
  }

  static Future<String?> getEmail() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyEmail);
  }

  static Future<String?> getRole() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyRole);
  }
}
