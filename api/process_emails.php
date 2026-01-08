<?php
/**
 * Processeur d'emails - Exécute le worker une seule fois
 * À appeler depuis l'app Flutter après chaque ajout dans Firebase
 */

// Sécurité : vérifier l'API key
$apiKey = $_GET['api_key'] ?? $_POST['api_key'] ?? '';
if ($apiKey !== 'P0rt@ge2025!') {
    http_response_code(401);
    echo json_encode(['success' => false, 'message' => 'Invalid API key']);
    exit;
}

// Charger le worker
require_once __DIR__ . '/vendor/autoload.php';

use Firebase\JWT\JWT;

// Configuration Firebase (même que email_worker.php)
define('FIREBASE_DATABASE_URL', 'https://sunlog-portage-default-rtdb.firebaseio.com/');
define('FIREBASE_CLIENT_EMAIL', 'firebase-adminsdk-fbsvc@sunlog-portage.iam.gserviceaccount.com');
define('FIREBASE_PRIVATE_KEY', "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQC6vz74cKrAt4Rb\nXFTD68WDkLmXa0aUl3Bu1wahI88kXG7LUXWPRFG+Wl3ckvjAZmzUxwP3XzfG4ymP\noRnF/nnzfrXIj8V4+hXsNtaotymz1rQVhwncvFtwq0xAjyFU6E4jtIGCMH9Q1/mA\nfyV0djE+rPKtCwCYBl9FUfKrQ43+z0TCZdDTy45jOvTVyelcDxBvJzvEvvmvueIx\nWwjdvBiK/a8gDtkUUccJ5CeHPQbHY3fUWeqdRv/woLJ5WYI1UZ66gS10TRntI3jh\nw0Q7ZQQnAfpBwzMGCK/myFXAO3+LeQSUx1YkM5Ap8esoyPVtkSqu7UtR3T7qCcr+\nU7k+T19DAgMBAAECggEAELvPWDK8Uj1/ijI5VD79uV7QCo3tyqXRSNVSvkC3sIHp\n2aUofBh6nKx7SacPzCnBacWViOaK2HMFh92/MfsuEVAS2PBtGPyL11lIneCfx4If\nK+ioTRPBu9RVpllM+s9AJTno+vH+jo9zx3xdLlTi78NOkYvxVy4G/m6r6IXKpQDl\nJetTHl+axMR8JxEEJtBkAq3BnCfaYyhzn2Etc2plECm4uu0mCYTsoc60mcMCjk+N\n95xyf7dVZFOYQgXWO2mI7PCC6NWP6Nc48AVTBsjIKxQBzZNt+5Ya9J4F4GxgALqB\nbAoVolUbobJtry3Zuuwm40++aVQcRB7DOGntiO89yQKBgQD2/ravir2kTDanSyvq\nEiJnkYiayv9qeTNvVIDUGnm6B31+bhdV8KnbrxKt99aVFVW2IE7j8jiZmxKH+Qyj\ndeWzaE99tkyEN4caGcshP8g0y5OHWXdgZTNtEt4MvMrhbac17UGtvgIBTzAFI3zV\nyCBFCswAjGRWMVhWrAIqf3bJiwKBgQDBjjfsWtSggq41zYZs+ehaAL51/yfJ2Fl4\nYnOuxokT95OYARJYaSqrhkQKkuH+o7qGhL+VYnWZ/CWKAiNQmhKPg+ooLLU+1TAu\nmal+JyYFZZS6jIXSGryxzlB9QxMiuNBtcKNhdIZvaSEtHcBj4RTWO4tubWRDfm4L\nc2vH8g5IKQKBgQCHz98b/ynv4YhbzNXEy1vnnvqCQwTWwvYpTUnZVwV/6QZ0Moza\nUI7VoRqgVhrDtwt+LZ2zcUj2DXLPGX59kyJO2Bh9g3Pnb7D2BSDQk4W+ogHo9qTR\neFQisbEvR9A2zFiZKnBm3Ie1uJkq+ix2UKiNzjYGRywUyOVOIx69x4DFqQKBgQCY\n+SHRt2fdA+tTsn/PmSO+HmBpOaPkrwznTEhJlbe5BC6uMAqjvVpv/cnA4Z2jdxtw\nPXJ9SjfP36x7in0Gsv6AVq212r/UTQGrkt6WSbKPCV2monERQPhpPrn2hhCVnKN+\nG0vFNicZ3mjOE3l+duHU/3KPb/2SKlYmzq4cdH49IQKBgFtF+o6WBA1fzavjUpoX\nCttCvbRSpLqQ/QEL4BmEJOgZ0GJFZF26oR48Mb+Eoam2U32wXYpZg0T7SFb43zzA\nVyLPmbuMasxP4F3PcSgN2YAgdAUh71WJ4WWy/cSRncbqKMM33/V4Is3b/9LlHcJk\nvfqjW7TlA4W1G20z+gGOM+bE\n-----END PRIVATE KEY-----\n");
define('SEND_MAIL_ENDPOINT', 'http://my.sunlog-portage.fr/api/send_mail.php');
define('SEND_MAIL_API_KEY', 'P0rt@ge2025!');
define('MAX_ATTEMPTS', 3);

