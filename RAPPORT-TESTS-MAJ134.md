# Atelier Fayet 33 — MAJ134

Préparée le 4 décembre 2026 sur la livraison complète MAJ133. Aucun déploiement ni écriture de production.

## Modifications livrées

- Champ de commentaire par article replié par défaut dans Modifier la liste, avec indicateur renseigné. Le repli ne supprime pas la saisie et ne déclenche pas la sauvegarde.
- Ordre de lecture restauré : produit, commentaire facultatif, quantité tout à droite. Même composant pour commandes ouvertes et validées.
- Poste informatique de gestion sur support métallique, tablette clavier sous l’écran, colonne et quatre roulettes. Le bureau Organisation est conservé. Le plan et le fond de Mon poste partagent le même SVG.

## WorkOrder : limite vérifiée

L’ouverture dans l’onglet courant est conservée. Le contrôle réseau du lien WorkOrder a renvoyé une redirection vers la connexion Google ; les réponses de cette connexion comportent `X-Frame-Options: DENY`. Cela empêche de garantir une iframe avec notre barre Retour, notamment lorsqu’une authentification est nécessaire. Le code d’Atelier ne peut pas ajouter son bouton au document externe après une navigation complète.

Aucune iframe inutilisable ni interception d’authentification n’est introduite. Aucun proxy, modification des en-têtes distants ou affaiblissement de la sécurité de session. Un autre onglet pourrait conserver Atelier ouvert ; cela reste un choix distinct de l’onglet courant demandé précédemment. Aucun résultat de session WorkOrder authentifiée n’est revendiqué. La page distante peut aussi appliquer des règles supplémentaires après connexion.

Référence technique : [MDN — X-Frame-Options](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/X-Frame-Options). Le mode DENY interdit l’intégration dans un cadre. Le contrôle réseau ci-dessus est une observation directe, pas une validation complète du service tiers.

## Tests locaux

| Vérification | Résultat |
| --- | --- |
| Compilation de l’application | TypeScript/Vite réussis |
| Zone de commentaire | Détails fermés à l’ouverture et à la réouverture du formulaire ; ouverture volontaire sans focus automatique du textarea |
| Saisie puis repli | Texte conservé, envoyé une seule fois à `workshop_save_order133` lors de l’enregistrement |
| Caractère facultatif | Champ non obligatoire, limite de 500 caractères conservée |
| Commande ouverte | Commentaire associé au bon produit ; quantité dans le dernier élément de la ligne |
| Commande validée | Même ordre produit/commentaire/quantité ; texte conservé |
| Droits | Champ désactivé pour un collaborateur consultant une commande validée |
| Pictogramme de gestion | Support, écran, tablette clavier et quatre roulettes présents dans le SVG |
| Mon poste | SVG identique à celui du plan pour une même affectation |
| Bureau Organisation | Variante distincte conservée |
| WorkOrder | URL HTTPS, target=_self et refus de navigation après confirmation refusée conservés ; aucune nouvelle iframe ou popup |
| Non-régression par comparaison | Les fonctions SQL/Edge, extracteurs PDF, cibles, horaires En réunion, tâches communes et calculs ne sont pas modifiés |

Tests des composants réels avec React/JSDOM, réponses Supabase contrôlées et catalogues indépendants neutralisés dans le harnais. Les assertions portent sur l’état des éléments details, les interactions, le payload de sauvegarde et l’ordre du DOM. Elles ne constituent pas une mesure de mise en page sur téléphone réel. Le nouveau SVG a été rendu en PNG et inspecté visuellement. Les quantités sont placées dans une colonne finale automatique et alignée à droite ; le commentaire peut se répartir sur plusieurs lignes sur mobile.

Pas de téléphone physique, de navigateur complet ou de synchronisation réelle entre plusieurs appareils. Le moteur SQL133 n’est pas remplacé et ses tests précédents ne sont pas présentés comme une nouvelle validation en production.

## Périmètre et installation

Quatre fichiers source sont modifiés : `order-requests.tsx`, `order-line133.tsx`, `update133.css`, `management-model133.tsx`. Les autres sources et ressources, les dépendances, les configurations et les fonctions Edge sont conservées. Aucun nouveau SQL, droit ou champ de base de données. Le SQL133 reste un prérequis, disponible dans la livraison133.

Aucune dépendance de production, API payante, nouvelle requête périodique ni abonnement. Les anciens guides et SQL sont exclus de ce nouveau ZIP uniquement ; cela ne retire rien de la base existante. Les fichiers d’essai, journaux de diagnostic et rendus intermédiaires ne sont pas inclus.
