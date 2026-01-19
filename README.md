# 📧 AutoMails - Assistant Email IA avec Résumé Quotidien

> Système automatisé de classification et résumé d'emails via IA, envoyé quotidiennement sur Telegram

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/user/automails)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Status](https://img.shields.io/badge/status-MVP-orange.svg)](PRD.md)

---

## 🎯 Objectif

AutoMails vous aide à **reprendre le contrôle de votre boîte email** en:

1. 📥 Récupérant automatiquement vos emails non lus (Gmail)
2. 🤖 Les classifiant intelligemment avec Claude AI (5 catégories)
3. 📱 Vous envoyant un résumé clair et actionnable sur Telegram chaque matin à 9h

**Résultat**: En moins d'1 minute, vous savez exactement quels emails nécessitent votre attention immédiate.

---

## ✨ Fonctionnalités

### MVP (Version Actuelle - v1.0)

- ✅ **Récupération automatique** des emails non lus (inbox, 24h)
- ✅ **Classification IA** en 5 catégories:
  - 🔴 **CRITIQUE**: Urgence absolue (<2h)
  - 🟠 **URGENT**: Action sous 24h
  - 🟡 **IMPORTANT**: Action nécessaire
  - 🔵 **INFORMATIF**: Lecture seule
  - ⚫ **SPAM**: À ignorer
- ✅ **Résumé quotidien** formaté et structuré
- ✅ **Top 3 priorités** du jour
- ✅ **Déduplication** des emails déjà traités
- ✅ **Envoi Telegram** à 9h chaque matin

### Roadmap

**V1 - Production Perso** (à venir):
- Déduplication des threads Gmail
- Statistiques détaillées
- Règles spam avancées
- Error handling robuste

**V2 - Apprentissage** (futur):
- Feedback utilisateur via Telegram
- VIP scoring automatique
- Prompt adaptatif
- Analytics dashboard

Voir [PRD.md](PRD.md) pour plus de détails.

---

## 🏗️ Architecture

### Stack Technique

- **Orchestration**: n8n (auto-hébergé)
- **Source emails**: Gmail API (OAuth 2.0)
- **Classification IA**: Anthropic Claude 3.5 Haiku
- **Notifications**: Telegram Bot API
- **Stockage**: SQLite (déduplication)
- **Scheduling**: Cron intégré n8n

### Schéma du Workflow

```
Gmail → SQLite Check → Filter → Loop [Claude AI] → Aggregate → Format → Telegram → SQLite Insert
```

---

## 🚀 Installation Rapide

### Prérequis

- n8n installé et fonctionnel
- Compte Gmail
- Compte Telegram
- Compte Anthropic (API Claude)

### Étapes

1. **Cloner ou télécharger ce projet**:
```bash
cd ~/Documents
git clone [url-du-repo] automails
cd automails
```

2. **Configurer les APIs**:
   - Suivre le guide complet: [AUTOMAILS_SETUP.md](AUTOMAILS_SETUP.md)
   - Créer le bot Telegram (~5 min)
   - Configurer Gmail API (~10 min)
   - Obtenir la clé Claude API (~5 min)

3. **Créer la base de données**:
```bash
cd scripts
./reset_db.sh        # Linux/Mac
.\reset_db.ps1       # Windows
```

4. **Importer le workflow dans n8n**:
   - Suivre: [workflows/WORKFLOW_GUIDE.md](workflows/WORKFLOW_GUIDE.md)
   - Configurer les credentials
   - Tester manuellement

5. **Activer le workflow**:
   - Toggle "Active" dans n8n
   - Attendre le lendemain 9h ou modifier le cron pour tester

**Temps total estimé**: 1-2 heures

---

## 📚 Documentation

### Guides Principaux

| Fichier | Description |
|---------|-------------|
| [AUTOMAILS_SETUP.md](AUTOMAILS_SETUP.md) | 📖 Guide complet de configuration (APIs, credentials, tests) |
| [PRD.md](PRD.md) | 📋 Product Requirements Document (fonctionnalités, roadmap) |
| [PROMPT_CLASSIFICATION.md](PROMPT_CLASSIFICATION.md) | 🧠 Prompt Claude, exemples, versioning |
| [workflows/WORKFLOW_GUIDE.md](workflows/WORKFLOW_GUIDE.md) | 🔧 Construction pas-à-pas du workflow n8n |
| [scripts/README.md](scripts/README.md) | 🛠️ Documentation des scripts utilitaires |

### Guides Spécifiques

- **Premier setup**: Commencer par `AUTOMAILS_SETUP.md`
- **Créer le workflow**: Voir `workflows/WORKFLOW_GUIDE.md`
- **Modifier le prompt**: Éditer `PROMPT_CLASSIFICATION.md`
- **Troubleshooting**: Section dans `AUTOMAILS_SETUP.md`

---

## 🛠️ Scripts Utilitaires

Tous les scripts sont dans le dossier `scripts/`:

### reset_db - Réinitialiser la base de données

```bash
./scripts/reset_db.sh        # Linux/Mac
.\scripts\reset_db.ps1       # Windows
```

Crée ou vide la base SQLite pour forcer le retraitement des emails.

### test_telegram - Tester l'envoi Telegram

```bash
./scripts/test_telegram.sh "BOT_TOKEN" "CHAT_ID"        # Linux/Mac
.\scripts\test_telegram.ps1 -BotToken "TOKEN" -ChatId "ID"  # Windows
```

Envoie un message test pour valider la configuration Telegram.

### backup_workflow - Sauvegarder le workflow

```bash
./scripts/backup_workflow.sh        # Linux/Mac
.\scripts\backup_workflow.ps1       # Windows
```

Aide à créer des backups du workflow n8n.

Voir [scripts/README.md](scripts/README.md) pour plus de détails.

---

## 📊 Exemple de Résumé

Voici à quoi ressemble le message Telegram quotidien:

```
📊 RÉSUMÉ EMAILS NON-LUS
Samedi 18 janvier 2026

🔴 CRITIQUE (1)
- [Monitoring] Production API down - Error 500 (08:45)

🟠 URGENT (2)
- [Client ABC] Validation devis - réponse avant 18h (09:15)
- [Manager] Réunion décalée à 14h aujourd'hui (07:30)

🟡 IMPORTANT (3)
- [Équipe] Planning sprint prochain (08:20)
- [RH] Formulaire congés à remplir (07:45)
- [Fournisseur] Nouvelle offre services cloud (06:30)

🔵 INFORMATIF (5)
5 email(s) informatif(s)

⚫ SPAM (8)
8 email(s) indésirable(s)

💡 PRIORITÉS DU JOUR:
1. Production API down - Vérifier logs immédiatement
2. Validation devis - Lire et répondre avant 18h
3. Réunion décalée à 14h - Bloquer agenda

🔗 Ouvrir Gmail
```

---

## 💰 Coûts

### Version Auto-Hébergée (Recommandée)

| Service | Coût mensuel |
|---------|--------------|
| n8n (local) | **Gratuit** |
| Gmail API | **Gratuit** |
| Claude API | **~1-2€** (50 emails/jour) |
| Telegram Bot | **Gratuit** |
| **TOTAL** | **~1-2€/mois** |

### Alternative Cloud

Si vous hébergez n8n sur un VPS ou n8n Cloud:

| Service | Coût mensuel |
|---------|--------------|
| n8n Cloud | ~20€ |
| OU VPS (self-hosted) | ~5-10€ |
| Claude API | ~1-2€ |
| **TOTAL** | **~6-22€/mois** |

**Recommandation**: Commencer en auto-hébergé local (quasi-gratuit).

---

## 🎨 Personnalisation

### Modifier l'heure d'exécution

Dans n8n, nœud **Schedule Trigger**:
```
0 8 * * *    # 8h au lieu de 9h
0 18 * * *   # 18h pour un résumé de fin de journée
```

### Changer les catégories

Éditer `PROMPT_CLASSIFICATION.md`, section "Prompt Actuel".

Exemples de modifications:
- Ajouter une catégorie "VIP"
- Fusionner INFORMATIF et SPAM
- Créer une catégorie "PERSONNEL"

### Personnaliser le message Telegram

Dans n8n, nœud **Function - Format Message**:
- Changer les émojis
- Modifier le layout
- Ajouter/supprimer des sections
- Ajuster le nombre d'emails affichés

### Filtrer certains expéditeurs

Dans n8n, nœud **Gmail**:
```
is:unread in:inbox newer_than:1d -from:newsletter@example.com
```

---

## 🐛 Problèmes Courants

### "Aucun email dans le résumé"

**Solutions**:
- Vérifier que vous avez des emails non lus
- Vérifier les filtres Gmail (`is:unread in:inbox`)
- Regarder les logs d'exécution dans n8n

### "Message Telegram non reçu"

**Solutions**:
- Vérifier le Chat ID (nombre, pas @username)
- Tester avec `scripts/test_telegram`
- Vérifier que le bot n'est pas bloqué

### "Emails apparaissent en double"

**Solutions**:
- Vérifier que la base SQLite existe
- Exécuter `scripts/reset_db` et re-tester
- Vérifier le nœud SQLite Insert

### "Erreur Claude API 401"

**Solutions**:
- Vérifier la clé API dans les credentials n8n
- Vérifier le header `x-api-key`
- Vérifier le crédit sur votre compte Anthropic

Voir [AUTOMAILS_SETUP.md](AUTOMAILS_SETUP.md) section Troubleshooting pour plus.

---

## 🔐 Sécurité et Confidentialité

### Données Stockées

- **SQLite**: Uniquement les IDs Gmail (pas le contenu)
- **Claude API**: Le contenu des emails est envoyé temporairement pour classification
- **Telegram**: Le résumé final est envoyé (contenu visible)

### Bonnes Pratiques

1. **Ne jamais commiter** les credentials (tokens, clés API)
2. **Utiliser OAuth Gmail** (pas de mot de passe stocké)
3. **Auto-héberger n8n** pour garder le contrôle
4. **Vérifier les logs** régulièrement
5. **Backup du workflow** avant modifications

### Conformité RGPD

- Les emails ne sont pas stockés en clair
- Traitement automatisé uniquement
- Pas de partage avec des tiers (sauf APIs nécessaires)
- Vous contrôlez toutes vos données

---

## 🤝 Contribution

Ce projet est en **MVP**. Les contributions sont bienvenues !

### Idées d'Amélioration

- [ ] Support de plusieurs comptes Gmail
- [ ] Intégration WhatsApp en plus de Telegram
- [ ] Dashboard web pour statistiques
- [ ] Support Outlook/Exchange
- [ ] Mode "Do Not Disturb" (pause temporaire)
- [ ] Résumé hebdomadaire en plus du quotidien

### Comment Contribuer

1. Fork le projet
2. Créer une branche (`git checkout -b feature/AmazingFeature`)
3. Commiter vos changements (`git commit -m 'Add: Amazing feature'`)
4. Push (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

---

## 📝 Changelog

### v1.0.0 - MVP (2026-01-18)

**Ajouté**:
- Classification IA des emails (Claude 3.5 Haiku)
- 5 catégories de classification
- Résumé quotidien sur Telegram
- Déduplication avec SQLite
- Scripts utilitaires (reset_db, test_telegram, backup_workflow)
- Documentation complète

**Tech Stack**:
- n8n auto-hébergé
- Gmail API
- Anthropic Claude API
- Telegram Bot API
- SQLite

---

## 📄 Licence

Ce projet est sous licence **MIT**.

Vous êtes libre de:
- Utiliser commercialement
- Modifier
- Distribuer
- Utiliser en privé

Voir [LICENSE](LICENSE) pour plus de détails.

---

## 👤 Auteur

**Votre Nom**
- Configuration et déploiement: [Votre Email]
- Documentation: Ce repo

---

## 🙏 Remerciements

- **n8n** pour l'excellent outil de workflow automation
- **Anthropic** pour Claude AI et son API accessible
- **Gmail API** pour l'accès programmatique aux emails
- **Telegram** pour leur bot API simple et efficace

---

## 📞 Support

- **Documentation**: Voir les guides dans ce repo
- **Issues**: Ouvrir une issue sur GitHub
- **Discussions**: Section Discussions GitHub

---

## 🔗 Liens Utiles

- [Documentation n8n](https://docs.n8n.io)
- [Gmail API Reference](https://developers.google.com/gmail/api)
- [Claude API Docs](https://docs.anthropic.com)
- [Telegram Bot API](https://core.telegram.org/bots/api)

---

**⭐ Si ce projet vous aide, n'hésitez pas à lui donner une étoile !**

**📧 Reprenez le contrôle de votre boîte email dès aujourd'hui avec AutoMails ! 🚀**
