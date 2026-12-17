import 'package:firebase_auth/firebase_auth.dart';
import 'package:herhealth/services/api_service.dart';
import 'package:herhealth/services/push.dart';
import 'package:herhealth/utils/shared_prefs_helper.dart';

/// WHO IS LOGGED IN.
///
/// Login has two steps:
///   1. Firebase checks the email and password (the login screens do this).
///   2. [Session.loginToBackend] sends the Firebase ID token to POST /api/auth/firebase.
///      The backend checks the token, creates or finds the user in MySQL and answers
///      with the profile and the ROLE (USER, DOCTOR or ADMIN).
///
/// The role always comes from the backend. The app only uses it to pick the right
/// dashboard; every API is protected again on the server.
class Session {
  static Map<String, dynamic>? user; // the backend's user profile

  static String get publicId => user?['publicId'] ?? '';
  static String get name => user?['name'] ?? '';
  static String get email => user?['email'] ?? '';
  static String get role => user?['role'] ?? ''; // USER / DOCTOR / ADMIN
  static bool get isDoctor => role == 'DOCTOR';
  static bool get isPatient => role == 'USER';

  /// Step 2 of login. [expectedRole] is 'USER' on the patient screens and 'DOCTOR' on the
  /// doctor screens. Throws an [ApiException] with a clear message when the account
  /// belongs to the other role, is an admin, or is blocked. In that case the user is
  /// signed out again.
  ///
  /// [phone] is the number typed on the registration screen; the backend saves it.
  /// [newAccount] = true right after registration: when the backend refuses the new
  /// account (for example the phone number is already used), the Firebase login that
  /// was just created is removed again, so the user can correct the form and retry.
  static Future<void> loginToBackend({
    required String expectedRole,
    String? name,
    String? phone,
    bool newAccount = false,
  }) async {
    final token = await ApiService.idToken();
    if (token == null) throw ApiException('Please log in again.');

    try {
      final data = await ApiService.post('auth/firebase', {
        'idToken': token,
        'role': expectedRole, // used only the first time, to create the account
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      });
      user = Map<String, dynamic>.from(data['user']);
    } catch (_) {
      if (newAccount) {
        try {
          await FirebaseAuth.instance.currentUser?.delete();
        } catch (_) {}
      }
      await logout();
      rethrow;
    }

    if (role != expectedRole) {
      final actual = role;
      await logout();
      throw ApiException(switch (actual) {
        'DOCTOR' => 'This is a doctor account. Please use "Login as Doctor".',
        'USER' => 'This is a patient account. Please use "Login as Patient".',
        _ => 'Admin accounts must use the HerHealth admin web panel.',
      });
    }

    await SharedPrefsHelper.saveUserSession(
      uid: FirebaseAuth.instance.currentUser!.uid,
      email: email,
      fullName: Session.name,
      phone: phone ?? user?['phone'],
      role: isDoctor ? 'doctor' : 'patient',
    );
    Push.register(); // not awaited: login must not wait for push
  }

  /// Called when the app starts: is somebody still logged in, and with which role?
  /// Returns 'USER', 'DOCTOR' or null (nobody / blocked / admin).
  static Future<String?> restore() async {
    if (FirebaseAuth.instance.currentUser == null) {
      await SharedPrefsHelper.clearSession();
      return null;
    }
    try {
      user = Map<String, dynamic>.from(await ApiService.get('users/me'));
    } on ApiException catch (e) {
      if (e.status == 401 || e.status == 403) {
        await logout(); // blocked, deleted, or never registered in the backend
        return null;
      }
      // Server not reachable: keep the saved role so the app can show an error screen
      final saved = await SharedPrefsHelper.getRole();
      if (saved == null) return null;
      user = {
        'role': saved == 'doctor' ? 'DOCTOR' : 'USER',
        'name': await SharedPrefsHelper.getFullName() ?? '',
        'email': await SharedPrefsHelper.getEmail() ?? '',
      };
    }
    if (role != 'USER' && role != 'DOCTOR') {
      await logout();
      return null;
    }
    Push.register();
    return role;
  }

  /// Reloads the profile after it was edited.
  static Future<void> refresh() async {
    user = Map<String, dynamic>.from(await ApiService.get('users/me'));
    await SharedPrefsHelper.saveUserSession(
      uid: FirebaseAuth.instance.currentUser?.uid ?? '',
      email: email,
      fullName: name,
      role: isDoctor ? 'doctor' : 'patient',
    );
  }

  static Future<void> logout() async {
    await Push.unregister(); // while the login token still works
    user = null;
    await SharedPrefsHelper.clearSession();
    await FirebaseAuth.instance.signOut();
  }
}
