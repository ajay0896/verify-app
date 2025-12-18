Markdown# 📱 CertiVerify Mobile App

![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-blue) ![Dart](https://img.shields.io/badge/Dart-3.0%2B-blue) ![Backend](https://img.shields.io/badge/Backend-PHP%20Native-orange) ![Status](https://img.shields.io/badge/Status-Development-green)

**CertiVerify** adalah aplikasi mobile berbasis Flutter untuk memverifikasi keaslian sertifikat digital menggunakan pemindaian **QR Code** dan algoritma **SHA-256**. Aplikasi ini dikembangkan sebagai tugas *Project Based Learning (PBL)* untuk mendukung **SDG 4 (Quality Education)** dengan mencegah pemalsuan dokumen akademik.

> ⚠️ **PENTING:** Repository ini hanya berisi *Source Code* aplikasi Mobile (Frontend). Backend (API & Web Generator) berada di repository terpisah dan wajib diinstall agar aplikasi dapat berjalan.

---

## ✨ Fitur Utama

Aplikasi ini menerapkan konsep **CRUD** dan **Verifikasi Digital**:

* **🔐 Autentikasi:** Login dan Register pengguna mobile.
* **📷 Scan QR Code:** Memindai QR pada sertifikat fisik/digital untuk validasi.
* **✅ Verifikasi Real-time:** Mencocokkan hash sertifikat dengan database server via REST API.
* **💾 Dompet Sertifikat (Create & Read):** Menyimpan sertifikat yang valid ke dalam akun pengguna.
* **🗑️ Manajemen Data (Delete):** Menghapus sertifikat yang tersimpan di dompet.
* **👤 Profil Pengguna (Update):** Mengelola biodata, email, dan foto profil.

---

## 🛠️ Teknologi yang Digunakan

| Komponen | Teknologi | Keterangan |
| :--- | :--- | :--- |
| **Frontend** | Flutter (Dart) | UI/UX Mobile App |
| **Backend** | PHP Native | REST API & Web Generator |
| **Database** | MySQL | Penyimpanan Data User & Sertifikat |
| **Library** | Mobile Scanner | Fitur Kamera QR |
| **Networking** | HTTP Package | Koneksi ke API |

---

## 🚀 Panduan Instalasi (Step-by-Step)

Untuk menjalankan project ini, Anda harus menyiapkan **Backend** terlebih dahulu, baru kemudian **Mobile App**.

### 1. Instalasi Backend API (Wajib)

Aplikasi mobile membutuhkan server lokal. Kami menggunakan repository `api-pab` untuk backend.

1.  **Siapkan Web Server:** Pastikan **XAMPP** (Apache & MySQL) atau **Laragon** sudah aktif.
2.  **Masuk ke Folder Root Server:**
    Buka terminal (CMD/Git Bash) dan arahkan ke folder server Anda:
    * *Pengguna XAMPP:* `cd C:\xampp\htdocs`
    * *Pengguna Laragon:* `cd C:\laragon\www`
3.  **Clone Repository API:**
    Download source code backend ke dalam folder tersebut:
    ```bash
    git clone [https://github.com/ajay0896/api-pab.git](https://github.com/ajay0896/api-pab.git)
    ```
4.  **Setup Database:**
    * Buka **phpMyAdmin** (`http://localhost/phpmyadmin`).
    * Buat database baru (misal: `db_certiverify`). *Cek file `koneksi.php` di folder api-pab untuk nama database yang tepat.*
    * Import file `.sql` yang terdapat di dalam folder `api-pab` yang baru saja di-clone.
5.  **Tes API:**
    Buka browser dan akses `http://localhost/api-pab/`. Jika folder terbuka atau muncul pesan JSON, backend siap.

### 2. Instalasi Aplikasi Mobile (Flutter)

1.  **Clone Repository Mobile:**
    ```bash
    git clone [https://github.com/USERNAME_ANDA/certiverify-mobile.git](https://github.com/USERNAME_ANDA/certiverify-mobile.git)
    ```
2.  **Masuk ke Folder Project:**
    ```bash
    cd certiverify-mobile
    ```
3.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```

---

## 🔗 Konfigurasi Koneksi (PENTING!)

Agar HP atau Emulator bisa terhubung ke server localhost di laptop, Anda **harus mengubah URL API**. `localhost` tidak akan berfungsi di HP.

1.  Buka Command Prompt (CMD) di laptop, ketik: `ipconfig`.
2.  Catat **IPv4 Address** (contoh: `192.168.1.15`).
3.  Buka project Flutter, edit file **`lib/utils/constants.dart`** (atau `lib/services/api_service.dart`):

```dart
// ❌ SALAH (Hanya jalan di browser laptop)
// static const String baseUrl = 'http://localhost/api-pab/';

// ✅ BENAR (Ganti 192.168.1.XX dengan IP Laptop Anda)
static const String baseUrl = '[http://192.168.1.15/api-pab/](http://192.168.1.15/api-pab/)'; 
Catatan: Pastikan HP/Device testing terhubung ke jaringan Wi-Fi yang sama dengan Laptop/Server.📸 Tangkapan LayarLogin ScreenDashboardScan QRHasil Valid<img src="assets/screenshots/login.png" width="200" alt="Login"/><img src="assets/screenshots/dashboard.png" width="200" alt="Dashboard"/><img src="assets/screenshots/scan.png" width="200" alt="Scan"/><img src="assets/screenshots/valid.png" width="200" alt="Valid"/>📂 Struktur Folder ProjectBerikut adalah gambaran struktur direktori pada source code aplikasi mobile ini:Plaintextlib/
├── models/             # Representasi data (Class User, Class Sertifikat)
│   ├── user_model.dart
│   └── certificate_model.dart
│
├── screens/            # Halaman Antarmuka (UI)
│   ├── auth/           # Folder khusus login/register
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── dashboard/      # Halaman utama
│   │   └── dashboard_screen.dart
│   ├── scanner/        # Fitur kamera QR
│   │   └── scan_screen.dart
│   ├── wallet/         # Fitur dompet/list sertifikat
│   │   └── wallet_screen.dart
│   └── profile/        # Halaman profil user
│       └── profile_screen.dart
│
├── services/           # Logika komunikasi ke API (HTTP Request)
│   ├── auth_service.dart
│   └── api_service.dart
│
├── utils/              # Konfigurasi global
│   ├── constants.dart  # Menyimpan URL API & Warna Aplikasi
│   └── theme.dart      # Mengatur tema teks/font
│
├── widgets/            # Komponen UI yang bisa dipakai ulang
│   ├── custom_button.dart
│   ├── input_field.dart
│   └── result_card.dart
│
└── main.dart           # Titik awal aplikasi (Entry Point)
👥 Tim PengembangProject ini dikembangkan oleh Kelompok 4 sebagai bagian dari tugas Project Based Learning (PBL) Mata Kuliah Pemrograman Aplikasi Bergerak.NoNama MahasiswaNIMPeran (Role)1.Fajar & Putra[NIM]Backend Engineer(Setup Database, API PHP, & Web Generator)2.Fajar & Bintang[NIM]UI/UX Designer(Desain Figma, Slicing Asset, & Styling Widget)3.Andreas[NIM]Mobile Developer(Integrasi Logic, Fitur Kamera, & State Management)4.Bintang & Andreas[NIM]QA & Technical Writer(Testing Blackbox, Dokumentasi README, & Artikel Ilmiah)📝 LisensiProject ini bersifat Open Source untuk tujuan pendidikan di bawah lisensi MIT.
