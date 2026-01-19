# Prompt de Classification des Emails

Ce fichier contient le prompt utilisé pour classifier les emails avec Claude AI, ainsi que l'historique des versions.

---

## 📌 Version Actuelle: v1.0

**Date**: 2026-01-18
**Modèle**: claude-3-5-haiku-20241022
**Tokens estimés**: ~400-500 tokens input + ~50-100 tokens output

---

## 🎯 Prompt v1.0 (MVP)

### Prompt complet pour n8n HTTP Request

```json
{
  "model": "claude-3-5-haiku-20241022",
  "max_tokens": 300,
  "messages": [{
    "role": "user",
    "content": "Tu es un assistant de classification d'emails professionnel. Analyse cet email et classe-le dans UNE des 5 catégories suivantes :\n\n🔴 CRITIQUE : Panne, incident, problème bloquant production, urgence absolue (<2h)\n🟠 URGENT : Deadline proche (aujourd'hui/demain), décision rapide nécessaire (<24h)\n🟡 IMPORTANT : Action nécessaire mais pas urgente, suivi projet\n🔵 INFORMATIF : Pas d'action requise, newsletter, notification, confirmation\n⚫ SPAM : Marketing, publicité, non sollicité\n\nEmail à analyser:\nExpéditeur: {{ $json.from }}\nSujet: {{ $json.subject }}\nCorps: {{ $json.snippet }}\nDate: {{ $json.internalDate }}\n\nRéponds UNIQUEMENT au format JSON suivant (sans markdown, sans ```json):\n{\n  \"urgency\": \"CRITIQUE|URGENT|IMPORTANT|INFORMATIF|SPAM\",\n  \"reason\": \"Explication courte (max 15 mots)\",\n  \"action\": \"Action suggérée ou 'Aucune'\"\n}"
  }]
}
```

### Variables n8n à remplacer

Dans le body JSON du nœud HTTP Request, utilisez ces variables:

- `{{ $json.from }}` - Adresse email de l'expéditeur
- `{{ $json.subject }}` - Sujet de l'email
- `{{ $json.snippet }}` - Extrait du corps (premiers 200 caractères environ)
- `{{ $json.internalDate }}` - Date de réception (timestamp Gmail)

---

## 📊 Format de Réponse Attendu

Claude doit retourner un JSON pur (sans balises markdown):

```json
{
  "urgency": "URGENT",
  "reason": "Deadline demain 12h pour validation contrat",
  "action": "Lire et répondre avant 12h demain"
}
```

### Valeurs possibles pour `urgency`

- `CRITIQUE` - Urgence absolue, action immédiate
- `URGENT` - Action sous 24h
- `IMPORTANT` - Action nécessaire mais pas urgente
- `INFORMATIF` - Lecture seule, pas d'action
- `SPAM` - À ignorer ou archiver

---

## 🧪 Exemples de Classification

### Exemple 1: Email CRITIQUE

**Input**:
```
Expéditeur: alerts@heroku.com
Sujet: [CRITICAL] Production app down - Database connection failed
Corps: Your app production-api-v2 has crashed. Database connection timeout...
Date: 2026-01-18T08:45:00Z
```

**Output attendu**:
```json
{
  "urgency": "CRITIQUE",
  "reason": "App production down, base de données inaccessible",
  "action": "Vérifier logs et redémarrer service immédiatement"
}
```

---

### Exemple 2: Email URGENT

**Input**:
```
Expéditeur: client@entreprise.fr
Sujet: Validation devis - réponse attendue aujourd'hui
Corps: Bonjour, nous avons besoin de votre validation sur le devis envoyé hier...
Date: 2026-01-18T09:15:00Z
```

**Output attendu**:
```json
{
  "urgency": "URGENT",
  "reason": "Client attend validation devis aujourd'hui",
  "action": "Lire devis et envoyer validation"
}
```

---

### Exemple 3: Email IMPORTANT

**Input**:
```
Expéditeur: manager@societe.com
Sujet: Réunion de planning - semaine prochaine
Corps: Bonjour, merci de confirmer votre disponibilité pour la réunion de planning...
Date: 2026-01-18T08:30:00Z
```

**Output attendu**:
```json
{
  "urgency": "IMPORTANT",
  "reason": "Confirmation présence réunion semaine prochaine",
  "action": "Vérifier agenda et confirmer disponibilité"
}
```

---

### Exemple 4: Email INFORMATIF

**Input**:
```
Expéditeur: noreply@github.com
Sujet: [GitHub] Successful deployment to production
Corps: Your deployment to production has completed successfully...
Date: 2026-01-18T07:22:00Z
```

**Output attendu**:
```json
{
  "urgency": "INFORMATIF",
  "reason": "Notification de déploiement réussi",
  "action": "Aucune"
}
```

---

### Exemple 5: Email SPAM

**Input**:
```
Expéditeur: marketing@newsletter-promo.com
Sujet: 🎉 Offre exceptionnelle -70% ce week-end !
Corps: Ne manquez pas nos promotions exclusives... Unsubscribe
Date: 2026-01-18T06:00:00Z
```

**Output attendu**:
```json
{
  "urgency": "SPAM",
  "reason": "Newsletter marketing non sollicitée",
  "action": "Archiver ou se désinscrire"
}
```

---

## 🔍 Règles de Classification (Guidelines)

### CRITIQUE
- Mots-clés: "down", "crashed", "emergency", "incident", "critique", "panne", "urgent"
- Expéditeur: Monitoring, alertes système, clients VIP
- Contexte: Production impactée, sécurité compromise
- Timing: Action requise < 2h

### URGENT
- Mots-clés: "deadline", "aujourd'hui", "demain", "asap", "rapidement"
- Expéditeur: Clients, managers, partenaires
- Contexte: Décision attendue, validation nécessaire
- Timing: Action requise < 24h

### IMPORTANT
- Mots-clés: "cette semaine", "confirmer", "prochaine étape", "suivi"
- Expéditeur: Collègues, clients, projets en cours
- Contexte: Avancement projet, tâches à planifier
- Timing: Action requise sous quelques jours

### INFORMATIF
- Mots-clés: "notification", "confirmation", "rapport", "update"
- Expéditeur: Systèmes automatiques, newsletters techniques
- Contexte: Information passive, pas d'action attendue
- Timing: Lecture optionnelle

### SPAM
- Mots-clés: "unsubscribe", "promotion", "offre", "marketing"
- Expéditeur: noreply@, no-reply@, marketing@, promo@
- Contexte: Publicité, masse mailing, non sollicité
- Timing: Aucune action

---

## 🛠️ Utilisation dans n8n

### Configuration du nœud HTTP Request

1. **Method**: POST
2. **URL**: `https://api.anthropic.com/v1/messages`
3. **Authentication**: Utiliser la credential "Anthropic Claude API"
4. **Headers**:
   ```json
   {
     "anthropic-version": "2023-06-01",
     "Content-Type": "application/json"
   }
   ```
