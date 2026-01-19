PRD – Assistant Email IA → Résumé Quotidien Telegram
1. Contexte & objectif
L’utilisateur veut une application qui:

Récupère tous les emails non lus de sa boîte Gmail (inbox, non archivés) sur une période définie (par défaut, les dernières 24h).
​

Classe automatiquement chaque email dans 5 catégories: Critique, Urgent, Important, Informatif, Spam.
​

Génère chaque jour à 9h un résumé clair et actionnable envoyé sur Telegram (WhatsApp éventuellement plus tard).
​

Le PRD se concentre sur le quoi et le pourquoi, pas sur l’implémentation technique détaillée.

2. Utilisateur cible & problèmes
2.1 Utilisateur cible
Professionnel tech / indépendant (automation, trading, IA).

Reçoit un volume d’emails suffisant pour générer de la charge mentale.

Utilise Gmail comme boîte principale.
​

Souhaite réduire le temps passé à trier et prioriser les emails.

2.2 Problèmes à résoudre
Trop d’emails, difficulté à voir ce qui est vraiment important / urgent.
​

Perte de temps dans le tri manuel, surtout le matin.

Manque de vision globale quotidienne (“où sont les 3 trucs à faire maintenant ?”).

Fatigue décisionnelle liée à la boîte de réception.
​

2.3 Objectif produit
Fournir chaque jour un résumé structuré des emails non lus.

Mettre en évidence:

Les emails critiques à traiter immédiatement.

Les actions à effectuer.

Ce qui peut être ignoré ou archivé.
​

3. Périmètre fonctionnel
3.1 Sources & filtres
Source unique: compte Gmail de l’utilisateur.
​

Emails à traiter:

Uniquement les emails non lus.

Inbox uniquement (ignorer les emails déjà archivés).
​

Par défaut: emails reçus dans les 24 dernières heures (ou depuis le dernier rapport).

3.2 Classification des emails
Chaque email doit être classé dans une des 5 catégories:

Critique

Urgent

Important

Informatif

Spam

L’algorithme (IA + règles) doit évaluer:

Le contenu (sujet + corps).
​

L’expéditeur (contact VIP, client, robot, newsletter, etc.).
​

La présence de mots-clés d’urgence ou d’actions.
​

L’objectif est de réduire au maximum le bruit dans les catégories hautes (Critique/Urgent).

4. Règles métier de classification
4.1 Critique
Un email est Critique si:

Il signale une panne, un incident, un problème bloquant (prod down, sécurité, incident client…).
​

Il contient des mentions explicites comme:

“URGENT”, “CRITIQUE”, “EMERGENCY”, “DOWN”, “PRODUCTION”, “incident”, “erreur critique”.
​

Il nécessite idéalement une réponse ou une action en moins de 2h.

Il provient potentiellement d’un expéditeur très important (patron, client majeur, partenaire clé).
​

4.2 Urgent
Un email est Urgent si:

Il contient des notions de deadlines proches:

“avant ce soir”, “demain”, “deadline”, “asap”, “dans la journée”.
​

Il demande une décision, validation ou réponse rapide.

La conséquence d’un retard est gênante mais non critique.

Délai de traitement souhaité: < 24h.

4.3 Important
Un email est Important si:

Il nécessite une action ou un suivi, mais sans contrainte de temps immédiate.

Exemples:

Documents à lire, tâches à intégrer dans un backlog.

Informations importantes sur des projets en cours.

4.4 Informatif
Un email est Informatif si:

Il n’y a pas d’action explicite attendue.

Il est principalement destiné à l’information:

Newsletters, rapports automatiques, confirmations, notifications.
​

4.5 Spam
Un email est Spam si:

Il s’agit clairement de marketing de masse ou d’envois non sollicités.

Présence de signaux comme:

“unsubscribe”, “désinscription”, tracking marketing.
​

Expéditeur typique: noreply@, no-reply@, notifications@ ou domaines connus comme publicitaires.
​

5. Sortie attendue (rapport quotidien)
5.1 Format général (Telegram)
Chaque jour à 9h, l’utilisateur reçoit un message Telegram sous cette forme:

text
📊 RÉSUMÉ EMAILS NON-LUS – {DATE}

🔴 CRITIQUE ({N})
- [Expéditeur] Sujet (HH:MM)
- ...

🟠 URGENT ({N})
- [Expéditeur] Sujet (HH:MM)
- ...

🟡 IMPORTANT ({N})
- [Expéditeur] Sujet (HH:MM)
- ...

🔵 INFORMATIF ({N})
- {N} emails (liste partielle ou simple compteur si très nombreux)

