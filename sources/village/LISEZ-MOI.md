# L’atelier de Montcrottin

Le plan utilise les axes de Godot. Le centre de la place est en (0, 0), le nord pointe vers les Z négatifs. Les distances sont en mètres. L’espace de promenade mesure environ 394 m de côté. Le centre et les quartiers les plus détaillés s’étendent de l’école jusqu’à la grange du hameau, à 90 mètres à l’est de la place. Le terrain vallonné, les champs et les chemins prennent ensuite le relais.

## Où aller

| Endroit | X | Z | À découvrir |
|---|---:|---:|---|
| Boulangerie | −8,83 | −14,20 | Comptoir, four, livraisons et gouttière à chevrons jaunes |
| Maison du héros | 3,86 | 15,42 | Salon, panoplie, salle de bains et porte vers le marché |
| Maison aux volets bruns | −12,95 | 5,37 | Fenêtre latérale et accès au toit |
| Maison aux volets bleus | −6,34 | 15,88 | Salon et étage |
| Garage | −14,60 | −30,88 | Établi, pots et pneus |
| Grange | −2,87 | −34,96 | Meules et caisses |
| Ferme | 9,54 | −36,27 | Intérieur et étage |
| Mairie | 5,97 | −13,82 | Échelle à gauche de la façade |
| Stade Gaston Tirôbut | −31 | −20 | Ballon à tirer vers le but |
| Le parc des Toutous | −27 | 9 | Portiques et chiens |
| Le pré des Cabots | 24 | −28 | Slalom et chiens |
| Le clos des Chiots | 32 | 28 | Parcours violet |
| Marché | −2 | 26,75 | Étalages et fanions |
| Porte des Halles | 19 | 38 | Passage voûté vers la cour |
| Cour de Léon | 28 | 39 | Caisses, balcon, marquise et toit |
| Séchoir | 24,35 | 44,62 | Passage à plat ventre vers la rue de derrière |
| Lavoir communal | 46,92 | 38,70 | Bassin de grès et linge à sécher |
| Passerelle | 57 | 34 | Passage à pied sec vers le verger du hameau |
| Gué du Bredin | 57 | 18 | Lit de graviers balisé, 28 cm d’eau |
| Grange du hameau | 90 | 0 | Charrette, bottes et fenil traversant |
| Verger du hameau | 87 | 26 | Sentier vers la passerelle |
| Jardin public | 28 | 9 | Toboggan et balançoires |
| Pont | 57 | 0 | Traversée de la rivière |
| Moulin des Quatre-Vents | −38 | −84 | Ailes en toile et deux grandes arches traversantes |
| Premier verger | −52 | −70 | Trois rangs de pommiers à l’ouest du moulin |
| Second verger | 25 | 68 | Pommes rouges et cageots au sud du village |
| Passage sous la haie | −31 | −66 | Tunnel à parcourir en rampant vers l’est |

Les sept premières lignes indiquent les maisons à deux entrées. Elles disposent aussi d’une sortie vers le balcon. Approche-toi de la poignée, de la sonnette ou de la fenêtre et utilise **E** ou **Y** lorsque l’action apparaît. La grange du hameau reste ouverte des deux côtés. Les façades sans indication d’ouverture sont fermées. Près d’un banc, la même touche fait s’envoler les pigeons. Les cartons se tassent sous une pression et la poubelle du café s’ouvre. L’alarme des voitures se déclenche parfois à l’atterrissage.

## La boucle du lavoir

Depuis la place, traverse la maison du héros pour déboucher au marché. Suis les fanions jusqu’à la porte des Halles et passe sous la voûte. La cour de Léon offre deux échappées. Les caisses marquées de jaune mènent au balcon, à la marquise et au toit. Au ras du sol, tiens **Ctrl** pour ramper sous le séchoir et ressortir dans la ruelle de service.

Descends les marches jusqu’au bassin, longe le côté nord du lavoir et traverse la passerelle. Monte à travers le verger puis remonte vers la grange. Tu peux revenir par le grand pont de pierre ou longer la rive jusqu’au gué entre les piquets rouges et blancs. À l’ouest du gué, suis le panneau du parc canin pour remplir ton sac. Les allées du jardin public permettent ensuite de rejoindre la place.

## La balade des Quatre-Vents

Quitte le bourg par le passage entre l’école et le garage. Le premier panneau, vers (−21, −44), indique la montée. Le sentier de terre longe un bouquet de tournesols et rejoint le moulin. On peut entrer sous les ailes, traverser la réserve de sacs de farine et ressortir de l’autre côté.

À mi-pente, une trouée sur la droite du sentier conduit sous une haie. Garde la touche **Ctrl** enfoncée jusqu’à ce que ton héros rampe, puis avance vers l’est pour trouver le goûter de la cabane secrète. Les gâteaux et les pommes des vergers font partie du décor.

## Reconstruire les décors

Depuis la racine du projet, avec Python 3, Pillow, Blender 5.3.1 et Godot 4.8 installés, lancer la commande suivante.

```bash
bash sources/village/construire.sh
```

La variable d’environnement `GODOT` permet d’indiquer un autre emplacement pour l’exécutable. Les arguments disponibles sont `rapide` pour reconstruire les ressources de jeu sans Blender puis les tester, `scene` pour exécuter uniquement les tests physiques et `controles` pour analyser la syntaxe des scripts de production.

Le script `atelier.py` fixe la graine et contient les primitives géométriques, les maisons, le mobilier, l’église et les toits. Il appelle `finition.py` pour la carrosserie, les massifs et les intérieurs, puis `quartiers.py` pour les équipements secondaires et la campagne. Le module `coteaux.py` génère le moulin, les bosquets, les vergers, les bottes de foin et le tunnel végétal avec sa propre graine aléatoire. La version 1.5 utilise `relief.py` pour le sol, le lit de la rivière et le plateau du hameau. Les maillages d’eau ne portent aucune collision. `rives.py` et `lavoir.py` dessinent les traversées et les nouvelles rues. Les bâtiments du hameau sont dans `hameau.py`, les intérieurs dans `interieurs.py` et les sentiers périphériques dans `lisieres.py`.

Les textures de pavés et de grain sont calculées par le générateur. Aucune image ni maquette extérieure n’est incorporée aux décors.

Le convertisseur `assembler.gd` écrit la ressource Godot `monde/lotissement.res` avec les maillages, les matériaux sources, les collisions et les emplacements des objets animés. Le script `blender.py` lit les mêmes données et enregistre `Montcrottin.blend`. La reconstruction remplace ces deux fichiers. Enregistrer toute variante manuelle sous un autre nom au préalable.

Le projet Blender contient les lots de géométrie répartis en collections, la couche de couleurs **Pigment**, la caméra de la place et les modèles animés dans une collection masquée. Les comportements, les lumières d’intérieur, les réactions et le mouvement de l’eau ou du feuillage se trouvent dans `monde/village.gd` et `monde/matieres.gdshader`. Modifier le fichier Blender seul ne met pas à jour la version Godot.

## Portée des vérifications

Le contrôle autonome vérifie les dix départs, les trois zones, les trois parcs, les accès aux huit échelles, la proximité d’une position utilisable pour chacune des 47 interactions, le dégagement de la traversée des quatorze portes ouvertes et les hauteurs de l’escalier de la boulangerie. Une capsule contrôle également le sentier et les deux porches en 97 positions, puis le passage à plat ventre en 23 positions. Les collisions des accessoires sont simplifiées. Les figurants et animaux suivent des trajectoires animées, sans simulation de foule ni de trafic. Les portes restent interactives après le calcul de la navigation.
