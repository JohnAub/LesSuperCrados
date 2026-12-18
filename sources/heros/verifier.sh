#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p "$HOME/.cache/agent-tmp"
export TMPDIR
TMPDIR="$(mktemp -d "$HOME/.cache/agent-tmp/verifier-crados.XXXXXXXX")"
worker=''
nettoyer() {
    if [[ -n "$worker" ]] && kill -0 "$worker" 2>/dev/null; then
        kill -TERM "$worker" 2>/dev/null || true
        wait "$worker" || true
    fi
    if lsof -t +D "$TMPDIR" 2>/dev/null | grep -q .; then
        echo "Répertoire encore utilisé : $TMPDIR" >&2
        return
    fi
    [[ "$TMPDIR" == "$HOME/.cache/agent-tmp/verifier-crados."???????? ]] && rm -r -- "$TMPDIR"
}
trap nettoyer EXIT
trap 'exit 130' INT TERM
export XDG_DATA_HOME="$TMPDIR/donnees" XDG_CACHE_HOME="$TMPDIR/cache" XDG_CONFIG_HOME="$TMPDIR/config"
mkdir -p "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
export GODOT="${GODOT:-godot}"
cp -r ../../heros "$TMPDIR/heros"
cp verifier.gd "$TMPDIR/"
printf "config_version=5\n" > "$TMPDIR/project.godot"
essai() {
    timeout -k 3s 45s "$GODOT" --headless --path "$TMPDIR" --audio-driver Dummy "$@" &
    worker=$!
    wait "$worker"
    worker=''
}
essai --import > "$TMPDIR/import.log"
essai --script verifier.gd --quit-after 10 > "$TMPDIR/resultat.log" 2>&1
cat "$TMPDIR/resultat.log"
grep -q "Vérification terminée" "$TMPDIR/resultat.log"
if grep -q "ERROR" "$TMPDIR/resultat.log"; then exit 1; fi
if [[ "${1:-}" == "poses" ]]; then
    timeout -k 5s 90s blender --background --factory-startup --threads 4 --python-exit-code 1 L_atelier_du_mercredi.blend --python poses.py &
    worker=$!
    wait "$worker"
    worker=''
fi
