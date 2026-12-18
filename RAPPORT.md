# Les Super-Crados — La bataille de Montcrottin

> Rapport historique de la première version. Le jalon Git `montcrottin-phase-1` conserve ses relevés d’origine. Les vérifications courantes et la visite du village agrandi figurent dans [le rapport de la phase 1.5](PHASE-1.5.md).

**Version Linux du 17 décembre 2026** · Jeu solo en français · Godot 4.8 stable · GDScript · Vulkan Forward+

Pour démarrer, lancer [Jouer.sh](Jouer.sh). La première visite conseillée passe par **Comment jouer → Essayer le tutoriel**. La [planche des 27 captures](preuves/planche.png) et la [bande-annonce](livraison/Bande-annonce.mp4) montrent le jeu sur la machine cible. Les [commandes](COMMANDES.md) et les [instructions d’atelier](README.md) sont fournies avec les sources.

## Ce que contient le jeu

| Domaine | Contenu jouable |
|---|---|
| Les parties | La grande bataille se gagne à dix touches. Dans La guerre des quartiers, deux équipes de cinq se disputent trois fanions jusqu’à 100 points. Promenade libre retire les adversaires. Le tutoriel guide le joueur en six gestes. |
| Les héros | Six silhouettes jouables, du casque de Capitaine Passoire à la coiffure de Tornade Rose. Animations squelettiques par interpolation, jambes à cinématique inverse, regard, sourcils, grimaces, cape et flexible animés. Gants et lanceur propres à la vue subjective. |
| Le village | Environ 394 m de côté. La place, l’église, la mairie, l’école, les marchés, les maisons, le stade et les trois parcs se concentrent autour de la fontaine. Plus loin, on trouve le moulin, les vergers, le passage sous la haie et le pont sur la rivière. Voir le [plan des lieux avec coordonnées](sources/village/LISEZ-MOI.md). |
| À explorer | Sept bâtiments meublés ouvrent leurs portes. Huit échelles et trois gouttières donnent accès aux toits. Saut, roulade, glissade, passage à plat ventre, franchissement des obstacles bas, changement d’épaule, buissons et abris. Certaines voitures rebondissent et déclenchent leur alarme. |
| Les lanceurs | Cacaboum, Crotto-Matic, Méga-Prout, Crott’Express et Catapulte à caca. Portée, vitesse, trajectoire, dispersion, chargeur, cadence et son varient. Les deux armes à effet de zone tiennent compte des murs. Les surfaces reçoivent des projections, gouttelettes et coulures. |
| Les réserves | Le sac affiche son niveau. Une partie commence avec huit billes chargées et 24 en réserve. Le sac peut en contenir 48. Les trois parcs offrent chacun neuf prises réutilisables. L’aspirateur les entraîne vers le lanceur puis le réservoir. Un repère guide le joueur à court de munitions. |
| Le lavabo | Une touche déclenche la grimace, la panique et le passage au lavabo. Le joueur ouvre le robinet, prend l’éponge, la savonne, frotte puis rince. Une deuxième caméra rend en direct le même personnage, ses mouvements, les taches et la mousse. Le retour devant la maison donne environ cinq secondes de protection. |
| Les adversaires | Neuf enfants, trois difficultés. Navigation recalculée à partir des collisions du bourg, vérification de la ligne de vue, mémoire brève et bruit des tirs. Les tactiques incluent tirs depuis les toits, couvert près d’un véhicule, recherche de munitions et défense des fanions. Les figurants et animaux ne rapportent aucune touche. |
| La vie de la place | Chiens, chat, pigeons, papillons, passants, répliques de circonstance et partie de football. Portes, fenêtres et sonnettes choisies, couvercle, cartons qui s’aplatissent, balançoires, bancs et ballon. |
| Le profil | Huit médailles, trois nouvelles palettes à débloquer, choix du héros, difficultés, compteurs, réglages et sauvegarde locale. La fin de manche affiche les statistiques et propose une revanche. |
| L’ambiance | Quatre ambiances du matin au couchant. Cinq morceaux originaux et 44 fichiers d’effets et de voix. Mixage spatial, changement de musique en combat et volumes séparés. Les répliques utilisent des voix de synthèse françaises. |

