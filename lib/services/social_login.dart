import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:herhealth/services/api_service.dart';

/// Thrown when the user closes the Google / Facebook window. Nothing is shown for it.
class SocialLoginCancelled implements Exception {}

/// GOOGLE AND FACEBOOK LOGIN.
///
/// Both work like the email login, only step 1 is different:
///   1. Google / Facebook confirms who the user is and Firebase signs them in.
///   2. The login screen calls Session.loginToBackend(), which sends the Firebase ID
///      token to the backend. The backend creates or finds the user and gives the role.
///
/// In the browser Firebase opens its own popup window. On a phone the Google and
/// Facebook packages show the account chooser and hand a token to Firebase.
///
/// SETUP THAT MUST BE DONE ONCE IN THE CONSOLES (see README, "Social login"):
///   Google   - switch on "Google" in Firebase > Authentication > Sign-in method;
///              for Android also add the SHA-1 key of the app and download
///              google-services.json again.
///   Facebook - create a Facebook app, switch on "Facebook" in Firebase with its
///              App ID and secret; for Android also add the App ID to the app.
/// Until that is done these methods answer with a clear message instead of logging in.
class SocialLogin {
  static bool _googleReady = false;

  /// Returns the user's name from the Google account (used for a new account).
  static Future<String?> google() async {
    try {
      final UserCredential result;
      if (kIsWeb) {
        result = await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      } else {
        if (!_googleReady) {
          await GoogleSignIn.instance.initialize();
          _googleReady = true;
        }
        final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();
        final String? idToken = account.authentication.idToken;
        if (idToken == null) {
          throw ApiException('Google login is not set up for this app yet. Please use email and password.');
        }
        result = await FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      }
      return result.user?.displayName;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted) {
        throw SocialLoginCancelled();
      }
      throw ApiException('Google login is not set up for this app yet. Please use email and password.');
    } on FirebaseAuthException catch (e) {
      throw _readable(e, 'Google');
    }
  }

  /// Returns the user's name from the Facebook account (used for a new account).
  static Future<String?> facebook() async {
    try {
      final UserCredential result;
      if (kIsWeb) {
        result = await FirebaseAuth.instance.signInWithPopup(FacebookAuthProvider());
      } else {
        final LoginResult login = await FacebookAuth.instance.login();
        if (login.status == LoginStatus.cancelled) {
          throw SocialLoginCancelled();
        }
        if (login.status != LoginStatus.success || login.accessToken == null) {
          throw ApiException('Facebook login is not set up for this app yet. Please use email and password.');
        }
        result = await FirebaseAuth.instance
            .signInWithCredential(FacebookAuthProvider.credential(login.accessToken!.tokenString));
      }
      return result.user?.displayName;
    } on FirebaseAuthException catch (e) {
      throw _readable(e, 'Facebook');
    } on SocialLoginCancelled {
      rethrow;
    } on ApiException {
      rethrow;
    } catch (_) {
      // the Facebook package throws when no Facebook App ID is configured in the app
      throw ApiException('Facebook login is not set up for this app yet. Please use email and password.');
    }
  }

  // Firebase error code -> a sentence the user can understand
  static Exception _readable(FirebaseAuthException e, String provider) {
    switch (e.code) {
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
      case 'web-context-cancelled':
      case 'user-cancelled':
        return SocialLoginCancelled();
      case 'popup-blocked':
        return ApiException('The browser blocked the $provider window. Please allow pop-ups and try again.');
      case 'operation-not-allowed':
      case 'configuration-not-found':
      case 'invalid-credential':
      case 'unauthorized-domain':
        return ApiException('$provider login is not set up for this app yet. Please use email and password.');
      case 'account-exists-with-different-credential':
        return ApiException('This email already has an account. Please log in the way you registered.');
      case 'user-disabled':
        return ApiException('This account has been disabled.');
      case 'network-request-failed':
        return ApiException('Please check your internet connection.');
      default:
        return ApiException('$provider login failed. Please try again.');
    }
  }
}
