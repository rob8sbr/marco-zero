#!/bin/bash
# Gera os programas de Windows e Mac. Uso: GODOT=... RCODESIGN=... ferramentas/gera.sh <pasta de trabalho> <pasta de saída>
# A pasta de trabalho guarda as texturas comprimidas: a primeira vez leva cerca de 15 minutos; as seguintes, segundos.
set -e
P=$(cd "$(dirname "$0")/.." && pwd); T=$(realpath -m "$1"); S=$(realpath -m "$2"); mkdir -p "$T" "$S"; cd "$P"
tar --exclude=.git --exclude=.godot --exclude='*.import' --exclude=./ferramentas --exclude=./docs -cf - . | tar xf - -C "$T"
cd "$T"; sed -i 's/"compress\/mode": 0/"compress\/mode": 2/' project.godot; grep -q '"compress/mode": 2' project.godot
xvfb-run -a "$GODOT" --path . --audio-driver Dummy --import > import.log 2>&1 || true
if grep -E 'SCRIPT ERROR|SHADER ERROR|Error parsing' import.log; then exit 1; fi
W=$(mktemp -d); "$GODOT" --headless --path . --export-release Windows "$W/MarcoZero.exe" > win.log 2>&1; "$GODOT" --headless --path . --export-release Mac "$W/mac.zip" > mac.log 2>&1
test -s "$W/MarcoZero.exe" && test -s "$W/mac.zip"; cd "$W"; rm -f "$S"/MarcoZero-*.zip; zip -q -9 "$S/MarcoZero-Windows.zip" MarcoZero.exe
unzip -qo mac.zip; "$RCODESIGN" sign "Marco Zero.app" > sign.log 2>&1; zip -qry -9 "$S/MarcoZero-Mac.zip" "Marco Zero.app"; rm -rf "$W"; ls -la "$S"