## Mesures sur la machine cible

Les relevés proviennent du jeu lancé sous **Fedora 45**, sur un **Ryzen 7 PRO 8840HS** et une **Radeon 780M** intégrée avec RADV PHOENIX. Godot 4.8 utilise Vulkan Forward+ dans une fenêtre de **1 600 × 1 000**. Les essais graphiques mesurent la durée réelle entre deux images du moteur. Ils utilisent une sortie audio muette et un profil isolé. Le chronométrage exclut le démarrage du programme.

Le préréglage initial est **Haute qualité, échelle 3D de 90 %, plafond de 60 images/s**. Le jeu conserve la définition de l’interface et reconstruit l’image 3D avec FSR sous 100 %. L’option Ultra rend la scène à sa définition native. Les niveaux de qualité modulent aussi les ombres, l’occlusion ambiante, la lueur et l’anticrénelage. La cible a permis de conserver Forward+.

### Capacité de rendu sur la place

La caméra pivote au milieu des neuf adversaires avec un joueur protégé. Le limiteur et la synchronisation verticale sont désactivés pour cette mesure. Chaque série débute après 65 images et s’arrête à 1 050 images ou 6,5 secondes. Le 95ᵉ percentile indique la durée sous laquelle se trouvent 95 % des images. À 60 images/s, le temps disponible par image est de 16,67 ms.

| Réglage | Échelle 3D | Images | Durée | Moyenne | 95ᵉ percentile | 99ᵉ percentile |
|---|---:|---:|---:|---:|---:|---:|
| Performance | 65 % | 1 050 | 4,74 s | 221,45 i/s | 9,72 ms | 12,09 ms |
| Équilibré | 80 % | 1 050 | 6,45 s | 162,89 i/s | 12,12 ms | 13,05 ms |
| Haute qualité | 90 % | 845 | 6,51 s | 129,90 i/s | 14,70 ms | 15,59 ms |
| Ultra | 100 % | 614 | 6,51 s | 94,33 i/s | 16,28 ms | 18,13 ms |

[Relevé des quatre réglages](preuves/performances.csv), avec le nombre moyen d’appels de dessin et de triangles.

### Parcours en haute qualité

Pour chaque vue, le moteur rend d’abord 32 images puis mesure environ 2,35 secondes. Les cadres sont fixes, les personnages et les effets continuent de bouger. Au lavabo, la caméra du miroir et la mousse sont actives.

| Vue | Moyenne | 95ᵉ percentile |
|---|---:|---:|
| Place en combat | 114,25 i/s | 13,94 ms |
| Parc des Toutous | 131,45 i/s | 11,64 ms |
| Stade | 155,03 i/s | 11,18 ms |
| Boulangerie | 127,64 i/s | 12,45 ms |
| Toits | 113,91 i/s | 13,53 ms |
| Moulin | 172,29 i/s | 11,60 ms |
| Miroir et mousse | 115,29 i/s | 13,59 ms |

[Relevé du parcours](preuves/parcours.csv). Ces échantillons courts ne renseignent pas sur une session prolongée, une alimentation sur batterie, le plein écran en 1 920 × 1 200 ou d’autres pilotes.

### Limiteurs en conditions normales

En **Haute qualité**, la synchronisation verticale du projet et le limiteur du menu restent actifs. Sur la place, les neuf adversaires jouent, le joueur est protégé et la caméra pivote. Après deux secondes de mise en route par manche, chaque séquence dure quinze secondes.

