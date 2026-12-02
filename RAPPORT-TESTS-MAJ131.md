# Atelier Fayet 33 — MAJ131

Préparée le 2 décembre 2026 sur MAJ130. Aucun déploiement ni modification de données de production.

## Modifications

- Retrait personnel des messages déjà envoyés entre encadrants, avec confirmation. La copie de notification de cet utilisateur est retirée par la fonction de suppression existante ; les autres destinataires, l’auteur et les programmations futures restent inchangés.
- Tâches communes affichées en liste : case à gauche pour terminer/réouvrir l’ensemble, sous-actions dépliables, destinataires et échéance visibles, filtres À faire/Terminées/Toutes.
- Une projection des mêmes tâches dans Mes tâches pour leurs destinataires, sans création de doublons dans les tâches individuelles. Compteurs et priorités personnelles incluent ces tâches une seule fois.
- Vérifications de droits, de version de tâche et d’attribution sur les nouveaux points de validation SQL. Lecture partagée par les deux vues, réponse de mutation appliquée immédiatement et lectures anciennes ignorées pendant une écriture.

## Résultats locaux

| Test | Résultat |
| --- | --- |
| Compilation | TypeScript et Vite réussis |
| Multi-attribution | Les deux destinataires peuvent terminer/réouvrir la même tâche et lire le même état |
| Non-destinataire | Consultation possible mais validation refusée, même avec un ancien helper simulé permissif |
| Encadrant non destinataire | Validation autorisée, sans projection dans ses tâches personnelles |
| Administration et modération | Validation conservée |
| Invité/directeur/suspension/anonyme | Validation refusée ; invité servi par la démonstration en lecture seule |
| Sous-actions | Modification ciblée, cases partielles et champs supplémentaires conservés |
| Validation globale | Toutes les sous-actions mises à jour dans une seule transaction et une seule version |
| Concurrence | Tâche ou attribution périmée refusée, rechargement sans écrasement silencieux |
| Attribution simple ancienne | Normalisée et reconnue comme attribution personnelle |
| Toute l’équipe | Projection et validation pour les collaborateurs concernés |
| Tâche supprimée | Absente des lectures et non validable |
| Absence de duplication | Identifiant partagé conservé ; aucune tâche individuelle créée par la projection |
| Interface personnelle | Même tâche dans les deux sections, compteur diminué puis augmenté à la réouverture ; tâche individuelle inchangée |
| Gestion existante | Création multi-actions, échéance, attribution multiple, édition et suppression reliées aux RPC existants |
| Messages | Retrait du seul historique courant, idempotence, nettoyage de sa copie de notification, autres copies conservées |
| Programmation future | Non retirable par le nouveau bouton ; ancien formulaire de l’auteur conservé |
| Message sans droit d’accès | Suppression refusée |
| Table d’historique | RLS activée, pas de lecture directe client, identité issue de auth.uid |
| Réinstallation | Script exécuté deux fois sans doublon ni action métier |

## Méthodes et limites

Les tests SQL utilisent PGlite isolé, la chaîne d’identité fournie et les définitions précédemment transmises de `workshop_common86`, `workshop_common_assign94`, `workshop_scheduled83` et du mécanisme de suppression de notification. Des fixtures reproduisent les tables et des helpers contrôlés représentent certains anciens lecteurs et droits d’encadrant. Un ancien helper volontairement permissif vérifie notamment que le nouveau point de validation refuse quand même une personne non affectée. Les vérifications SQL129/130 sont rejouées avant les scénarios131.

Les composants réels sont testés avec React/JSDOM et réponses Supabase contrôlées : navigation vers Mes tâches, validation et réouverture des deux vues, sous-actions, compteur, gestion et confirmation de suppression des messages. Ces interactions ne constituent pas un test visuel complet dans un navigateur physique. Les RPC de gestion anciens sont vérifiés côté interface ; leurs moteurs SQL complets ne sont pas tous disponibles dans le diagnostic fourni et ne sont pas présentés comme retestés intégralement.

Pas de téléphone physique, échange réseau réel entre appareils, livraison push ou accès à Supabase de production. Les contrôles après installation sont indiqués dans le guide. Les états des tâches sont partagés en base ; les autres appareils les reprennent au cycle de synchronisation existant, environ 20 secondes.

## Sécurité et ressources

Les nouvelles commandes recontrôlent l’identité active, la suspension/bannissement et les destinataires. Elles sérialisent l’attribution et la mise à jour des sous-actions et refusent les versions périmées. Les attributs `mine` et `can_tick` envoyés au navigateur ne donnent aucun droit d’écriture : l’autorisation est recalculée côté SQL. Les fonctions de gestion antérieures et les autres rubriques sont conservées.

Le retrait des messages est personnel. Une table privée lie uniquement utilisateur et message retiré, avec clés étrangères ; son accès client direct est fermé. Le lecteur garde les règles d’accès antérieures et masque uniquement les retraits de auth.uid. Le message source et les autres copies restent disponibles.

Les tâches communes existantes ne sont pas migrées vers des copies individuelles. Leurs titres, identifiants, destinataires, échéances et sous-actions restent stockés dans les structures existantes. Les relances Déchets conservent leur suivi spécialisé. Les modifications de MAJ130, notamment les cibles et l’alerte sur les commandes de la semaine passée, ne sont pas réécrites.

Aucune dépendance de production, API payante, nouvelle clé, fonction Edge ou abonnement. Une lecture partagée des tâches alimente le compteur et les deux vues, avec le cycle existant ; les retraits personnels ajoutent une petite ligne d’historique. Les quotas globaux ne sont pas mesurés.

## Périmètre des fichiers

Comparaison avec MAJ130 : trois fichiers source modifiés (`common-tasks.tsx`, `scheduled83.tsx`, `workshop.tsx`) et trois fichiers source ajoutés (état partagé, ligne de tâche et styles131). Les autres sources, les ressources publiques, les fonctions Edge, les dépendances et la configuration de build sont identiques. Deux SQL131 et la documentation courante accompagnent le ZIP. Les anciens guides et SQL130 sont retirés de cette livraison uniquement ; leur installation en base reste nécessaire. Le script de vérification131 a aussi été exécuté dans la base de test : tous ses indicateurs valent `true`.
