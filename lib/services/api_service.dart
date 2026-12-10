import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator connecting to localhost backend
  static const String baseUrl = 'http://10.0.2.2:9090/api';

  static Future<Map<String, String>> _getHeaders() async {
    String? token;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        token = await user.getIdToken();
      } catch (e) {
        debugPrint("Error fetching Firebase token: $e");
      }
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- POST REQUEST ---
  static Future<dynamic> postRequest(String endpoint, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to perform POST request: $e');
    }
  }

  // --- GET REQUEST ---
  static Future<dynamic> getRequest(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to perform GET request: $e');
    }
  }

  // --- PUT REQUEST ---
  static Future<dynamic> putRequest(String endpoint, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to perform PUT request: $e');
    }
  }

  // --- DELETE REQUEST ---
  static Future<dynamic> deleteRequest(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/$endpoint'),
        headers: headers,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to perform DELETE request: $e');
    }
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      dynamic errorData;
      try {
        errorData = jsonDecode(response.body);
      } catch (e) {
        throw Exception('API Error: ${response.statusCode}');
      }
      throw Exception(errorData['message'] ?? 'API Error: ${response.statusCode}');
    }
  }
}
