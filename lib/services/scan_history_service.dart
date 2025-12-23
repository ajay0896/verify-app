import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verify_certif_app/models/certificate.dart';

class ScanHistoryService {
  static const String _historyKey = 'scan_history';
  static const int _maxHistoryItems = 10;

  /// Save scanned certificate to history with timestamp
  static Future<void> addToHistory(Certificate certificate) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await getHistory();

      // Create history item with timestamp
      final historyItem = {
        'certificate': {
          'kode_unik_hash': certificate.kodeUnikHash,
          'nama_peserta': certificate.namaPeserta,
          'nama_kegiatan': certificate.namaKegiatan,
          'tanggal_kegiatan': certificate.tanggalKegiatan,
          'juara': certificate.juara,
          'nomor_sertifikat': certificate.nomorSertifikat,
          'email_peserta': certificate.emailPeserta,
          'is_owner': certificate.isOwner,
          'ownership_message': certificate.ownershipMessage,
        },
        'scan_time': DateTime.now().toIso8601String(),
      };

      // Check if certificate already exists in history
      history.removeWhere((item) {
        final cert = item['certificate'] as Map<String, dynamic>;
        return cert['kode_unik_hash'] == certificate.kodeUnikHash;
      });

      // Add to beginning of list
      history.insert(0, historyItem);

      // Keep only last N items
      if (history.length > _maxHistoryItems) {
        history.removeRange(_maxHistoryItems, history.length);
      }

      // Save to preferences
      await prefs.setString(_historyKey, jsonEncode(history));
    } catch (e) {
      print('Error saving scan history: $e');
    }
  }

  /// Get scan history
  static Future<List<Map<String, dynamic>>> getHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_historyKey);

      if (historyJson == null || historyJson.isEmpty) {
        return [];
      }

      final List<dynamic> decoded = jsonDecode(historyJson);
      return decoded.map((item) => item as Map<String, dynamic>).toList();
    } catch (e) {
      print('Error loading scan history: $e');
      return [];
    }
  }

  /// Clear all history
  static Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_historyKey);
    } catch (e) {
      print('Error clearing scan history: $e');
    }
  }

  /// Format scan time to relative time (e.g., "2 hours ago", "Just now")
  static String formatScanTime(String isoTime) {
    try {
      final scanTime = DateTime.parse(isoTime);
      final now = DateTime.now();
      final difference = now.difference(scanTime);

      if (difference.inSeconds < 60) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} min ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else {
        // Format as date
        return '${scanTime.day}/${scanTime.month}/${scanTime.year}';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}
