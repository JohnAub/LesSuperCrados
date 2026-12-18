#!/usr/bin/env bash
# Appeler sans argument pour produire les décors dans Godot et Blender.
set -euo pipefail
cd "$(dirname "$0")/../.."
export GODOT="${GODOT:-godot}"
job=""
mkdir -p "$HOME/.cache/agent-tmp"
TMPDIR=$(mktemp -d "$HOME/.cache/agent-tmp/montcrottin-decors.XXXXXXXX")
export TMPDIR
nettoyer() {
  trap - EXIT INT TERM
  if [[ -n $job ]]; then
    kill -TERM -- "-$job" 2>/dev/null || true
    wait "$job" 2>/dev/null || true
  fi
  if lsof -t +D "$TMPDIR" 2>/dev/null | grep -q '[0-9]'; then echo "Dossier occupé, conservé : $TMPDIR" >&2; return 1; fi
  if [[ $TMPDIR == "$HOME"/.cache/agent-tmp/montcrottin-decors.???????? ]]; then rm -rf -- "$TMPDIR"; fi
}
trap nettoyer EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
export XDG_DATA_HOME="$TMPDIR/donnees" XDG_CACHE_HOME="$TMPDIR/cache" XDG_CONFIG_HOME="$TMPDIR/config"
mkdir -p "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
produire() {
  timeout -k 6s 150s "$@" &
  job=$!
  echo "Atelier de décors · PID $job"
  wait "$job"
  job=""
}
if [[ ${1:-} == scene ]]; then produire "$GODOT" --headless --path . --script sources/village/controle.gd; exit; fi
if [[ ${1:-} == controles ]]; then
  for s in monde/village.gd sources/village/assembler.gd; do produire "$GODOT" --headless --path . --check-only --script "$s"; done
  exit
fi
produire python3 sources/village/atelier.py
produire "$GODOT" --headless --path . -s sources/village/assembler.gd
mv "$TMPDIR/village.res" monde/lotissement.res
if [[ ${1:-} == rapide ]]; then produire "$GODOT" --headless --path . --script sources/village/controle.gd; fi
if [[ ${1:-} != rapide ]]; then
  produire blender --factory-startup --background --threads 3 --python-exit-code 1 --python sources/village/blender.py
  mv "$TMPDIR/Montcrottin.blend" sources/village/Montcrottin.blend
fi
