# 🚀 Quick Start - AutoMails en 30 minutes

Ce guide vous permet de démarrer rapidement avec AutoMails. Pour plus de détails, consultez [AUTOMAILS_SETUP.md](AUTOMAILS_SETUP.md).

---

## ⏱️ Checklist Rapide

Suivez ces étapes dans l'ordre:

### ☑️ Étape 1: Créer le Bot Telegram (5 min)

1. Ouvrir Telegram → chercher **@BotFather**
2. Envoyer `/newbot`
3. Nommer le bot: "AutoMails Alert Bot"
4. Noter le **token** (ex: `123456789:ABCdefGHI...`)

**Récupérer votre Chat ID**:
1. Chercher **@userinfobot**
2. Envoyer `/start`
3. Noter votre **Chat ID** (ex: `987654321`)

✅ **Sauvegarder**: Token + Chat ID quelque part

---

### ☑️ Étape 2: Configurer Gmail API (10 min)

1. Aller sur [Google Cloud Console](https://console.cloud.google.com)
2. Créer un projet "AutoMails"
3. Activer **Gmail API** (dans Library)
4. Créer credentials OAuth 2.0 (Type: Desktop app)
5. Télécharger le fichier JSON

✅ **Sauvegarder**: Le fichier JSON

---

### ☑️ Étape 3: Obtenir Clé Claude API (5 min)

1. Aller sur [console.anthropic.com](https://console.anthropic.com)
2. Se connecter
3. Créer une clé API (Settings → API Keys)
4. Noter la clé (commence par `sk-ant-...`)

✅ **Sauvegarder**: Clé API Claude

---

### ☑️ Étape 4: Créer la Base de Données (2 min)

**Windows (PowerShell)**:
```powershell
cd scripts
.\reset_db.ps1
```

**Linux/Mac**:
```bash
cd scripts
./reset_db.sh
```

✅ **Vérifier**: Message "Base de données créée avec succès"

---

### ☑️ Étape 5: Tester Telegram (2 min)

**Windows**:
```powershell
cd scripts
.\test_telegram.ps1 -BotToken "VOTRE_TOKEN" -ChatId "VOTRE_CHAT_ID"
```

**Linux/Mac**:
```bash
cd scripts
./test_telegram.sh "VOTRE_TOKEN" "VOTRE_CHAT_ID"
```

✅ **Vérifier**: Réception du message test sur Telegram

---

### ☑️ Étape 6: Configurer n8n Credentials (5 min)

Dans n8n:

**1. Gmail OAuth2**:
- Credentials → Add → Gmail OAuth2 API
- Uploader le fichier JSON
- Tester la connexion

**2. Anthropic API**:
- Credentials → Add → HTTP Request (Header Auth)
- Header Name: `x-api-key`
- Value: Votre clé Claude

**3. Telegram Bot**:
- Credentials → Add → Telegram Bot
- Token: Votre bot token

✅ **Vérifier**: Toutes les credentials sont vertes (testées OK)

---

### ☑️ Étape 7: Créer le Workflow (15 min)

**Option A - Import** (si disponible):
1. Menu n8n → Import from File
2. Sélectionner `workflows/automails-daily-report.json`
3. Configurer les credentials dans chaque nœud

**Option B - Manuel**:
Suivre le guide complet: [workflows/WORKFLOW_GUIDE.md](workflows/WORKFLOW_GUIDE.md)

Les 11 nœuds à créer:
1. Schedule Trigger (cron: `0 9 * * *`)
2. Gmail - Get Messages
3. SQLite - Check Processed
4. Function - Filter New
5. Split In Batches
6. HTTP Request - Claude
7. Function - Parse Classification
8. Function - Aggregate
9. Function - Format Message
10. Telegram - Send
11. SQLite - Insert Processed

✅ **Vérifier**: Tous les nœuds sont connectés

---

### ☑️ Étape 8: Tester le Workflow (3 min)

1. Dans n8n, cliquer **Execute Workflow**
2. Observer l'exécution
3. Vérifier la réception sur Telegram

✅ **Vérifier**: Message reçu avec le bon format

---

### ☑️ Étape 9: Activer (1 min)

1. Cliquer sur **Active** en haut à droite
2. Le workflow devient vert

✅ **C'est fait !** Le workflow s'exécutera à 9h chaque jour

---

## 🎉 Félicitations !

Vous recevrez votre premier résumé quotidien demain matin à 9h.

### Prochaines Étapes

1. **Personnaliser**: Modifier l'heure, les catégories, le message
2. **Optimiser**: Ajuster le prompt pour votre contexte
3. **Améliorer**: Passer à la V1 (voir PRD.md)

### Ressources

- **Guide complet**: [AUTOMAILS_SETUP.md](AUTOMAILS_SETUP.md)
- **Troubleshooting**: Section dans AUTOMAILS_SETUP.md
- **Personnalisation**: [PROMPT_CLASSIFICATION.md](PROMPT_CLASSIFICATION.md)

---

## ❓ Problèmes ?

### Gmail ne retourne aucun email

→ Vérifier que vous avez des emails non lus dans l'inbox

### Message Telegram non reçu

→ Vérifier le Chat ID (doit être un nombre)
→ Re-tester avec `scripts/test_telegram`

### Erreur Claude API

→ Vérifier la clé API
→ Vérifier le header `x-api-key`

### Emails en double

→ Exécuter `scripts/reset_db` et re-tester

---

**Besoin d'aide ?** Consultez [AUTOMAILS_SETUP.md](AUTOMAILS_SETUP.md) pour plus de détails.

**Bon courage ! 🚀**
