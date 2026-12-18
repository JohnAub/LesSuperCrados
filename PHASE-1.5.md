# Montcrottin · Phase 1.5

[Lancer le jeu](Jouer.sh) · [Archive Linux](livraison/LesSuperCrados-Linux.tar.gz) · [Commandes](COMMANDES.md) · [18 vues du joueur](preuves/phase15/aperçu.jpg)

## Deux balades depuis la fontaine

**[Le tour du lavoir](livraison/Parcours-Montcrottin.mp4) · 311 m.** Traverse **Chez nous** et sors par la porte du marché. Passe sous la voûte des Halles. Chez Léon, les caisses mènent au toit et le passage sous le séchoir à une ruelle discrète. Descends au lavoir, traverse la passerelle, monte entre les pommiers et traverse la grange rouge. Du fenil, repère le clocher. Reviens par le gué balisé de rouge et blanc, aspire des munitions au clos des Chiots et rentre par les balançoires puis la ruelle de l’épicerie.

**[La fuite du boulanger](livraison/Fuite-du-boulanger.mp4) · 118 m.** Entre à gauche de l’église, longe le comptoir et sors côté livraisons. Grimpe à la gouttière aux chevrons jaunes avec **E** ou **Y**. [Depuis le toit](preuves/phase15/vue-du-fournil.jpg), cherche les agrès bleus du parc des Toutous de l’autre côté du terrain de foot, à droite de la maison. Redescends pour remplir ton sac et reviens par la rue du P’tit Vélo.

## Ce qui change

- Sept maisons meublées ont deux portes et un accès au balcon. La grange du hameau se traverse à pied ou par le fenil. Les chemins des champs reviennent vers le village.
- Les [branches proches](preuves/phase15/comparatif-feuilles.jpg) et les panneaux gênants s’effacent progressivement. La caméra se recentre entre les volets. Les murs restent opaques et arrêtent les tirs. Au [gué](preuves/phase15/15-gue.jpg), les pieds entrent dans 28 cm d’eau et chaque pas produit des gouttes, des ronds et un bruit d’eau.
- Les adversaires circulent entre la place et la ferme, ouvrent les portes et perdent la piste d’un héros caché. La carte signale le parc le plus proche quand le sac se vide. Les noms, « BEURK ! » et les taches laissent le viseur libre.

## Vérifications sur Fedora

Les deux films suivent de vraies parties en difficulté **Petit héros**, avec neuf rivaux et des commandes automatisées. Aucun déplacement instantané ni protection supplémentaire pendant les trajets réussis. Le [grand tour](preuves/phase15/sentiers.txt) prend 53,7 s et [le fournil](preuves/phase15/fournil.txt) 26,7 s. Les rivaux peuvent interrompre une tentative, comme à la sortie de la grange lors d’un essai.

| Contrôles | Résultat |
|---|---|
| [Jeu](preuves/verification.txt) et [manches](preuves/endurance.txt) | 93 contrôles réussis, deux modes menés à la victoire par les adversaires avec le joueur en observation. Lavabo, [miroir](preuves/phase15/miroir.jpg) et retour protégé vérifiés |
| [Intérieurs](preuves/phase15/interieurs.txt) et [ferme](preuves/phase15/hameau.txt) | 77 et 47 contrôles réussis. Aucun mur sur 4 951 segments de caméra. Six sauts jusqu’au toit de Léon et quatre jusqu’au fenil avec les mouvements du héros |
| [Rivière](preuves/phase15/sentiers.txt) et [adversaires](preuves/phase15/adversaires.txt) | 12 traversées dans l’eau dans les deux sens, deux à sec. 18 contrôles de navigation, tir, ravitaillement, visibilité et affichage réussis |
| [Livraison](preuves/autonome.txt) | Archive extraite à part, empreintes vérifiées, lancement, tir, miroir et retour au jeu sans erreur ni avertissement |

**Radeon 780M, Vulkan, 1 600 × 1 000, Haute qualité à 90 %, neuf adversaires.** Sur les dix mêmes vues mobiles de trois secondes, la moyenne passe de [163,9](preuves/phase15/avant.csv) à [139,9 images/s](preuves/phase15/apres.csv), soit −14,6 %. La vue la plus lourde passe de 122,6 à 117,0 images/s. Le plus haut 95ᵉ percentile par vue passe de 14,0 à 14,5 ms. Le rendu éloigné réutilise les matériaux sans calculer le masquage des feuilles.

**Limites.** Ce relevé court utilise une caméra programmée, un joueur protégé, un son muet et aucun plafond d’images ni synchronisation verticale. Il ne garantit pas la cadence d’une partie entière. Le deuxième enregistrement mentionné dans la demande n’était pas joint. Les problèmes ont été reproduits dans le jeu, puis examinés sur les nouvelles prises, notamment [dans la ruelle avant correction](preuves/phase15/ruelle-avant.jpg) et [après correction](preuves/phase15/ruelle.jpg). Le lavage jouable conserve sa scène dédiée. Le jalon Git `montcrottin-phase-1` et [l’archive précédente](livraison/phase1/LesSuperCrados-Linux.tar.gz) permettent de retrouver la première version.
