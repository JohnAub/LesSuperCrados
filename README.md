# Les Super-Crados
## La bataille de Montcrottin

**Phase 1.5** · Jeu solo en français, pour Linux x86-64. Une partie oppose le joueur à neuf enfants pilotés par le jeu. Le mode Promenade libre permet de découvrir le village sans compétition.

![Le menu de Montcrottin](preuves/manette/accueil.jpg)

### Jouer

**[Télécharger la dernière version pour Linux x86-64](https://github.com/JohnAub/LesSuperCrados/releases/latest/download/LesSuperCrados-Linux.tar.gz)** · [Bande-annonce (MP4, 29 s)](https://github.com/JohnAub/LesSuperCrados/releases/download/0.1.5/Bande-annonce.mp4)

Extraire l’archive, ouvrir le dossier `LesSuperCrados-Linux` et lancer `./Jouer.sh`.

Depuis le dossier du projet, lancer `./Jouer.sh`. Le script utilise en priorité **livraison/LesSuperCrados**, un exécutable autonome avec toutes les données incorporées. Avec cet exécutable, aucun éditeur, installateur, serveur ou accès à Internet n’est nécessaire. Depuis les sources seules, installer Godot 4.8 et lancer une première fois `./outils/atelier.sh importer` avant `./Jouer.sh`.

Pour transporter le jeu, copier **livraison/LesSuperCrados-Linux.tar.gz**, extraire l’archive et lancer **Jouer.sh**. Le jeu nécessite une session graphique, un processeur x86-64 et un pilote Vulkan compatible avec Godot Forward+. Si une copie sur un autre système de fichiers a perdu le droit d’exécution, utiliser `chmod +x Jouer.sh LesSuperCrados` dans le dossier décompressé.

Pour un enfant qui débute, sélectionner **Modes et difficulté → Très facile**. Il suffit de maintenir **RT** face à un rival visible. La visée suit le rival et le chargeur se remplit automatiquement tant qu’il reste des billes dans le sac. Le menu **Manette** permet de personnaliser les 14 commandes depuis l’accueil ou la pause.

- [Guide des commandes et du lavabo](COMMANDES.md)
- [Configuration de la manette](preuves/manette/boutons.jpg) · [Difficulté](preuves/manette/niveau.jpg) · [Visée assistée](preuves/manette/visee.jpg)
- [Contrôles à la manette simulée](preuves/manette/vulkan.txt) · [Essai du jeu extrait de l’archive](preuves/autonome.txt)
- [Nouveautés, mesures et limites de la phase 1.5](PHASE-1.5.md)
- [Parcours en jeu de la fontaine au hameau](livraison/Parcours-Montcrottin.mp4)
- [La fuite par le toit de la boulangerie](livraison/Fuite-du-boulanger.mp4)
- [Vues des nouveaux quartiers](preuves/phase15/aperçu.jpg)
- [Inventaire et licences](licences/INVENTAIRE.md)
- Première version · [Rapport](RAPPORT.md) · [Captures](preuves/planche.png)

### Sauvegarde

Le profil est local. Le jeu compilé écrit dans `user://montcrottin.cfg`, généralement `~/.local/share/LesSuperCrados/montcrottin.cfg` ou le dossier de données de l’application sous `XDG_DATA_HOME`. Le jeu conserve les commandes de manette, la difficulté, les options, le dernier héros, les couleurs, les médailles, les victoires et les touches cumulées. Un ancien profil conserve ses réglages et reçoit les boutons par défaut. Les adversaires et la progression d’une manche sont recréés à chaque départ.

Si elle est disponible, [l’archive Linux de la phase 1](livraison/phase1/LesSuperCrados-Linux.tar.gz) peut être décompressée dans un dossier séparé pour rejouer à cette version. Les deux versions utilisent le même profil par défaut.

### Modifier le jeu

Ouvrir **project.godot** dans Godot 4.8, laisser l’import terminer et lancer la scène principale. Aucun module complémentaire n’est requis. Les dossiers **sources**, **outils**, **preuves**, **livraison** et **licences** sont exclus de l’import automatique. Les scripts de test dans **essais** restent hors du paquet distribué.

| Dossier | Responsabilité |
|---|---|
| jeu | Règles, commandes, partie, caméra, IA, projectiles, éclairage, ciel |
| heros | Six modèles articulés, animation procédurale, vue subjective, shaders de costume |
| monde | Maillages et collisions regroupés dans la ressource de village, interactions et effets |
| vie | Pigeons, plumes, papillons, répliques des passants et joueurs de football |
| bain | Mobilier, miroir, effets et cinq étapes du lavage |
| interface | Menus, mini-carte, affichage de partie, logo et polices |
| son | Musique, effets, voix et mixeur spatial |
| sources | Deux ateliers Blender, données et scripts de fabrication |
| essais | Scénarios de contrôle, chronométrage et réalisation de la bande-annonce |

Les ateliers restent modifiables. Lire les consignes des [personnages](sources/heros/README.md), des [décors](sources/village/LISEZ-MOI.md) et de la [musique](sources/audio/LISEZMOI.md) avant de régénérer les données. Les scripts de production remplacent les rendus et maillages correspondants. Conserver les retouches manuelles dans un fichier distinct ou les reporter dans le générateur.

### Activer le contrôle avant chaque commit

Git n’active pas les hooks au clonage. Sur chaque nouveau poste, depuis la racine du projet, configurez le pseudo et l’adresse **noreply** de votre compte GitHub dans ce clone. Si la CLI `gh` est déjà connectée au bon compte, les commandes suivantes récupèrent ces informations.

```bash
git config --local user.name "$(gh api user --jq .login)"
git config --local user.email "$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
```

Avec Git 2.36 ou plus récent, Python 3.10+, Pillow, zstandard et curl, lancez le programme d’installation.

```bash
./outils/installer-hook.py
```

Sur Fedora, les deux modules Python sont fournis par `python3-pillow` et `python3-zstandard`. Vous pouvez aussi les installer dans un environnement isolé avec `python3 -m venv .git/privacy/venv` puis `.git/privacy/venv/bin/python -m pip install Pillow zstandard`.

L’installation pour Linux x86-64 ou ARM64 télécharge Gitleaks dans les données locales de Git, vérifie son empreinte SHA-256 et active `.githooks` pour ce clone. Avant chaque commit, le hook vérifie l’identité Git et les fichiers indexés, notamment les chemins personnels, les secrets et les métadonnées des images et fichiers Blender. L’analyse se fait hors ligne. Pour la relancer manuellement, utilisez `git hook run pre-commit`.

### Reproduire les essais

Les scripts cherchent `godot` dans le `PATH`. Pour utiliser un autre emplacement, définir `GODOT` avec le chemin absolu de l’exécutable de Godot 4.8. Chaque commande lance un processus borné, avec son propre répertoire temporaire privé sur disque sous `~/.cache/agent-tmp`. Les scénarios utilisent un profil en mémoire.

| Commande depuis la racine | Résultat |
|---|---|
| `./outils/atelier.sh importer` | Importe les polices, scènes GLB et sons |
| `./outils/atelier.sh verifier` | Vérifie la boucle de jeu sans écran et écrit preuves/verification.txt |
| `./outils/atelier.sh manette` | Simule les boutons, les sticks et les gâchettes, les menus, le tir assisté et le lavabo dans un profil temporaire |
| `./outils/atelier.sh manette-images` | Rejoue ces contrôles sous Vulkan et enregistre les captures dans preuves/manette |
| `./outils/atelier.sh endurance` | Laisse les adversaires terminer deux parties et écrit preuves/endurance.txt |
| `./outils/atelier.sh sentiers` | Parcourt le grand tour en bataille, puis teste les deux rives, les ponts, le passage bas et les sauts de la cour |
| `./outils/atelier.sh sentiers --fournil` | Traverse la boulangerie, monte sur le toit, rejoint le parc et retourne sur la place |
| `./outils/atelier.sh interieurs` | Contrôle les sept maisons, les sorties et la caméra |
| `./outils/atelier.sh hameau` | Essaie les passages de la ferme et l’ascension du fenil |
| `./outils/atelier.sh adversaires` | Teste les itinéraires, le ravitaillement, la visibilité, les tirs et le dégagement du viseur |
| `./outils/atelier.sh photos15` | Enregistre les vues du joueur dans preuves/phase15 |
| `./outils/atelier.sh balade` | Filme le grand tour d’une traite et produit livraison/Parcours-Montcrottin.mp4 |
| `./outils/atelier.sh balade --fournil` | Filme la traversée de la boulangerie et produit livraison/Fuite-du-boulanger.mp4 |
| `./outils/atelier.sh apres` | Rejoue les dix vues mobiles du comparatif sur la version courante. Le relevé avant.csv appartient au jalon de départ |
| `./outils/atelier.sh photo` | Prend les captures JPEG dans la fenêtre Vulkan |
| `./outils/atelier.sh mesure` | Mesure les quatre réglages en jeu, sans plafond d’images ni synchronisation verticale |
| `./outils/atelier.sh plafonds` | Compare les plafonds de 60 et 30 images/s pendant trois séquences de 15 secondes |
| `./outils/atelier.sh film` | Enregistre les séquences du moteur, monte le son et encode la vidéo avec FFmpeg |
| `./outils/atelier.sh modele` | Récupère uniquement le modèle Linux de l’archive officielle 4.8 et vérifie son CRC |
| `./outils/atelier.sh exporter` | Produit le binaire Linux dans livraison |
| `./outils/atelier.sh autonome` | Exécute un scénario court dans le binaire sorti de l’éditeur |
| `./outils/atelier.sh licences` | Extrait les licences embarquées dans le moteur |
| `./outils/distribuer.sh` | Assemble et contrôle l’archive Linux transportable |
| `./outils/verifier_archive.sh` | Extrait l’archive, vérifie les empreintes, lance le jeu avec un profil isolé puis nettoie la copie d’essai |

Le modèle Linux local de l’atelier et les produits de livraison sont exclus de l’historique Git. Après une restauration depuis Git sur un autre poste, lancer d’abord **importer**, puis **modele** et **exporter**. Pour refaire la vidéo, lancer **film** avant **distribuer.sh**. Le fichier de projet et toutes les ressources de jeu restent utilisables dans l’éditeur sans télécharger de modèle d’export.
