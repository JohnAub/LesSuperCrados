# Décrire les quatre difficultés avant de jouer

## Context

Le [ticket #2](https://github.com/JohnAub/LesSuperCrados/issues/2) et la [note d’opportunité](https://github.com/JohnAub/LesSuperCrados/issues/2#issuecomment-7856014849) signalent que trois choix affichent le même conseil dans [Modes et difficulté](../interface/menu.gd#L261-L289).

À adversaire identique, la [vitesse de base](../jeu/ruses.gd#L134-L198) augmente de 2,1 à 3,05 puis 3,9 et 4,7 dans l’ordre des boutons. L’erreur de tir diminue de 0,15 à 0,095 puis 0,055 et 0,024. La [visée](../jeu/partie.gd#L295-L315) peut aider à tous les niveaux, avec une [assistance spécifique](../jeu/assistance.gd) en Très facile. En [Promenade libre](../jeu/partie.gd#L203-L216), seul le joueur apparaît.

## User story

En tant qu’enfant, je veux lire ce qui change quand je choisis une difficulté afin de trouver celle qui me convient sans lancer une partie d’essai.

## Acceptance criteria

Les critères 1 à 6 sont vérifiables sous Godot en mode headless. Les textes entre guillemets ou dans le tableau sont littéraux, sans les délimiteurs.

1. **Étant donné** La grande bataille ou La guerre des quartiers, **quand** le panneau « Modes et difficulté » affiche un niveau sélectionné, **alors** la description sous les boutons contient exactement la phrase correspondante suivie d’une espace et de la phrase du critère 2. Aucun conseil de changer de niveau ne s’y ajoute.

   | Niveau (valeur enregistrée) | Phrase |
   | --- | --- |
   | Très facile (3) | Les adversaires sont les plus lents et visent le moins bien. |
   | Petit héros (0) | Les adversaires vont plus vite et visent mieux qu’en Très facile. |
   | Super-héros (1) | Les adversaires vont plus vite et visent mieux qu’en Petit héros. |
   | Légende du caca (2) | Les adversaires sont les plus rapides et visent le mieux. |

2. **Étant donné** chacun des quatre niveaux, **quand** le panneau lit le réglage `help`, **alors** il ajoute « L’aide à la visée est activée. » si vrai et « L’aide à la visée est coupée. » si faux. Ouvrir le panneau conserve cette valeur. Valider Très facile, même déjà sélectionné, réactive l’aide et affiche la phrase active. Valider un autre niveau conserve la valeur précédente.
3. **Étant donné** chacun des trois modes, **quand** on valide successivement les quatre boutons par clic gauche, puis dans l’ordre inverse avec la commande de validation de la manette, **alors** dès la première image après chaque validation, le texte correspond au nouveau choix et l’unique « SÉLECTIONNÉ » apparaît sous ce bouton. Survoler ou déplacer le focus seul conserve le choix et le texte.
4. **Étant donné** chaque niveau et chaque état de l’aide, **quand** on choisit Promenade libre, **alors** la première ligne affiche « En Promenade libre, tu joues sans adversaires. » et la seconde affiche « En bataille, » suivi d’une espace et du texte des critères 1 et 2 avec le premier « Les » en minuscule. Changer de niveau actualise la seconde ligne dès la première image. Revenir à l’une ou l’autre bataille rétablit immédiatement le texte du critère 1 seul, aide comprise.
5. **Étant donné** un profil enregistré pour chacune des 24 combinaisons de mode, difficulté et aide, y compris Très facile avec l’aide coupée via Options, **quand** on revient depuis l’accueil puis qu’on répète après rechargement du profil, **alors** dès la première image le repère et la description correspondent aux trois valeurs enregistrées sans devoir revalider.
6. **Étant donné** ces 24 combinaisons dans le repère logique [1440 × 900](../project.godot), **quand** la mise en page est calculée, **alors** les rectangles visibles des quatre boutons de difficulté, du repère, de la description, du retour et de « JOUER ! » restent dans la fenêtre et ne se chevauchent pas. Le bas des difficultés précède ou touche le haut du repère, son bas précède ou touche la description, qui finit au plus tard à y = 715, haut de « JOUER ! ». Chaque ligne entière tient dans la largeur utile et la somme des hauteurs avec interlignes tient dans la hauteur utile, mesurées avec les polices et tailles effectives, marges déduites. Vérifier aussi « SÉLECTIONNÉ » et « JOUER ! » sans coupe ni points de suspension.
7. **Étant donné** les mêmes états rendus sous Vulkan, **quand** on examine les captures à 1440 × 900 avec le focus successivement sur le niveau et sur « JOUER ! », **alors** chaque ligne, accent et signe de ponctuation reste lisible en entier, sans recouvrement par les cadres, ombres ou effets de focus. Ce contrôle visuel complète les mesures headless.

## Out of scope

Aucun changement des commandes, du focus, des réglages, de la sauvegarde, de l’équilibrage, de l’assistance en jeu ou des autres écrans.

## Technical impact

L’affichage relève de [`modes()`](../interface/menu.gd#L261-L289). Les [règles et le profil](../jeu/regles.gd#L8-L69), `jeu/ruses.gd`, `jeu/partie.gd` et `jeu/assistance.gd` restent inchangés. Le fichier `user://montcrottin.cfg` reste un `ConfigFile`, section `profil`, avec `mode` et `difficulty` entiers et `help` booléen. Aucun texte enregistré, aucune migration, aucune dépendance ajoutée. [Le scénario manette](../essais/manette.gd#L155) documente la réactivation existante.

## Risks

- L’ordre des boutons diffère des indices enregistrés. Le tableau et le rechargement couvrent cette inversion. La deuxième ligne en promenade exige le contrôle des dimensions et du rendu.
- Selon `policy.yaml`, aucun déclencheur de spécification identifié. Pas de question ouverte (`open-questions`), de risque d’effacement ou de changement de format (`user-data`), de dépendance d’exécution (`new-dependency`) ni de saisie réaffichée, lien externe dans le jeu, secret ou changement d’accès (`security`).
- Décision produit consignée par le [gatekeeper](https://github.com/JohnAub/LesSuperCrados/issues/2). Intervention humaine requise au-delà de deux allers-retours de spécification ou de revue, après trois tentatives de développement infructueuses, en cas d’échec de factory-guard, de désaccord explicite, de diff supérieur à 1 000 lignes hors fichiers générés et verrous ou avant fusion de publication suivie d’un tag.

## Open questions
