#!/usr/bin/env bash
# Troca o ícone do app entre o padrão e o de Natal (as duas versões ficam guardadas em app/android/icones).
# Uso: ferramentas/trocar_icone.sh padrao   # volta ao ícone de sempre
#      ferramentas/trocar_icone.sh natal    # ícone de Natal
# Depois: suba uma versão nova (versionCode) para o ícone mudar no celular. O ícone da LOJA (512) é separado:
#   docs/artes/icone-512.png (padrão) e docs/artes/natal/icone-natal-512.png (Natal) — troque na Play Console se quiser.
set -euo pipefail
cd "$(dirname "$0")/.."
modo="${1:-}"
case "$modo" in padrao | natal) ;; *) echo "Uso: $0 padrao|natal" >&2; exit 1 ;; esac
origem="app/android/icones/$modo"
res="app/android/app/src/main/res"
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  cp "$origem/mipmap-$d/ic_launcher.png" "$origem/mipmap-$d/ic_launcher_foreground.png" "$res/mipmap-$d/"
done
cp "$origem/drawable/ic_launcher_background.xml" "$res/drawable/"
echo "Ícone do app: $modo"
