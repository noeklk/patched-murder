#!/bin/sh
# mcmurder-tweaks installer for macOS / Linux (Modrinth App).
# Install / update:  curl -fsSL https://raw.githubusercontent.com/noeklk/patched-murder/main/install.sh | sh
# Uninstall:         curl -fsSL https://raw.githubusercontent.com/noeklk/patched-murder/main/install.sh | sh -s -- --uninstall
set -eu

REPO="noeklk/patched-murder"
JAR="mcmurder-tweaks.jar"
URL="https://github.com/$REPO/releases/latest/download/$JAR"
UNINSTALL=0
[ "${1:-}" = "--uninstall" ] && UNINSTALL=1

echo ""
echo "=== Harpy Express - correctif mcmurder-tweaks ==="

DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
found=0
TMP=""
if [ "$UNINSTALL" = 0 ]; then
  TMP="$(mktemp)"
  trap 'rm -f "$TMP"' EXIT
  echo "Telechargement de $JAR ..."
  curl -fsSL "$URL" -o "$TMP"
  expected="$(curl -fsSL "$URL.sha256" | awk '{print $1}')"
  if command -v sha256sum >/dev/null 2>&1; then actual="$(sha256sum "$TMP" | awk '{print $1}')"
  else actual="$(shasum -a 256 "$TMP" | awk '{print $1}')"; fi
  [ "$expected" = "$actual" ] || { echo "Fichier corrompu (SHA-256 different). Reessayez plus tard."; exit 1; }
  echo "Fichier verifie (SHA-256 OK)."
fi

for root in "$HOME/Library/Application Support/ModrinthApp/profiles" \
            "$HOME/Library/Application Support/com.modrinth.theseus/profiles" \
            "$DATA/ModrinthApp/profiles" "$DATA/com.modrinth.theseus/profiles"; do
  [ -d "$root" ] || continue
  for profile in "$root"/*/; do
    mods="${profile}mods"
    ls "$mods"/wathe-*.jar >/dev/null 2>&1 || continue
    found=1
    echo ""
    echo "Profil : $(basename "$profile")"
    for f in "$mods"/mcmurder-tweaks*.jar; do [ -e "$f" ] && rm -f "$f" && echo "  ancien correctif supprime : $(basename "$f")"; done
    # An older, privately shared build replaced Wathe itself: remove it so only the official Wathe remains.
    for f in "$mods"/wathe-*+mcmurder*.jar; do [ -e "$f" ] && rm -f "$f" && echo "  ancienne version modifiee de Wathe supprimee : $(basename "$f")"; done
    ls "$mods"/wathe-*.jar >/dev/null 2>&1 || echo "  ATTENTION : le mod Wathe officiel manque. Modrinth App : clic droit sur le profil > Repair."
    if [ "$UNINSTALL" = 1 ]; then echo "  Correctif desinstalle."; continue; fi
    cp "$TMP" "$mods/$JAR"
    echo "  Correctif installe : mods/$JAR"
  done
done

if [ "$found" = 0 ]; then
  echo "Aucun profil Harpy Express trouve dans le Modrinth App."
  echo "Installez d'abord le modpack 'The Last Voyage of the Harpy Express' 1.4.1, puis relancez cette commande."
  exit 1
fi
echo ""
echo "Termine ! Relancez le jeu depuis le Modrinth App (Play)."
