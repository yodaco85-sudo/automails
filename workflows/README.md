# Workflows n8n pour AutoMails

Ce dossier contient les templates de workflows n8n pour le projet AutoMails.

## 📋 Structure

### Template Principal

**Fichier**: `automails-daily-report-template.json`

Ce fichier contient un workflow n8n prêt à l'emploi avec la structure complète pour:
1. Récupérer les emails Gmail non lus
2. Vérifier s'ils ont déjà été traités (SQLite)
3. Classifier chaque email avec Claude AI
4. Agréger les résultats par catégorie
5. Formater un message Telegram
6. Envoyer le résumé quotidien
7. Marquer les emails comme traités

---

## 🚀 Utilisation

### Option 1: Import Direct (Recommandé)

1. Ouvrir n8n dans votre navigateur
2. Cliquer sur **Menu** (3 lignes en haut à gauche)
3. Sélectionner **Import from File**
4. Choisir `automails-daily-report-template.json`
5. Le workflow apparaît dans l'éditeur

### Option 2: Création Manuelle

Si vous préférez comprendre en construisant le workflow vous-même, suivez le guide dans `AUTOMAILS_SETUP.md` section "Architecture du Workflow".

---

## ⚙️ Configuration Post-Import

Après avoir importé le workflow, vous devez configurer les credentials:

### 1. Nœud Schedule Trigger
- Vérifier le fuseau horaire (Europe/Paris par défaut)
- Ajuster l'heure si nécessaire (9h par défaut)

### 2. Nœud Gmail
- **Credential**: Sélectionner "Gmail AutoMails" (créée dans AUTOMAILS_SETUP.md)
- **Filters**: `is:unread in:inbox newer_than:1d`
- **Max Results**: 100

### 3. Nœud SQLite (Check Processed)
- **Database Path**: Vérifier le chemin selon votre OS
  - Windows: `C:\Users\VOTRE_NOM\.n8n\automails_processed.db`
  - Linux/Mac: `~/.n8n/automails_processed.db`

### 4. Nœud HTTP Request (Claude API)
- **Credential**: Sélectionner "Anthropic Claude API"
- **Headers**: Vérifier que `x-api-key` et `anthropic-version` sont présents
- **Body**: Le prompt est déjà configuré (voir PROMPT_CLASSIFICATION.md)

### 5. Nœud Telegram
- **Credential**: Sélectionner "Telegram AutoMails Bot"
- **Chat ID**: Votre Chat ID Telegram
- **Parse Mode**: Markdown

### 6. Nœud SQLite (Insert Processed)
- **Database Path**: Même que le nœud Check Processed

---

## 🧪 Test du Workflow

### Test Rapide (Sans Trigger)

1. Dans l'éditeur de workflow
2. Cliquer sur **Execute Workflow** en bas
3. Observer l'exécution nœud par nœud
4. Vérifier le message reçu sur Telegram

### Test avec Trigger Modifié

1. Modifier temporairement le Schedule Trigger:
   - Au lieu de `0 9 * * *`
   - Mettre l'heure actuelle + 5 minutes
2. Activer le workflow
3. Attendre l'exécution automatique
4. Remettre à `0 9 * * *`

---

## 🏗️ Architecture du Workflow

```
┌─────────────────────────┐
│  Schedule Trigger       │
│  (Cron: 0 9 * * *)      │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  Gmail: Get Messages    │
│  (Unread, 24h, Inbox)   │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  SQLite: Check IDs      │
│  (Already processed?)   │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  Function: Filter New   │
│  (Remove duplicates)    │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  Loop: For Each Email   │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  HTTP: Claude API       │
│  (Classify email)       │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  Function: Aggregate    │
│  (Group by urgency)     │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  Function: Format Msg   │
│  (Create Telegram text) │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  Telegram: Send         │
│  (Daily report)         │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  SQLite: Insert IDs     │
│  (Mark as processed)    │
└─────────────────────────┘
```

---

## 📝 Personnalisation

### Modifier le Prompt de Classification

Le prompt est dans le nœud **HTTP Request (Claude API)**, dans le body JSON.

Pour le modifier:
1. Éditer `PROMPT_CLASSIFICATION.md`
2. Copier la nouvelle version du prompt
3. Coller dans le body du nœud HTTP Request
4. Tester avec quelques emails
5. Ajuster si nécessaire

