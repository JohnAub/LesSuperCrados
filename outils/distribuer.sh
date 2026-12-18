#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
pid=""
stopper() {
    trap - EXIT INT TERM
    if [[ -n $pid ]]; then
        kill -TERM -- "-$pid" 2>/dev/null || true
        wait "$pid" 2>/dev/null || true
    fi
}
trap stopper EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
etape() {
    timeout -k 5s 110s "$@" &
    pid=$!
    echo "Distribution · PID $pid"
    wait "$pid"
    pid=""
}
test -x livraison/LesSuperCrados
cp -p Jouer.sh COMMANDES.md livraison/
mkdir -p livraison/licences
cp licences/{INVENTAIRE.md,Godot.txt,OFL.txt} livraison/licences/
cd livraison
etape tar --owner=0 --group=0 --numeric-owner --transform='s|^|LesSuperCrados-Linux/|' -czf LesSuperCrados-Linux.tar.gz LesSuperCrados Jouer.sh COMMANDES.md licences
etape gzip -t LesSuperCrados-Linux.tar.gz
etape tar -tzf LesSuperCrados-Linux.tar.gz
produits=(LesSuperCrados LesSuperCrados-Linux.tar.gz)
if [[ -f Bande-annonce.mp4 ]]; then produits+=(Bande-annonce.mp4); fi
if [[ -f Parcours-Montcrottin.mp4 ]]; then produits+=(Parcours-Montcrottin.mp4); fi
if [[ -f Fuite-du-boulanger.mp4 ]]; then produits+=(Fuite-du-boulanger.mp4); fi
sha256sum "${produits[@]}" > SHA256SUMS
etape sha256sum --check SHA256SUMS
