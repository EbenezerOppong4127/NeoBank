# NeoBanks — Répartition de la présentation (3 personnes)

Application bancaire mobile/web (Flutter + PWA) avec backend REST PHP/MySQL.
Chaque partie ci-dessous est indépendante et couvre une couche complète du projet — de quoi présenter 100% de la matière sans chevauchement.

---

## Personne 1 — Architecture & Frontend Flutter

**Ce qu'il faut présenter :**

- **Clean Architecture** : présentation des 3 couches (`domain`, `data`, `presentation`) et pourquoi cette séparation (testabilité, découplage, remplacement du backend sans toucher à l'UI — démonstration vivante : on est passés de SQLite à une API REST sans changer un seul écran).
- **Domain layer** (`lib/domain/`) : entités (`User`, `Account`, `Transaction`), interfaces de repository (contrats abstraits), usecases (`LoginUser`, `TransferFunds`, `TopUpAccount`...).
- **State management avec GetX** : contrôleurs réactifs (`AuthController`, `AccountController`, `LedgerController`), `Obx()`, réactivité (`RxList`, `RxBool`).
- **Design system** : thème premium (couleurs `AppColors`, typographie serif `AppTextStyles`), composants réutilisables (`PremiumButton`, `PremiumTextField`).
- **Navigation** : `AppShell`, bottom nav animée, 5 onglets (Dashboard, Ledger, Insights, Transfer, Profile).
- **Démo à montrer** : parcours complet — landing page → login → dashboard → navigation entre les onglets.

**Fichiers clés à connaître** :
`lib/domain/entities/`, `lib/domain/repositories/`, `lib/domain/usecases/`, `lib/presentation/controllers/`, `lib/presentation/pages/shell/app_shell.dart`, `lib/core/constants/`

---

## Personne 2 — Backend API & Base de données

**Ce qu'il faut présenter :**

- **API REST en PHP** (`api.php`, fichier unique) : routage par paramètre `?action=`, endpoints (`register`, `login`, `logout`, `currentUser`, `changePassword`, `accounts`, `transfer`, `transferExternal`, `topUp`, `transactions`).
- **Authentification par token** : génération de token aléatoire sécurisé (`random_bytes`), stockage en base (`auth_tokens`), validation via header `Authorization: Bearer`.
- **Sécurité des mots de passe** : hashing bcrypt (`password_hash`/`password_verify`) — expliquer pourquoi c'est mieux qu'un simple SHA-256 non salé (résistance aux rainbow tables, coût de calcul ajustable).
- **Schéma MySQL** : 4 tables (`users`, `accounts`, `transactions`, `auth_tokens`), clés étrangères, moteur InnoDB (pourquoi pas MyISAM — support des transactions et contraintes FK).
- **Transactions atomiques** : `beginTransaction()`/`commit()`/`rollBack()` sur les opérations de transfert — expliquer pourquoi c'est critique dans une app bancaire (cohérence des soldes, prévention de pertes d'argent en cas d'erreur mi-parcours).
- **Verrouillage pessimiste** (`SELECT ... FOR UPDATE`) : comment on évite les conditions de course sur les soldes lors de transferts concurrents.
- **Démo à montrer** : tester l'API directement (Postman/PowerShell), montrer une requête `login` puis un appel authentifié `accounts`, montrer le contenu de la base MySQL (phpMyAdmin ou requêtes SQL en direct).

**Fichiers clés à connaître** :
`C:\wamp64\www\neobank\api.php` (ou son équivalent sur le serveur de prod), schéma SQL des 4 tables.

---

## Personne 3 — Fonctionnalités métier, déploiement & PWA

**Ce qu'il faut présenter :**

- **Fonctionnalités bancaires** :
  - Transferts entre comptes propres (checking ↔ savings) et vers un tiers externe.
  - Simulateur de frais/délai (`_TransferEstimate`) : gratuit et instantané en interne, frais de 1.5% + délai d'1 jour ouvré pour un virement externe — expliquer que c'est une simulation réaliste des rails de paiement réels (comme un vrai virement bancaire/SEPA).
  - Top-up (recharge de compte).
  - Page **Insights** (nouveauté) : graphique en anneau (donut chart, dessiné avec `CustomPainter`, sans dépendance externe), catégorisation automatique des dépenses par mots-clés, suivi de budget mensuel avec barre de progression.
- **Déploiement PWA** :
  - Qu'est-ce qu'une PWA (Progressive Web App) : manifest.json, icônes multi-résolution, installable sur mobile comme une app native.
  - Pipeline de build : `flutter build web --release --base-href /neobank/`.
  - Hébergement sur serveur Apache/Ubuntu (`app.achetermoi.com/neobank/`), configuration du sous-dossier, HTTPS obligatoire pour l'installation PWA.
- **Sécurité applicative** :
  - `flutter_secure_storage` pour stocker le token de session côté client.
  - Nettoyage du serveur suite à une tentative d'intrusion détectée (fichier malveillant déguisé en `wp-includes`) — bon exemple concret de sécurité opérationnelle à mentionner.
- **Démo à montrer** : ouvrir l'app sur téléphone via l'URL de prod, montrer l'installation PWA (icône sur l'écran d'accueil), faire un virement en live et montrer l'onglet Insights se mettre à jour.

**Fichiers clés à connaître** :
`web/manifest.json`, `lib/presentation/pages/shell/insights_page.dart`, `lib/presentation/pages/shell/transfer_page.dart`, configuration Apache vhost.

---

## Identifiants de démonstration

- **Email** : `demo@neobank.test`
- **Mot de passe** : `Test1234`
- Compte pré-rempli avec 13 transactions historiques sur ~12 jours pour que le dashboard, le ledger et les insights aient du contenu réaliste dès la démo.

## Conseils pour la présentation

- Chacun peut ouvrir l'app en simultané sur son propre téléphone/laptop pour montrer sa partie sans dépendre des autres.
- Prévoir une transition claire : Personne 1 (architecture/UI) → Personne 2 (API/données, "ce qui se passe quand on appuie sur Login") → Personne 3 (fonctionnalités avancées + où ça tourne en prod).
- Si le jury demande "pourquoi PHP/MySQL et pas Firebase ?" → répondre que ça montre une maîtrise de bout en bout (API custom, SQL, sécurité) plutôt que de déléguer à un service managé.
