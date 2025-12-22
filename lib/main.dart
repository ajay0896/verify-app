import 'package:flutter/material.dart';
import 'package:verify_certif_app/screens/login_screen.dart';
import 'package:verify_certif_app/screens/register_screen.dart';
import 'package:verify_certif_app/screens/dashboard_screen.dart';
import 'package:verify_certif_app/screens/qr_scanner_screen.dart';
import 'package:verify_certif_app/screens/certificate_detail_screen_v2.dart';
import 'package:verify_certif_app/screens/wallet_screen.dart';
import 'package:verify_certif_app/screens/profile_screen.dart';
import 'package:verify_certif_app/models/certificate.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final initialRoute = prefs.getInt('user_id') != null
      ? '/dashboard'
      : '/login';
  runApp(MainApp(initialRoute: initialRoute));
}

class MainApp extends StatelessWidget {
  final String initialRoute;
  const MainApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CertiVerify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF5865F2),
      ),
      initialRoute: initialRoute,
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/qr-scanner': (context) => const QRScannerScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
      onGenerateRoute: (settings) {
        // Handle dynamic routes with arguments
        if (settings.name == '/certificate-detail') {
          final certificate = settings.arguments as Certificate;
          return MaterialPageRoute(
            builder: (context) =>
                CertificateDetailScreen(certificate: certificate),
          );
        }
        return null;
      },
    );
  }
}
