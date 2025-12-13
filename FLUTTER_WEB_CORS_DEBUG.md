# Flutter Web CORS Troubleshooting Guide

## 🔍 Masalah
API berhasil di Thunder Client (200 OK) tapi **gagal dari Flutter Web Chrome**.

## ✅ Solusi Step-by-Step

### **Step 1: Update verify.php**

**PENTING:** Handle OPTIONS request **SEBELUM** `require koneksi.php`

Copy file `verify_php_FIXED.php` atau update verify.php dengan struktur ini:

```php
<?php
// CORS Headers
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept, Authorization');
header('Access-Control-Max-Age: 86400');
header('Content-Type: application/json');

// Handle OPTIONS SEBELUM require koneksi.php
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit(0);
}

// Sekarang baru load database
require '../koneksi.php';

// ... rest of code ...
```

### **Step 2: Restart Apache/XAMPP**
```bash
# Restart setelah edit PHP
```

### **Step 3: Clean Flutter Web Build**

```bash
# Di terminal project
flutter clean
flutter pub get
```

### **Step 4: Clear Browser Cache**

**Chrome:**
1. Tekan `Ctrl + Shift + Delete`
2. Pilih "Cached images and files"
3. Pilih "All time"
4. Klik "Clear data"

**Atau Hard Reload:**
- `Ctrl + Shift + R` (Windows)
- `Cmd + Shift + R` (Mac)

### **Step 5: Run Flutter Web dengan Flag**

```bash
# Run dengan CORS disabled (development only)
flutter run -d chrome --web-browser-flag "--disable-web-security"
```

### **Step 6: Check Browser Console**

1. Buka Chrome DevTools (F12)
2. Tab **Console** - lihat error messages
3. Tab **Network** - lihat request ke verify.php:
   - Harus ada 2 requests: OPTIONS (preflight) + POST
   - OPTIONS harus return 200 OK
   - POST harus return 200 OK dengan data

## 🔍 Debug Checklist

### ✅ Di Thunder Client/Postman
- [ ] POST request berhasil (200 OK)
- [ ] Response berisi data certificate

### ✅ Di Browser DevTools Network Tab
- [ ] Lihat request OPTIONS ke verify.php → Status: 200 OK
- [ ] Lihat request POST ke verify.php → Status: 200 OK
- [ ] Response Headers berisi:
  ```
  access-control-allow-origin: *
  access-control-allow-methods: POST, GET, OPTIONS
  access-control-allow-headers: Content-Type, Accept, Authorization
  ```

### ✅ Di Flutter Console
```
🔍 Sending verification request for hash: [hash]
📦 Extracted kode_unik from JSON: [kode_unik]
📡 API Response Status: 200
📡 API Response Body: {"status":"success",...}
✅ Certificate found: [nama]
```

## 🐛 Common Errors & Solutions

### Error: "Failed to fetch"
**Cause:** CORS headers tidak bekerja
**Fix:** 
- Pastikan OPTIONS handled sebelum require koneksi.php
- Restart Apache
- Clear browser cache

### Error: "XMLHttpRequest blocked by CORS policy"
**Cause:** Browser block preflight request
**Fix:**
- Add `Access-Control-Max-Age: 86400` header
- Check OPTIONS return 200, bukan 404/500

### Error: Network tab shows OPTIONS 404
**Cause:** PHP tidak handle OPTIONS method
**Fix:**
- Pastikan if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') ada
- OPTIONS harus exit(0) sebelum load database

### Error: Console shows "Preflight response has invalid status"
**Cause:** OPTIONS tidak return 200 OK
**Fix:**
- Pastikan http_response_code(200) di OPTIONS handler
- Jangan ada error di OPTIONS path

## 🧪 Test CORS di Browser Console

Buka Chrome DevTools Console, paste code ini:

```javascript
// Test CORS
fetch('http://localhost/verify-app/api/verify.php', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json'
  },
  body: JSON.stringify({ 
    kode_unik: '136310ccbbe4d715b2efc97e9d56afe3f9e3ba48801728e8a6b96324b634f4c5' 
  })
})
.then(response => {
  console.log('Status:', response.status);
  return response.json();
})
.then(data => {
  console.log('Data:', data);
})
.catch(error => {
  console.error('Error:', error);
});
```

**Expected Output:**
```
Status: 200
Data: {status: "success", message: "Certificate verified", data: {...}}
```

## 🔧 Alternative: Local CORS Proxy (Development)

Jika masih tidak bisa, gunakan proxy:

```bash
# Install cors-anywhere
npm install -g cors-anywhere

# Run proxy
cors-anywhere
```

Update baseUrl di Flutter:
```dart
static const String baseUrl = 'http://localhost:8080/http://localhost/verify-app/api';
```

## ⚠️ Production Notes

Untuk production, ganti:
```php
header('Access-Control-Allow-Origin: *');
```

Dengan domain spesifik:
```php
header('Access-Control-Allow-Origin: https://yourdomain.com');
```
