# Guide de Construction du Workflow n8n AutoMails

Ce guide vous accompagne pas à pas pour créer le workflow AutoMails dans n8n.

## 🎯 Vue d'Ensemble

Le workflow complet contient **10 nœuds** principaux:

1. Schedule Trigger
2. Gmail - Get Messages
3. SQLite - Check Processed IDs
4. Function - Filter New Emails
5. Split In Batches
6. HTTP Request - Claude Classification
7. Function - Parse Classification
8. Function - Aggregate by Urgency
9. Function - Format Telegram Message
10. Telegram - Send Message
11. SQLite - Insert Processed IDs

**Temps estimé**: 1-2 heures

---

## 📝 Étape par Étape

### Nœud 1: Schedule Trigger

**Ajouter le nœud**:
1. Cliquer sur **+** dans n8n
2. Chercher "Schedule Trigger"
3. Cliquer pour ajouter

**Configuration**:
- **Trigger Interval**: Custom (Cron)
- **Mode**: Every Day
- **Hour**: 9
- **Minute**: 0
- **Timezone**: Europe/Paris (ou votre fuseau)

**Ou en mode cron**:
- **Cron Expression**: `0 9 * * *`

---

### Nœud 2: Gmail - Get Messages

**Ajouter le nœud**:
1. Connecter au Schedule Trigger
2. Chercher "Gmail"
3. Sélectionner

**Configuration**:
- **Credential**: Gmail AutoMails (à créer si pas fait)
- **Resource**: Message
- **Operation**: Get Many
- **Filters**:
  - **Simple**: `is:unread in:inbox newer_than:1d`
- **Format**: Full
- **Max Results**: 100

---

### Nœud 3: SQLite - Check Processed IDs

**Ajouter le nœud**:
1. Connecter à Gmail
2. Chercher "SQLite"
3. Sélectionner

**Configuration**:
- **Credential**: SQLite AutoMails (à créer)
- **Operation**: Execute Query
- **Query**:

```sql
SELECT gmail_id FROM processed_emails
```

**Note**: Ce nœud récupère tous les IDs déjà traités. Le filtrage se fera dans le Function node suivant.

---

### Nœud 4: Function - Filter New Emails

**Ajouter le nœud**:
1. Connecter à SQLite
2. Chercher "Code"
3. Sélectionner "Code" (Function node)

**Configuration**:
- **Language**: JavaScript
- **Code**:

```javascript
// Récupérer les IDs déjà traités depuis SQLite
const processedIdsNode = $('SQLite').all();
const processedIds = processedIdsNode.map(item => item.json.gmail_id);

// Récupérer tous les emails depuis Gmail
const gmailNode = $('Gmail').all();

// Filtrer les emails non encore traités
const newEmails = gmailNode.filter(email => {
  return !processedIds.includes(email.json.id);
});

// Si aucun nouvel email, retourner un message spécial
if (newEmails.length === 0) {
  return [{
    json: {
      no_new_emails: true,
      message: "Aucun nouvel email à traiter"
    }
  }];
}

// Retourner les nouveaux emails
return newEmails;
```

---

### Nœud 5: Split In Batches

**Ajouter le nœud**:
1. Connecter au Function node
2. Chercher "Split In Batches"
3. Sélectionner

**Configuration**:
- **Batch Size**: 1
- **Options**: Laisser par défaut

**Pourquoi?**: Pour traiter chaque email un par un dans Claude.

---

### Nœud 6: HTTP Request - Claude Classification

**Ajouter le nœud**:
1. Connecter au Split In Batches
2. Chercher "HTTP Request"
3. Sélectionner

**Configuration**:
- **Method**: POST
- **URL**: `https://api.anthropic.com/v1/messages`
- **Authentication**: Predefined Credential Type
  - **Type**: Header Auth
  - **Credential**: Anthropic Claude API
- **Send Headers**: Yes
  - **Name**: `anthropic-version`
  - **Value**: `2023-06-01`
  - **Name**: `Content-Type`
  - **Value**: `application/json`
- **Send Body**: Yes
- **Body Content Type**: JSON
- **Specify Body**: Using JSON
- **JSON**:

