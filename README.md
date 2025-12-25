# 📱 Verify Certificate App - Flutter

![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-blue) ![Dart](https://img.shields.io/badge/Dart-3.0%2B-blue) ![Backend](https://img.shields.io/badge/Backend-PHP%20Native-orange) ![Status](https://img.shields.io/badge/Status-Active%20Development-green)

**Verify Certificate App** adalah aplikasi mobile berbasis **Flutter** untuk memverifikasi keaslian sertifikat digital menggunakan pemindaian **QR Code** dan validasi hash **SHA-256**. Aplikasi ini mendukung **verifikasi real-time**, **manajemen dompet sertifikat**, dan **profile management** dengan kemampuan multi-user yang terpisah per akun.

> ⚠️ **REQUIREMENT:** Aplikasi ini memerlukan **Backend API** (PHP + MySQL) yang berjalan di server lokal atau jaringan yang sama. Lihat [API_CONFIG_GUIDE.md](API_CONFIG_GUIDE.md) untuk setup.

---

## ✨ Fitur Utama

- 🔐 **Autentikasi:** Login & Register dengan validasi email
- 📷 **Scan QR Code:** Pindai QR sertifikat untuk verifikasi real-time
- ✅ **Verifikasi Sertifikat:** Cocokkan hash SHA-256 dengan database
- 💾 **Dompet Sertifikat:** Simpan & kelola sertifikat terverifikasi per akun
- 🗑️ **Manajemen Wallet:** Hapus sertifikat dari dompet dengan validasi ownership
- 📱 **Scan History:** Riwayat scan tersimpan per user (bukan global)
- 👤 **Profile Management:** Edit nama lengkap, username, bio, dan password
- 🌐 **Multi-Platform Config:** Support LOCAL, SAME_NETWORK, dan PRODUCTION modes

---

## 🛠️ Tech Stack

| Komponen | Teknologi | Tujuan |
|----------|-----------|--------|
| **Frontend** | Flutter 3.0+ (Dart) | Mobile App UI/UX |
| **Backend** | PHP Native | REST API |
| **Database** | MySQL 5.7+ | User & Certificate Data |
| **Auth** | BCrypt Password Hashing | Keamanan Login |
| **QR** | Mobile Scanner Package | Kamera QR Code |
| **Network** | HTTP Package | API Communication |
| **Storage** | SharedPreferences | Local User Session |

---

## 📋 Project Structure

```
lib/
├── config/
│   └── api_config.dart          # Centralized API configuration
├── models/
│   └── certificate.dart         # Certificate data model
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── dashboard_screen.dart
│   ├── qr_scanner_screen.dart
│   ├── certificate_detail_screen.dart
│   ├── wallet_screen.dart
│   ├── profile_screen.dart
│   └── edit_profile_screen.dart # NEW: Edit profile with bio
├── services/
│   ├── auth_service.dart        # Login/Register/Logout
│   ├── certificate_service.dart # Certificate verification
│   ├── wallet_service.dart      # Wallet CRUD operations
│   ├── profile_service.dart     # Profile update API
│   └── scan_history_service.dart # Per-user scan history
├── widgets/
│   └── bottom_nav_bar.dart      # Navigation bar
└── utils/
    └── constants.dart           # Colors, text styles, constants
```

---

## 🚀 Installation & Setup

### Prerequisites
- **Flutter 3.0+** ([Install Flutter](https://flutter.dev/docs/get-started/install))
- **PHP 7.4+** with MySQL 5.7+ ([XAMPP](https://www.apachefriends.org/) or [Laragon](https://laragon.org/))
- **Backend API** ([api-pab repository](https://github.com/ajay0896/api-pab))

### Step 1: Clone & Setup Backend API
```bash
# Navigate to your web server root
cd C:\xampp\htdocs  # or C:\laragon\www

# Clone API repository
git clone https://github.com/ajay0896/api-pab.git
cd api-pab

# Setup database in phpMyAdmin (http://localhost/phpmyadmin)
# Create database 'db_pab' and import SQL file
```

### Step 2: Clone & Setup Mobile App
```bash
# Clone this repository
git clone https://github.com/ajay0896/verify_certif_app.git
cd verify_certif_app

# Install dependencies
flutter pub get

# Create/Update API config (see below)
```

### Step 3: Configure API Connection (IMPORTANT!)
Edit **`lib/config/api_config.dart`**:

```dart
class ApiConfig {
  // Choose API mode
  static const API_MODE currentMode = API_MODE.SAME_NETWORK;
  
  // Replace with your laptop's IPv4 address
  static const String laptopIP = '192.168.X.X';
  
  // Rest is automatic
}
```

**How to get your laptop's IP:**
```bash
# Windows (CMD)
ipconfig

# Mac/Linux (Terminal)
ifconfig
```

📖 **Full setup guide:** See [API_CONFIG_GUIDE.md](API_CONFIG_GUIDE.md)

---

## 🎯 API Modes

### 1. **LOCAL** (Browser/Emulator on Same Computer)
```dart
static const API_MODE currentMode = API_MODE.LOCAL;
```
- Browser: `http://localhost/api-pab/api`
- Android Emulator: `http://10.0.2.2/api-pab/api`
- iOS Simulator: `http://localhost/api-pab/api`

### 2. **SAME_NETWORK** ⭐ Recommended for HP
```dart
static const API_MODE currentMode = API_MODE.SAME_NETWORK;
static const String laptopIP = '192.168.1.100';
```
- HP & laptop on same WiFi
- URL: `http://192.168.1.100/api-pab/api`

### 3. **PRODUCTION** (Online Server)
```dart
static const API_MODE currentMode = API_MODE.PRODUCTION;
```
- Deploy to online server
- URL: `https://api.yourdomain.com/api-pab/api`

---

## 🧪 Running the App

### Run on Browser
```bash
flutter run -d chrome
```

### Run on Android Emulator
```bash
flutter run
```

### Build APK for Physical Device
```bash
flutter build apk --release
# File location: build/app/outputs/flutter-apk/app-release.apk
```

### Hot Reload During Development
```bash
# While running with flutter run, press:
# R - Hot reload
# r - Hot restart
# q - Quit
```

---

## 🔑 Key Features Explained

### 1. Centralized API Configuration
- **Single file to change:** `lib/config/api_config.dart`
- **Support 3 modes:** LOCAL, SAME_NETWORK, PRODUCTION
- **Auto-detect platform:** Web, Android, iOS

### 2. Per-User Scan History
- Each user has isolated scan history (not shared globally)
- History stored with `scan_history_{user_id}` key
- Cleared on logout automatically

### 3. Profile Management
- Edit full name, username, bio
- Change password securely
- Bio loads correctly on login/logout
- All changes reflected immediately

### 4. Wallet Management
- Save certificates with email validation
- Delete certificates with ownership check
- List saved certificates per user
- Form-encoded + JSON fallback for POST requests

### 5. Admin Features
- Email validation before certificate generation
- Prevents registration of non-existent emails
- QR code generation with SHA-256 hashing

---

## 📱 User Flow

```
[Login/Register] 
    ↓
[Dashboard - Recent Scans]
    ├─→ [QR Scanner] → [Certificate Detail] → [Save to Wallet]
    ├─→ [Wallet] → [View/Delete Certificates]
    └─→ [Profile] → [View/Edit Profile]
```

---

## 🐛 Troubleshooting

### API Connection Issues
**Problem:** "Cannot reach server" or timeout  
**Solution:**
1. Check IP in `ApiConfig.laptopIP` is correct
2. Verify HP & laptop on same WiFi
3. Check firewall allows port 80
4. Test: `http://192.168.X.X/api-pab/api/verify.php` in browser

### Bio Not Loading
**Problem:** Bio field empty after login  
**Solution:**
- App auto-fetch bio on login (no extra action needed)
- If still empty, clear app cache and re-login

### Per-User History Not Working
**Problem:** See another user's scan history  
**Solution:**
- Clear SharedPreferences: Settings → Apps → Clear Storage
- Or uninstall & reinstall app

---

## 📚 API Endpoints Used

| Method | Endpoint | Purpose |
|--------|----------|---------|
| POST | `/auth.php` | Login/Register (includes bio field) |
| POST | `/verify.php` | Verify certificate by QR hash |
| POST | `/wallet_save.php` | Save certificate to wallet |
| GET | `/wallet_list.php` | List wallet certificates |
| POST | `/wallet_list.php` | Delete from wallet |
| POST | `/update_profile.php` | Update user profile |

---

## 🔐 Security Notes

- ✅ Passwords hashed with BCrypt
- ✅ Email validation before certificate generation
- ✅ User ownership validation on wallet delete
- ✅ Per-user data isolation (scan history, wallet)
- ⚠️ API runs on HTTP (localhost assumed)
- ⚠️ For production: Use HTTPS and proper authentication

---

## 👨‍💼 Team & Contributors

**Project:** PAB (Project Based Learning)  
**Developer:** KELOMPOK 4  
**Status:** Active Development

---

## 📄 License

This project is part of an academic assignment. Feel free to use for educational purposes.

---

## 📞 Support

For issues or questions:
1. Check [API_CONFIG_GUIDE.md](API_CONFIG_GUIDE.md) first
2. Review app logs: `flutter run` console
3. Check backend logs in PHP server

---

**Last Updated:** December 26, 2025  
**Version:** 1.0.0
