# Script PowerShell pour tester l'envoi de messages Telegram
# Usage: .\test_telegram.ps1

param(
    [string]$BotToken,
    [string]$ChatId
)

Write-Host "📱 Test d'envoi de message Telegram" -ForegroundColor Cyan
Write-Host ""

# Vérifier les paramètres
if (-not $BotToken -or -not $ChatId) {
    Write-Host "❌ Paramètres manquants" -ForegroundColor Red
    Write-Host ""
    Write-Host "Usage:" -ForegroundColor Yellow
    Write-Host "  .\test_telegram.ps1 -BotToken 'VOTRE_TOKEN' -ChatId 'VOTRE_CHAT_ID'" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Exemple:" -ForegroundColor Yellow
    Write-Host "  .\test_telegram.ps1 -BotToken '123456:ABC-DEF' -ChatId '987654321'" -ForegroundColor Gray
    Write-Host ""
    exit 1
}

# Message de test
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$message = @"
🧪 **Test AutoMails**

Ceci est un message de test envoyé le $timestamp

✅ Si vous recevez ce message, la configuration Telegram fonctionne correctement !

**Bot Token**: ${BotToken:0:10}...
**Chat ID**: $ChatId
"@

Write-Host "Envoi du message de test..." -ForegroundColor Cyan
Write-Host "Bot Token: ${BotToken:0:10}..." -ForegroundColor Gray
Write-Host "Chat ID: $ChatId" -ForegroundColor Gray
Write-Host ""

# Préparer le body JSON
$body = @{
    chat_id = $ChatId
    text = $message
    parse_mode = "Markdown"
} | ConvertTo-Json

# Envoyer la requête
$url = "https://api.telegram.org/bot$BotToken/sendMessage"

try {
    $response = Invoke-RestMethod -Uri $url -Method Post -Body $body -ContentType "application/json"

    if ($response.ok -eq $true) {
        Write-Host "✅ Message envoyé avec succès!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Détails:" -ForegroundColor Cyan
        Write-Host "  Message ID: $($response.result.message_id)" -ForegroundColor Gray
        Write-Host "  Date: $(Get-Date -UnixTimeSeconds $response.result.date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray
        Write-Host ""
        Write-Host "✅ Configuration Telegram validée!" -ForegroundColor Green
    } else {
        Write-Host "❌ Erreur lors de l'envoi" -ForegroundColor Red
        Write-Host "Réponse: $response" -ForegroundColor Gray
    }
}
catch {
    Write-Host "❌ Erreur lors de la requête" -ForegroundColor Red
    Write-Host "Message d'erreur: $_" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Vérifications:" -ForegroundColor Yellow
    Write-Host "  - Le Bot Token est-il correct?" -ForegroundColor Gray
    Write-Host "  - Le Chat ID est-il correct?" -ForegroundColor Gray
    Write-Host "  - Avez-vous envoyé au moins un message au bot?" -ForegroundColor Gray
    exit 1
}
