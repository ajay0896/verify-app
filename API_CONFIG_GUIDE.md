# 🌐 API Configuration Guide

## 📋 Daftar Isi
1. [Konfigurasi](#konfigurasi)
2. [Mode API](#mode-api)
3. [Testing untuk Berbagai Platform](#testing-untuk-berbagai-platform)
4. [Troubleshooting](#troubleshooting)

---

## 🔧 Konfigurasi

Semua konfigurasi API terpusat di **satu file**:
```
lib/config/api_config.dart
```

### Cara Mengganti Base URL

Edit file `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // UBAH INI SESUAI MODE YANG DIINGINKAN
  static const API_MODE currentMode = API_MODE.SAME_NETWORK;

  // UBAH INI DENGAN IP LAPTOP ANDA (untuk SAME_NETWORK mode)
  static const String laptopIP = '192.168.1.100';
  
  // Sisanya otomatis
}
```

---

## 📡 Mode API

### 1. `LOCAL` - Untuk Browser/Emulator di Komputer Sama
**Gunakan ketika:**
- Menjalankan di browser Flutter web
- Menjalankan di Android emulator di komputer yang sama
- Server PHP di localhost

**Cara:**
```dart
static const API_MODE currentMode = API_MODE.LOCAL;
```

**URL yang dihasilkan:**
- Browser: `http://localhost/api-pab/api`
- Android Emulator: `http://10.0.2.2/api-pab/api`
- iOS Simulator: `http://localhost/api-pab/api`

---

### 2. `SAME_NETWORK` ⭐ (Recommended untuk HP)
**Gunakan ketika:**
- Menjalankan di HP/tablet fisik
- Teman kelompok menjalankan di HP mereka
- HP dan laptop di WiFi yang sama

**Cara:**

#### Step 1: Dapatkan IP Address Laptop
**Windows:**
```cmd
ipconfig
```
Cari `IPv4 Address` (contoh: `192.168.1.100`)

**Mac/Linux:**
```bash
ifconfig
# atau
hostname -I
```

#### Step 2: Update ApiConfig
```dart
// lib/config/api_config.dart

class ApiConfig {
  static const API_MODE currentMode = API_MODE.SAME_NETWORK;
  
  // GANTI 192.168.1.100 DENGAN IP LAPTOP ANDA
  static const String laptopIP = '192.168.1.100';
  
  static const int apiPort = 80;
  static const String apiPath = '/api-pab/api';
}
```

#### Step 3: Pastikan Firewall Laptop
**Windows:**
- Buka Windows Defender Firewall
- Klik "Allow an app through firewall"
- Pastikan Apache/XAMPP sudah di-allow

**Mac/Linux:**
- `sudo ufw allow 80` (jika menggunakan UFW)

#### Step 4: Test HP di WiFi Sama
```bash
# Di HP, buka browser dan test:
http://192.168.1.100/api-pab/api/verify.php
# (ganti IP sesuai laptop Anda)
```

**URL yang dihasilkan:**
```
http://192.168.1.100/api-pab/api
```

---

### 3. `PRODUCTION` - Server Online
**Gunakan ketika:**
- Deploy ke server online
- Pakai domain/IP public

**Cara:**
```dart
static const API_MODE currentMode = API_MODE.PRODUCTION;

// Implementasi _getProductionUrl()
static String _getProductionUrl() {
  return 'https://api.example.com/api-pab/api';
}
```

---

## 🧪 Testing untuk Berbagai Platform

### ✅ Setup Awal
1. Edit `lib/config/api_config.dart`
2. Set `currentMode` sesuai kebutuhan
3. Jika SAME_NETWORK, set `laptopIP` dengan IP laptop Anda

### 📱 Testing Web Browser (LOCAL Mode)
```bash
# Terminal di project folder
flutter run -d chrome

# Atau jika sudah running:
# Hot reload (tekan R di terminal)
```

**Expected:**
- App terbuka di browser
- Bisa login/register
- API calls bekerja normal

### 📱 Testing Android Emulator (LOCAL Mode)
```bash
# Terminal
flutter run
```

**Expected:**
- App terbuka di emulator
- Bisa login/register
- History per-user working

### 📱 Testing HP Fisik (SAME_NETWORK Mode)

#### Step 1: Connect HP ke WiFi Laptop
- HP dan laptop harus di WiFi sama

#### Step 2: Build APK
```bash
flutter build apk --release
# File: build/app/outputs/flutter-apk/app-release.apk
```

#### Step 3: Install ke HP
```bash
# Pakai ADB atau transfer file APK dan install manual
adb install build/app/outputs/flutter-apk/app-release.apk
```

#### Step 4: Test
- Buka app di HP
- Coba login/register
- Coba scan QR
- Cek recent history

**Expected:**
- Semua API calls bekerja
- Data per-user tersimpan dengan benar

---

### 🤝 Testing Multi-User (Teman Kelompok)

Setelah setiap teman update `ApiConfig` dengan IP laptop yang sama:

1. **Teman 1:**
   - Install app di HP mereka
   - Edit `lib/config/api_config.dart` dengan IP laptop
   - `flutter run` atau build APK

2. **Teman 2:**
   - Lakukan hal yang sama dengan IP laptop yang sama

3. **Test:**
   - Teman 1 scan QR → history muncul di Teman 1
   - Teman 2 scan QR → history muncul di Teman 2 (bukan Teman 1)
   - Setiap akun punya wallet sendiri

---

## 🐛 Troubleshooting

### ❌ "Cannot reach server" / Network timeout

**Penyebab:**
- IP address salah
- Laptop firewall blocking
- WiFi berbeda

**Solusi:**
```bash
# Di HP, test dengan ping
ping 192.168.1.100
# Harus reply (bukan "Destination unreachable")

# Atau test API langsung:
# Buka browser HP:
# http://192.168.1.100/api-pab/api/verify.php
# Harus return JSON, bukan error
```

### ❌ "Got no element" saat login

**Penyebab:**
- Database tidak ada di laptop
- Path API salah

**Solusi:**
```bash
# Check di laptop:
# 1. phpMyAdmin harus bisa akses db_pab
# 2. Verify http://localhost/api-pab/api/verify.php working
# 3. Check IP di ApiConfig benar
```

### ❌ History tidak tersimpan per-user

**Penyebab:**
- SharedPreferences cache lama

**Solusi:**
```bash
# Clear app data:
# Android: Settings > Apps > verify_certif_app > Clear Storage
# Atau uninstall dan install lagi
```

### ❌ "ERROR: user_id not found" di logs

**Penyebab:**
- User tidak login dengan benar
- Session hilang

**Solusi:**
```bash
# Login ulang
# Check di ProfileScreen bahwa user_id tersimpan:
# Debug: print SharedPreferences value
```

---

## 📝 Checklist Sebelum Deploy

- [ ] IP laptop benar di `ApiConfig.laptopIP`
- [ ] `currentMode` sesuai dengan tujuan
- [ ] Firewall laptop allow port 80
- [ ] HP dan laptop WiFi sama
- [ ] Server PHP running di laptop
- [ ] Database db_pab ada
- [ ] Test login bisa
- [ ] Test scan QR bisa
- [ ] History per-user working

---

## 🎯 Quick Commands

```bash
# Test config saat hot reload
flutter run -d chrome

# Build APK untuk testing
flutter build apk --release

# Clear cache
flutter clean

# Rebuild
flutter pub get
flutter run

# Check PHP server
# Windows: buka http://localhost/
# Harus muncul dashboard XAMPP
```

---

## 📞 Need Help?

Jika ada error:
1. Check console logs (`flutter run`)
2. Check `lib/config/api_config.dart` IP address
3. Check firewall laptop
4. Try `flutter clean && flutter pub get`
5. Restart emulator/HP

Enjoy! 🚀
