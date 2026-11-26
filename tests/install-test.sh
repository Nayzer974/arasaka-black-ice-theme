#!/usr/bin/env bash
# Tries install.sh in a throw-away home. `gsettings` is replaced by a stub that keeps its values in a file there,
# so the real settings are never touched.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
export HOME="$W/home" XDG_CONFIG_HOME="$W/home/.config" XDG_DATA_HOME="$W/home/.local/share"
mkdir -p "$HOME" "$W/bin"
cat > "$W/bin/gsettings" <<'STUB'
#!/usr/bin/env bash
db="$HOME/gsettings.db"; touch "$db"
case "$1" in
    get) grep -F "$2 $3	" "$db" | tail -n 1 | cut -f2 | grep . || echo "''" ;;
    set) printf '%s %s\t%s\n' "$2" "$3" "$4" >> "$db" ;;
esac
STUB
chmod +x "$W/bin/gsettings"
export PATH="$W/bin:$PATH"
fail=0
check() { if eval "$2"; then echo "  ok   $1"; else echo "  FAIL $1"; fail=1; fi; }
T="$XDG_CONFIG_HOME"

"$ROOT/install.sh" --dry-run >/dev/null
check "dry run writes nothing" '[[ ! -e "$T/blackice" && ! -e "$T/gnomac" ]]'
"$ROOT/install.sh" >/dev/null
check "no host at all (no GNOMAC): BLACK ICE's folder is created" '[[ -f "$T/blackice/themes/arasaka-black-ice/theme.json" ]]'
check "GNOMAC's folder is not created behind your back" '[[ ! -e "$T/gnomac" ]]'
check "no script is copied" '[[ -z "$(find "$T/blackice/themes" -name "*.py")" ]]'
check "no boot video is shipped" '[[ -z "$(find "$T/blackice/themes" -name "*.webm")" ]]'
out="$("$ROOT/install.sh")"
check "a second run leaves it alone" 'grep -q "left as it is" <<<"$out"'
mkdir -p "$T/gnomac"
"$ROOT/install.sh" >/dev/null
check "GNOMAC present: installed there too" '[[ -f "$T/gnomac/themes/arasaka-black-ice/theme.json" ]]'
echo marker > "$T/blackice/themes/arasaka-black-ice/mine.txt"
"$ROOT/install.sh" --replace --blackice >/dev/null
check "--replace puts the new one" '[[ ! -e "$T/blackice/themes/arasaka-black-ice/mine.txt" ]]'
check "--replace keeps the old one beside" '[[ -f "$(ls -d "$T"/blackice/themes/arasaka-black-ice.old-* | head -1)/mine.txt" ]]'
gsettings set org.gnome.desktop.background picture-uri "'file:///before.jpg'" 2>/dev/null || true
"$ROOT/install.sh" --wallpaper --font >/dev/null 2>&1
check "wallpaper set" 'gsettings get org.gnome.desktop.background picture-uri | grep -q black-ice-1920x1080.png'
check "font installed for the user only" '[[ -f "$XDG_DATA_HOME/fonts/arasaka-black-ice/Oxanium-Variable.ttf" ]]'
"$ROOT/install.sh" --remove >/dev/null 2>&1
check "remove: theme folders moved aside, not deleted" '[[ ! -e "$T/blackice/themes/arasaka-black-ice" && -n "$(ls -d "$T"/blackice/themes/arasaka-black-ice.removed-*)" ]]'
check "remove: the previous wallpaper is back" 'gsettings get org.gnome.desktop.background picture-uri | grep -q before.jpg'
check "remove: the font is moved aside" '[[ ! -e "$XDG_DATA_HOME/fonts/arasaka-black-ice" ]]'
((fail)) && { echo "FAILED"; exit 1; }
echo "all install tests passed"
