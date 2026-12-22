#!/bin/bash
# Photographs the game for the App Store, one staged scene at a time, in each language.
# Usage: capture.sh <simulator-udid> <app-path> <out-dir> [en,pt-BR,es] [start,gameplay,players,fruit,gameover]
# Needs a Debug build: the -screenshotScene launch argument only exists there (it also turns ads off).
set -euo pipefail
sim="$1"; app="$2"; out="$3"; langs="${4:-en,pt-BR,es}"; shots="${5:-start,gameplay,players,fruit,gameover}"
bundle=com.candidohdiego.fruitball
xcrun simctl boot "$sim" 2>/dev/null || true
xcrun simctl bootstatus "$sim" -b >/dev/null
xcrun simctl ui "$sim" appearance light
xcrun simctl status_bar "$sim" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4 --operatorName ""
mkdir -p "$out"

shoot() { # waits until the app has drawn (not a blank launch frame) and two shots in a row match
  local file="$1" prev="$out/.prev.png"
  sleep 4
  for _ in $(seq 1 20); do
    xcrun simctl io "$sim" screenshot "$prev" >/dev/null 2>&1
    sleep 1.5
    xcrun simctl io "$sim" screenshot "$file" >/dev/null 2>&1
    python3 -c "
import sys
from PIL import Image, ImageChops
a, b = (Image.open(p).convert('RGB') for p in sys.argv[1:])
w, h = b.size
drawn = len(set(b.crop((0, h // 4, w, h * 3 // 4)).convert('L').resize((40, 40)).getdata())) > 25
sys.exit(0 if drawn and ImageChops.difference(a, b).getbbox() is None else 1)" "$prev" "$file" && { rm -f "$prev"; return; }
  done
  rm -f "$prev"; echo "still moving: $file" >&2
}

# Same coins, best score and players in every language. The game over scene starts below
# the run's score so it shows a new best.
common=(-coins 1240 -ownedSkins "(rookie,messy,rolando,dentinho,neymer)")
IFS=, read -ra list <<< "$langs"
IFS=, read -ra scenes <<< "$shots"
for lang in "${list[@]}"; do
  locale=$(echo "$lang" | sed 's/-/_/'); [ "$lang" = en ] && locale=en_US; [ "$lang" = es ] && locale=es_ES
  for shot in "${scenes[@]}"; do
    case "$shot" in
      start)    extra=(-highscore 97 -selectedSkin dentinho) ;;
      gameplay) extra=(-highscore 97 -selectedSkin dentinho) ;;
      players)  extra=(-highscore 97 -selectedSkin dentinho) ;;
      fruit)    extra=(-highscore 97 -selectedSkin rolando) ;;
      gameover) extra=(-highscore 97 -selectedSkin neymer) ;;
      *) echo "unknown shot: $shot" >&2; exit 1 ;;
    esac
    xcrun simctl terminate "$sim" "$bundle" 2>/dev/null || true
    xcrun simctl uninstall "$sim" "$bundle" 2>/dev/null || true
    xcrun simctl install "$sim" "$app"
    xcrun simctl launch "$sim" "$bundle" -AppleLanguages "($lang)" -AppleLocale "$locale" \
      -screenshotScene "$shot" "${common[@]}" "${extra[@]}" >/dev/null
    shoot "$out/$lang-$shot.png"
    echo "$out/$lang-$shot.png"
  done
done
xcrun simctl terminate "$sim" "$bundle" 2>/dev/null || true
