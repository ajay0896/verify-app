import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Update this base URL when testing on a real device or production
  static const String baseUrl = 'http://localhost/verify-app/api';
  // static const String baseUrl = 'https://12a250b983b1.ngrok-free.app/verify-app/api';

  /// Attempt to login. On success this will store user_id and full_name
  /// in SharedPreferences and return the user map. On failure returns
  /// a map with `success: false` and `message`.
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final uri = Uri.parse('$baseUrl/auth.php');
    final body = jsonEncode({
      'action': 'login',
      'username': username,
      'password': password,
    });

    final resp = await http.post(uri,
        headers: {'Content-Type': 'application/json'}, body: body);

    if (resp.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(resp.body);
      if (json['status'] == 'success' && json['data'] is Map) {
        final user = Map<String, dynamic>.from(json['data']);
        final prefs = await SharedPreferences.getInstance();
        // Save minimal user info for auto-login
        if (user.containsKey('user_id')) {
          await prefs.setInt('user_id', (user['user_id'] as num).toInt());
        }
        if (user.containsKey('full_name')) {
          await prefs.setString('full_name', user['full_name'] ?? '');
        }
        if (user.containsKey('username')) {
          await prefs.setString('username', user['username'] ?? '');
        }

        return {'success': true, 'data': user};
      }

      return {
        'success': false,
        'message': json['message'] ?? 'Login failed',
      };
    }

    return {
      'success': false,
      'message': 'Network error: ${resp.statusCode}'
    };
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('full_name');
    await prefs.remove('username');
  }

  static Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    if (id == null) return null;
    return {
      'user_id': id,
      'full_name': prefs.getString('full_name') ?? '',
      'username': prefs.getString('username') ?? ''
    };
  }
}
