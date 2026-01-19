# Guide de Configuration Automails avec n8n

Ce guide vous accompagne pas à pas pour configurer votre système de résumé quotidien d'emails avec n8n auto-hébergé.

## 📋 Prérequis

- n8n installé et fonctionnel en local
- Compte Gmail actif
- Compte Telegram
- Compte Anthropic (pour Claude API)

---

## 🔐 Étape 1: Configuration des APIs et Bots (30-60 min)

### 1.1 Créer le Bot Telegram

1. Ouvrir Telegram et chercher **@BotFather**
2. Envoyer la commande `/newbot`
3. Choisir un nom pour le bot (ex: "AutoMails Alert Bot")
4. Choisir un username (ex: "automails_alert_bot")
5. **Sauvegarder le token** fourni (format: `123456789:ABCdefGHIjklMNOpqrsTUVwxyz`)

**Récupérer votre Chat ID**:
1. Envoyer un message à votre bot
2. Chercher **@userinfobot** sur Telegram
3. Envoyer `/start` à ce bot
4. **Sauvegarder votre Chat ID** (ex: `123456789`)

**Credentials à noter**:
```
TELEGRAM_BOT_TOKEN=123456789:ABCdefGHIjklMNOpqrsTUVwxyz
TELEGRAM_CHAT_ID=123456789
```

---

### 1.2 Configurer Gmail API

