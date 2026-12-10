# Rapport MAJ135 — 10 décembre 2026

Livraison préparée à partir de l'archive MAJ134. Aucun accès en écriture à Supabase de production, aucun déploiement Cloudflare et aucune donnée fictive ajoutée en production.

## Modifications

- Camionnette 1,5 t sur le seul poste utilitaire `mecalegere`, reprise dans les composants partagés du plan et de Mon poste. Type et orientation du pont conservés.
- Type de sondage Texte libre, abstention, anonymat par réponse, obligation facultative administrateur, gestion des réponses nominatives et publication des résultats.
- Conservation des lecteurs historiques derrière les nouvelles fonctions pour les sondages à choix. Correction du découpage des options saisies sur plusieurs lignes.
- Deux tables privées avec RLS et sans droits directs pour les clients ; sept RPC authentifiées avec contrôle du rôle côté serveur, verrouillage des sondages et contrôle de version.
- Aucun paquet ajouté ou mis à jour dans l'application. Aucun service externe, secret ou API supplémentaire.

## Tests effectués

### Compilation

`npm run build` : TypeScript et Vite réussis.

### SQL isolé

Exécution dans PostgreSQL embarqué PGlite avec identités de test distinctes : administrateur, modérateur, deux collaborateurs, invité, directeur, compte suspendu et accès anonyme. La migration a été exécutée deux fois.

Les définitions historiques disponibles dans le diagnostic fourni ont été chargées pour la création, la lecture, les votes, la correction et les obligations. Les wrappers SQL et l'identité d'authentification non présents dans ce diagnostic ont été représentés par des adaptateurs de test contrôlés. Il ne s'agit pas d'une réplique complète de la base ni de Supabase Auth.

Résultats réussis :

- Création facultative et obligatoire selon le rôle ; longueur et contenu des réponses validés ; texte vide refusé, abstention autorisée.
- Réponse nominative, réponse anonyme, passage d'une réponse nominative à anonyme et suppression de ses informations nominatives de l'interface.
- Réponses anonymes sans nom, identifiant individuel, version, UID ou dates de correction dans le résultat destiné aux gestionnaires ; anciens lecteurs également protégés.
- Accès direct aux tables privées et exécution anonyme des nouvelles RPC refusés ; comptes en lecture seule et suspendus refusés en écriture dans le contexte testé.
- Réponse concurrente rejetée, correction nominative contrôlée, réponse anonyme protégée contre une correction à partir d'un identifiant deviné.
- Obligation levée par un texte ou une abstention ; ancien vote technique seul insuffisant ; absence de doublon entre obligation directe et bouton lié.
- Suppression d'une réponse nominative rétablissant l'obligation ; rubrique désactivée et fermeture du sondage prises en compte.
- Résultats accessibles aux collaborateurs après fermeture et publication seulement, sans identité des répondants ; absence des textes réels pour l'invité.
- Suppression du sondage avec suppression en cascade des données ajoutées.
- Anciens choix multiples, réponses nominatives, correction historique et contenu de lecture conservés.
- Lecteur de liste historique retournant un tableau JSONB ou un ensemble de lignes compatible.
- Tous les indicateurs du script de vérification135 vrais dans la base isolée.

### Interface React isolée

Tests des composants réels avec JSDOM ; Supabase remplacé par un adaptateur de réponse maîtrisé :

- Création du type texte avec obligation et motif, sans imposer une liste de choix ; navigation vers la bonne fiche.
- Bouton d'envoi désactivé pour un texte vide ; activation par abstention ; anonymat indépendant ; une seule requête lors de l'envoi.
- Événement d'actualisation du contrôle obligatoire ; application débloquée après participation enregistrée.
- Brouillon conservé pendant l'actualisation de fond et lors d'un conflit de version.
- Actions de gestion sur les réponses nominatives, absence d'action individuelle sur les anonymes.
- Création à choix multiples conservant l'ancien RPC et deux options pour deux lignes réellement saisies.
- Camionnette uniquement sur le poste utilitaire ; même SVG dans Mon poste et le plan ; six variantes des autres ponts strictement identiques au rendu SVG précédent.

### Vérification visuelle

Rendu des SVG de la camionnette dans les deux orientations, avec pont deux colonnes et pont ciseaux. Faces de la carrosserie adaptées à l'orientation. Pas de modification des dessins des autres véhicules.

## Limites de validation

Pas de test sur téléphone physique, dans Chrome réel ou sur la session de production ; pas de test réseau entre deux appareils réels. La synchronisation conserve le mécanisme de rafraîchissement existant et ses événements locaux. Les tests isolés ne démontrent pas l'absence de toute régression sur les nombreuses autres pages de l'application. Les vérifications ciblent les composants modifiés et leurs contrats historiques disponibles.

Un essai après installation reste nécessaire avec un compte collaborateur, un modérateur et l'administrateur, notamment pour le rafraîchissement entre appareils et l'affichage dans les thèmes personnels.

## Confidentialité et consommation

L'anonymat masque l'identité dans l'application ; un lien technique au compte est conservé dans la table privée pour les doublons et l'obligation. Le propriétaire du projet Supabase garde son accès technique aux données. Le texte saisi n'est pas expurgé automatiquement d'un nom que le répondant y écrirait.

Les calculs graphiques sont locaux. Les réponses et le réglage obligatoire utilisent Supabase existant. Une réponse est limitée à 4000 caractères, un seul enregistrement par compte et sondage, et les lectures reprennent la cadence existante. Pas de nouveau timer, stockage d'images, intelligence artificielle ou fournisseur payant. La consommation exacte dépend du nombre de sondages et d'utilisateurs ; le maintien dans les quotas gratuits existants ne peut pas être garanti sans connaître leur utilisation actuelle.

## Contenu de livraison

Code complet, ressources publiques, fonctions Edge précédentes inchangées, configuration existante, migration135, vérification en lecture seule et guide actuel. Dépendances locales, build, essais, journaux, diagnostics personnels, anciens guides/SQL, archives imbriquées et `_redirects` exclus.
