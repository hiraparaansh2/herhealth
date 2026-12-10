import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:herhealth/services/api_error.dart';
import 'package:herhealth/services/user_api.dart';

/// Thrown when the backend refuses or fails the login. The user is already signed out of Firebase,
/// and [message] can be shown to them as-is.
class LoginFailed implements Exception {
  final String message;
  LoginFailed(this.message);
  @override
  String toString() => message;
}

/// The account is suspended (backend answered 403).
class LoginBlocked extends LoginFailed {
  LoginBlocked(super.message);
}

class Session {
  Session._();

  /// Call right after a successful Firebase sign-in.
  ///
  /// Creates or refreshes the user in the backend and returns it (with its real role).
  /// With [allowCreate] false, no new backend account is created: if this Firebase user has none yet,
  /// it is signed out and [LoginFailed] carries [notRegisteredMessage].
  ///
  /// Returns null only if the backend cannot be reached (and [allowCreate] is true), so the Firebase-only
  /// parts of the app keep working.
  /// Any other backend error signs the user out and throws [LoginFailed] (or [LoginBlocked] when the account
  /// is suspended), so the app never carries on with a missing or broken backend account.
  ///
  /// The backend no longer rejects a phone number that is already registered (it just does not store it),
  /// so there is no retry without the phone any more.
  static Future<BackendUser?> syncAfterLogin({
    required String role,
    String? name,
    String? phone,
    bool allowCreate = true,
    String notRegisteredMessage = 'This account is not registered for this login.',
  }) async {
    try {
      if (!allowCreate) {
        try {
          await UserApi.me();
        } catch (e) {
          if (apiErrorStatus(e) == 404) {
            await FirebaseAuth.instance.signOut();
            throw LoginFailed(notRegisteredMessage);
          }
          rethrow;
        }
      }
      return await UserApi.sync(role: role, name: name, phone: phone);
    } on LoginFailed {
      rethrow;
    } catch (e) {
      // Unreachable is tolerated only when we were allowed to create the account anyway; otherwise we
      // could not check that this user may use this login, so it is safer to refuse.
      if (_isUnreachable(e) && allowCreate) {
        debugPrint('Backend unreachable during login: $e');
        return null;
      }
      await FirebaseAuth.instance.signOut();
      if (apiErrorStatus(e) == 403) throw LoginBlocked(apiErrorMessage(e));
      debugPrint('Backend sync failed: $e');
      throw LoginFailed('Could not finish signing in: ${apiErrorMessage(e)}');
    }
  }

  /// No HTTP response at all (offline, server down, timeout).
  static bool _isUnreachable(Object e) =>
      e is DioException &&
      e.response == null &&
      (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout);
}