```json
{
  "model": "claude-3-5-haiku-20241022",
  "max_tokens": 300,
  "messages": [
    {
      "role": "user",
      "content": "Tu es un assistant de classification d'emails professionnel. Analyse cet email et classe-le dans UNE des 5 catégories suivantes :\n\n🔴 CRITIQUE : Panne, incident, problème bloquant production, urgence absolue (<2h)\n🟠 URGENT : Deadline proche (aujourd'hui/demain), décision rapide nécessaire (<24h)\n🟡 IMPORTANT : Action nécessaire mais pas urgente, suivi projet\n🔵 INFORMATIF : Pas d'action requise, newsletter, notification, confirmation\n⚫ SPAM : Marketing, publicité, non sollicité\n\nEmail à analyser:\nExpéditeur: {{ $json.payload.headers.find(h => h.name === 'From').value }}\nSujet: {{ $json.payload.headers.find(h => h.name === 'Subject').value }}\nCorps: {{ $json.snippet }}\nDate: {{ $json.internalDate }}\n\nRéponds UNIQUEMENT au format JSON suivant (sans markdown, sans ```json):\n{\n  \"urgency\": \"CRITIQUE|URGENT|IMPORTANT|INFORMATIF|SPAM\",\n  \"reason\": \"Explication courte (max 15 mots)\",\n  \"action\": \"Action suggérée ou 'Aucune'\"\n}"
    }
  ]
}
```

**Note**: Les expressions `{{ }}` sont des variables n8n qui seront remplacées automatiquement.

---

### Nœud 7: Function - Parse Classification

**Ajouter le nœud**:
1. Connecter au HTTP Request
2. Chercher "Code"
3. Sélectionner "Code"

**Configuration**:
- **Language**: JavaScript
- **Code**:

```javascript
// Récupérer la réponse de Claude
const claudeResponse = $input.item.json;

// Extraire le texte de la réponse
const responseText = claudeResponse.content[0].text;

// Parser le JSON
let classification;
try {
  classification = JSON.parse(responseText);
} catch (error) {
  // Si erreur de parsing, mettre en INFORMATIF par défaut
  classification = {
    urgency: "INFORMATIF",
    reason: "Erreur de classification",
    action: "Vérifier manuellement"
  };
}

// Récupérer les données de l'email original
const emailData = $('Split In Batches').item.json;

// Extraire les informations utiles
const from = emailData.payload.headers.find(h => h.name === 'From').value;
const subject = emailData.payload.headers.find(h => h.name === 'Subject').value;
const date = new Date(parseInt(emailData.internalDate));

// Retourner l'email avec sa classification
return {
  json: {
    gmail_id: emailData.id,
    from: from,
    subject: subject,
    date: date.toISOString(),
    time: date.toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' }),
    urgency: classification.urgency,
    reason: classification.reason,
    action: classification.action
  }
};
```

---

### Nœud 8: Function - Aggregate by Urgency

**Ajouter le nœud**:
1. Après le loop (connecter au dernier Function)
2. **Important**: Ce nœud doit être APRÈS la boucle Split In Batches
3. Chercher "Code"
4. Sélectionner "Code"

**Configuration**:
- **Language**: JavaScript
- **Mode**: Run Once for All Items
- **Code**:

```javascript
// Récupérer tous les emails classifiés
const allEmails = $input.all();

// Initialiser les catégories
const categories = {
  CRITIQUE: [],
  URGENT: [],
  IMPORTANT: [],
  INFORMATIF: [],
  SPAM: []
};

// Grouper par urgence
allEmails.forEach(email => {
  const urgency = email.json.urgency;
  if (categories[urgency]) {
    categories[urgency].push(email.json);
  }
});

// Trier chaque catégorie par heure (plus récent en premier)
Object.keys(categories).forEach(key => {
  categories[key].sort((a, b) => new Date(b.date) - new Date(a.date));
});

