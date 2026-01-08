# Script de nettoyage du serveur FTP
# Ce script supprime tous les fichiers SAUF le dossier /api/

$ftpServer = "ftp://home219245573.1and1-data.host"
$username = "acc629134696"
$password = Read-Host "Entrez le mot de passe FTP" -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
$plainPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)

Write-Host "🔍 Connexion au serveur FTP..." -ForegroundColor Yellow

# Liste des fichiers à supprimer (à la racine)
$filesToDelete = @(
    "index.html",
    "main.dart.js",
    "flutter.js",
    "flutter_bootstrap.js",
    "flutter_service_worker.js",
    "manifest.json",
    "version.json",
    "favicon.png",
    ".last_build_id"
)

# Liste des dossiers à supprimer (à la racine)
$foldersToDelete = @(
    "assets",
    "canvaskit",
    "icons"
)

Write-Host "`n🗑️  Suppression des fichiers..." -ForegroundColor Cyan

foreach ($file in $filesToDelete) {
    try {
        $uri = "$ftpServer/$file"
        $request = [System.Net.FtpWebRequest]::Create($uri)
        $request.Credentials = New-Object System.Net.NetworkCredential($username, $plainPassword)
        $request.Method = [System.Net.WebRequestMethods+Ftp]::DeleteFile
        $response = $request.GetResponse()
        Write-Host "  ✓ Supprimé: $file" -ForegroundColor Green
        $response.Close()
    }
    catch {
        Write-Host "  ⚠ Fichier non trouvé ou déjà supprimé: $file" -ForegroundColor DarkGray
    }
}

Write-Host "`n📁 Suppression des dossiers..." -ForegroundColor Cyan
Write-Host "  ⚠ Note: Les dossiers doivent être vides pour être supprimés" -ForegroundColor Yellow

foreach ($folder in $foldersToDelete) {
    Write-Host "  - Dossier: $folder (à supprimer manuellement si nécessaire)" -ForegroundColor DarkGray
}

Write-Host "`n✅ Nettoyage terminé!" -ForegroundColor Green
Write-Host "📝 Le dossier /api/ a été préservé" -ForegroundColor Green
Write-Host "`n💡 Vous pouvez maintenant uploader les nouveaux fichiers depuis build\web\" -ForegroundColor Cyan
