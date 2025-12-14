# 📱 CertiVerify Mobile App

![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-blue) ![Dart](https://img.shields.io/badge/Dart-3.0%2B-blue) ![Status](https://img.shields.io/badge/Status-Development-orange) ![License](https://img.shields.io/badge/License-MIT-green)

**CertiVerify** adalah aplikasi mobile berbasis Flutter untuk memverifikasi keaslian sertifikat digital menggunakan pemindaian **QR Code** dan algoritma **SHA-256**. Aplikasi ini dikembangkan untuk mendukung **SDG 4 (Quality Education)** dengan mencegah pemalsuan dokumen akademik.

> **Catatan:** Repository ini hanya berisi *Source Code* aplikasi Mobile (Frontend). Backend (API & Web Generator) berjalan terpisah menggunakan PHP Native & MySQL.

---

## ✨ Fitur Utama
Aplikasi ini memiliki fitur **CRUD** dan **Verifikasi**:

* **🔐 Autentikasi:** Login dan Register pengguna mobile.
* **📷 Scan QR Code:** Memindai QR pada sertifikat fisik/digital.
* **✅ Verifikasi Real-time:** Mencocokkan hash sertifikat dengan database server via API.
* **b💾 Dompet Sertifikat (Create/Read):** Menyimpan riwayat sertifikat yang valid ke dalam akun pengguna.
* **🗑️ Manajemen Data (Delete):** Menghapus sertifikat yang tersimpan.
* **👤 Profil Pengguna (Update):** Mengelola biodata dan foto profil.

---

## 🛠️ Teknologi yang Digunakan

* **Frontend:** Flutter (Dart)
* **Backend:** PHP Native (terpisah)
* **Database:** MySQL (terpisah)
* **State Management:** `setState` (Sederhana untuk tugas PBL)
* **Packages Kunci:**
    * `mobile_scanner`: Untuk fitur kamera QR.
    * `http`: Untuk komunikasi dengan REST API.
    * `shared_preferences`: Untuk menyimpan sesi login lokal.
    * `google_fonts`: Untuk tipografi UI.

---

## 🚀 Cara Menjalankan Project (Instalasi)

### 1. Prasyarat Backend (Wajib Disiapkan Dulu)
Karena aplikasi ini butuh data, pastikan Backend sudah jalan:
1.  Pastikan **XAMPP/Laragon** aktif (Apache & MySQL).
2.  Import file database (`db_certiverify.sql`) ke phpMyAdmin.
3.  Pastikan folder API PHP Anda bisa diakses di browser (contoh: `http://localhost/certiverify-api/`).

### 2. Instalasi Aplikasi Mobile
1.  **Clone** repository ini:
    ```bash
    git clone [https://github.com/username-anda/certiverify-mobile.git](https://github.com/username-anda/certiverify-mobile.git)
    ```
2.  Masuk ke folder project:
    ```bash
    cd certiverify-mobile
    ```
3.  Install dependencies:
    ```bash
    flutter pub get
    ```

---

## 🔗 Konfigurasi Koneksi API (PENTING!)

Agar aplikasi di HP/Emulator bisa "berbicara" dengan XAMPP di laptop, Anda **TIDAK BISA** menggunakan `localhost`. Ikuti langkah ini:

1.  Buka Command Prompt (CMD) di laptop, ketik: `ipconfig`.
2.  Cari **IPv4 Address** (contoh: `192.168.1.10`).
3.  Buka file konfigurasi di project Flutter:
    📂 **`lib/utils/constants.dart`** (atau `lib/services/api_service.dart`)
4.  Ubah variabel `baseUrl` sesuai IP laptop Anda:

```dart
// ❌ JANGAN PAKAI INI (Hanya jalan di Simulator iOS/Android Emulator tertentu)
// static const String baseUrl = 'http://localhost/certiverify-api/';

// ✅ GANTI DENGAN INI (Sesuaikan dengan IP Laptop Anda)
static const String baseUrl = '[http://192.168.1.10/certiverify-api/](http://192.168.1.10/certiverify-api/)';
