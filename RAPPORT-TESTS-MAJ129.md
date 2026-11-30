# Atelier Fayet 33 — MAJ129

Préparée le 1er décembre 2026 sur les sources complètes de MAJ128. Aucun déploiement, accès à Supabase de production, envoi réel ou migration de production n’a été effectué.

## Modifications

1. Notifications obligatoires uniquement sur les appareils mobiles réels ; exemption PC fondée sur la détection d’appareil existante. Les droits d’accès PC ne changent pas. Inscription du service worker indépendante du montage de l’espace privé pour la première activation mobile.
2. Bibliothèque vectorielle des pictogrammes des cibles, avec radiateur de refroidissement, seringue et pare-brise. Choix enregistré par cible, synchronisé et repris dans l’écran atelier. Création administrateur et modification administrateur/modérateur ; les délégations de quantités restent limitées aux quantités.
3. Vérification préventive de la commande de la semaine suivante avant ajout ou hausse, y compris les cuves dont le libellé de volume varie. Une annulation n’enregistre pas l’ajout. Les restrictions de visibilité existantes restent appliquées côté serveur.
4. Résultat OCR unique automatiquement appliqué au champ ; plusieurs possibilités à choisir. La photo de lecture reste locale et est libérée après remplissage.
5. Retrait de la récupération personnelle par code, demande d’aide par ID conservée, accès des anciennes fonctions de code fermé. Code Edge de fermeture HTTP410 fourni. La réinitialisation administrateur est préservée.
6. Démonstration invité sur les composants collaborateur, avec données fictives, congé d’essai en mémoire et lecteur limité au seul signalement choisi. Sélection administrateur sans dépendance à une ancienne adresse mail.

## Résultats locaux

| Vérification | Résultat |
| --- | --- |
| TypeScript et Vite | Compilation réussie |
| Obligation PC | Espace ouvert sans permission et sans RPC de contrôle obligatoire |
| Obligation mobile | Refus bloquant ; Échap sans effet ; ouverture après activation ; révocation rebloquante |
| Pictogrammes | Radiateur choisi à la création et seringue à la modification, paramètres transmis et rafraîchissement demandé |
| Droits SQL | Admin crée, admin/modérateur modifient ; collaborateur/invité/anonyme/suspendu refusés pour ces modifications |
| Table de pictogrammes | RLS activée, aucun accès direct client ; lecteurs limités aux RPC autorisés |
| Concurrence | Conflit de pictogramme détecté ; échec du moteur de quantité sans changement résiduel d’icône ; retour automatique testé |
| Écran PC | Lecteur avec jeton valide enrichi ; mauvais jeton refusé ; écran indisponible non enrichi |
| Doublon sur saisie | Popup de semaine suivante, annulation conservant le formulaire sans écriture ; confirmation enregistrant |
| Doublon sur cuve | Même vérification exercée depuis le plan d’huile ; annulation sans ajout |
| Correspondances | Volumes de livraison en cuve rapprochés ; conditionnements distincts conservés ; hausses, diminutions, renommages et ruptures testés |
| Visibilité des doublons | Filtre existant réutilisé ; article réservé masqué au collaborateur et visible au modérateur ; invité et rubrique fermée refusés |
| Scanner | Résultat unique auto-rempli, aperçu libéré ; ambiguïté au choix ; aucune photo ni mutation de signalement envoyée par le scanner |
| Mot de passe oublié | Demande par ID via le mécanisme existant, sans champ de code ni appel à workshop-recovery |
| Ancien code | Appels des anciennes fonctions fermés ; invalidation utilisée par l’administrateur toujours autorisée |
| Fonction Edge retirée | Génération/réinitialisation renvoient410 ; origine non autorisée403 ; GET405 et prérequête204 ; aucune opération Auth |
| Invité | Interface collaborateur et affectation fictive, objectif/réalisé fictifs ; données de l’équipe du fixture non affichées |
| Congé invité | Simulation, sans RPC de création/modification, demande affichée en attente localement |
| Déchets invité | Deux demandes fictives et rack local en lecture seule |
| Signalement invité | Liste et détail du seul choix administrateur ; photos autorisées ; autre ID et autres rôles refusés par le lecteur dédié |
| Sélection de la fiche | Administrateur autorisé pour une fiche d’administrateur ; autres rôles refusés ; bouton relié au nouveau sélecteur |
| Réinstallation SQL | Script exécuté deux fois sans doublon ni envoi historique |
| Diagnostic | Script de lecture seule exécuté ; tous les indicateurs à true dans la base de test |
| Dépendances | package.json et package-lock.json identiques à MAJ128 ; aucune dépendance de test livrée |

