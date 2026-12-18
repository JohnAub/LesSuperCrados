#!/usr/bin/env bash
# Exerce le lanceur distribué dans un répertoire indépendant du projet et de ses caches.
set -euo pipefail
racine="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
mkdir -p "$HOME/.cache/agent-tmp"
TMPDIR=$(mktemp -d "$HOME/.cache/agent-tmp/crados-archive.XXXXXXXX")
export TMPDIR
pid=""
nettoyer() {
    trap - EXIT INT TERM
    if [[ -n $pid ]]; then
        kill -TERM -- "-$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
    fi
    cd "$racine"
    if lsof -t +D "$TMPDIR" 2>/dev/null | grep -q '[0-9]'; then echo "Dossier encore occupé : $TMPDIR" >&2; return 1; fi
    if [[ "$TMPDIR" == "$HOME"/.cache/agent-tmp/crados-archive.???????? ]]; then rm -rf -- "$TMPDIR"; fi
}
trap nettoyer EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
etape() {
    timeout -k 6s 70s "$@" &
    pid=$!
    echo "Contrôle de l’archive · PID $pid" >&2
    wait "$pid"
    pid=""
}
export XDG_DATA_HOME="$TMPDIR/donnees" XDG_CACHE_HOME="$TMPDIR/cache" XDG_CONFIG_HOME="$TMPDIR/config"
mkdir -p "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
cd "$racine/livraison"
etape sha256sum --check SHA256SUMS
etape tar -xzf LesSuperCrados-Linux.tar.gz -C "$TMPDIR"
cd "$TMPDIR"
test -x LesSuperCrados-Linux/Jouer.sh
test -x LesSuperCrados-Linux/LesSuperCrados
etape cmp LesSuperCrados-Linux/LesSuperCrados "$racine/livraison/LesSuperCrados"
etape ./LesSuperCrados-Linux/Jouer.sh --audio-driver Dummy --resolution 1600x1000 --quit-after 520 -- --controle-export > "$TMPDIR/demarrage.txt" 2>&1 || { cat "$TMPDIR/demarrage.txt"; exit 1; }
cat "$TMPDIR/demarrage.txt"
grep -q 'AUTONOME OK' "$TMPDIR/demarrage.txt"
if grep -E 'ERROR|SCRIPT ERROR|WARNING' "$TMPDIR/demarrage.txt"; then exit 1; fi
{
    echo "Archive Linux extraite hors du projet. Profil et caches isolés."
    sha256sum LesSuperCrados-Linux/{Jouer.sh,LesSuperCrados}
    cat "$TMPDIR/demarrage.txt"
} > "$racine/preuves/autonome.txt"