| Plafond | Moyenne | 95ᵉ percentile | 99ᵉ percentile | Image la plus longue | Images au-delà de 1,5 période |
|---|---:|---:|---:|---:|---:|
| 60 i/s, première manche | 59,79 i/s | 18,33 ms | 19,26 ms | 56,24 ms | 2 sur 897 |
| 30 i/s | 30,00 i/s | 34,64 ms | 35,39 ms | 36,56 ms | 0 sur 451 |
| 60 i/s, nouvelle manche | 59,58 i/s | 18,21 ms | 19,14 ms | 59,33 ms | 4 sur 894 |

Le seuil de la dernière colonne est de 25 ms à 60 i/s et de 50 ms à 30 i/s. Les [mesures finales](preuves/plafonds.csv) confirment un débit proche des plafonds sur ces séquences. Des saccades ponctuelles restent possibles.

Avant l’optimisation, le [premier essai](preuves/plafonds-premier-essai.csv) puis le [deuxième essai](preuves/plafonds-deuxieme-essai.csv) montraient une image à 146 puis 207 ms au premier combat. Une [série de diagnostic](preuves/plafonds-diagnostic.csv) a aussi enregistré une pause isolée de 896 ms à 30 i/s. Une réserve de 96 objets pour les impacts et une première projection sur les pavés sont désormais préparées dès le menu. Aucune pause comparable n’est réapparue durant la dernière série. L’origine exacte de la pause de 896 ms n’a pas été établie.

Les mesures sans limiteur et le parcours ont été effectués avant cette dernière optimisation. Ce sont les résultats plafonnés qui correspondent à la dernière version du jeu.

## Contrôles de jeu et d’image

- **[92 contrôles réussis, aucun échec](preuves/verification.txt)**. Le scénario vérifie la navigation dans les menus, les actions au clavier et à la manette par injection d’événements, la visée, le saut, la roulade, la glissade, les toits, les trois gouttières, le franchissement des seuils de retour et les trois parcs. Il contrôle aussi le tir de chaque arme, les transferts de billes, les cartons, le tutoriel, le profil relu depuis le disque, la visibilité, les scores et les résultats.
- **[Deux manches autonomes terminées](preuves/endurance.txt)**. Le joueur reste protégé en hauteur. Les neuf adversaires jouent en difficulté Super-héros. Aucun point ou résultat ne leur est attribué par le script. Gus Turbo a atteint dix touches en 93,5 s, avec 183 tirs tous adversaires confondus. En conquête, les trois fanions ont été capturés. Les Rouges ont atteint 100 points contre 95,48 en 98,7 s, avec 123 tirs. Les neuf adversaires ont repris le jeu après un lavage dans chacune des manches. Ces durées sont des temps de jeu simulés à 60 pas par seconde.
- **Le lavage** a été exercé pour les six costumes avec des entrées au clavier, à la souris ou à la manette simulées. Le parcours guidé dure environ huit secondes en répondant aux consignes. Le joueur peut prendre plus longtemps. Le miroir, les taches en cours de nettoyage et la sortie propre sont visibles sur les captures [avant](preuves/09-miroir.jpg), [pendant](preuves/10-savon.jpg) et [après](preuves/18-propre.jpg).
- **Les accès** ont été vérifiés avec les collisions de Godot. Le contrôle géométrique porte notamment sur les dix départs, les sept portes, les huit échelles, les marches de la boulangerie, 97 positions sur le sentier et les porches du moulin et 23 sous la haie. Un déplacement contrarié provoque un saut, un changement de trajet puis un retour de secours pour un adversaire qui continue à piétiner. Pour le joueur, **Échap → Revenir sur la place** reste disponible. L’ensemble des trajectoires possibles n’a pas été parcouru.
- **Les images** proviennent du rendu Vulkan. L’inspection a conduit entre autres à abaisser le lanceur en vue subjective, à dégager la vue sur le moulin et à retirer les adversaires qui masquaient le héros à l’écran de résultat. La [victoire](preuves/19-victoire.jpg) a été cadrée en plaçant successivement dix cibles devant le lanceur. La physique du tir et le décompte sont ceux du jeu. Les résultats des parties autonomes sont consignés séparément.
- **La bande-annonce** dure 29,43 secondes. Godot a enregistré les scènes avec des mouvements de caméra et des actions scénarisés. FFmpeg a produit 883 images H.264 à 30 images/s en 1 600 × 1 000, avec une piste stéréo AAC à 48 kHz. Le décodage intégral et la [planche du montage](preuves/montage.png) ont servi à contrôler le résultat.
- **[L’archive native](preuves/autonome.txt)** a été extraite dans un répertoire indépendant. Le contrôle compare le binaire avec celui de la livraison puis lance le script fourni, avec un profil et des caches vides. La séquence couvre le village, le personnage, un tir avec impact, le lavabo, le miroir et le retour à la partie. Les [empreintes SHA-256](livraison/SHA256SUMS) identifient les trois produits livrés.

