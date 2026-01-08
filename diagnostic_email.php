<?php
/**
 * Script de diagnostic pour le système d'envoi d'emails
 * Exécutez ce script sur votre serveur pour vérifier la configuration
 */

header('Content-Type: text/html; charset=UTF-8');

echo "<!DOCTYPE html>
<html lang='fr'>
<head>
    <meta charset='UTF-8'>
    <title>Diagnostic Email - Sunlog Portage</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 900px; margin: 20px auto; padding: 20px; background: #f5f5f5; }
        .container { background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #333; border-bottom: 3px solid #4CAF50; padding-bottom: 10px; }
        h2 { color: #555; margin-top: 30px; }
        .check { margin: 10px 0; padding: 10px; border-radius: 5px; }
        .ok { background: #d4edda; color: #155724; border-left: 4px solid #28a745; }
        .warning { background: #fff3cd; color: #856404; border-left: 4px solid #ffc107; }
        .error { background: #f8d7da; color: #721c24; border-left: 4px solid #dc3545; }
        .info { background: #d1ecf1; color: #0c5460; border-left: 4px solid #17a2b8; }
        code { background: #f4f4f4; padding: 2px 6px; border-radius: 3px; font-family: monospace; }
        pre { background: #f4f4f4; padding: 15px; border-radius: 5px; overflow-x: auto; }
        .section { margin: 20px 0; }
    </style>
</head>
<body>
    <div class='container'>
        <h1>🔍 Diagnostic Système Email - Sunlog Portage</h1>
        <p><strong>Date :</strong> " . date('Y-m-d H:i:s') . "</p>
";

// ============================================
// 1. VÉRIFICATION DES FICHIERS
// ============================================
echo "<h2>📁 1. Vérification des fichiers</h2>";

$files = [
    'send_mail.php' => __DIR__ . '/send_mail.php',
    'email_worker.php' => __DIR__ . '/email_worker.php',
    'vendor/autoload.php' => __DIR__ . '/vendor/autoload.php',
    'vendor/firebase/php-jwt' => __DIR__ . '/vendor/firebase/php-jwt',
];

foreach ($files as $name => $path) {
    if (file_exists($path)) {
        echo "<div class='check ok'>✅ <strong>$name</strong> : Présent</div>";
    } else {
        echo "<div class='check error'>❌ <strong>$name</strong> : MANQUANT<br>
              <small>Chemin attendu : $path</small></div>";
    }
}

// ============================================
// 2. VÉRIFICATION PHP
// ============================================
echo "<h2>🐘 2. Configuration PHP</h2>";

echo "<div class='check info'>Version PHP : <strong>" . phpversion() . "</strong></div>";

$required_extensions = ['curl', 'json', 'openssl', 'mbstring'];
foreach ($required_extensions as $ext) {
    if (extension_loaded($ext)) {
        echo "<div class='check ok'>✅ Extension <code>$ext</code> : Activée</div>";
    } else {
        echo "<div class='check error'>❌ Extension <code>$ext</code> : MANQUANTE</div>";
    }
}

// ============================================
// 3. VÉRIFICATION PHPMAILER
// ============================================
echo "<h2>📧 3. PHPMailer</h2>";

if (file_exists(__DIR__ . '/vendor/autoload.php')) {
    require_once __DIR__ . '/vendor/autoload.php';
    
    if (class_exists('PHPMailer\\PHPMailer\\PHPMailer')) {
        echo "<div class='check ok'>✅ PHPMailer : Installé et accessible</div>";
        
        // Vérifier la version
        try {
            $mail = new \PHPMailer\PHPMailer\PHPMailer();
            echo "<div class='check info'>Version PHPMailer détectée</div>";
        } catch (Exception $e) {
            echo "<div class='check warning'>⚠️ PHPMailer présent mais erreur d'instanciation</div>";
        }
    } else {
        echo "<div class='check error'>❌ PHPMailer : Classes non trouvées<br>
              <small>Exécutez : <code>composer require phpmailer/phpmailer</code></small></div>";
    }
} else {
    echo "<div class='check error'>❌ Composer autoload manquant<br>
          <small>Exécutez : <code>composer install</code></small></div>";
}

// ============================================
// 4. CONFIGURATION SMTP (depuis send_mail.php)
// ============================================
echo "<h2>⚙️ 4. Configuration SMTP</h2>";

if (file_exists(__DIR__ . '/send_mail.php')) {
    $content = file_get_contents(__DIR__ . '/send_mail.php');
    
    // Vérifier si les valeurs par défaut sont toujours présentes
    if (strpos($content, 'votre-email@gmail.com') !== false) {
        echo "<div class='check error'>❌ Configuration SMTP : Valeurs par défaut détectées !<br>
              <small>Vous devez modifier <code>send_mail.php</code> avec vos vraies identifiants SMTP</small></div>";
    } else {
        echo "<div class='check ok'>✅ Configuration SMTP : Modifiée (valeurs personnalisées détectées)</div>";
    }
    
    // Extraire les constantes
    preg_match("/define\('SMTP_HOST',\s*'([^']+)'/", $content, $host);
    preg_match("/define\('SMTP_PORT',\s*(\d+)/", $content, $port);
    preg_match("/define\('SMTP_USERNAME',\s*'([^']+)'/", $content, $user);
    
    if (!empty($host[1])) {
        echo "<div class='check info'>🌐 SMTP Host : <code>{$host[1]}</code></div>";
        echo "<div class='check info'>🔌 SMTP Port : <code>{$port[1]}</code></div>";
        echo "<div class='check info'>👤 SMTP User : <code>{$user[1]}</code></div>";
    }
} else {
    echo "<div class='check error'>❌ send_mail.php non trouvé</div>";
}

// ============================================
// 5. TEST CONNEXION SMTP
// ============================================
echo "<h2>🔌 5. Test de connexion SMTP</h2>";

if (!empty($host[1]) && !empty($port[1])) {
    $smtp_host = $host[1];
    $smtp_port = $port[1];
    
    $connection = @fsockopen($smtp_host, $smtp_port, $errno, $errstr, 10);
    
    if ($connection) {
        echo "<div class='check ok'>✅ Connexion au serveur SMTP réussie<br>
              <small>Serveur : {$smtp_host}:{$smtp_port}</small></div>";
        fclose($connection);
    } else {
        echo "<div class='check error'>❌ Impossible de se connecter au serveur SMTP<br>
              <small>Erreur : $errstr ($errno)</small><br>
              <small>Vérifiez que le port {$smtp_port} n'est pas bloqué par le pare-feu</small></div>";
    }
} else {
    echo "<div class='check warning'>⚠️ Configuration SMTP incomplète, test de connexion impossible</div>";
}

// ============================================
// 6. VÉRIFICATION FIREBASE
// ============================================
echo "<h2>🔥 6. Configuration Firebase</h2>";

if (file_exists(__DIR__ . '/email_worker.php')) {
    $worker_content = file_get_contents(__DIR__ . '/email_worker.php');
    
    preg_match("/define\('FIREBASE_DATABASE_URL',\s*'([^']+)'/", $worker_content, $fb_url);
    preg_match("/define\('SEND_MAIL_ENDPOINT',\s*'([^']+)'/", $worker_content, $endpoint);
    preg_match("/define\('SEND_MAIL_API_KEY',\s*'([^']+)'/", $worker_content, $api_key);
    
    if (!empty($fb_url[1])) {
        echo "<div class='check info'>🔥 Firebase URL : <code>{$fb_url[1]}</code></div>";
    }
    
    if (!empty($endpoint[1])) {
        echo "<div class='check info'>📡 Endpoint Email : <code>{$endpoint[1]}</code></div>";
        
        // Vérifier que l'endpoint est accessible
        $current_url = "http://{$_SERVER['HTTP_HOST']}" . dirname($_SERVER['REQUEST_URI']) . "/send_mail.php";
        if ($endpoint[1] === $current_url || strpos($endpoint[1], $_SERVER['HTTP_HOST']) !== false) {
            echo "<div class='check ok'>✅ L'endpoint pointe vers ce serveur</div>";
        } else {
            echo "<div class='check warning'>⚠️ L'endpoint pointe vers un autre serveur<br>
                  <small>Actuel : {$endpoint[1]}<br>Ce serveur : $current_url</small></div>";
        }
    }
    
    if (!empty($api_key[1])) {
        // Ne pas afficher la clé complète pour la sécurité
        $masked_key = substr($api_key[1], 0, 5) . '***';
        echo "<div class='check info'>🔑 API Key : <code>$masked_key</code></div>";
    }
}

// ============================================
// 7. PERMISSIONS
// ============================================
echo "<h2>🔒 7. Permissions des fichiers</h2>";

$log_file = __DIR__ . '/send_mail_errors.log';
$test_write = @file_put_contents($log_file, "[TEST] " . date('Y-m-d H:i:s') . "\n", FILE_APPEND);

if ($test_write !== false) {
    echo "<div class='check ok'>✅ Écriture dans les logs : Autorisée<br>
          <small>Fichier : $log_file</small></div>";
} else {
    echo "<div class='check error'>❌ Écriture dans les logs : REFUSÉE<br>
          <small>Vérifiez les permissions du dossier</small></div>";
}

// ============================================
// 8. RECOMMANDATIONS
// ============================================
echo "<h2>💡 8. Recommandations</h2>";

echo "<div class='section'>";

if (strpos($content, 'votre-email@gmail.com') !== false) {
    echo "<div class='check error'>
        <strong>ACTION REQUISE :</strong> Configurez les identifiants SMTP<br>
        <small>Modifiez le fichier <code>send_mail.php</code> avec vos vraies valeurs</small>
    </div>";
}

echo "<div class='check info'>
    <strong>Pour tester l'envoi d'email :</strong><br>
    1. Accédez à <code>test_email.html</code> dans votre navigateur<br>
    2. Ou utilisez curl :<br>
    <pre>curl -X POST " . "http://{$_SERVER['HTTP_HOST']}" . dirname($_SERVER['REQUEST_URI']) . "/send_mail.php \\
  -d 'api_key=P0rt@ge2025!' \\
  -d 'to=votre-email@test.com' \\
  -d 'subject=Test' \\
  -d 'text=Test'</pre>
</div>";

echo "</div>";

echo "
    </div>
</body>
</html>";
?>
