import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:verify_certif_app/models/certificate.dart';

class CertificateService {
  // Untuk running di Chrome (localhost):
  static const String baseUrl = 'http://localhost/verify-app/api';
  
  // Untuk running di Mobile Device (ganti dengan IP komputer):
  // static const String baseUrl = 'https://12a250b983b1.ngrok-free.app/verify-app/api';

  /// Verify certificate by hash via API
  /// Returns Certificate if successful, throws exception if failed
  static Future<Certificate> verifyCertificate(String hash) async {
    try {
      print('🔍 Sending verification request for hash: $hash');
      
      final response = await http.post(
        Uri.parse('$baseUrl/verify.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'kode_unik': hash,
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Request timeout'),
      );

      print('📡 API Response Status: ${response.statusCode}');
      print('📡 API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        // Check if API returned success
        if (jsonData['success'] == true || 
            jsonData['status'] == 'success' || 
            jsonData['data'] != null) {
          // Extract certificate data
          final certData = jsonData['data'] ?? jsonData['certificate'] ?? jsonData;
          print('✅ Certificate found: ${certData['nama_peserta'] ?? 'Unknown'}');
          return Certificate.fromJson(certData);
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

  VerificationException({
    required this.message,
    required this.code,
  });

  @override
  String toString() => message;
}
