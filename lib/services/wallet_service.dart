import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class WalletService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost/api-pab/api';
    } else if (Platform.isAndroid) {
      return 'http://192.168.100.253/api-pab/api';
    } else if (Platform.isIOS) {
      return 'http://localhost/api-pab/api';
    }
    return 'http://localhost/api-pab/api';
  }

  /// Save certificate to wallet
  static Future<Map<String, dynamic>> saveCertificate({
    required String kodeUnikHash,
    required String kategoriPersonal,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      if (userId == null) {
        return {'status': 'failed', 'message': 'User not logged in'};
      }

      final url = Uri.parse('$baseUrl/wallet_save.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'kode_unik_hash': kodeUnikHash,
          'kategori_personal': kategoriPersonal,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        return {
          'status': 'failed',
          'message': error['message'] ?? 'Failed to save certificate',
        };
      }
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

      final url = Uri.parse('$baseUrl/wallet_list.php?user_id=$userId');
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
      final url = Uri.parse('$baseUrl/wallet_list.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'delete', 'id': walletId}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        return {
          'status': 'failed',
          'message': error['message'] ?? 'Failed to delete certificate',
        };
      }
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