## Périmètre et limites

J’ai privilégié le quartier jouable et la boucle de la bataille. La finition reste celle d’un jeu indépendant stylisé. Le niveau de détail, la diversité des animations et les essais utilisateurs restent en deçà d’une production AAA.

- **Densité du décor.** Les rues et les activités se concentrent sur une centaine de mètres autour de la place. La campagne se parcourt librement, avec des champs et des bois plus espacés. Des éléments de façade sont réutilisés. Sept bâtiments ont un intérieur. L’église et la plupart des vitrines restent fermées. Le lavabo se joue dans une pièce séparée avec une transition automatique. Il n’existe pas de parcours à pied continu entre la maison et cette pièce.
- **Personnages et habitants.** Les neuf adversaires réemploient les six modèles, avec des variantes de taille et de couleur. Les doigts suivent la main dans une pose de prise. Le tissu et le tuyau sont animés par les os et les shaders. Certains gestes partagent une même pose, notamment les rechargements. Des glissements de pieds ou des recouvrements restent possibles dans les groupes. Les animaux et figurants suivent des circuits et de courtes réactions. Les vélos et une partie du mobilier servent au décor.
- **Simulation.** Les adversaires patrouillent principalement dans le bourg. Après une touche, ils se dirigent vers leur seuil et se lavent hors champ pendant trois à cinq secondes. Au bout de 16 secondes de trajet, une sécurité déclenche le lavage même si la porte est inaccessible. La partie est suspendue pendant le lavage du joueur. Les taches de décor restent au maximum 36 secondes et les plus anciennes sont recyclées. Une nouvelle manche remet la carte à zéro.
- **Rendu.** Le village est chargé en mémoire avec des lots de géométrie, des distances d’affichage, des collisions simplifiées et des animations plus espacées au loin. La lumière utilise le ciel, des ombres dynamiques, des lumières locales, du brouillard de profondeur et, selon la qualité, de l’occlusion ambiante. Le projet se passe de lumière globale précalculée, de volumétrie avancée et de chargement continu des quartiers.
- **Validation.** Les essais couvrent un poste Fedora. La manette physique, l’écoute sur enceintes, l’accessibilité auprès d’enfants, l’équilibre sur des dizaines de parties et le comportement thermique sur une soirée entière restent à vérifier. Les voix synthétiques ont une diction reconnaissable. Le profil enregistre les réglages et la progression entre les manches, sans reprise au milieu d’une bataille.

## Sources de fabrication

Le projet comprend les ateliers Blender des [héros](sources/heros/L_atelier_du_mercredi.blend) et du [village](sources/village/Montcrottin.blend), les scripts Python, les modèles importables et le code du jeu. Le [logo](interface/logo.png) a été créé avec ImageGen selon cette [consigne de création](sources/logo.txt). L’[inventaire des sources et licences](licences/INVENTAIRE.md) accompagne le projet et l’archive. Les étapes pour rejouer les contrôles et réexporter le jeu sont dans le [guide du projet](README.md).
