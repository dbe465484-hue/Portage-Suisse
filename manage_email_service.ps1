# Script de gestion du service Email Worker
# Nécessite des droits administrateur pour certaines opérations

$ServiceName = "SunlogEmailWorker"
$LogDirectory = Join-Path $PSScriptRoot "logs"

function Show-Menu {
    Clear-Host
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "   Gestion du Service Email Worker" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    # Afficher le statut actuel
    $service = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    if ($service) {
        $statusColor = if ($service.Status -eq "Running") { "Green" } else { "Yellow" }
        Write-Host "Statut actuel: " -NoNewline
        Write-Host $service.Status -ForegroundColor $statusColor
    } else {
        Write-Host "Statut actuel: " -NoNewline
        Write-Host "Service non installé" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Host "Actions disponibles:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  1. Démarrer le service" -ForegroundColor White
    Write-Host "  2. Arrêter le service" -ForegroundColor White
    Write-Host "  3. Redémarrer le service" -ForegroundColor White
    Write-Host "  4. Voir le statut détaillé" -ForegroundColor White
    Write-Host "  5. Voir les logs en temps réel" -ForegroundColor White
    Write-Host "  6. Voir les derniers logs (50 lignes)" -ForegroundColor White
    Write-Host "  7. Ouvrir le dossier des logs" -ForegroundColor White
    Write-Host "  0. Quitter" -ForegroundColor White
    Write-Host ""
}

function Start-EmailService {
    Write-Host "Démarrage du service..." -ForegroundColor Cyan
    try {
        Start-Service -Name $ServiceName -ErrorAction Stop
        Start-Sleep -Seconds 2
        $service = Get-Service -Name $ServiceName
        if ($service.Status -eq "Running") {
            Write-Host "Service démarré avec succès!" -ForegroundColor Green
        }
    } catch {
        Write-Host "Erreur: $_" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Appuyez sur une touche pour continuer..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Stop-EmailService {
    Write-Host "Arrêt du service..." -ForegroundColor Cyan
    try {
        Stop-Service -Name $ServiceName -ErrorAction Stop
        Start-Sleep -Seconds 2
        Write-Host "Service arrêté avec succès!" -ForegroundColor Green
    } catch {
        Write-Host "Erreur: $_" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Appuyez sur une touche pour continuer..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Restart-EmailService {
    Write-Host "Redémarrage du service..." -ForegroundColor Cyan
    try {
        Restart-Service -Name $ServiceName -ErrorAction Stop
        Start-Sleep -Seconds 2
        Write-Host "Service redémarré avec succès!" -ForegroundColor Green
    } catch {
        Write-Host "Erreur: $_" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Appuyez sur une touche pour continuer..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Show-ServiceStatus {
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Statut détaillé du service" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    try {
        $service = Get-Service -Name $ServiceName -ErrorAction Stop
        Write-Host "Nom           : $($service.Name)" -ForegroundColor White
        Write-Host "Nom d'affichage: $($service.DisplayName)" -ForegroundColor White
        Write-Host "Statut        : $($service.Status)" -ForegroundColor $(if ($service.Status -eq "Running") { "Green" } else { "Yellow" })
        Write-Host "Type démarrage: $($service.StartType)" -ForegroundColor White
        
        # Informations supplémentaires via WMI
        $wmiService = Get-WmiObject Win32_Service | Where-Object { $_.Name -eq $ServiceName }
        if ($wmiService) {
            Write-Host "ID Processus  : $($wmiService.ProcessId)" -ForegroundColor White
            Write-Host "Chemin : $($wmiService.PathName)" -ForegroundColor White
        }
    } catch {
        Write-Host "Service non trouvé ou erreur d'accès" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Host "Appuyez sur une touche pour continuer..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Show-LiveLogs {
    $logFile = Join-Path $LogDirectory "email_worker_stdout.log"
    
    if (-not (Test-Path $logFile)) {
        Write-Host "Fichier de log introuvable: $logFile" -ForegroundColor Red
        Write-Host ""
        Write-Host "Appuyez sur une touche pour continuer..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        return
    }
    
    Write-Host "Affichage des logs en temps réel..." -ForegroundColor Cyan
    Write-Host "Appuyez sur Ctrl+C pour arrêter" -ForegroundColor Yellow
    Write-Host ""
    
    try {
        Get-Content $logFile -Wait -Tail 20
    } catch {
        Write-Host "Erreur lors de la lecture des logs: $_" -ForegroundColor Red
    }
}

function Show-RecentLogs {
    $logFile = Join-Path $LogDirectory "email_worker_stdout.log"
    
    if (-not (Test-Path $logFile)) {
        Write-Host "Fichier de log introuvable: $logFile" -ForegroundColor Red
        Write-Host ""
        Write-Host "Appuyez sur une touche pour continuer..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        return
    }
    
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "50 dernières lignes du log" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    try {
        Get-Content $logFile -Tail 50
    } catch {
        Write-Host "Erreur lors de la lecture des logs: $_" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Host "Appuyez sur une touche pour continuer..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Open-LogDirectory {
    if (Test-Path $LogDirectory) {
        Start-Process explorer.exe -ArgumentList $LogDirectory
        Write-Host "Dossier des logs ouvert dans l'explorateur" -ForegroundColor Green
    } else {
        Write-Host "Dossier des logs introuvable: $LogDirectory" -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "Appuyez sur une touche pour continuer..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

# Boucle principale
do {
    Show-Menu
    $choice = Read-Host "Choisissez une option"
    
    switch ($choice) {
        "1" { Start-EmailService }
        "2" { Stop-EmailService }
        "3" { Restart-EmailService }
        "4" { Show-ServiceStatus }
        "5" { Show-LiveLogs }
        "6" { Show-RecentLogs }
        "7" { Open-LogDirectory }
        "0" { 
            Write-Host "Au revoir!" -ForegroundColor Cyan
            exit 0
        }
        default { 
            Write-Host "Option invalide!" -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
} while ($true)
