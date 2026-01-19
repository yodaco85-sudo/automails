# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

AutoMails est un système d'automatisation n8n qui classifie les emails Gmail avec Claude AI et envoie un résumé quotidien sur Telegram.

**Stack**: n8n (orchestration) + Gmail API + Anthropic Claude 3.5 Haiku + Telegram Bot + SQLite

## Architecture

```
Gmail API → SQLite Check → Filter → Loop [Claude Classification] → Aggregate → Format → Telegram → SQLite Insert
```

Le workflow n8n contient 11 noeuds principaux :
1. Schedule Trigger (cron `0 9 * * *`)
2. Gmail Get Messages (`is:unread in:inbox newer_than:1d`)
3. SQLite Check Processed IDs
4. Function Filter New Emails
5. Split In Batches
6. HTTP Request Claude Classification
7. Function Parse Classification
8. Function Aggregate by Urgency
9. Function Format Telegram Message
10. Telegram Send
11. SQLite Insert Processed IDs

## Key Files

| Fichier | Usage |
|---------|-------|
| `PRD.md` | Spécifications produit (MVP → V1 → V2) |
| `PROMPT_CLASSIFICATION.md` | Prompt Claude pour classification 5 niveaux |
| `workflows/WORKFLOW_GUIDE.md` | Construction pas-à-pas du workflow n8n |
| `AUTOMAILS_SETUP.md` | Guide complet de configuration |

## Classification Categories

- `CRITIQUE` : Urgence absolue, action < 2h
- `URGENT` : Deadline proche, action < 24h
- `IMPORTANT` : Action nécessaire, pas urgente
- `INFORMATIF` : Lecture seule
- `SPAM` : Marketing, à ignorer

## Scripts

```bash
# Créer/réinitialiser la base SQLite
./scripts/reset_db.sh          # Linux/Mac
.\scripts\reset_db.ps1         # Windows

# Tester l'envoi Telegram
./scripts/test_telegram.sh "BOT_TOKEN" "CHAT_ID"

# Backup du workflow
./scripts/backup_workflow.sh
```

## Database

SQLite stockée dans `~/.n8n/automails_processed.db` :
```sql
CREATE TABLE processed_emails (
    gmail_id TEXT PRIMARY KEY,
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## n8n Code Conventions

- Utiliser `$input.all()` pour récupérer tous les items
- Utiliser `$('NodeName').all()` pour référencer un noeud spécifique
- Variables dans expressions : `{{ $json.field }}`
- Mode "Run Once for All Items" pour l'agrégation

## API Claude

- Endpoint : `https://api.anthropic.com/v1/messages`
- Header : `x-api-key` + `anthropic-version: 2023-06-01`
- Modèle : `claude-3-5-haiku-20241022`
- Réponse JSON : `{ "urgency": "...", "reason": "...", "action": "..." }`

## Roadmap

- **MVP** (actuel) : Classification + résumé quotidien
- **V1** : Déduplication threads, règles spam avancées, stats
- **V2** : Feedback utilisateur, VIP scoring, prompt adaptatif
