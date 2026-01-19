# Script PowerShell pour sauvegarder les workflows n8n
# Usage: .\backup_workflow.ps1

$BACKUP_DIR = ".\backups"
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

Write-Host "💾 Backup des workflows n8n AutoMails" -ForegroundColor Cyan
Write-Host ""

# Créer le dossier de backup s'il n'existe pas
if (-not (Test-Path $BACKUP_DIR)) {
    Write-Host "Création du dossier de backup..." -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $BACKUP_DIR | Out-Null
}

Write-Host "⚠️  IMPORTANT: Ce script nécessite que vous exportiez manuellement le workflow depuis n8n" -ForegroundColor Yellow
Write-Host ""
Write-Host "Étapes pour exporter depuis n8n:" -ForegroundColor Cyan
Write-Host "  1. Ouvrir n8n dans votre navigateur" -ForegroundColor Gray
Write-Host "  2. Ouvrir le workflow 'AutoMails Daily Report'" -ForegroundColor Gray
Write-Host "  3. Cliquer sur le menu (3 points) en haut à droite" -ForegroundColor Gray
Write-Host "  4. Sélectionner 'Download'" -ForegroundColor Gray
Write-Host "  5. Sauvegarder le fichier JSON" -ForegroundColor Gray
Write-Host ""

# Demander si l'utilisateur a déjà exporté le fichier
$hasExported = Read-Host "Avez-vous déjà exporté le workflow? (yes/no)"

if ($hasExported -eq "yes") {
    Write-Host ""
    Write-Host "Veuillez déplacer le fichier exporté vers le dossier de backup:" -ForegroundColor Cyan
    Write-Host "  $BACKUP_DIR\automails-daily-report_$timestamp.json" -ForegroundColor Gray
    Write-Host ""

    # Chercher le fichier dans les téléchargements
    $downloadsPath = "$env:USERPROFILE\Downloads"
    $workflowFiles = Get-ChildItem -Path $downloadsPath -Filter "*AutoMails*" -ErrorAction SilentlyContinue |
                     Sort-Object LastWriteTime -Descending |
                     Select-Object -First 1

    if ($workflowFiles) {
        Write-Host "Fichier trouvé dans les Téléchargements:" -ForegroundColor Green
        Write-Host "  $($workflowFiles.FullName)" -ForegroundColor Gray
        Write-Host ""

        $copyFile = Read-Host "Voulez-vous copier ce fichier dans le dossier de backup? (yes/no)"

        if ($copyFile -eq "yes") {
            $destFile = "$BACKUP_DIR\automails-daily-report_$timestamp.json"
            Copy-Item -Path $workflowFiles.FullName -Destination $destFile

            if ($?) {
                Write-Host "✅ Backup créé avec succès!" -ForegroundColor Green
                Write-Host "Fichier: $destFile" -ForegroundColor Gray
            } else {
                Write-Host "❌ Erreur lors de la copie" -ForegroundColor Red
                exit 1
            }
        }
    } else {
        Write-Host "Aucun fichier workflow trouvé dans les Téléchargements" -ForegroundColor Yellow
    }
} else {
    Write-Host "Veuillez d'abord exporter le workflow depuis n8n" -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "📂 Backups disponibles:" -ForegroundColor Cyan
$backups = Get-ChildItem -Path $BACKUP_DIR -Filter "*.json" -ErrorAction SilentlyContinue
if ($backups) {
    foreach ($backup in $backups) {
        $size = "{0:N2} KB" -f ($backup.Length / 1KB)
        Write-Host "  - $($backup.Name) ($size)" -ForegroundColor Gray
    }
} else {
    Write-Host "  Aucun backup trouvé" -ForegroundColor Gray
}

Write-Host ""
Write-Host "💡 Conseil: Créez un backup après chaque modification importante du workflow" -ForegroundColor Yellow