### Changer l'Heure d'Exécution

Dans le nœud **Schedule Trigger**:
- Format cron: `MINUTE HOUR DAY MONTH WEEKDAY`
- Exemples:
  - `0 9 * * *` - Tous les jours à 9h
  - `0 8 * * 1-5` - Lundi à vendredi à 8h
  - `0 18 * * *` - Tous les jours à 18h

### Modifier le Format du Message

Dans le nœud **Function: Format Message**:
- Éditer le code JavaScript
- Changer les émojis, le layout, les sections
- Respecter la limite Telegram: 4096 caractères

### Filtrer Certains Emails

Dans le nœud **Gmail**:
- Ajouter des filtres Gmail:
  - `-from:newsletter@` (exclure)
  - `is:important` (seulement importants Gmail)
  - `has:attachment` (avec pièces jointes)

---

## 🔄 Versions du Workflow

### v1.0 - MVP (Actuel)

**Fonctionnalités**:
- Récupération emails Gmail (24h, non lus, inbox)
- Classification IA avec Claude Haiku
- 5 catégories (Critique, Urgent, Important, Informatif, Spam)
- Envoi Telegram quotidien à 9h
- Déduplication basique (SQLite)

**Limitations**:
- Pas de gestion des threads
- Pas de VIP scoring
- Pas de feedback utilisateur

### v1.1 - Production Perso (Planifié)

**Ajouts prévus**:
- Déduplication threads Gmail
- Statistiques dans le rapport
- Amélioration règles spam
- Error handling avancé
- Filtres avancés Gmail

### v2.0 - Apprentissage (Futur)

**Ajouts prévus**:
- Feedback utilisateur (boutons Telegram)
- VIP scoring automatique
- Prompt adaptatif
- Analytics dashboard
- API externe pour ML

---

## 🐛 Troubleshooting

### Le workflow ne s'importe pas

**Solutions**:
- Vérifier que n8n est à jour (>= 1.0.0)
- Vérifier le format JSON (pas de caractères bizarres)
- Essayer de copier/coller le JSON manuellement
- Créer le workflow manuellement si problème persiste

### Les credentials ne sont pas reconnues

**Solutions**:
- Créer d'abord toutes les credentials (voir AUTOMAILS_SETUP.md)
- Après import, re-sélectionner les credentials dans chaque nœud
- Tester chaque credential individuellement

### Le workflow s'exécute mais sans résultat

**Solutions**:
- Vérifier que vous avez des emails non lus
- Vérifier les filtres Gmail dans le nœud
- Regarder les logs d'exécution dans n8n
- Tester nœud par nœud en mode manuel

### Erreur sur le nœud SQLite

**Solutions**:
- Vérifier que la base existe (utiliser `scripts/reset_db`)
- Vérifier le chemin de la base (OS dépendant)
- Créer la base manuellement si nécessaire

---

## 📊 Monitoring

### Voir l'Historique des Exécutions

1. Dans n8n, menu **Executions** (à gauche)
2. Liste de toutes les exécutions
3. Cliquer sur une pour voir les détails
4. Vérifier les erreurs éventuelles

### Métriques à Surveiller

- **Temps d'exécution**: Doit être < 30 secondes normalement
- **Nombre d'emails traités**: Cohérent avec votre inbox
- **Erreurs API Claude**: Surveiller les erreurs 429 (rate limit)
- **Messages Telegram**: Tous reçus à 9h pile

---

## 💾 Backup

### Créer un Backup

Utiliser le script:
```bash
cd scripts
./backup_workflow.sh
```

Ou manuellement:
1. Ouvrir le workflow dans n8n
2. Menu (3 points) → Download
3. Sauvegarder dans `workflows/backups/`

### Restaurer un Backup

1. Menu n8n → Import from File
2. Sélectionner le fichier backup
3. Re-configurer les credentials si nécessaire

---

## 📞 Support

Pour des questions sur le workflow:
1. Consulter `AUTOMAILS_SETUP.md` pour la configuration
2. Consulter `PROMPT_CLASSIFICATION.md` pour le prompt
3. Voir les exemples dans ce README
4. Consulter la [documentation n8n](https://docs.n8n.io)

---

**Dernière mise à jour**: 2026-01-18
**Version du workflow**: 1.0 (MVP)