## Méthodes et limites

Les nouveaux SQL sont exécutés dans PGlite/PostgreSQL isolé avec comptes, rôles, tables et données fictifs. La chaîne d’identité fournie précédemment et la fonction existante `order_view90` sont réutilisées. Les anciens moteurs de création/sauvegarde des cibles, le contrôle des rubriques, les helpers de qualification des lignes et le lecteur PC126 sont représentés par des substituts contrôlés pour exercer les nouveaux contrôles et les annulations ; ce n’est pas un test de bout en bout de l’ensemble des migrations historiques. L’accès aux anciens codes est vérifié par leurs privilèges, sans utilisation d’un compte réel.

Les interactions TSX sont exercées avec React, JSDOM et les composants réels : ouverture des formulaires, saisie, clics, annulation et paramètres de RPC. Les réponses Supabase, la permission et l’abonnement Push sont simulés. Pour tester le remplissage automatique, la capture et la réponse OCR sont contrôlées ; les fonctions réelles de cadrage et de préparation de l’image de MAJ128 restent inchangées. Aucun nouveau taux de reconnaissance sur des plaques réelles n’est annoncé.

La fonction Edge de fermeture est transpilée et exécutée avec des requêtes HTTP locales et environnement contrôlé. Aucune clé privée n’est utilisée et aucune mise à jour Auth n’est appelée.

Chromium présent sous forme de lanceur ne disposait pas de son exécutable ; son téléchargement a échoué. Les tests d’interactions ci-dessus ne sont donc pas des tests visuels complets en navigateur. La caméra physique, les notifications livrées sur téléphone, les échanges réels entre deux appareils, les réglages système et les quotas globaux ne sont pas vérifiés ici. Le guide indique les contrôles à faire après installation.

## Préservation et sécurité

Comparaison des sources, ressources publiques et fonctions Edge avec MAJ128 : 191 fichiers identiques, 18 modifiés, six ajoutés et l’ancien composant de récupération personnelle supprimé. Les ressources publiques, modèles de ponts, déplacement des non-affectés, moteur de permissions des affectations et trois autres fonctions Edge sont inchangés. Le fichier de configuration Supabase documente seulement la fermeture de workshop-recovery.

Les nouveaux lecteurs/mutations vérifient l’identité, la suspension et le bannissement. La table privée de pictogrammes n’est pas exposée directement. Le lecteur invité n’accepte que le rôle Invité actif et la fiche liée dans `workshop_guest_settings` ; l’ancien choix est conservé. Le sélecteur vérifie à nouveau les droits administrateur côté SQL. Les anciennes règles d’écriture des autres rubriques ne sont pas étendues aux invités.

Les formulaires de congé de démonstration utilisent uniquement un état React en mémoire. Les informations fictives ne sont pas ajoutées aux compteurs, demandes ou notifications de l’équipe. Les catalogues/configurations continuent à être consultés selon les droits existants. La présentation de données fictives n’est pas présentée comme une refonte de tous les anciens lecteurs de démonstration côté serveur.

La vérification de doublon réutilise le filtrage de commandes et les permissions existants. Elle reste une aide préventive : elle n’interdit pas une confirmation volontaire et ne verrouille pas deux semaines pendant le temps où le popup reste ouvert. Les moteurs de sauvegarde existants conservent leurs contrôles de version.

Aucune API payante, abonnement, nouvelle clé ou dépendance de production. Une lecture légère des icônes est ajoutée au cycle de synchronisation ; les vérifications de doublon ont lieu lors des ajouts. La lecture obligatoire des notifications est supprimée sur PC. L’impact global sur les quotas gratuits n’est pas mesuré.