// Retourner les catégories
return {
  json: {
    categories: categories,
    total: allEmails.length,
    counts: {
      CRITIQUE: categories.CRITIQUE.length,
      URGENT: categories.URGENT.length,
      IMPORTANT: categories.IMPORTANT.length,
      INFORMATIF: categories.INFORMATIF.length,
      SPAM: categories.SPAM.length
    }
  }
};
```

---

### Nœud 9: Function - Format Telegram Message

**Ajouter le nœud**:
1. Connecter au nœud Aggregate
2. Chercher "Code"
3. Sélectionner "Code"

**Configuration**:
- **Language**: JavaScript
- **Code**:

```javascript
const data = $input.item.json;
const categories = data.categories;
const counts = data.counts;

// Date du jour
const today = new Date().toLocaleDateString('fr-FR', {
  weekday: 'long',
  year: 'numeric',
  month: 'long',
  day: 'numeric'
});

// Début du message
let message = `📊 *RÉSUMÉ EMAILS NON-LUS*\n${today}\n\n`;

// Fonction helper pour formater une liste d'emails
function formatEmailList(emails, maxCount = 10) {
  if (emails.length === 0) return '';

  let text = '';
  const displayCount = Math.min(emails.length, maxCount);

  for (let i = 0; i < displayCount; i++) {
    const email = emails[i];
    // Tronquer le sujet si trop long
    const subject = email.subject.length > 50
      ? email.subject.substring(0, 50) + '...'
      : email.subject;
    text += `- [${email.from.split('<')[0].trim()}] ${subject} (${email.time})\n`;
  }

  if (emails.length > maxCount) {
    text += `_... et ${emails.length - maxCount} autre(s)_\n`;
  }

  return text;
}

// CRITIQUE
message += `🔴 *CRITIQUE (${counts.CRITIQUE})*\n`;
if (counts.CRITIQUE > 0) {
  message += formatEmailList(categories.CRITIQUE);
} else {
  message += '_Aucun_\n';
}
message += '\n';

// URGENT
message += `🟠 *URGENT (${counts.URGENT})*\n`;
if (counts.URGENT > 0) {
  message += formatEmailList(categories.URGENT);
} else {
  message += '_Aucun_\n';
}
message += '\n';

// IMPORTANT
message += `🟡 *IMPORTANT (${counts.IMPORTANT})*\n`;
if (counts.IMPORTANT > 0) {
  message += formatEmailList(categories.IMPORTANT, 5);
} else {
  message += '_Aucun_\n';
}
message += '\n';

// INFORMATIF (résumé seulement)
message += `🔵 *INFORMATIF (${counts.INFORMATIF})*\n`;
if (counts.INFORMATIF > 0) {
  message += `_${counts.INFORMATIF} email(s) informatif(s)_\n`;
} else {
  message += '_Aucun_\n';
}
message += '\n';

// SPAM (compteur seulement)
message += `⚫ *SPAM (${counts.SPAM})*\n`;
if (counts.SPAM > 0) {
  message += `_${counts.SPAM} email(s) indésirable(s)_\n`;
} else {
  message += '_Aucun_\n';
}
message += '\n';

// Priorités du jour (top 3)
message += `💡 *PRIORITÉS DU JOUR:*\n`;
const priorities = [
  ...categories.CRITIQUE.slice(0, 3),
  ...categories.URGENT.slice(0, 3),
  ...categories.IMPORTANT.slice(0, 3)
].slice(0, 3);

if (priorities.length > 0) {
  priorities.forEach((email, index) => {
    message += `${index + 1}. ${email.subject.substring(0, 40)}... - ${email.action}\n`;
  });
} else {
  message += '_Aucune priorité aujourd\'hui_\n';
}

message += '\n🔗 [Ouvrir Gmail](https://mail.google.com/mail/u/0/#inbox)';

// Vérifier la taille (limite Telegram: 4096 caractères)
if (message.length > 4000) {
  message = message.substring(0, 3950) + '\n\n_[Message tronqué - trop long]_';
}

