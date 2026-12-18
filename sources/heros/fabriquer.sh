#!/usr/bin/env bash
# Génère les GLB éditables et conserve en parallèle une galerie Blender.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p "$HOME/.cache/agent-tmp"
export TMPDIR
TMPDIR="$(mktemp -d "$HOME/.cache/agent-tmp/atelier-crados.XXXXXXXX")"
worker=''
nettoyer() {
    if [[ -n "$worker" ]] && kill -0 "$worker" 2>/dev/null; then
        kill -TERM "$worker" 2>/dev/null || true
        wait "$worker" || true
    fi
    if command -v lsof >/dev/null && lsof -t +D "$TMPDIR" 2>/dev/null | grep -q .; then
        echo "Répertoire encore utilisé : $TMPDIR" >&2
        return
    fi
    [[ "$TMPDIR" == "$HOME/.cache/agent-tmp/atelier-crados."???????? ]] && rm -r -- "$TMPDIR"
}
trap nettoyer EXIT
trap 'exit 130' INT TERM
if [[ "${1:-}" == "galerie" ]]; then
    args=(L_atelier_du_mercredi.blend --python galerie.py)
else
    args=(--python atelier.py)
fi
timeout --kill-after=7s 180s blender --background --factory-startup --threads 4 --python-exit-code 1 "${args[@]}" &
worker=$!
wait "$worker"
worker=''
