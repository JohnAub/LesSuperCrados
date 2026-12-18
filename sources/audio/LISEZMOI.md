# Le bal des ventouses

Les cinq morceaux originaux partagent un thème et un ensemble d’instruments
fabriqués par synthèse additive, modulation de fréquence, bruit filtré et
cordes pincées simulées. Les huit divisions d’une mesure dans la partition
correspondent à des croches, décalées pour le rebond de la fanfare.
Les effets sont synthétisés à 32 kHz. Les sept courtes voix françaises
utilisent eSpeak NG avec variations de débit et de timbre. Aucun son n’est
extrait d’un jeu ou d’une banque d’échantillons.

Pour reproduire les fichiers depuis la racine du projet, exécuter
`python3 sources/audio/fanfare.py` avec NumPy, eSpeak NG et FFmpeg (encodeur
libvorbis) installés. L’interpréteur Python intégré à Blender contient NumPy.
Les fichiers des dossiers `son/musiques` et `son/effets` seront remplacés.
Rouvrir le projet dans Godot pour les réimporter.

## Vérification

Après import de toutes les ressources, depuis la racine du jeu, le test
`godot --headless --fixed-fps 60 res://sources/audio/controle.tscn` ouvre la
pièce avec chacun des six costumes de base. Il vérifie la présence des sons,
les cinq transitions de lavage, la progression des taches, le partage du
monde 3D entre les deux caméras et la sortie. Les événements de clavier,
souris et manette sont injectés dans le contrôleur. Ce contrôle ne juge ni
l’image du miroir ni l’écoute sur de vraies enceintes.

Les 44 échantillons mono sont accompagnés de cinq morceaux stéréo. Les
mesures suivantes proviennent du filtre `ebur128=peak=true` de FFmpeg
appliqué aux fichiers Ogg, avant le mixage selon les réglages du joueur.

| Morceau | Durée | Niveau intégré | Crête vraie |
| --- | ---: | ---: | ---: |
| Menu | 63,47 s | −12,7 LUFS | −2,1 dBTP |
| Balade | 76,04 s | −13,4 LUFS | −2,1 dBTP |
| Bataille | 53,33 s | −12,1 LUFS | −2,1 dBTP |
| Victoire | 7,27 s | −11,4 LUFS | −2,1 dBTP |
| Défaite | 10,21 s | −13,2 LUFS | −2,1 dBTP |
