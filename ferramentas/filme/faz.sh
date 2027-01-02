#!/bin/bash
# Grava o filme de abertura com o próprio jogo. Uso: GODOT=... ferramentas/filme/faz.sh <pasta dos quadros>. Sem placa de vídeo leva mais de uma hora.
set -e
P=$(cd "$(dirname "$0")/../.." && pwd); Q=$(realpath -m "$1"); mkdir -p "$Q"; cd "$P"
node regras/monta.js "$Q/regras.js" ferramentas/filme/vitrine.js; printf '#!/bin/bash\nexec node "%s/regras.js"\n' "$Q" > "$Q/regras.sh"; chmod +x "$Q/regras.sh"
[ -n "$SO_VIDEO" ] || REGRAS="$Q/regras.sh" QUADROS="$Q" xvfb-run -a "$GODOT" --path . res://jogo.tscn --audio-driver Dummy --fixed-fps 20 --resolution 1600x900 -- jogo "$Q" filme:baia:27:${DE:-0}:540:1
ffmpeg -y -loglevel error -framerate 20 -i "$Q/q%04d.jpg" -c:v libtheora -q:v 6 -g 48 -pix_fmt yuv420p interface/abertura.ogv; ls -la interface/abertura.ogv
