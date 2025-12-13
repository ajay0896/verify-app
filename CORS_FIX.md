# CORS Fix untuk Flutter Web

## Masalah
Ketika Flutter Web (Chrome) mencoba akses PHP API, muncul error:
```
ClientException: Failed to fetch
```

## Penyebab
Browser block request karena **CORS (Cross-Origin Resource Sharing)** policy.

## Solusi: Update verify.php

Tambahkan CORS headers di **AWAL file** `verify.php`:

```php
<?php
// ===== CORS HEADERS (Tambahkan ini di baris paling atas) =====
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept');
header('Content-Type: application/json');

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}
// ===== END CORS HEADERS =====

require '../koneksi.php';

// ... rest of your code ...
```

## File verify.php Lengkap dengan CORS:

```php
<?php
// CORS Headers
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept');
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require '../koneksi.php';

// Get JSON data from mobile app
$input = file_get_contents('php://input');
$data = json_decode($input, true);

// Validation
if (!$data || !isset($data['kode_unik'])) {
    http_response_code(400);
    echo json_encode([
        'status' => 'failed',
        'message' => 'kode_unik is required'
    ]);
    exit;
}

$kode_unik = trim($data['kode_unik']);

try {
    // Query database untuk verify sertifikat
    $sql = "SELECT * FROM sertifikat_master WHERE kode_unik_hash = ?";
    
    $stmt = $conn->prepare($sql);
    
    if ($stmt === false) {
        throw new Exception("Prepare failed: " . $conn->error);
    }
    
    $stmt->bind_param('s', $kode_unik);
    
    if (!$stmt->execute()) {
        throw new Exception("Execute failed: " . $stmt->error);
    }
    
    $result = $stmt->get_result();
    
    if ($result->num_rows > 0) {
        $cert = $result->fetch_assoc();
        
        // Certificate found - return success with data
        http_response_code(200);
        echo json_encode([
            'status' => 'success',
            'message' => 'Certificate verified',
            'data' => [
                'kode_unik_hash' => $cert['kode_unik_hash'],
                'nama_peserta' => $cert['nama_peserta'],
                'nama_kegiatan' => $cert['nama_kegiatan'],
                'tanggal_kegiatan' => $cert['tanggal_kegiatan'],
                'juara' => $cert['juara'],
                'nomor_sertifikat' => $cert['nomor_sertifikat'],
                'email_peserta' => $cert['email_peserta'],
                'created_at' => $cert['created_at']
            ]
        ]);
    } else {
        // Certificate not found - return failed
        http_response_code(404);
        echo json_encode([
            'status' => 'failed',
            'message' => 'Certificate not found'
        ]);
    }
    
    $stmt->close();
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'failed',
        'message' => 'Server error: ' . $e->getMessage()
    ]);
}

$conn->close();
?>
```

## Test CORS

### 1. Test di Browser Console:
Buka Chrome DevTools (F12), masuk ke Console, paste:

```javascript
fetch('http://localhost/verify-app/api/verify.php', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ kode_unik: 'test123' })
})
.then(r => r.json())
.then(d => console.log(d))
```

### 2. Cek Network Tab:
- Klik Network tab di DevTools
- Run Flutter app dan scan QR
- Lihat request ke `verify.php`
- Status harus **200 OK**, bukan **CORS error**

## Troubleshooting

### Error masih muncul?
1. **Restart Apache/XAMPP** setelah edit verify.php
2. **Clear browser cache** (Ctrl + Shift + Delete)
3. **Hard reload** Flutter app (Ctrl + Shift + R)

### Alternative: Disable CORS di Chrome (Development Only)
```bash
chrome.exe --disable-web-security --user-data-dir="C:/ChromeDevSession"
```

⚠️ **WARNING**: Jangan gunakan untuk production!
