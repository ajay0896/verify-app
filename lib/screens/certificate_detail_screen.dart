import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:verify_certif_app/utils/constants.dart';
import 'package:verify_certif_app/models/certificate.dart';
import 'package:verify_certif_app/services/wallet_service.dart';

class CertificateDetailScreen extends StatefulWidget {
  final Certificate certificate;

  const CertificateDetailScreen({Key? key, required this.certificate})
    : super(key: key);

  @override
  State<CertificateDetailScreen> createState() =>
      _CertificateDetailScreenState();
}

class _CertificateDetailScreenState extends State<CertificateDetailScreen> {
  bool _isInWallet = false;
  bool _isCheckingWallet = true;
  late Certificate _certificate;

  @override
  void initState() {
    super.initState();
    // Copy certificate and verify ownership based on current logged-in user
    _certificate = widget.certificate;
    _verifyOwnershipAndCheckWallet();
  }

  Future<void> _verifyOwnershipAndCheckWallet() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userEmail = prefs.getString('email');

      // Update isOwner status berdasarkan email user yang login
      if (userEmail != null && userEmail.isNotEmpty) {
        final isOwner = _certificate.emailPeserta?.toLowerCase().trim() ==
            userEmail.toLowerCase().trim();
        
        // Buat certificate baru dengan isOwner yang benar
        _certificate = Certificate(
          kodeUnikHash: _certificate.kodeUnikHash,
          namaPeserta: _certificate.namaPeserta,
          namaKegiatan: _certificate.namaKegiatan,
          tanggalKegiatan: _certificate.tanggalKegiatan,
          juara: _certificate.juara,
          nomorSertifikat: _certificate.nomorSertifikat,
          emailPeserta: _certificate.emailPeserta,
          createdAt: _certificate.createdAt,
          userId: _certificate.userId,
          isOwner: isOwner,
          ownershipMessage: isOwner
              ? '✅ Ini adalah sertifikat Anda'
              : '⚠️ Anda bukan pemilik sertifikat ini',
        );
      }
    } catch (e) {
      print('Error verifying ownership: $e');
    }

    // Check if already in wallet
    _checkIfInWallet();
  }

  Future<void> _checkIfInWallet() async {
    final inWallet = await WalletService.isInWallet(
      _certificate.kodeUnikHash,
    );

    if (mounted) {
      setState(() {
        _isInWallet = inWallet;
        _isCheckingWallet = false;
      });
    }
  }

  void _showSaveDialog(BuildContext context) {
    final categoryController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tambahkan ke Dompet',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Certificate Preview Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.bookmark,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _certificate.namaKegiatan,
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Certificate Preview',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Recipient Info
                    Row(
                      children: [
                        const Icon(
                          Icons.person,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _certificate.namaPeserta,
                          style: AppTextStyles.subheading,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Date Info
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _certificate.tanggalKegiatan,
                          style: AppTextStyles.subheading,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Category Input (Optional)
                    TextField(
                      controller: categoryController,
                      decoration: InputDecoration(
                        hintText: 'e.g., Sertifikat Lomba Kampus',
                        hintStyle: AppTextStyles.subheading,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tambahkan catatan untuk mengorganisir sertifikat Anda',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          // Ensure certificate has an email for ownership validation
                          final certEmail = _certificate.emailPeserta ?? '';
                          if (certEmail.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Email peserta tidak tersedia. Tidak dapat menyimpan ke dompet.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          
                          final category =
                              categoryController.text.trim().isEmpty
                              ? 'Umum'
                              : categoryController.text.trim();

                          // Close bottom sheet first
                          Navigator.pop(context);
                          
                          // Show loading dialog
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (loadingContext) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );

                          // Save to wallet
                          final result = await WalletService.saveCertificate(
                            kodeUnikHash: _certificate.kodeUnikHash,
                            kategoriPersonal: category,
                            emailPeserta: _certificate.emailPeserta ?? '',
                          );

                          // Close loading dialog
                          if (context.mounted) {
                            Navigator.pop(context);
                          }

                          // Show result
                          if (context.mounted) {
                            if (result['status'] == 'success') {
                              // Update state
                              setState(() {
                                _isInWallet = true;
                              });
                              _showSuccessDialog(context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result['message'] ??
                                        'Gagal menyimpan sertifikat',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Simpan Sekarang',
                          style: AppTextStyles.button.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                'Berhasil Disimpan!',
                style: AppTextStyles.heading.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Text(
                'Sertifikat telah ditambahkan ke dompet Anda',
                style: AppTextStyles.subheading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Lihat Dompet Button
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pushReplacementNamed('/wallet');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Lihat Dompet',
                  style: AppTextStyles.button.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),

              // Tutup Button
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pushReplacementNamed('/dashboard');
                },
                child: Text(
                  'Tutup',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Icon
              Container(
                margin: const EdgeInsets.only(
                  top: 24,
                  bottom: 24,
                  left: 24,
                  right: 24,
                ),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 24,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(
                    255,
                    255,
                    255,
                    255,
                  ), // background warna "usih"
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_user,
                        color: Colors.white,
                        size: 56,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Sertifikat Valid',
                      style: AppTextStyles.heading.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Certificate Verified Successfully',
                      style: AppTextStyles.subheading,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    // Ownership Badge
                    if (_certificate.ownershipMessage != null)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _certificate.isOwner
                                ? const Color(0xFFE8F5E9)
                                : const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _certificate.isOwner
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFFFF9800),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _certificate.isOwner
                                    ? Icons.person
                                    : Icons.info_outline,
                                size: 16,
                                color: _certificate.isOwner
                                    ? const Color(0xFF4CAF50)
                                    : const Color(0xFFFF9800),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _certificate.ownershipMessage!,
                                  style: AppTextStyles.caption.copyWith(
                                    color: _certificate.isOwner
                                        ? const Color(0xFF2E7D32)
                                        : const Color(0xFFE65100),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              // Certificate Info Card
              Container(
                width: 800,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(
                      'Nama Peserta',
                      _certificate.namaPeserta,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Kegiatan', _certificate.namaKegiatan),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      'Tanggal',
                      _certificate.tanggalKegiatan,
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Juara', _certificate.juara ?? 'N/A'),
                    if (_certificate.nomorSertifikat != null) ...[
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        'No. Sertifikat',
                        _certificate.nomorSertifikat!,
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Status Badges
                    Row(
                      children: [
                        // Verified Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Verified',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_isInWallet) ...[
                          const SizedBox(width: 8),
                          // In Wallet Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.wallet,
                                  color: AppColors.primary,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Di Dompet',
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Save to Wallet Button
                    ElevatedButton(
                      onPressed: _isCheckingWallet
                          ? null
                          : (_isInWallet || !_certificate.isOwner)
                          ? null
                          : () => _showSaveDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isInWallet
                            ? Colors.grey[400]
                            : AppColors.primary,
                        disabledBackgroundColor: Colors.grey[300],
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isCheckingWallet
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isInWallet
                                      ? Icons.check_circle
                                      : !_certificate.isOwner
                                      ? Icons.lock
                                      : Icons.wallet,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _isInWallet
                                        ? 'Sudah Tersimpan di Dompet'
                                        : !_certificate.isOwner
                                        ? 'Hanya Pemilik yang Bisa Menyimpan'
                                        : 'Simpan ke Dompet',
                                    style: AppTextStyles.button.copyWith(
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),

                    // Scan Again Button
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushReplacementNamed('/qr-scanner');
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.primary),
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_scanner, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Scan Ulang',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