// Fonctions simplifiées (copié de email_worker.php)
function get_firebase_token() {
    $now = time();
    $payload = [
        'iss' => FIREBASE_CLIENT_EMAIL,
        'sub' => FIREBASE_CLIENT_EMAIL,
        'aud' => 'https://oauth2.googleapis.com/token',
        'iat' => $now,
        'exp' => $now + 3600,
        'scope' => 'https://www.googleapis.com/auth/firebase.database'
    ];
    
    $jwt = JWT::encode($payload, FIREBASE_PRIVATE_KEY, 'RS256');
    
    $ch = curl_init('https://oauth2.googleapis.com/token');
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query([
        'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion' => $jwt
    ]));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    
    $response = curl_exec($ch);
    curl_close($ch);
    
    $data = json_decode($response, true);
    return $data['access_token'] ?? null;
}

function get_pending_emails($token) {
    $url = FIREBASE_DATABASE_URL . '/email_queue.json?access_token=' . $token . '&orderBy="status"&equalTo="pending"';
    $ch = curl_init($url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    $response = curl_exec($ch);
    curl_close($ch);
    return json_decode($response, true) ?: [];
}

function send_email($to, $subject, $text, $html = null) {
    $data = ['to' => $to, 'subject' => $subject, 'text' => $text, 'api_key' => SEND_MAIL_API_KEY];
    if ($html) $data['html'] = $html;
    
    $ch = curl_init(SEND_MAIL_ENDPOINT);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query($data));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    curl_setopt($ch, CURLOPT_TIMEOUT, 30);
    
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    
    return $httpCode === 200;
}

function update_email_status($token, $emailId, $status) {
    $url = FIREBASE_DATABASE_URL . '/email_queue/' . $emailId . '.json?access_token=' . $token;
    $data = json_encode(['status' => $status, 'processedAt' => date('c')]);
    
    $ch = curl_init($url);
    curl_setopt($ch, CURLOPT_CUSTOMREQUEST, 'PATCH');
    curl_setopt($ch, CURLOPT_POSTFIELDS, $data);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    curl_exec($ch);
    curl_close($ch);
}

// Traiter les emails
$token = get_firebase_token();
if (!$token) {
    echo json_encode(['success' => false, 'message' => 'Failed to get Firebase token']);
    exit;
}

$emails = get_pending_emails($token);
$processed = 0;
$sent = 0;

foreach ($emails as $id => $email) {
    $processed++;
    if (send_email($email['to'], $email['subject'], $email['text'], $email['html'] ?? null)) {
        update_email_status($token, $id, 'sent');
        $sent++;
    }
}

echo json_encode([
    'success' => true,
    'processed' => $processed,
    'sent' => $sent,
    'timestamp' => date('c')
]);
?>
