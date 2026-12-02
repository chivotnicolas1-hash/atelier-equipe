# Atelier Fayet 33 — MAJ132

Import des cibles du jour, préparé le 2 décembre 2026 sur MAJ131. Aucune intervention sur Supabase ou Cloudflare de production.

## Diagnostic et correctif

L’ancien `daily-targets-parser.ts` rejetait les deux PDF fournis avec « Tableau A4 centre non reconnu ». La reproduction a été effectuée avec les objets de texte extraits des deux fichiers par la version de PDF.js utilisée dans l’application. Les contraintes en cause étaient l’ordre fixe des groupes, le nom Géométrie non abrégé, le nombre de colonnes et le seul format de date courte reconnu.

Le nouveau lecteur associe les en-têtes Purge, Batteries montées, Géométrie et Clim à leurs groupes Cible / Qtés / Écart par leur position. Les autres groupes restent ignorés, quel que soit leur ordre. Les dates courtes et complètes sont reconnues ; la semaine, les totaux hebdomadaires et le total mensuel ne deviennent jamais des journées. Les zéros explicites sont conservés, les cellules absentes ou ambiguës bloquent l’aperçu.

Les pages successives peuvent être réunies si leurs dates ne se répètent pas et si les en-têtes figurent sur chaque page. L’aperçu précise la période reconnue et prévient lorsque le document ne couvre pas un mois entier. Il ne crée ni ne supprime les journées absentes du PDF. L’année et la confirmation du centre restent à vérifier par l’administrateur.

## Documents réellement vérifiés

| Document fourni | Format | Résultat |
| --- | --- | --- |
| `Enjeux saison - A4 centre (1).pdf` | Dates complètes, Purge en premier et Géométrie avant BEG | 20 dates, du 1 au 20 décembre 2026 ; document partiel signalé |
| `Enjeux saison - A4 centre(1).pdf` | Dates courtes, semaines et totaux, Huile en premier et Géométrie après Pneus | 31 dates, du 1 au 31 décembre 2026 ; totaux exclus |

Le premier fichier s’arrête au 20 : les jours suivants ne figurent pas dans cette page. Les rendus des deux PDF ont été inspectés pour confirmer la disposition et la correspondance des colonnes. Les 204 valeurs extraites (51 lignes × 4 cibles) ont été comparées à une transcription de contrôle. Les 80 valeurs des vingt dates communes correspondent entre les deux exports.

| Date | Purge | Batteries | Géométrie | Clim |
| --- | ---: | ---: | ---: | ---: |
| 01/12/2026 | 3 | 3 | 6 | 1 |
| 02/12/2026 | 3 | 3 | 6 | 2 |
| 05/12/2026 | 4 | 5 | 10 | 2 |
| 06/12/2026 | 0 | 0 | 0 | 0 |
| 20/12/2026 | 0 | 0 | 0 | 0 |
| 31/12/2026 — deuxième document | 3 | 4 | 6 | 1 |

Empreintes SHA-256 des fichiers sources :

- Dates complètes : `0ab4c41e15cc7fa9ad8b3a8635683a8e2cdbe0a810721f73c1013c582ed18540`.
- Dates courtes : `45230157b6bfad972d8bd2fa214761fba6a845cdfc5a8ffa17ae66191dc4944e`.

## Tests effectués

| Vérification locale | Résultat |
| --- | --- |
| PDF.js réel, même version que l’application | Extraction des deux fichiers réussie |
| Valeurs jour par jour | 204/204 valeurs conformes à la transcription de contrôle |
| Ancien code | Rejet des deux fichiers reproduit avant correction |
| Ordres de colonnes différents et en-têtes abrégés | Réussis sur les documents fournis |
| Ancien intitulé complet Géométrie | Reconnu dans une variante contrôlée |
| Coordonnées PDF | Résultats invariants après changement d’échelle 0,6 / 1,5 / 2 et translation |
| Ordre des objets PDF | Résultats inchangés après inversion de leur ordre |
| Date fragmentée en plusieurs objets | Reconnue dans une variante contrôlée |
| Pages successives | 31 dates fusionnées, sans faux avertissement de mois partiel |
| Mauvaise année, date impossible et année hors limites | Refus explicite |
| En-tête ou cellule cible manquants | Refus explicite |
| Valeur négative ou ambiguë | Refus explicite |
| Dates dupliquées sur plusieurs pages | Refus explicite, sans écriture |
| Formulaire réel React/DOM | Aperçu complet de chaque fichier, quatre valeurs par date vérifiées |
| Confirmation | Aucun RPC d’import au simple chargement ; confirmation nécessaire |
| Sélection de dates | Seules les dates cochées sont envoyées |
| Remplacement | `p_replace=false` et `true` transmis correctement au moteur existant |
| Changement d’année | Réanalyse sans relire le PDF, confirmation réinitialisée |
| Erreur serveur simulée | Message visible, aucun faux succès, nouvel essai possible |
| Mémoire | Chargements PDF détruits après lecture, y compris les refus d’analyse |
| Compilation de l’application | TypeScript et Vite réussis |

Les scénarios de données dégradées utilisent des variantes isolées ; aucune fausse donnée n’a été ajoutée à Supabase. L’extraction a réellement utilisé les PDF et PDF.js. Les tests de formulaire utilisent React/JSDOM avec réponses de lecture PDF et Supabase contrôlées : ils vérifient l’interface et le contenu du RPC, pas un enregistrement sur la base de production. Aucun test visuel sur téléphone physique ni navigateur complet n’est revendiqué. La synchronisation et le moteur SQL existants ne sont pas remplacés ; l’enregistrement effectif doit être vérifié après installation avec le guide.

## Périmètre et ressources

Deux fichiers source sont modifiés : `src/lib/daily-targets-parser.ts` et `src/daily-targets.tsx`. Les autres sources, ressources publiques, fonctions Edge, dépendances et configurations sont identiques à MAJ131. Les tâches communes, messages entre encadrants et correctifs précédents sont conservés. Les anciens guides et SQL131 sont exclus de ce nouveau ZIP uniquement ; leur installation en base reste nécessaire.

Aucune migration, nouvelle permission, clé, dépendance de production, API payante ou abonnement. Lecture locale et un seul appel au RPC d’import existant lors de la validation. Le contrôle qualité, les ventes déjà saisies et les cibles personnalisées ne sont pas ajoutés au payload du PDF. Pas de mesure des quotas globaux du projet. Les PDF privés et fichiers de tests intermédiaires ne sont pas inclus dans le ZIP.