5. **Body**: JSON (copier le prompt ci-dessus)
6. **Response Format**: JSON

### Parsing de la réponse

La réponse de Claude sera dans ce format:

```json
{
  "id": "msg_...",
  "type": "message",
  "role": "assistant",
  "content": [
    {
      "type": "text",
      "text": "{\"urgency\":\"URGENT\",\"reason\":\"...\",\"action\":\"...\"}"
    }
  ],
  "model": "claude-3-5-haiku-20241022",
  "stop_reason": "end_turn",
  "usage": {
    "input_tokens": 450,
    "output_tokens": 50
  }
}
```

**Extraire le JSON**: `{{ JSON.parse($json.content[0].text) }}`

Dans un Function Node suivant:
```javascript
const responseText = $input.item.json.content[0].text;
const classification = JSON.parse(responseText);

return {
  json: {
    ...items[0].json,
    urgency: classification.urgency,
    reason: classification.reason,
    action: classification.action
  }
};
```

---

## 📈 Historique des Versions

### v1.0 - 2026-01-18 (MVP)

**Changements**:
- Prompt initial pour MVP
- 5 catégories de base
- Format JSON simple
- Optimisé pour Claude Haiku

**Limitations connues**:
- Pas de contexte VIP (tous expéditeurs traités également)
- Pas de prise en compte de l'historique
- Classification basique sans nuances