⚫ SPAM ({N})
- {N} emails (détaillés ou non, selon volume)

💡 PRIORITÉS DU JOUR:
1. ...
2. ...
3. ...

🔗 Ouvrir Gmail: {URL vers inbox}
Les emails sont groupés par urgence, ensuite triés par heure (récent en haut).
​

Le rapport met en avant un Top 3 des actions prioritaires (surtout à partir de Critique/Urgent/Important).
​

Le message doit rester sous la limite de taille de Telegram.
​
​

5.2 Contenu minimal par email
Pour chaque ligne d’email affichée:

Expéditeur (nom ou email).

Sujet (éventuellement tronqué).

Heure de réception.

Pas besoin du corps complet dans le rapport (juste pour IA côté backend).
​

6. Roadmap produit (phases)
6.1 MVP – “Ça marche”
Objectif: rapport quotidien fonctionnel et utile.

Fonctionnalités obligatoires:

Trigger quotidien à 9h.
​
​

Récupération des emails non lus (24h, inbox, non archivés) depuis Gmail.
​

Classification IA en 5 niveaux pour chaque email.
​

Agrégation, tri et génération du message texte.
​

Envoi du message sur Telegram.
​

Logging minimal des exécutions (succès/erreur, nombre d’emails).
​

Pas encore:

Pas de base de données complexe.

Pas de feedback utilisateur.

Pas de gestion d’erreurs avancée.

6.2 V1 – “Production perso”
Objectif: robustesse, persistance, réduction du bruit.

Ajouts fonctionnels:

Persistance des IDs des emails déjà traités pour éviter les doublons.
​

Déduplication de threads et de mails quasi-identiques.

Règles plus fines sur le spam (noreply, newsletters, etc.).
​

Amélioration du rapport:

Statistiques (totaux, répartition par urgence).

Gestion des gros volumes (ex: limiter détails sur Informatif/Spam).
​

Meilleure gestion des erreurs:

Messages explicites en cas de problème de connexion Gmail ou IA.
​

6.3 V2 – “Ça apprend de toi”
Objectif: apprentissage et personnalisation.

Ajouts fonctionnels:

Mécanisme de feedback utilisateur (via Telegram) pour corriger la classification.
​

Profil d’expéditeur (VIP scoring) basé sur:

Historique d’urgences.

Feedback utilisateur.

Fréquence de contact.
​

Prompt IA adaptatif qui prend en compte:

Listes de VIP.

Cas de sur-classification / sous-classification passés.
​

Nettoyage automatique (ex: archiver certains Spam/Informatif après X jours).
​

Statistiques historiques (analytics simple).

6.4 Hors-périmètre (future)
Auto-rédaction de réponses.
​

Intégration calendrier.
​

Application mobile dédiée.
​

Partage multi-utilisateurs avancé.
​

7. Contraintes & exigences non fonctionnelles
Confidentialité: le contenu des emails doit être traité de manière sécurisée (pas de stockage non nécessaire du corps complet, éviter logs sensibles).
​

Fiabilité:

Le rapport doit arriver tous les jours à 9h ou remonter un message d’erreur en cas d’échec.
​

Performance:

Capable de gérer au moins quelques dizaines d’emails non lus/jour sans dépasser des délais raisonnables.
​

Coût:

Utilisation d’un modèle IA peu coûteux (type GPT-4o mini ou équivalent).
​

8. Interfaces attendues (haut niveau)
8.1 Entrées
Gmail API:

Authentification OAuth / accès en lecture aux emails.
​

8.2 Services internes
Service de classification IA:

Entrée: sujet + corps + métadonnées (expéditeur, date).

Sortie: urgency, reason, suggested_action.
​

8.3 Sorties
Message Telegram quotidien:

Contient le résumé structuré décrit plus haut.
​

9. Critères de succès
9.1 Pour le MVP
L’utilisateur reçoit tous les jours à 9h un message Telegram.
​
​

Tous les emails non lus (24h, inbox) sont présents dans le rapport, classés dans une des 5 catégories.
​

L’utilisateur peut, en < 1 minute, identifier ce qu’il doit traiter en premier (Critique/Urgent).

9.2 Pour V1
Aucun email n’apparaît deux fois dans des rapports consécutifs sans raison.
​

Le spam est significativement réduit dans les catégories hautes.
​

9.3 Pour V2
La qualité de la classification perçue par l’utilisateur s’améliore avec le temps (grâce au feedback et au scoring).
​

Ce PRD peut être directement utilisé par un agent de codage pour:

Définir les workflows (ex. n8n).

Concevoir les prompts IA.

Implémenter les phases MVP → V1 → V2 de manière itérative.