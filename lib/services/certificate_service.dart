import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verify_certif_app/models/certificate.dart';
import 'package:verify_certif_app/services/scan_history_service.dart';

class CertificateService {
  // Get the appropriate base URL based on platform
  static String get baseUrl {
    if (kIsWeb) {
      // Running on web (Chrome, Firefox, etc.)
      return 'http://localhost/api-pab/api';
    } else if (Platform.isAndroid) {
      // Android physical device - use computer's WiFi IP address
      return 'http://192.168.100.253/api-pab/api';
    } else if (Platform.isIOS) {
      // iOS physical device - use computer's WiFi IP address
      return 'http://192.168.100.253/api-pab/api';
    } else {
      // Fallback for other platforms
      return 'http://localhost/api-pab/api';
    }
  }

  /// Verify certificate by hash via API
  /// Returns Certificate if successful, throws exception if failed
  static Future<Certificate> verifyCertificate(String hash) async {
    try {
      print('🔍 Sending verification request for hash: $hash');

      // Get current user email from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userEmail = prefs.getString('email');

      final requestBody = {
        'kode_unik': hash,
        if (userEmail != null) 'user_email': userEmail,
      };

      final response = await http
          .post(
            Uri.parse('$baseUrl/verify.php'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Request timeout'),
          );

      print('📡 API Response Status: ${response.statusCode}');
      print('📡 API Response Body: ${response.body}');

      // Validasi response bukan HTML (error page)
      if (response.body.trim().startsWith('<')) {
        throw VerificationException(
          message: 'Server returned HTML error. Check backend logs.',
          code: 'INVALID_RESPONSE',
        );
      }

      if (response.statusCode == 200) {
        late final jsonData;
        try {
          jsonData = jsonDecode(response.body);
        } on FormatException catch (e) {
          throw VerificationException(
            message: 'Invalid JSON response: ${e.message}',
            code: 'INVALID_JSON',
          );
        }

        // Check if API returned success
        if (jsonData['success'] == true ||
            jsonData['status'] == 'success' ||
            jsonData['data'] != null) {
          // Extract certificate data and ownership info
          final certData =
              jsonData['data'] ?? jsonData['certificate'] ?? jsonData;

          // Add ownership info from root level to certData
          certData['is_owner'] = jsonData['is_owner'] ?? false;
          certData['ownership_message'] = jsonData['ownership_message'];

          print(
            '✅ Certificate found: ${certData['nama_peserta'] ?? 'Unknown'} - Owner: ${certData['is_owner']}',
          );

          final certificate = Certificate.fromJson(certData);

          // Save to scan history
          await ScanHistoryService.addToHistory(certificate);

          return certificate;
        } else {
          // API returned error response
          throw VerificationException(
            message: jsonData['message'] ?? 'Certificate verification failed',
            code: 'VERIFICATION_FAILED',
          );
        }
      } else if (response.statusCode == 404) {
        throw VerificationException(
          message: 'Certificate not found in database',
          code: 'NOT_FOUND',
        );
      } else {
        throw VerificationException(
          message: 'Server error: ${response.statusCode}',
          code: 'SERVER_ERROR',
        );
      }
    } on VerificationException {
      rethrow;
    } catch (e) {
      print('❌ Error: ${e.toString()}');
      throw VerificationException(
        message: 'Network error: ${e.toString()}',
        code: 'NETWORK_ERROR',
      );
    }
  }
}

class VerificationException implements Exception {
  final String message;
  final String code;

  VerificationException({required this.message, required this.code});

  @override
  String toString() => message;
}
