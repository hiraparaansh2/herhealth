import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// An error returned by the backend (or a network problem), with a message
/// that is safe to show to the user.
class ApiException implements Exception {
  final String message;
  final int status; // HTTP status, 0 = could not reach the server

  ApiException(this.message, {this.status = 0});

  @override
  String toString() => message;
}

/// THE ONE PLACE THAT TALKS TO THE SPRING BOOT BACKEND.
///
/// - Every request carries "Authorization: Bearer <Firebase ID token>".
///   Firebase refreshes the token by itself, so we ask for it before each call.
/// - The backend always answers {"success": true, "message": "...", "data": ...}.
///   These methods return only the "data" part, or throw an [ApiException].
///
/// Server address (first one that is set wins):
///   1. the address saved in the app (role screen -> "Server address")
///   2. --dart-define=API_BASE_URL=http://192.168.1.10:8080  when building
///   3. default: http://10.0.2.2:8080 on the Android emulator, http://localhost:8080 elsewhere
class ApiService {
  static const String _buildTimeUrl = String.fromEnvironment('API_BASE_URL');
  static const String _prefsKey = 'server_address';
  static String? _savedUrl;

  /// Call once at startup (main.dart).
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _savedUrl = prefs.getString(_prefsKey);
  }

  /// e.g. http://192.168.1.10:8080  (without /api)
  static String get serverUrl {
    if (_savedUrl != null && _savedUrl!.isNotEmpty) return _savedUrl!;
    if (_buildTimeUrl.isNotEmpty) return _buildTimeUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static String get baseUrl => '$serverUrl/api';

  /// ws://host:8080/ws for the live chat
  static String get webSocketUrl =>
      '${serverUrl.replaceFirst(RegExp('^http'), 'ws')}/ws';

  /// Saves a new server address. Empty = back to the default.
  static Future<void> setServerUrl(String url) async {
    var clean = url.trim();
    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    final prefs = await SharedPreferences.getInstance();
    if (clean.isEmpty) {
      await prefs.remove(_prefsKey);
      _savedUrl = null;
    } else {
      await prefs.setString(_prefsKey, clean);
      _savedUrl = clean;
    }
  }

  /// Turns "/api/files/abc.png" (from the backend) into a full address.
  static String fileUrl(String path) =>
      path.startsWith('http') ? path : '$serverUrl$path';

  /// The current Firebase ID token, or null when nobody is logged in.
  static Future<String?> idToken() async {
    return FirebaseAuth.instance.currentUser?.getIdToken();
  }

  static Future<Map<String, String>> authHeaders() async {
    final token = await idToken();
    return {if (token != null) 'Authorization': 'Bearer $token'};
  }

  static Future<Map<String, String>> _jsonHeaders() async => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        ...await authHeaders(),
      };

  static Uri _uri(String endpoint) => Uri.parse('$baseUrl/$endpoint');

  static Future<dynamic> get(String endpoint) async {
    return _send(() async => http.get(_uri(endpoint), headers: await _jsonHeaders()));
  }

  static Future<dynamic> post(String endpoint, [Map<String, dynamic>? body]) async {
    return _send(() async => http.post(_uri(endpoint),
        headers: await _jsonHeaders(), body: jsonEncode(body ?? {})));
  }

  static Future<dynamic> put(String endpoint, [Map<String, dynamic>? body]) async {
    return _send(() async => http.put(_uri(endpoint),
        headers: await _jsonHeaders(), body: jsonEncode(body ?? {})));
  }

  static Future<dynamic> delete(String endpoint) async {
    return _send(() async => http.delete(_uri(endpoint), headers: await _jsonHeaders()));
  }

  static Future<dynamic> deleteWithBody(String endpoint, Map<String, dynamic> body) async {
    return _send(
        () async => http.delete(_uri(endpoint), headers: await _jsonHeaders(), body: jsonEncode(body)));
  }

  /// Uploads one file (image or PDF). Returns its path, e.g. "/api/files/abc.png".
  static Future<String> upload(List<int> bytes, String fileName) async {
    final data = await _send(() async {
      final request = http.MultipartRequest('POST', _uri('files'))
        ..headers.addAll(await authHeaders())
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));
      return http.Response.fromStream(await request.send());
    });
    return data['url'] as String;
  }

  static Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 20));
    } catch (_) {
      throw ApiException(
          'Cannot reach the server. Check your internet connection and the server address.');
    }

    dynamic body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body is Map<String, dynamic> ? body['data'] : body;
    }

    // Validation errors come as {"errors": {"field": "reason"}}: show the first reason
    String message = 'Something went wrong (${response.statusCode})';
    if (body is Map<String, dynamic>) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        message = errors.values.first.toString();
      } else if (body['message'] != null) {
        message = body['message'].toString();
      }
    }
    throw ApiException(message, status: response.statusCode);
  }
}
