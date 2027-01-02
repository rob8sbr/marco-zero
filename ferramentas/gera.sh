#!/bin/bash
# Gera os programas de Windows e Mac (.zip, instalador .exe e .dmg), cada um com o programa das regras ao lado. Uso: GODOT=... RCODESIGN=... BUN=... ferramentas/gera.sh <pasta de trabalho> <pasta de saída>
# A pasta de trabalho guarda as texturas comprimidas: a primeira vez leva cerca de 15 minutos; as seguintes, segundos.
set -e
P=$(cd "$(dirname "$0")/.." && pwd); T=$(realpath -m "$1"); S=$(realpath -m "$2"); mkdir -p "$T" "$S"; cd "$P"
node regras/monta.js "$S/regras.js"; for a in linux-x64-baseline windows-x64-baseline darwin-arm64; do "$BUN" build --compile --minify-whitespace --target=bun-$a "$S/regras.js" --outfile "$S/regras-$a" > /dev/null; done
tar --exclude=.git --exclude=./regras --exclude=.godot --exclude='*.import' --exclude=./ferramentas --exclude=./docs -cf - . | tar xf - -C "$T"
cd "$T"; sed -i 's/"compress\/mode": 0/"compress\/mode": 2/' project.godot; grep -q '"compress/mode": 2' project.godot
xvfb-run -a "$GODOT" --path . --audio-driver Dummy --import > import.log 2>&1 || true
if grep -E 'SCRIPT ERROR|SHADER ERROR|Error parsing' import.log; then exit 1; fi
W=$(mktemp -d); "$GODOT" --headless --path . --export-release Windows "$W/MarcoZero.exe" > win.log 2>&1; "$GODOT" --headless --path . --export-release Mac "$W/mac.zip" > mac.log 2>&1
test -s "$W/MarcoZero.exe" && test -s "$W/mac.zip"; cd "$W"; rm -f "$S"/MarcoZero-*.zip; mkdir -p "Marco Zero"; mv MarcoZero.exe "Marco Zero/"; cp "$S"/regras-windows-x64-baseline.exe "Marco Zero/regras.exe"; zip -qr -6 "$S/MarcoZero-Windows.zip" "Marco Zero"
V=$(sed -n 's/^const VERSAO := "\(.*\)"/\1/p' "$P/jogo/jogo.gd"); rm -f "$S"/MarcoZero-Instalador-"$V".exe "$S"/MarcoZero-Mac-"$V".dmg
(cd "$P/ferramentas/instalador"; makensis -V2 -INPUTCHARSET UTF8 -DVERSAO="$V" "-DORIGEM=$W/Marco Zero" "-DSAIDA=$S/MarcoZero-Instalador-$V.exe" windows.nsi)
unzip -qo mac.zip; cp "$S/regras-darwin-arm64" "Marco Zero.app/Contents/MacOS/regras"; chmod +x "Marco Zero.app/Contents/MacOS/regras"; "$RCODESIGN" sign "Marco Zero.app" > sign.log 2>&1; zip -qry -6 "$S/MarcoZero-Mac.zip" "Marco Zero.app"; python3 "$P/ferramentas/instalador/dmg.py" "$W/Marco Zero.app" "$S/MarcoZero-Mac-$V.dmg"; 
# A versão anotada em ferramentas/base.json é a da última instalação completa. Versão seguinte sai também como atualização pequena (.mzu). Para recomeçar de uma instalação nova, apague base.json.
B="$P/ferramentas/base.json"; X="$W/Marco Zero/MarcoZero.exe"; Y="$W/Marco Zero.app/Contents/Resources/Marco Zero.pck"
if [ ! -s "$B" ] || grep -q "\"versao\": \"$V.0\"" "$B"; then python3 "$P/ferramentas/atualizacao.py" base "$X" "$Y" "$V.0" "$B"; else python3 "$P/ferramentas/atualizacao.py" faz "$X" "$Y" "$S/regras.js" "$V" "$B" "$S/MarcoZero-Atualizacao-$V.mzu"; fi
rm -rf "$W"; ls -la "$S"
