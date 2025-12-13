<?php
// ============================================
// CORS Headers - HARUS DI PALING ATAS
// ============================================
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept, Authorization');
header('Access-Control-Max-Age: 86400'); // Cache preflight for 24 hours
header('Content-Type: application/json');

// ============================================
// Handle OPTIONS Preflight Request
// PENTING: Ini HARUS sebelum require koneksi.php
// ============================================
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit(0);
}

// ============================================
// NOW load database connection
// ============================================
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