return {
  json: {
    message: message,
    totalEmails: data.total
  }
};
```

---

### Nœud 10: Telegram - Send Message

**Ajouter le nœud**:
1. Connecter au Function Format
2. Chercher "Telegram"
3. Sélectionner

**Configuration**:
- **Credential**: Telegram AutoMails Bot
- **Resource**: Message
- **Operation**: Send Message
- **Chat ID**: Votre Chat ID (nombre)
- **Text**: `={{ $json.message }}`
- **Additional Fields**:
  - **Parse Mode**: Markdown

---

### Nœud 11: SQLite - Insert Processed IDs

**Ajouter le nœud**:
1. Connecter au Telegram node
2. Chercher "SQLite"
3. Sélectionner

**Configuration**:
- **Credential**: SQLite AutoMails
- **Operation**: Execute Query
- **Query**:

```sql
INSERT OR IGNORE INTO processed_emails (gmail_id, processed_at)
SELECT '{{ $json.gmail_id }}', datetime('now')
FROM (
  {{ $('Parse Classification').all().map(item =>
    `SELECT '${item.json.gmail_id}' as gmail_id`
  ).join(' UNION ALL ') }}
)
```

**Alternative plus simple** (si la requête ci-dessus pose problème):
Créer un Function node avant SQLite qui prépare les données:

```javascript
const emails = $('Parse Classification').all();
const ids = emails.map(e => e.json.gmail_id);

// Retourner les IDs à insérer
return ids.map(id => ({
  json: { gmail_id: id }
}));
```

Puis dans SQLite:
```sql
INSERT OR IGNORE INTO processed_emails (gmail_id, processed_at)
VALUES ('{{ $json.gmail_id }}', datetime('now'))
```

---

## ✅ Vérifications Finales

### Checklist de Configuration

- [ ] Tous les nœuds sont connectés dans le bon ordre
- [ ] Les credentials sont configurées et testées
- [ ] Le cron est réglé sur `0 9 * * *`
- [ ] Le Chat ID Telegram est correct
- [ ] La base SQLite existe et est accessible
- [ ] Le prompt Claude est copié correctement

### Test du Workflow

1. **Exécution manuelle**:
   - Cliquer sur "Execute Workflow"
   - Observer chaque nœud s'exécuter
   - Vérifier qu'il n'y a pas d'erreurs

2. **Vérifier le message Telegram**:
   - Le message doit arriver sur votre Telegram
   - Le format doit être correct
   - Les catégories doivent faire sens

3. **Vérifier la base SQLite**:
```bash
sqlite3 ~/.n8n/automails_processed.db "SELECT COUNT(*) FROM processed_emails;"
```
   - Le nombre doit correspondre aux emails traités

### Activation

1. Cliquer sur **Active** en haut à droite du workflow
2. Le workflow devient vert
3. Il s'exécutera automatiquement à 9h chaque jour

---

## 🐛 Debugging

### Erreur sur un nœud spécifique

1. Cliquer sur le nœud en erreur
2. Regarder le message d'erreur en détail
3. Vérifier la configuration du nœud
4. Tester le nœud individuellement

### Les variables n8n ne s'affichent pas

- Utiliser le mode "Expression" (icône fx)
- Vérifier que les nœuds précédents ont bien des données
- Utiliser `{{ }}` pour les expressions

### Erreur "Cannot read property"

- Vérifier que le nœud référencé existe
- Utiliser `$('NomDuNode')` avec le nom exact
- Vérifier que les données existent avant de les lire

---

## 💡 Conseils

1. **Sauvegarder régulièrement**: Utiliser `scripts/backup_workflow.sh`
2. **Tester par étapes**: Ne pas tout créer d'un coup
3. **Utiliser les logs**: Regarder les exécutions dans n8n
4. **Commencer simple**: MVP d'abord, optimiser ensuite

---

## 📚 Ressources

- [Documentation n8n](https://docs.n8n.io)
- [Gmail API Reference](https://developers.google.com/gmail/api)
- [Claude API Docs](https://docs.anthropic.com)
- [Telegram Bot API](https://core.telegram.org/bots/api)

---

**Bon courage pour votre workflow ! 🚀**

Si vous rencontrez des problèmes, consultez `AUTOMAILS_SETUP.md` pour plus de détails.
