#!/bin/bash
# Script Bash pour tester l'envoi de messages Telegram
# Usage: ./test_telegram.sh BOT_TOKEN CHAT_ID

BOT_TOKEN="$1"
CHAT_ID="$2"

echo "📱 Test d'envoi de message Telegram"
echo ""

# Vérifier les paramètres
if [ -z "$BOT_TOKEN" ] || [ -z "$CHAT_ID" ]; then
    echo "❌ Paramètres manquants"
    echo ""
    echo "Usage:"
    echo "  ./test_telegram.sh BOT_TOKEN CHAT_ID"
    echo ""
    echo "Exemple:"
    echo "  ./test_telegram.sh '123456:ABC-DEF' '987654321'"
    echo ""
    exit 1
fi

# Message de test
timestamp=$(date '+%Y-%m-%d %H:%M:%S')
message="🧪 **Test AutoMails**

Ceci est un message de test envoyé le $timestamp

✅ Si vous recevez ce message, la configuration Telegram fonctionne correctement !

**Bot Token**: ${BOT_TOKEN:0:10}...
**Chat ID**: $CHAT_ID"

echo "Envoi du message de test..."
echo "Bot Token: ${BOT_TOKEN:0:10}..."
echo "Chat ID: $CHAT_ID"
echo ""

# Envoyer la requête
url="https://api.telegram.org/bot$BOT_TOKEN/sendMessage"

response=$(curl -s -X POST "$url" \
  -H "Content-Type: application/json" \
  -d "{
    \"chat_id\": \"$CHAT_ID\",
    \"text\": $(echo "$message" | jq -Rs .),
    \"parse_mode\": \"Markdown\"
  }")

# Vérifier le résultat
ok=$(echo "$response" | jq -r '.ok')

if [ "$ok" = "true" ]; then
    echo "✅ Message envoyé avec succès!"
    echo ""
    echo "Détails:"
    message_id=$(echo "$response" | jq -r '.result.message_id')
    echo "  Message ID: $message_id"
    date_unix=$(echo "$response" | jq -r '.result.date')
    date_formatted=$(date -d "@$date_unix" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || date -r "$date_unix" '+%Y-%m-%d %H:%M:%S')
    echo "  Date: $date_formatted"
    echo ""
    echo "✅ Configuration Telegram validée!"
else
    echo "❌ Erreur lors de l'envoi"
    echo "Réponse: $response"
    echo ""
    echo "Vérifications:"
    echo "  - Le Bot Token est-il correct?"
    echo "  - Le Chat ID est-il correct?"
    echo "  - Avez-vous envoyé au moins un message au bot?"
    exit 1
fi
