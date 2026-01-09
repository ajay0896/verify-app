import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

/// API Configuration
/// Centralized configuration untuk semua base URL di project
class ApiConfig {
  /// Pilih mode API yang ingin digunakan
  /// 
  /// Mode tersedia:
  /// 1. API_MODE.LOCAL - Server di localhost (hanya untuk browser/emulator di komputer yang sama)
  /// 2. API_MODE.SAME_NETWORK - Server di WiFi yang sama (HP dan laptop di network yang sama)
  /// 3. API_MODE.PRODUCTION - Server production online
  static const API_MODE currentMode = API_MODE.SAME_NETWORK;

  /// IP Address laptop/komputer ketika menggunakan SAME_NETWORK mode
  /// GANTI dengan IP address laptop Anda!
  /// Cara mendapatkan IP:
  /// - Windows: buka CMD, ketik "ipconfig", lihat "IPv4 Address"
  /// - Mac/Linux: buka Terminal, ketik "ifconfig" atau "hostname -I"
  /// Contoh: 192.168.1.100
  static const String laptopIP = '192.168.1.158'; // GANTI DENGAN IP LAPTOP ANDA 

  /// Port API (default 80 untuk HTTP, 443 untuk HTTPS)
  static const int apiPort = 80;

  /// Path API
  static const String apiPath = '/api-pab/api';

  /// Get base URL based on current mode
  static String get baseUrl {
    switch (currentMode) {
      case API_MODE.LOCAL:
        return _getLocalUrl();
      case API_MODE.SAME_NETWORK:
        return _getSameNetworkUrl();
      case API_MODE.PRODUCTION:
        return _getProductionUrl();
    }
  }

  /// Local URL (untuk browser atau Android emulator di komputer yang sama)
  static String _getLocalUrl() {
    if (kIsWeb) {
      // Browser di komputer
      return 'http://localhost$apiPath';
    } else if (Platform.isAndroid) {
      // Android emulator - 10.0.2.2 maps to host's localhost
      return 'http://10.0.2.2$apiPath';
    } else if (Platform.isIOS) {
      // iOS simulator
      return 'http://localhost$apiPath';
    }
    return 'http://localhost$apiPath';
  }

  /// Same Network URL (HP dan laptop di WiFi yang sama)
  static String _getSameNetworkUrl() {
    return 'http://$laptopIP$apiPath';
  }

  /// Production URL (server online)
  static String _getProductionUrl() {
    // TODO: Ganti dengan production server URL
    return 'https://api.example.com$apiPath';
  }

  /// Debug info - print current configuration
  static void printConfig() {
    print('═══════════════════════════════════════');
    print('🔧 API Configuration');
    print('═══════════════════════════════════════');
    print('Mode: ${currentMode.toString().split('.').last}');
    print('Base URL: $baseUrl');
    print('Platform: ${kIsWeb ? 'Web' : Platform.operatingSystem}');
    print('═══════════════════════════════════════');
  }
}

enum API_MODE {
  LOCAL, // localhost (browser/emulator di komputer yang sama)
  SAME_NETWORK, // IP address laptop (HP dan laptop di WiFi yang sama)
  PRODUCTION, // Server online
}
