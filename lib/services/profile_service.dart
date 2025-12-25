import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verify_certif_app/config/api_config.dart';

class ProfileService {
  /// Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? username,
    String? bio,
    String? password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) {
        return {'status': 'failed', 'message': 'User not logged in'};
      }

      final Map<String, dynamic> payload = {'user_id': userId};
      
      if (fullName != null) payload['full_name'] = fullName;
      if (username != null) payload['username'] = username;
      if (bio != null) payload['bio'] = bio;
      if (password != null && password.isNotEmpty) payload['password'] = password;

      final url = Uri.parse('${ApiConfig.baseUrl}/update_profile.php');
      
      try {
        print('ProfileService.updateProfile -> POST $url');
        print('Payload: ${jsonEncode(payload)}');
      } catch (_) {}

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      try {
        print('ProfileService.updateProfile <- ${response.statusCode} ${response.body}');
      } catch (_) {}

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final result = jsonDecode(response.body);
          
          // Update SharedPreferences with new data
          if (result['status'] == 'success' && result['data'] != null) {
            if (result['data']['full_name'] != null) {
              await prefs.setString('full_name', result['data']['full_name']);
            }
            if (result['data']['username'] != null) {
              await prefs.setString('username', result['data']['username']);
            }
            if (result['data']['bio'] != null) {
              await prefs.setString('bio', result['data']['bio'] ?? '');
            }
          }
          
          return result;
        } catch (e) {
          return {
            'status': 'failed',
            'message': 'Unexpected response: ${response.body}'
          };
        }
      }

      String body = response.body;
      String msg = 'Failed to update profile (status ${response.statusCode})';
      try {
        final err = jsonDecode(body);
        msg = err['message'] ?? msg;
      } catch (_) {}

      return {
        'status': 'failed',
        'message': msg,
        'raw': body,
        'statusCode': response.statusCode,
      };
    } catch (e) {
      return {'status': 'failed', 'message': 'Error: ${e.toString()}'};
    }
  }
}
