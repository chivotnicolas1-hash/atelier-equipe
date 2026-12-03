# Atelier Fayet 33 — MAJ133

Préparée le 3 décembre 2026 sur la livraison complète MAJ132. Aucun déploiement ou changement de données de production.

## Modifications

1. Commentaires facultatifs de 500 caractères sur chaque ligne de commande. Saisie dans Modifier la liste, affichage à droite de la ligne dans les commandes ouvertes et validées et reprise dans l’export PDF. Les commentaires survivent à l’ajout d’un article depuis le catalogue.
2. Dernière cible de vente centrée lorsque leur nombre est impair, uniquement à une largeur maximale de 700 px. Les contrôles qualité ne participent pas au calcul. Même principe pour les cibles de l’écran atelier sur mobile.
3. Un composant WorkOrder partagé utilise l’URL HTTPS existante et l’onglet courant. Suppression du mécanisme popup/about:blank. La confirmation nécessaire est effectuée avant la navigation ; les comptes invités conservent leur démonstration.
4. Pictogrammes SVG isométriques distincts pour le comptoir de gestion et le bureau d’organisation ; réutilisation exacte dans le plan et le fond de Mon poste.
5. En réunion dans l’import et la modification des horaires. Détection textuelle avec vérification manuelle ; journée non disponible à l’atelier, sans créneau ni affectation. Le libellé est partagé avec les vues horaires.

## Résultats locaux

| Vérification | Résultat |
| --- | --- |
| Compilation de l’application | TypeScript/Vite réussis |
| Commentaire facultatif et limite | Champ non obligatoire, limite de 500 caractères, type et longueur contrôlés en SQL |
| Sauvegarde de commande | Création, modification, effacement et conservation du commentaire après ajout d’une autre ligne |
| Métadonnées | Auteur d’origine et identifiants conservés par le moteur existant, une seule nouvelle version |
| Concurrence de commande | Version périmée refusée, sans écrasement du commentaire |
| Lignes réservées | Lignes et commentaires cachés conservés en base mais non révélés au collaborateur ; tentative de modification refusée |
| Commande validée | Modification collaborateur refusée ; correction administrateur suit le moteur existant |
| Invité/suspension/anonyme | Nouveaux accès d’écriture refusés dans les scénarios SQL |
| Interface de commande | Pas de clavier automatique, champ distinct par article, sauvegarde unique, blocage pendant l’écriture, réouverture et lecture après validation |
| Cibles impaires | Scénarios de 5, 6 et 7 ventes : dernière case marquée uniquement si nécessaire, qualité exclue |
| Portée mobile | Règles CSS limitées à 700 px et sélecteurs renforcés contre les règles globales précédentes |
| WorkOrder | URL existante et target=_self ; confirmation avant navigation, refus et état occupé sans navigation, aucun appel de popup dans le composant |
| Gestion en 3D | Deux variantes distinctes, même SVG entre Mon poste et pictogramme ; rendu PNG contrôlé visuellement |
| Réunion dans le PDF d’horaires | Reconnaissance dans une fixture de planning hebdomadaire, journée décochée par défaut, sélection volontaire, payload meeting avec créneaux vides |
| Réunion en SQL | Import mixte / réunion seule / import normal, objectifs et ratios, saved/skipped conservés, remplacement et journée confirmée protégés |
| Échec d’import | Une erreur ultérieure annule intégralement les modifications de journées et d’objectifs du même appel |
| Modification manuelle | Présent → réunion → présent et conflit de version vérifiés avec le moteur fourni |
| Installation SQL | Réexécution sans doublon ; vérification133 exécutée, tous les indicateurs true |
| Export PDF | Génération réelle avec commentaire et ligne sans commentaire ; extraction du texte et rendu visuel vérifiés |

## Méthodes et limites

Les tests SQL utilisent PGlite isolé, avec les définitions fournies de `workshop_save_order_before59`, des wrappers de commande90, de `order_view90`, de `workshop_save_schedule` et le script125 de formation. Des helpers contrôlés reproduisent l’identité, les droits et la visibilité réservée. Le moteur complet d’import n’étant pas dans le diagnostic récupéré, ses décisions de sauvegarde/refus sont représentées par une fixture contractuelle : les nouveaux wrappers sont testés, pas la totalité du moteur d’import de production. L’ordre des arguments du moteur simulé diffère volontairement pour vérifier l’appel par noms de paramètres.

Les composants réels sont testés avec React/JSDOM et réponses serveur contrôlées. Les catalogues indépendants sont remplacés par des composants neutres dans ce harnais. Les tests de réunion utilisent une fixture textuelle Orquest ; aucun nouveau PDF d’horaires n’a été fourni pour cette mise à jour. Le centrage mobile est vérifié sur les classes/règles et leur portée, pas par un moteur de mise en page de navigateur physique. Les nouveaux SVG et le PDF d’export ont été rendus et examinés.

Aucun téléphone physique, service distant WorkOrder, association Android, navigateur complet, authentification ou synchronisation réelle entre plusieurs appareils n’est présenté comme testé. Le réglage du système qui associe une URL à une application peut prendre la main ; le code produit uniquement une navigation HTTPS normale dans l’onglet courant. La déconnexion PC à la sortie de page reste le mécanisme de sécurité antérieur.

## Sécurité et ressources

Les nouvelles commandes utilisent `actor129`, les contrôles de rubrique et les moteurs d’écriture existants. Le wrapper de commande ajoute seulement le commentaire sur les articles nettoyés par le moteur ; les lignes réservées retournées au client restent celles autorisées par le lecteur existant. Les textes sont affichés comme texte React, pas comme HTML.

Le statut meeting est ajouté à la contrainte existante sans retirer ses valeurs. Aucun horaire ni commande n’est réécrit lors de l’installation. Les étapes intermédiaires d’enregistrement sont dans la même transaction. Les fonctions sont SECURITY DEFINER avec search_path vide, accès anonyme retiré ; aucun accès direct à une nouvelle table n’est ajouté.

Aucune dépendance de production, clé, API payante, fonction Edge ou abonnement supplémentaire. Les nouveaux pictogrammes sont du SVG local. Une commande garde un seul appel de sauvegarde ; l’import de réunions délègue une petite opération par journée concernée dans la même transaction, sans nouvelle boucle réseau. Les quotas globaux ne sont pas mesurés.

Les ponts, le glisser-déposer, les positions de postes, les composants des tâches communes/messages131 et l’extracteur des deux modèles de cibles132 ne sont pas réécrits. Le rapport ne prétend pas refaire une validation exhaustive de toutes les fonctions antérieures.
