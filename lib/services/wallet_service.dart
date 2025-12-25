import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verify_certif_app/config/api_config.dart';

class WalletService {
  /// Save certificate to wallet
  static Future<Map<String, dynamic>> saveCertificate({
    required String kodeUnikHash,
    required String kategoriPersonal,
    required String emailPeserta,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) {
        return {'status': 'failed', 'message': 'User not logged in'};
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/wallet_save.php');
      final payload = {
        'user_id': userId,
        'kode_unik_hash': kodeUnikHash,
        'kategori_personal': kategoriPersonal,
        'email_user': emailPeserta,
      };

      // Debug: print request that's being sent
      try {
        // Use print so it shows in debug console
        print('WalletService.saveCertificate -> POST $url');
        print('Payload: ${jsonEncode(payload)}');
      } catch (_) {}

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      // Debug: print response for diagnostics
      try {
        print('WalletService.saveCertificate <- ${response.statusCode} ${response.body}');
      } catch (_) {}

      // Handle success (2xx)
      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          return jsonDecode(response.body);
        } catch (e) {
          return {
            'status': 'failed',
            'message': 'Unexpected response: ${response.body}'
          };
        }
      }

      // Non-success: try to parse JSON error, otherwise return raw body
      String body = response.body;
      String msg = 'Failed to save certificate (status ${response.statusCode})';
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

  /// Get wallet list
  static Future<Map<String, dynamic>> getWalletList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) {
        return {
          'status': 'failed',
          'message': 'User not logged in',
          'data': [],
        };
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/wallet_list.php?user_id=$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        return {
          'status': 'failed',
          'message': error['message'] ?? 'Failed to get wallet list',
          'data': [],
        };
      }
    } catch (e) {
      return {
        'status': 'failed',
        'message': 'Error: ${e.toString()}',
        'data': [],
      };
    }
  }

  /// Delete certificate from wallet
  static Future<Map<String, dynamic>> deleteCertificate(int walletId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) {
        return {'status': 'failed', 'message': 'User not logged in'};
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/wallet_list.php');

      // First try JSON (existing behavior)
      final jsonPayload = jsonEncode({'action': 'delete', 'id': walletId, 'user_id': userId});
      try {
        print('WalletService.deleteCertificate -> POST $url (json)');
        print('Payload: $jsonPayload');
      } catch (_) {}

      var response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonPayload,
      );

      try {
        print('WalletService.deleteCertificate <- ${response.statusCode} ${response.body}');
      } catch (_) {}

      // If server didn't accept JSON, try form-encoded (many PHP handlers expect this)
      if (response.statusCode != 200) {
        final formBody = 'action=delete&id=$walletId&user_id=$userId';
        try {
          print('Retrying as form-urlencoded');
          print('Form body: $formBody');
        } catch (_) {}

        response = await http.post(
          url,
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          body: formBody,
        );

        try {
          print('WalletService.deleteCertificate (form) <- ${response.statusCode} ${response.body}');
        } catch (_) {}
      }

      if (response.statusCode == 200) {
        try {
          return jsonDecode(response.body);
        } catch (e) {
          return {
            'status': 'failed',
            'message': 'Unexpected response: ${response.body}'
          };
        }
      }

      String body = response.body;
      String msg = 'Failed to delete certificate (status ${response.statusCode})';
      try {
        final error = jsonDecode(body);
        msg = error['message'] ?? msg;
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

  /// Check if certificate is already in wallet
  static Future<bool> isInWallet(String kodeUnikHash) async {
    try {
      final result = await getWalletList();

      if (result['status'] == 'success') {
        final certificates = result['data'] as List<dynamic>;
        return certificates.any(
          (cert) => cert['kode_unik_hash'] == kodeUnikHash,
        );
      }

      return false;
    } catch (e) {
      return false;
    }
  }
}
