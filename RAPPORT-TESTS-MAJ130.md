# Atelier Fayet 33 — MAJ130

Préparée le 2 décembre 2026 sur MAJ129. Aucun changement de production ni déploiement effectué.

## Livré

- Alerte basée sur les commandes validées pendant la semaine civile passée, selon la date de validation et l’heure de Paris du serveur. Exclusion des ruptures, commandes supprimées, ouvertes et de la commande éditée. Conservation du filtrage des articles réservés et de la reconnaissance des huiles en cuve.
- Correction ciblée du faux conflit d’une journée sans cibles : SQL NULL et JSON null sont normalisés pour la comparaison ; zéro et ligne absente restent distincts. Les vrais conflits restent refusés. La définition originale est sauvegardée et ses ACL conservées.
- Diagnostic de lecture seule pour une installation dont le moteur aurait une autre forme.

**Deuxième modèle PDF mis de côté à la demande de l’utilisateur.** L’extracteur existant est strictement conservé.

## Tests locaux

| Test | Résultat |
| --- | --- |
| Reproduction avant correction | La création de cibles sans ligne existante échoue avec le faux conflit dans le moteur fourni |
| Journée sans PDF | Création manuelle réussie après correction |
| Modification habituelle | Correction d’une cible existante réussie |
| Concurrence | Deuxième écriture avec ancien état refusée ; première correction conservée |
| Zéro et absence | Une ligne de zéros ne peut pas être écrasée en présentant un état absent |
| Validation | Quantité négative refusée |
| Droits | Collaborateur sans délégation refusé ; délégation des quantités conservée, sans droit de modifier les pictogrammes |
| Migration | Réexécution sans double sauvegarde ; ACL de la fonction conservées |
| Semaine de commande différente | Une validation pendant la semaine passée est retrouvée même si le libellé de la commande correspond à une semaine future |
| Faux doublons | Commandes de cette semaine, ouvertes et supprimées exclues ; article différent exclu |
| Rupture | Article déclaré non livré exclu |
| Permissions des articles | Produit réservé masqué au collaborateur et visible au modérateur ; invité refusé pour cette vérification |
| Ancien historique | Commande sans date de validation retrouvée par sa semaine, avec signalement de l’incertitude |
| Interaction commande | Popup sur saisie et huile en cuve ; annulation sans écriture ; confirmation conservée |
| Formulaire de cibles sans PDF | État attendu avec base null et quantités initiales zéro transmis correctement, pictogramme conservé |
| Compilation | TypeScript et Vite réussis |
| Parseur PDF | Fichier identique à MAJ129 ; aucune modification de l’extraction existante |

## Méthodes et limites

Les tests SQL utilisent PGlite isolé, des fixtures de rôles/comptes/commandes et les définitions de la chaîne d’identité et du moteur `workshop_save_service_targets` fournies précédemment. Le lecteur de cibles simule l’absence SQL de ligne, et le relais86 contrôlé transmet l’état JSON de base : ce parcours reproduit le faux conflit puis vérifie la correction du moteur réel fourni. Les helpers de catalogue, certains moteurs86 et le lecteur PC restent des substituts contrôlés dans les tests repris de MAJ129. Les contrôles de MAJ129 ont été rejoués avant les nouveaux scénarios.

Les interactions TSX sont testées avec React/JSDOM, réponses Supabase contrôlées et composants réels. Elles vérifient les paramètres de formulaire et l’absence d’enregistrement après annulation. Aucun test visuel complet dans un navigateur physique, échange réel entre appareils ou appel à Supabase de production n’est revendiqué. La date de contrôle SQL est calculée relativement au serveur, sans dépendre de l’horloge du poste utilisateur.

Le correctif d’installation recherche une seule comparaison connue dans la définition actuellement installée. Une autre forme entraîne un arrêt transactionnel pour analyse ; il n’écrase pas une fonction inconnue. Les procédures de synchronisation, import PDF, vente, notification, affectation, invitation et récupération de compte de MAJ129 ne sont pas réécrites.

Aucune dépendance de production, API payante, fonction Edge ou clé supplémentaire. Le nombre de vérifications de commande reste le même ; seule la fenêtre historique change. Les quotas globaux ne sont pas mesurés.
