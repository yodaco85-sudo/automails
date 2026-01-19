# Scripts Utilitaires AutoMails

Ce dossier contient des scripts pour faciliter la gestion du projet AutoMails.

## 📜 Scripts Disponibles

### 1. reset_db - Réinitialiser la base de données

Vide ou crée la base de données SQLite qui stocke les IDs des emails déjà traités.

**Windows (PowerShell)**:
```powershell
.\reset_db.ps1
```

**Linux/Mac (Bash)**:
```bash
./reset_db.sh
```

**Fonctionnalités**:
- Crée la base de données si elle n'existe pas
- Vide toutes les données avec confirmation
- Affiche le nombre d'emails enregistrés
- Optimise la base avec VACUUM

**Quand l'utiliser**:
- Première installation
- Pour forcer le retraitement de tous les emails
- Pour nettoyer les données de test
- Si vous rencontrez des problèmes de doublons

---

### 2. test_telegram - Tester l'envoi Telegram

Envoie un message de test à votre bot Telegram pour valider la configuration.

**Windows (PowerShell)**:
```powershell
.\test_telegram.ps1 -BotToken "VOTRE_TOKEN" -ChatId "VOTRE_CHAT_ID"
```

**Linux/Mac (Bash)**:
```bash
./test_telegram.sh "VOTRE_TOKEN" "VOTRE_CHAT_ID"
```

**Exemple**:
```bash
./test_telegram.sh "123456789:ABCdefGHIjklMNOpqrsTUVwxyz" "987654321"
```

**Fonctionnalités**:
- Envoie un message de test formaté
- Affiche les détails de la réponse (Message ID, date)
- Valide la configuration du bot et du chat ID

**Quand l'utiliser**:
- Première configuration du bot Telegram
- Pour vérifier que les credentials sont correctes
- Avant d'activer le workflow en production
- En cas de problème d'envoi de messages

---

### 3. backup_workflow - Sauvegarder le workflow n8n

Aide à créer des backups du workflow n8n.

**Windows (PowerShell)**:
```powershell
.\backup_workflow.ps1
```

**Linux/Mac (Bash)**:
```bash
./backup_workflow.sh
```

**Fonctionnalités**:
- Crée un dossier `backups/` si nécessaire
- Guide l'utilisateur pour exporter depuis n8n
- Détecte automatiquement le fichier dans les Téléchargements
- Nomme le backup avec timestamp

**Quand l'utiliser**:
- Avant de modifier le workflow
- Après avoir terminé une version stable
- Régulièrement (recommandé: hebdomadaire)
- Avant une mise à jour de n8n

---

## 🛠️ Prérequis

### Windows (PowerShell)

Les scripts PowerShell (.ps1) nécessitent:
- PowerShell 5.1 ou supérieur (inclus dans Windows 10/11)
- SQLite pour Windows (reset_db.ps1)
  - Télécharger depuis: https://www.sqlite.org/download.html
  - Extraire `sqlite3.exe` dans un dossier du PATH

**Exécution des scripts PowerShell**:

Si vous rencontrez une erreur de politique d'exécution:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Linux/Mac (Bash)

Les scripts bash (.sh) nécessitent:
- Bash (préinstallé)
- SQLite (reset_db.sh)
  - Ubuntu/Debian: `sudo apt install sqlite3`
  - Mac: `brew install sqlite3`
- curl (test_telegram.sh, préinstallé)
- jq (test_telegram.sh)
  - Ubuntu/Debian: `sudo apt install jq`
  - Mac: `brew install jq`

**Rendre les scripts exécutables**:
```bash
chmod +x *.sh
```

---

## 📂 Structure des Données

### Base de données SQLite

**Localisation**:
- Windows: `%USERPROFILE%\.n8n\automails_processed.db`
- Linux/Mac: `~/.n8n/automails_processed.db`

**Schéma**:
```sql
CREATE TABLE processed_emails (
    gmail_id TEXT PRIMARY KEY,
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**Exemple de données**:
```
gmail_id              | processed_at
---------------------|-------------------
18d4f2a3b5c6e7f8     | 2026-01-18 09:15:23
18d4f2a3b5c6e7f9     | 2026-01-18 09:15:24
```

### Backups

**Localisation**: `./backups/`

**Format**: `automails-daily-report_YYYYMMDD_HHMMSS.json`

**Exemple**:
```
backups/
├── automails-daily-report_20260118_093045.json
├── automails-daily-report_20260115_142130.json
└── automails-daily-report_20260110_101520.json
```

---

## 🔍 Exemples d'Utilisation

### Scénario 1: Premier Setup

```bash
# 1. Créer la base de données
./reset_db.sh

# 2. Tester Telegram
./test_telegram.sh "YOUR_TOKEN" "YOUR_CHAT_ID"

# 3. Configurer n8n puis créer un backup
./backup_workflow.sh
```

### Scénario 2: Debugging - Emails en Double

```bash
# Vérifier combien d'emails sont enregistrés
sqlite3 ~/.n8n/automails_processed.db "SELECT COUNT(*) FROM processed_emails;"

# Si nécessaire, vider la base pour retraiter
./reset_db.sh

# Réexécuter le workflow manuellement dans n8n
```

### Scénario 3: Changement de Bot Telegram

```powershell
# 1. Tester le nouveau bot
.\test_telegram.ps1 -BotToken "NEW_TOKEN" -ChatId "NEW_CHAT_ID"

# 2. Si OK, mettre à jour la credential dans n8n

# 3. Créer un backup avant modification
.\backup_workflow.ps1
```

---

## 🐛 Dépannage

### reset_db

**Erreur: "SQLite n'est pas installé"**
- Windows: Télécharger et installer SQLite
- Linux: `sudo apt install sqlite3`
- Mac: `brew install sqlite3`

**Erreur: "Permission denied"**
- Linux/Mac: Vérifier les permissions avec `chmod +x reset_db.sh`
- Vérifier que vous avez accès au dossier `~/.n8n/`

### test_telegram

**Erreur: "Bot Token incorrect"**
- Vérifier le token dans @BotFather
- Format attendu: `123456789:ABCdefGHIjklMNOpqrsTUVwxyz`

**Erreur: "Chat ID incorrect"**
- Envoyer un message au bot
- Utiliser @userinfobot pour obtenir votre Chat ID
- Chat ID est un nombre, pas un @username

**Erreur: "jq not found" (Linux/Mac)**
- Installer jq: `sudo apt install jq` ou `brew install jq`

### backup_workflow

**Erreur: "Fichier non trouvé"**
- Exporter manuellement depuis n8n
- Vérifier le dossier Téléchargements
- Déplacer le fichier dans `./backups/` manuellement si nécessaire

---

## 💡 Bonnes Pratiques

1. **Backup régulier**:
   - Créer un backup avant toute modification
   - Garder au moins 3 versions de backup
   - Nettoyer les vieux backups (> 1 mois)

2. **Base de données**:
   - Ne pas supprimer manuellement le fichier `.db`
   - Utiliser toujours le script `reset_db`
   - Faire un backup avant de vider

3. **Tests**:
   - Tester Telegram après chaque changement de credentials
   - Tester avec le workflow manuel avant d'activer le cron
   - Vérifier les logs n8n après chaque exécution

---

## 📝 Notes

- Les scripts sont conçus pour être idempotents (exécutables plusieurs fois sans problème)
- Les scripts PowerShell et Bash font la même chose, choisissez selon votre OS
- Tous les scripts incluent des messages de confirmation pour les actions destructives
- Les chemins sont relatifs au dossier du projet

---

**Dernière mise à jour**: 2026-01-18
