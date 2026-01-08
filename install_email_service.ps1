# Script d'installation du service Email Worker avec NSSM
# Nécessite des droits administrateur...

# Config
$ServiceName = "SunlogEmailWorker"
$ServiceDisplayName = "Sunlog Email Worker"
$ServiceDescription = "Service de traitement automatique des emails en file d'attente Firebase"
$WorkingDirectory = $PSScriptRoot
$PhpExecutable = "php.exe" 
$ScriptFile = "email_worker.php"
$NssmPath = "nssm.exe"  #

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Installation du service Email Worker" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier les droits admin
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERREUR: Ce script nécessite des droits administrateur!" -ForegroundColor Red
    Write-Host "Veuillez exécuter PowerShell en tant qu'administrateur et réessayer." -ForegroundColor Yellow
    pause
    exit 1
}

# Vérifier PHP dispo
try {
    $phpVersion = & $PhpExecutable --version 2>$null
    Write-Host "PHP détecté: $($phpVersion.Split("`n")[0])" -ForegroundColor Green
} catch {
    Write-Host "PHP introuvable dans le PATH!" -ForegroundColor Red
    Write-Host "  Veuillez installer PHP ou spécifier le chemin complet dans le script." -ForegroundColor Yellow
    pause
    exit 1
}

# Vérifier NSSM est dispo
try {
    $nssmVersion = & $NssmPath --version 2>$null
    Write-Host "NSSM détecté" -ForegroundColor Green
} catch {
    Write-Host "NSSM introuvable!" -ForegroundColor Red
     pause
    exit 1
}

# Vérifier email_worker.php existe
$scriptPath = Join-Path $WorkingDirectory $ScriptFile
if (-not (Test-Path $scriptPath)) {
    Write-Host "Fichier $ScriptFile introuvable" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "email_worker.php trouvé" -ForegroundColor Green
Write-Host ""

# Vérifier si le service existe déjà
$existingService = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if ($existingService) {
    Write-Host "Le service existe déjà. Voulez-vous le réinstaller? (O/N)" -ForegroundColor Yellow
    $response = Read-Host
    if ($response -eq "O" -or $response -eq "o") {
        Write-Host "Arrêt et suppression du service existant..." -ForegroundColor Yellow
        & $NssmPath stop $ServiceName
        Start-Sleep -Seconds 2
        & $NssmPath remove $ServiceName confirm
        Start-Sleep -Seconds 2
        Write-Host "Service existant supprimé" -ForegroundColor Green
    } else {
        Write-Host "Installation annulée." -ForegroundColor Yellow
        pause
        exit 0
    }
}

# Installation du service
Write-Host ""
Write-Host "Installation du service..." -ForegroundColor Cyan

try {
    # Installer le service avec NSSM
    & $NssmPath install $ServiceName $PhpExecutable $ScriptFile
    
    # Config working directory
    & $NssmPath set $ServiceName AppDirectory $WorkingDirectory
    
    # Config nom d'affichage et la description
    & $NssmPath set $ServiceName DisplayName $ServiceDisplayName
    & $NssmPath set $ServiceName Description $ServiceDescription
    
    # Config démarrage automatique
    & $NssmPath set $ServiceName Start SERVICE_AUTO_START
    
    # Config rotation des logs
    $logDirectory = Join-Path $WorkingDirectory "logs"
    if (-not (Test-Path $logDirectory)) {
        New-Item -ItemType Directory -Path $logDirectory | Out-Null
    }
    
    & $NssmPath set $ServiceName AppStdout (Join-Path $logDirectory "email_worker_stdout.log")
    & $NssmPath set $ServiceName AppStderr (Join-Path $logDirectory "email_worker_stderr.log")
    & $NssmPath set $ServiceName AppRotateFiles 1
    & $NssmPath set $ServiceName AppRotateBytes 10485760  # 10 MB
    
    # Délai d'arrêt
    & $NssmPath set $ServiceName AppStopMethodConsole 30000
    & $NssmPath set $ServiceName AppStopMethodWindow 30000
    
    Write-Host "Service installé avec succès!" -ForegroundColor Green
    Write-Host ""
    
    # Démarrer le service
    Write-Host "Démarrage du service..." -ForegroundColor Cyan
    & $NssmPath start $ServiceName
    Start-Sleep -Seconds 3
    
    # Vérifier le statut
    $status = Get-Service -Name $ServiceName
    if ($status.Status -eq "Running") {
        Write-Host "Service démarré avec succès!" -ForegroundColor Green
    } else {
        Write-Host "Le service a été installé mais n'est pas en cours d'exécution." -ForegroundColor Yellow
        Write-Host "Statut: $($status.Status)" -ForegroundColor Yellow
    }
    
} catch {
    Write-Host "Erreur lors de l'installation: $_" -ForegroundColor Red
    pause
    exit 1
}

Write-Host ""
Write-Host "Installation terminée!" -ForegroundColor Green
Write-Host ""
Write-Host "Commandes utiles:" -ForegroundColor Cyan
Write-Host "  - Démarrer  : nssm start $ServiceName" -ForegroundColor White
Write-Host "  - Arrêter   : nssm stop $ServiceName" -ForegroundColor White
Write-Host "  - Redémarrer: nssm restart $ServiceName" -ForegroundColor White
Write-Host "  - Statut    : nssm status $ServiceName" -ForegroundColor White
Write-Host "  - Logs      : Get-Content logs\email_worker_stdout.log -Tail 50" -ForegroundColor White
Write-Host ""
Write-Host "Les logs sont enregistrés dans: $logDirectory" -ForegroundColor Yellow
Write-Host ""

pause
