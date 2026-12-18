# L’atelier du mercredi

La scène `L_atelier_du_mercredi.blend` contient les six enfants, leurs armatures, cinq lanceurs, l’aspirateur et les deux gants de la caméra subjective. Les accessoires, les palettes et les poids d’armature sont modifiables dans Blender. Les modèles et les pigments sont originaux. Aucune bibliothèque externe de personnages n’est nécessaire.

## Régénérer les modèles

Depuis ce dossier, avec Blender 5.3.1 dans le chemin de recherche du terminal, exécuter `./fabriquer.sh`. Le script remplace la scène Blender et les fichiers GLB du dossier du jeu. Avant de le relancer, conserver séparément toute retouche manuelle dans Blender ou reporter la modification dans `atelier.py`. Réimporter ensuite les GLB dans Godot 4.8.

Le repère de conception est celui de Godot. L’origine est au sol entre les deux chaussures, la verticale est Y et la direction du regard est −Z. Chaque armature comporte 29 os. La cape et le tuyau utilisent plusieurs poids par sommet. Le premier canal UV indique la matière et le second porte un masque de salissure. Les couleurs linéaires des sommets sont stockées dans l’attribut `Teinture`.

Les gestes sont calculés dans `acteur.gd` à partir de la vitesse, de la visée, de la pose et de l’état du sac. Les jambes utilisent un calcul analytique à deux segments. Les poses utilisent une interpolation des rotations des os. Les doigts sont sculptés dans la position de prise et suivent l’os de la main. Le vêtement et la chevelure suivent des mouvements secondaires paramétrés. Les gants de la caméra subjective ont leur propre géométrie et partagent les mêmes lanceurs.

## Contrôler une modification

- `./verifier.sh` crée un projet de test isolé et exécute Godot sans interface. La variable `GODOT` permet d’indiquer un autre emplacement de l’exécutable.
- `./fabriquer.sh galerie` produit `Galerie.png`, la planche avant et arrière des costumes.
- `./verifier.sh poses` extrait les poses calculées dans Godot et produit `Poses.png` dans Blender. De gauche à droite et de haut en bas, on voit le repos, la course, le saut, la roulade, la glissade, la marche accroupie, le déplacement à quatre pattes, l’escalade, la visée, le tir, le rechargement, l’aspiration, la panique, le lavage, la victoire et la réception au sol.

Les deux planches sont des rendus de contrôle sous Blender. Les effets de salissure, de mouillage et de rangement du flexible sont appliqués par les shaders du jeu.
