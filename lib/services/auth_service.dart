import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verify_certif_app/config/api_config.dart';

class AuthService {

  /// Attempt to login. On success this will store user_id and full_name
  /// in SharedPreferences and return the user map. On failure returns
  /// a map with `success: false` and `message`.
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth.php');
    final body = jsonEncode({
      'action': 'login',
      'username': username,
      'password': password,
    });

    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (resp.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(resp.body);
      if (json['status'] == 'success' && json['data'] is Map) {
        final user = Map<String, dynamic>.from(json['data']);
        final prefs = await SharedPreferences.getInstance();
        // Save minimal user info for auto-login
        if (user.containsKey('user_id')) {
          await prefs.setInt('user_id', (user['user_id'] as num).toInt());
        }
        if (user.containsKey('email')) {
          await prefs.setString('email', user['email'] ?? '');
        }
        if (user.containsKey('full_name')) {
          await prefs.setString('full_name', user['full_name'] ?? '');
        }
        if (user.containsKey('username')) {
          await prefs.setString('username', user['username'] ?? '');
        }
        if (user.containsKey('bio')) {
          await prefs.setString('bio', user['bio'] ?? '');
        }

        return {'success': true, 'data': user};
      }

      return {'success': false, 'message': json['message'] ?? 'Login failed'};
    }

    return {'success': false, 'message': 'Network error: ${resp.statusCode}'};
  }

  /// Register a new user. Sends username, email, password, full_name
  /// to the server endpoint which performs server-side hashing
  /// before saving to the database.
  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth.php');
    final body = jsonEncode({
      'action': 'register',
      'username': username,
      'email': email,
      'password': password,
      'full_name': fullName,
    });

    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (resp.statusCode == 200 || resp.statusCode == 201) {
      final Map<String, dynamic> json = jsonDecode(resp.body);
      if (json['status'] == 'success' && json['data'] is Map) {
        final user = Map<String, dynamic>.from(json['data']);
        final prefs = await SharedPreferences.getInstance();
        if (user.containsKey('user_id')) {
          await prefs.setInt('user_id', (user['user_id'] as num).toInt());
        }
        if (user.containsKey('email')) {
          await prefs.setString('email', user['email'] ?? '');
        }
        if (user.containsKey('full_name')) {
          await prefs.setString('full_name', user['full_name'] ?? '');
        }
        if (user.containsKey('username')) {
          await prefs.setString('username', user['username'] ?? '');
        }
        if (user.containsKey('bio')) {
          await prefs.setString('bio', user['bio'] ?? '');
        }

        return {'success': true, 'data': user};
      }

      return {
        'success': false,
        'message': json['message'] ?? 'Registration failed',
      };
    }

    return {'success': false, 'message': 'Network error: ${resp.statusCode}'};
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('email');
    await prefs.remove('full_name');
    await prefs.remove('username');
    await prefs.remove('bio');
  }

  static Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    if (id == null) return null;
    return {
      'user_id': id,
      'email': prefs.getString('email') ?? '',
      'full_name': prefs.getString('full_name') ?? '',
      'username': prefs.getString('username') ?? '',
      'bio': prefs.getString('bio') ?? '',
    };
  }
}
