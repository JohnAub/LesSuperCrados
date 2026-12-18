#!/usr/bin/env bash
# Lancement natif, y compris depuis le gestionnaire de fichiers.
set -euo pipefail
racine="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ -x "$racine/livraison/LesSuperCrados" ]]; then
    exec "$racine/livraison/LesSuperCrados" "$@"
fi
if [[ -x "$racine/LesSuperCrados" ]]; then
    exec "$racine/LesSuperCrados" "$@"
fi
moteur="${GODOT:-}"
if [[ ! -x "$moteur" ]]; then moteur="$(command -v godot || true)"; fi
if [[ -x "$moteur" && -e "$racine/project.godot" ]]; then
    exec "$moteur" --path "$racine" "$@"
fi
echo "Exécutable introuvable. Vérifie que le jeu est entièrement extrait." >&2
exit 1