**Améliorations prévues v1.1**:
- Ajouter règles anti-spam explicites (noreply, unsubscribe)
- Améliorer détection threads/conversations
- Affiner la distinction URGENT vs IMPORTANT

---

### v1.1 - À venir (V1)

**Améliorations prévues**:

1. **Règles spam explicites**:
```
Si l'expéditeur contient 'noreply', 'no-reply', 'marketing', 'promo' → probabilité SPAM élevée
Si le corps contient 'unsubscribe', 'se désinscrire' → SPAM
```

2. **Contexte threads**:
```
Si l'email fait partie d'un thread déjà classé → hériter de la priorité
```

3. **Détection VIP** (nécessite base de données):
```
Si l'expéditeur est dans la liste VIP → augmenter l'urgence d'un niveau
```

---

### v2.0 - Futur (V2 avec feedback)

**Fonctionnalités avancées**:

1. **Few-shot learning**:
   - Inclure 3-5 exemples de classifications passées validées
   - Adapter le prompt selon le feedback utilisateur

2. **Scoring VIP automatique**:
   - Calculer un score VIP basé sur historique
   - Ajuster classification selon ce score

3. **Prompt adaptatif**:
   - Générer dynamiquement le prompt selon profil utilisateur
   - Intégrer règles personnalisées apprises

---

## 💡 Conseils d'Optimisation

### Réduire les coûts

1. **Utiliser snippet au lieu de body complet**:
   - Gmail API fournit un `snippet` de ~200 caractères
   - Suffisant pour 90% des classifications
   - Économise tokens d'input

2. **Batch processing** (V1+):
   - Envoyer plusieurs emails dans un seul appel API
   - Format: Array d'emails
   - Claude classifie tous en une fois

3. **Caching** (V2):
   - Garder en cache les classifications par expéditeur
   - Si même expéditeur + sujet similaire → réutiliser

### Améliorer la précision

1. **Ajouter du contexte**:
   - Jour de la semaine (emails le week-end souvent moins urgents)
   - Heure de réception (emails de nuit souvent automatiques)
   - Présence de pièces jointes

2. **Enrichir avec métadonnées Gmail**:
   - Labels Gmail existants
   - Importance Gmail (high/normal/low)
   - Étoile ou marqueur

3. **Analyse de l'expéditeur**:
   - Domaine de l'email (corporatif vs gratuit)
   - Fréquence de contact
   - Historique de réponses

---

## 🧪 Testing du Prompt

### Tester localement avec curl

```bash
curl https://api.anthropic.com/v1/messages \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{
    "model": "claude-3-5-haiku-20241022",
    "max_tokens": 300,
    "messages": [{
      "role": "user",
      "content": "Tu es un assistant de classification...\n\nExpéditeur: test@example.com\nSujet: Test de classification\nCorps: Ceci est un test\nDate: 2026-01-18T09:00:00Z"
    }]
  }'
```

### Vérifier la réponse

La réponse doit:
- ✅ Être du JSON valide
- ✅ Contenir les 3 champs: urgency, reason, action
- ✅ Avoir une valeur d'urgency parmi les 5 catégories
- ✅ Avoir une reason < 20 mots
- ✅ Être cohérente avec les règles de classification

---

## 📞 Support

Pour des questions sur le prompt:
- Consulter les exemples ci-dessus
- Tester avec de vrais emails
- Ajuster selon vos besoins spécifiques
- Documenter les modifications dans ce fichier

---

**Dernière mise à jour**: 2026-01-18
**Auteur**: Configuration AutoMails
**Version**: 1.0 (MVP)