1. Aller sur [Google Cloud Console](https://console.cloud.google.com)
2. Créer un nouveau projet "AutoMails"
3. Activer **Gmail API**:
   - Menu → APIs & Services → Library
   - Chercher "Gmail API"
   - Cliquer "Enable"
4. Créer des credentials OAuth 2.0:
   - APIs & Services → Credentials
   - Cliquer "Create Credentials" → "OAuth client ID"
   - Type: "Desktop app"
   - Nom: "n8n-automails"
   - Télécharger le fichier JSON
5. **Sauvegarder le fichier JSON** dans un endroit sûr

**Scopes requis**:
- `https://www.googleapis.com/auth/gmail.readonly`

---

### 1.3 Obtenir une Clé API Anthropic (Claude)

1. Aller sur [console.anthropic.com](https://console.anthropic.com)
2. Se connecter ou créer un compte
3. Aller dans "API Keys"
4. Cliquer "Create Key"
5. Nommer la clé "automails-n8n"
6. **Sauvegarder la clé** (commence par `sk-ant-...`)

**Credential à noter**:
```
ANTHROPIC_API_KEY=sk-ant-api03-...
```

**Modèle recommandé**: `claude-3-5-haiku-20241022`
- Rapide
- Économique (~0.25$/M tokens input, 1.25$/M output)
- Excellent en français

---

## 🗄️ Étape 2: Créer la Base de Données SQLite (5 min)

Pour éviter les doublons, nous allons créer une petite base de données locale.

### Localisation

Le fichier sera créé dans le dossier de données n8n:
- **Windows**: `%USERPROFILE%\.n8n\`
- **Linux/Mac**: `~/.n8n/`

### Création de la base

Ouvrir un terminal et exécuter:

**Windows (PowerShell)**:
```powershell
sqlite3 "$env:USERPROFILE\.n8n\automails_processed.db" "CREATE TABLE IF NOT EXISTS processed_emails(gmail_id TEXT PRIMARY KEY, processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);"
```

**Linux/Mac**:
```bash
sqlite3 ~/.n8n/automails_processed.db "CREATE TABLE IF NOT EXISTS processed_emails(gmail_id TEXT PRIMARY KEY, processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);"
```

**Alternative**: Le script `scripts/reset_db.sh` peut aussi créer la base (voir section Scripts).

---

## ⚙️ Étape 3: Configuration des Credentials dans n8n (15-30 min)

### 3.1 Credential Gmail OAuth2

1. Dans n8n, aller à **Settings** → **Credentials**
2. Cliquer **Add Credential**
3. Chercher "Gmail OAuth2 API"
4. Remplir:
   - **Credential Name**: "Gmail AutoMails"
   - Uploader le fichier JSON téléchargé depuis Google Cloud Console
   - OU copier/coller Client ID et Client Secret
5. Cliquer **Connect my account**
6. Autoriser l'accès dans la fenêtre Google
7. **Tester** la connexion
8. Sauvegarder

---

### 3.2 Credential Anthropic API

n8n n'a pas de credential Anthropic natif, nous utiliserons **HTTP Request** avec authentification:

1. **Add Credential** → Chercher "HTTP Request (Generic Auth)"
2. Remplir:
   - **Credential Name**: "Anthropic Claude API"
   - **Authentication**: Generic Credential Type → Header Auth
   - **Header Name**: `x-api-key`
   - **Header Value**: Votre clé API Anthropic (commence par `sk-ant-...`)
3. Sauvegarder

**Note**: Cette credential sera utilisée dans le nœud HTTP Request pour appeler l'API Claude.

---

### 3.3 Credential Telegram Bot

1. **Add Credential** → Chercher "Telegram Bot"
2. Remplir:
   - **Credential Name**: "Telegram AutoMails Bot"
   - **Access Token**: Votre token Telegram (fourni par @BotFather)
3. Tester en envoyant un message test
4. Sauvegarder

---

### 3.4 Credential SQLite (si nécessaire)

Si n8n nécessite une credential pour SQLite:

1. **Add Credential** → Chercher "SQLite"
2. Remplir:
   - **Database File Path**:
     - Windows: `C:\Users\VOTRE_NOM\.n8n\automails_processed.db`
     - Linux/Mac: `/home/VOTRE_NOM/.n8n/automails_processed.db`
3. Sauvegarder

---

## 🔧 Étape 4: Importer le Workflow n8n

### Option A: Import manuel du fichier JSON

1. Dans n8n, cliquer sur **Menu** (3 lignes en haut à gauche)
2. Sélectionner **Import from File**
3. Choisir le fichier `workflows/automails-daily-report.json`
4. Le workflow apparaît dans l'éditeur

### Option B: Créer le workflow manuellement

Si vous préférez créer le workflow vous-même, suivez le guide détaillé dans la section **Architecture du Workflow** ci-dessous.

---

## 🏗️ Architecture du Workflow n8n

Le workflow suit cette structure:

```
[Schedule Trigger - Cron: 0 9 * * *]
    ↓
[Gmail - Fetch unread emails]
    ↓
[SQLite - Check processed IDs]
    ↓
[Function - Filter new emails]
    ↓
[Loop - For each email]
    ↓
[HTTP Request - Claude API classify]
    ↓
[Function - Aggregate by urgency]
    ↓
[Function - Format Telegram message]
    ↓
[Telegram - Send message]
    ↓
[SQLite - Insert processed IDs]
```

### Détail des nœuds principaux

#### 1. Schedule Trigger
- **Type**: Schedule Trigger
- **Mode**: Cron
- **Expression**: `0 9 * * *` (tous les jours à 9h)
- **Timezone**: Europe/Paris (ajuster selon votre fuseau)

#### 2. Gmail Node
- **Resource**: Message
- **Operation**: Get Many
- **Filters**:
  - Simple: `is:unread in:inbox newer_than:1d`
- **Format**: Full
- **Max Results**: 100
- **Credential**: Gmail AutoMails

#### 3. SQLite Check Processed
- **Operation**: Execute Query
- **Query**:
```sql
SELECT gmail_id FROM processed_emails
WHERE gmail_id IN ({{ $json.emailIds }})
```

#### 4. HTTP Request - Claude Classification
- **Method**: POST
- **URL**: `https://api.anthropic.com/v1/messages`
- **Authentication**: Predefined Credential → Anthropic Claude API
- **Headers**:
  - `anthropic-version`: `2023-06-01`
  - `Content-Type`: `application/json`
- **Body JSON**: Voir `PROMPT_CLASSIFICATION.md`

#### 5. Telegram Send
- **Resource**: Message
- **Operation**: Send Message
- **Chat ID**: Votre Chat ID Telegram
- **Text**: `{{ $json.formattedMessage }}`
- **Parse Mode**: Markdown

---

## 🧪 Étape 5: Test du Workflow (30-60 min)

### Test 1: Exécution manuelle

1. Dans l'éditeur de workflow n8n
2. Cliquer sur **Execute Workflow** en bas
3. Observer l'exécution nœud par nœud
4. Vérifier les données transitées entre chaque nœud

**Points de contrôle**:
- ✅ Gmail récupère des emails
- ✅ SQLite se connecte correctement
- ✅ Claude répond avec du JSON valide
- ✅ Le message Telegram est bien formaté
- ✅ Le message arrive sur Telegram

### Test 2: Test avec des vrais emails

1. Laisser quelques emails non lus dans votre inbox Gmail
2. Exécuter le workflow manuellement
3. Vérifier sur Telegram que le résumé est correct
4. Valider que la classification fait sens

### Test 3: Test du scheduling

1. **Modifier temporairement** le cron pour un test rapide:
   - Par exemple: exécution dans 5 minutes
   - Expression cron: calculer l'heure actuelle + 5 min
2. Activer le workflow
3. Attendre et vérifier la réception du message
4. **Remettre** le cron à `0 9 * * *`

---

## 🚀 Étape 6: Activation en Production (5 min)

1. **Vérifier** que tous les tests sont OK
2. **S'assurer** que le cron est bien à `0 9 * * *`
3. Dans l'éditeur de workflow, cliquer sur **Active** (en haut à droite)
4. Le workflow devient vert et le toggle passe à "ON"

**Le workflow s'exécutera maintenant automatiquement tous les jours à 9h.**

---

## 📊 Monitoring et Maintenance

### Vérifier les exécutions

1. Dans n8n, aller à **Executions** (menu de gauche)
2. Voir l'historique de toutes les exécutions
3. Cliquer sur une exécution pour voir les détails
4. En cas d'erreur, voir les logs détaillés

### Logs n8n

Les logs de n8n se trouvent généralement dans:
- **Docker**: `docker logs n8n`
- **npm**: Console où n8n a été lancé

### Vider la base de données (si nécessaire)

Utiliser le script:
```bash
./scripts/reset_db.sh
```

Ou manuellement:
```bash
sqlite3 ~/.n8n/automails_processed.db "DELETE FROM processed_emails;"
```

---

## 🛠️ Troubleshooting

### Problème: Gmail ne retourne aucun email

**Solutions**:
- Vérifier que vous avez des emails non lus dans l'inbox
- Vérifier les scopes OAuth (doit avoir `gmail.readonly`)
- Re-authentifier la credential Gmail dans n8n

### Problème: Claude API retourne une erreur 401

**Solutions**:
- Vérifier que la clé API est correcte dans la credential
- Vérifier que le header `x-api-key` est bien configuré
- Vérifier que vous avez du crédit sur votre compte Anthropic

### Problème: Message Telegram non reçu

**Solutions**:
- Vérifier le Chat ID (doit être un nombre, pas un username)
- Vérifier le token du bot
- Tester l'envoi d'un message simple avec le script `test_telegram.sh`

### Problème: Doublons d'emails dans les rapports

**Solutions**:
- Vérifier que la base SQLite existe et contient des données
- Vérifier que le nœud SQLite "Insert" s'exécute bien
- Utiliser le script `reset_db.sh` et re-tester

### Problème: Workflow ne se déclenche pas à 9h

**Solutions**:
- Vérifier que le workflow est bien **Active** (toggle ON)
- Vérifier l'expression cron: `0 9 * * *`
- Vérifier le fuseau horaire du trigger
- Redémarrer n8n si nécessaire

---

## 💰 Estimation des Coûts

### APIs

**Claude API (Anthropic)**:
- ~50 emails/jour × ~500 tokens/email = 25k tokens/jour
- Input: 25k × 0.25$/M = ~0.006$/jour
- Output: 25k × 1.25$/M = ~0.031$/jour
- **Total**: ~1$/mois

**Gmail API**: Gratuit (dans les limites gratuites)

**Telegram Bot API**: Gratuit

### Hébergement

**n8n auto-hébergé**:
- Gratuit si sur votre machine locale
- Si VPS: ~5-10€/mois

**Total estimé**: **1-2€/mois** (uniquement API Claude)

---

## 📝 Checklist de Setup Complet

- [ ] Bot Telegram créé (token + chat ID)
- [ ] Gmail API configurée (OAuth credentials)
- [ ] Clé API Anthropic obtenue
- [ ] Base SQLite créée
- [ ] Credential Gmail configurée dans n8n
- [ ] Credential Anthropic configurée dans n8n
- [ ] Credential Telegram configurée dans n8n
- [ ] Workflow importé ou créé
- [ ] Test manuel réussi
- [ ] Test avec vrais emails réussi
- [ ] Test scheduling réussi
- [ ] Workflow activé en production
- [ ] Premier rapport reçu le lendemain à 9h ✅

---

## 🔄 Évolutions Futures

### V1 - Améliorations Production

- Statistiques dans le rapport (% par catégorie)
- Déduplication des threads Gmail
- Règles spam avancées
- Gestion d'erreurs améliorée

### V2 - Apprentissage

- Feedback utilisateur via boutons Telegram
- VIP scoring basé sur historique
- Prompt adaptatif
- Dashboard analytics

**Pour ces évolutions, voir le fichier `PRD.md` section 6.**

---

## 📞 Support

En cas de problème:
1. Consulter la section **Troubleshooting** ci-dessus
2. Vérifier les logs d'exécution dans n8n
3. Consulter la documentation officielle:
   - [n8n Docs](https://docs.n8n.io)
   - [Gmail API Docs](https://developers.google.com/gmail/api)
   - [Anthropic API Docs](https://docs.anthropic.com)
   - [Telegram Bot API Docs](https://core.telegram.org/bots/api)

---

**Bon courage pour votre setup ! 🚀**
