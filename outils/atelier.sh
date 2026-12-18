#!/usr/bin/env bash
# Un répertoire privé sur disque par commande de production.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
mkdir -p "$HOME/.cache/agent-tmp"
TMPDIR=$(mktemp -d "$HOME/.cache/agent-tmp/montcrottin.XXXXXXXX")
export TMPDIR
job=""
nettoyer() {
    trap - EXIT INT TERM
    if [[ -n $job ]]; then
        kill -TERM -- "-$job" 2>/dev/null || true
        wait "$job" 2>/dev/null || true
    fi
    if lsof -t +D "$TMPDIR" 2>/dev/null | grep -q '[0-9]'; then echo "Dossier encore occupé : $TMPDIR" >&2; return 1; fi
    if [[ "$TMPDIR" == "$HOME"/.cache/agent-tmp/montcrottin.???????? ]]; then rm -rf -- "$TMPDIR"; fi
}
trap nettoyer EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
export XDG_DATA_HOME="$TMPDIR/donnees" XDG_CACHE_HOME="$TMPDIR/cache" XDG_CONFIG_HOME="$TMPDIR/config"
mkdir -p "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
export GODOT
mode="$1"; shift
case "$mode" in
    manette) set -- "$GODOT" --headless --path . --fixed-fps 60 --quit-after 6000 --audio-driver Dummy -- --test --manette ;;
    manette-images) set -- "$GODOT" --path . --resolution 1600x1000 --fixed-fps 60 --disable-vsync --quit-after 6000 --audio-driver Dummy -- --photo --manette ;;
    avant|apres) set -- "$GODOT" --path . --resolution 1600x1000 --audio-driver Dummy --disable-vsync --script essais/comparaison.gd -- --"$mode" ;;
    hameau|interieurs|sentiers|adversaires)
        cadence=60
        # La boucle de bataille reprend les mêmes images de visée que la prise.
        if [[ "$mode" == sentiers && $# == 0 ]]; then cadence=30; fi
        set -- "$GODOT" --headless --path . --fixed-fps "$cadence" --quit-after 20000 --audio-driver Dummy -- --test --"$mode" "$@" ;;
    photos15) set -- "$GODOT" --path . --fixed-fps 60 --quit-after 3000 --resolution 1600x1000 --audio-driver Dummy --disable-vsync -- --photo --photos15 "$@" ;;
    repetition) set -- "$GODOT" --headless --path . --fixed-fps 30 --quit-after 2200 --audio-driver Dummy -- --test --balade "$@" ;;
    balade)
        cadence=30
        titre=Parcours-Montcrottin
        if [[ "${1:-}" == --fournil ]]; then cadence=60; titre=Fuite-du-boulanger; fi
        set -- "$GODOT" --path . --write-movie "$TMPDIR/balade.avi" --fixed-fps "$cadence" --disable-vsync --resolution 1600x1000 --quit-after 2200 -- --photo --balade "$@" ;;
    importer) set -- "$GODOT" --headless --path . --import ;;
    endurance) set -- "$GODOT" --headless --fixed-fps 60 --quit-after 25000 --path . --audio-driver Dummy -- --endurance ;;
    verifier) set -- "$GODOT" --headless --fixed-fps 60 --quit-after 5000 --path . --audio-driver Dummy -- --test ;;
    photo) set -- "$GODOT" --path . --fixed-fps 60 --quit-after 2000 --resolution 1600x1000 --audio-driver Dummy --disable-vsync -- --photo ;;
    film) set -- "$GODOT" --path . --write-movie "$TMPDIR/capture.avi" --fixed-fps 30 --disable-vsync --resolution 1600x1000 --quit-after 1100 -- --film ;;
    mesure) set -- "$GODOT" --path . --quit-after 18000 --resolution 1600x1000 --audio-driver Dummy --disable-vsync -- --"$mode" "$@" ;;
    plafonds) set -- "$GODOT" --path . --quit-after 3900 --resolution 1600x1000 --audio-driver Dummy -- --mesure --plafonds ;;
    exporter) set -- "$GODOT" --headless --path . --export-release "Linux" livraison/LesSuperCrados ;;
    licences) set -- "$GODOT" --headless --path . --script outils/licences.gd ;;
    autonome) set -- "$PWD/livraison/LesSuperCrados" --audio-driver Dummy --resolution 1600x1000 --quit-after 520 -- --controle-export ;;
    modele) set -- python3 outils/modele.py ;;
    *) echo "Commande inconnue" >&2; exit 64 ;;
esac
timeout --kill-after=8s 240s "$@" &
job=$!
echo "Atelier $mode · PID $job"
wait "$job"
job=""

if [[ "$mode" == balade ]]; then
    timeout -k 8s 180s ffmpeg -y -hide_banner -loglevel error -nostdin -i "$TMPDIR/balade.avi" \
        -c:v libx264 -threads 5 -crf 20 -preset fast -pix_fmt yuv420p -vf "setsar=1" \
        -af "highpass=f=32,alimiter=limit=0.9" -c:a aac -b:a 160k -movflags +faststart "$TMPDIR/boucle.mp4" &
    job=$!
    echo "Encodage de la boucle · PID $job"
    wait "$job"
    job=""
    mv "$TMPDIR/boucle.mp4" "livraison/$titre.mp4"
fi

if [[ "$mode" == film ]]; then
    timeout -k 8s 180s ffmpeg -y -hide_banner -loglevel warning -nostdin -ss 0.30 -i "$TMPDIR/capture.avi" \
        -c:v libx264 -threads 5 -crf 17 -preset fast -pix_fmt yuv420p -vf "fade=t=in:st=0:d=0.28,setsar=1" \
        -af "highpass=f=32,alimiter=limit=0.9,afade=t=in:st=0:d=0.24,afade=t=out:st=27:d=1.35" \
        -c:a aac -b:a 192k -movflags +faststart "$TMPDIR/trailer.mp4" &
    job=$!
    echo "Encodage FFmpeg · PID $job"
    wait "$job"
    job=""
    mv "$TMPDIR/trailer.mp4" livraison/Bande-annonce.mp4
    timeout -k 3s 30s ffmpeg -hide_banner -loglevel error -y -threads 3 -i livraison/Bande-annonce.mp4 \
        -vf "fps=1,scale=384:240,tile=5x6:padding=4:margin=4:color=0x141d3a" -frames:v 1 -q:v 3 preuves/montage.png &
    job=$!
    echo "Vérification vidéo · PID $job"
    wait "$job"
    job=""
fi
