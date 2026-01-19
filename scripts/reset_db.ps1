# Script PowerShell pour réinitialiser la base de données SQLite
# Usage: .\reset_db.ps1

$DB_PATH = "$env:USERPROFILE\.n8n\automails_processed.db"

Write-Host "🗄️  Reset de la base de données AutoMails" -ForegroundColor Cyan
Write-Host ""

# Vérifier si SQLite est installé
$sqliteExists = Get-Command sqlite3 -ErrorAction SilentlyContinue
if (-not $sqliteExists) {
    Write-Host "❌ SQLite n'est pas installé ou n'est pas dans le PATH" -ForegroundColor Red
    Write-Host "Télécharger SQLite depuis: https://www.sqlite.org/download.html" -ForegroundColor Yellow
    exit 1
}

# Vérifier si la base existe
if (-not (Test-Path $DB_PATH)) {
    Write-Host "⚠️  La base de données n'existe pas encore" -ForegroundColor Yellow
    Write-Host "Création de la base..." -ForegroundColor Cyan

    # Créer la base et la table
    sqlite3 $DB_PATH "CREATE TABLE IF NOT EXISTS processed_emails(gmail_id TEXT PRIMARY KEY, processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);"

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Base de données créée avec succès!" -ForegroundColor Green
        Write-Host "Chemin: $DB_PATH" -ForegroundColor Gray
    } else {
        Write-Host "❌ Erreur lors de la création de la base" -ForegroundColor Red
        exit 1
    }
} else {
    # La base existe, demander confirmation avant suppression
    Write-Host "⚠️  La base de données existe déjà: $DB_PATH" -ForegroundColor Yellow
    Write-Host ""

    # Afficher le nombre de lignes avant suppression
    $count = sqlite3 $DB_PATH "SELECT COUNT(*) FROM processed_emails;"
    Write-Host "Nombre d'emails enregistrés: $count" -ForegroundColor Gray
    Write-Host ""

    $confirmation = Read-Host "Voulez-vous SUPPRIMER toutes les données? (yes/no)"

    if ($confirmation -eq "yes") {
        Write-Host "Suppression des données..." -ForegroundColor Cyan
        sqlite3 $DB_PATH "DELETE FROM processed_emails;"

        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Base de données vidée avec succès!" -ForegroundColor Green

            # Vacuum pour réduire la taille du fichier
            Write-Host "Optimisation de la base..." -ForegroundColor Cyan
            sqlite3 $DB_PATH "VACUUM;"

            Write-Host "✅ Terminé!" -ForegroundColor Green
        } else {
            Write-Host "❌ Erreur lors de la suppression" -ForegroundColor Red
            exit 1
        }
    } else {
        Write-Host "❌ Opération annulée" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "📊 État actuel de la base:" -ForegroundColor Cyan
$finalCount = sqlite3 $DB_PATH "SELECT COUNT(*) FROM processed_emails;"
Write-Host "Emails enregistrés: $finalCount" -ForegroundColor Gray
