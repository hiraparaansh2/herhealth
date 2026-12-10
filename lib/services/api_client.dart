import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// HTTP client for the HerHealth Spring Boot backend.
///
/// Every request carries the signed-in user's Firebase ID token as
/// `Authorization: Bearer <token>`; the backend verifies it with Firebase.
///
/// Base URL:
///   * Web / Windows / iOS simulator: http://localhost:8080
///   * Android emulator: http://10.0.2.2:8080
///   * Real phone: flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8080
class ApiClient {
  ApiClient._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host PC at 10.0.2.2; web/desktop/iOS simulator use localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static final Dio dio = _create();

  static Dio _create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        contentType: Headers.jsonContentType,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            try {
              final token = await user.getIdToken();
              if (token != null) options.headers['Authorization'] = 'Bearer $token';
            } catch (e) {
              // No token (offline refresh, revoked session...): fail this request instead of leaving it hanging.
              return handler.reject(DioException(
                requestOptions: options,
                error: e,
                type: DioExceptionType.connectionError,
                message: 'Could not get a sign-in token: $e',
              ));
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // Token rejected (e.g. expired): refresh once and retry.
          final user = FirebaseAuth.instance.currentUser;
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          if (error.response?.statusCode == 401 && user != null && !alreadyRetried) {
            try {
              final fresh = await user.getIdToken(true);
              final options = error.requestOptions
                ..headers['Authorization'] = 'Bearer $fresh'
                ..extra['retried'] = true;
              return handler.resolve(await dio.fetch(options));
            } catch (_) {
              // fall through to the original error
            }
          }
          handler.next(error);
        },
      ),
    );

    return dio;
  }
}
