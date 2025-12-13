import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:verify_certif_app/utils/constants.dart';
import 'package:verify_certif_app/services/certificate_service.dart';
import 'package:verify_certif_app/screens/verification_failed_screen.dart';
import 'dart:convert';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({Key? key}) : super(key: key);

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  late MobileScannerController cameraController;
  bool isScanning = false;
  bool hasScanned = false;
  String? lastScannedValue;

  @override
  void initState() {
    super.initState();
    cameraController = MobileScannerController(
      autoStart: true,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  /// Handle QR code scan result
  void _handleScan(BarcodeCapture capture) async {
    final List<Barcode> barcodes = capture.barcodes;

    if (barcodes.isEmpty) {
      return;
    }

    final scannedValue = barcodes.first.rawValue?.trim() ?? '';

    // Prevent duplicate scans
    if (scannedValue.isEmpty || hasScanned || scannedValue == lastScannedValue) {
      return;
    }

    print('📱 QR Scanned: $scannedValue');

    setState(() {
      hasScanned = true;
      isScanning = true;
      lastScannedValue = scannedValue;
    });

    // Stop camera
    await cameraController.stop();

    // Verify certificate via API
    _verifyCertificate(scannedValue);
  }

  /// Verify certificate by calling API
  void _verifyCertificate(String scannedData) async {
    try {
      print('🔄 Verifying certificate...');
      
      // Try to parse as JSON (if QR contains full certificate data)
      String kodeUnik = scannedData;
      try {
        final jsonData = jsonDecode(scannedData);
        if (jsonData is Map && jsonData.containsKey('kode_unik')) {
          kodeUnik = jsonData['kode_unik'];
          print('📦 Extracted kode_unik from JSON: $kodeUnik');
        }
      } catch (e) {
        // Not JSON, treat as raw hash
        print('📄 Using raw value as kode_unik: $kodeUnik');
      }
      
      final certificate = await CertificateService.verifyCertificate(kodeUnik);

      if (mounted) {
        print('✅ Verification successful!');
        // Navigate to certificate detail screen with success
        Navigator.of(context).pushReplacementNamed(
          '/certificate-detail',
          arguments: certificate,
        );
      }
    } catch (e) {
      print('❌ Verification failed: $e');

      if (mounted) {
        // Navigate to verification failed screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => VerificationFailedScreen(
              errorMessage: e.toString(),
            ),
          ),
        );
      }
    }
  }

  /// Show error dialog for failed verification
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.error, color: AppColors.error, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Verification Failed',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: AppTextStyles.body.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Try Again',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Scan QR Code',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          // Camera Scanner
          MobileScanner(
            controller: cameraController,
            onDetect: _handleScan,
            errorBuilder: (context, error) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.grey,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Camera Permission Required',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please enable camera access in settings',
                      style: AppTextStyles.subheading,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),

          // Scan Frame Overlay
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  flex: 1,
                  child: Container(color: Colors.black54),
                ),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(color: Colors.black54),
                      ),
                      // Scan Window
                      SizedBox(
                        width: 280,
                        height: 280,
                        child: CustomPaint(
                          painter: ScanFramePainter(),
                        ),
                      ),
                      Expanded(
                        child: Container(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    color: Colors.black54,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Position the QR code within the frame',
                          style: AppTextStyles.body.copyWith(
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Loading Indicator
          if (isScanning)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        'Verifying Certificate...',
                        style: AppTextStyles.body.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Custom painter for scan frame
class ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cornerLength = 30.0;
    const strokeWidth = 3.0;
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    // Top-left corner
    canvas.drawPath(
      Path()
        ..moveTo(0, cornerLength)
        ..lineTo(0, 0)
        ..lineTo(cornerLength, 0),
      paint,
    );

    // Top-right corner
    canvas.drawPath(
      Path()
        ..moveTo(size.width - cornerLength, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, cornerLength),
      paint,
    );

    // Bottom-left corner
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - cornerLength)
        ..lineTo(0, size.height)
        ..lineTo(cornerLength, size.height),
      paint,
    );

    // Bottom-right corner
    canvas.drawPath(
      Path()
        ..moveTo(size.width - cornerLength, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(ScanFramePainter oldDelegate) => false;
}
