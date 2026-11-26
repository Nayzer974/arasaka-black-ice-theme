#!/usr/bin/env bash
# Installs the ARASAKA // BLACK ICE theme (a folder of data) where a host reads it, with or without GNOMAC:
#   ~/.config/blackice/themes/arasaka-black-ice/   read by the BLACK ICE extension
#   ~/.config/gnomac/themes/arasaka-black-ice/     read by GNOMAC
# By default it goes into every host whose config folder exists; if none does it creates BLACK ICE's, so the
# theme is in place the day a host is installed. No sudo, no network, nothing outside your home. A theme that
# is already there is never overwritten: --replace moves it aside (<id>.old-<date>), it is not deleted.
#
#   ./install.sh                      install (hosts found, else BLACK ICE's folder)
#   ./install.sh --blackice           only ~/.config/blackice/themes
#   ./install.sh --gnomac             only ~/.config/gnomac/themes (created if needed)
#   ./install.sh --replace            replace an installed copy (the old one is kept beside it)
#   ./install.sh --wallpaper          also set the wallpaper (the previous one is written down for --remove)
#   ./install.sh --font               also install the Oxanium font for your user (~/.local/share/fonts)
#   ./install.sh --remove             take back what this script put (theme folders: moved aside, wallpaper, font)
#   ./install.sh --dry-run            say what would be done and do nothing
# HOME and XDG_CONFIG_HOME / XDG_DATA_HOME are honoured.

set -euo pipefail

ID="arasaka-black-ice"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE="$CONFIG/$ID"
FONT_DIR="$DATA/fonts/$ID"

info() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Run as your normal user, not root."
[[ -f "$HERE/theme.json" && -d "$HERE/assets" ]] || die "theme.json or assets/ is missing next to this script."

hosts=() replace=0 wallpaper=0 font=0 remove=0 dry=0
for arg in "$@"; do
    case "$arg" in
        --blackice) hosts+=(blackice) ;;
        --gnomac) hosts+=(gnomac) ;;
        --replace) replace=1 ;;
        --wallpaper) wallpaper=1 ;;
        --font) font=1 ;;
        --remove) remove=1 ;;
        --dry-run) dry=1 ;;
        -h|--help) sed -n '2,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) die "Unknown option: $arg (see --help)" ;;
    esac
done

if ((${#hosts[@]} == 0)); then
    [[ -d "$CONFIG/blackice" ]] && hosts+=(blackice)
    [[ -d "$CONFIG/gnomac" ]] && hosts+=(gnomac)
    ((${#hosts[@]})) || hosts=(blackice)
fi

run() { if ((dry)); then echo "   would: $*"; else "$@"; fi; }

stamp() { date +%Y%m%d-%H%M%S; }

set_wallpaper() {
    command -v gsettings >/dev/null || { echo "!! gsettings not found: the wallpaper is left alone."; return; }
    local dir="$1" size file
    size="$(gsettings get org.gnome.desktop.background picture-uri 2>/dev/null || echo UNSET)"
    file="$dir/assets/wallpaper/black-ice-1920x1080.png"
    [[ -f "$file" ]] || { echo "!! no wallpaper file in $dir: left alone."; return; }
    run mkdir -p "$STATE"
    if ((! dry)) && [[ ! -e "$STATE/previous-wallpaper" ]]; then
        {
            printf 'picture-uri\t%s\n' "$size"
            printf 'picture-uri-dark\t%s\n' "$(gsettings get org.gnome.desktop.background picture-uri-dark 2>/dev/null || echo UNSET)"
            printf 'picture-options\t%s\n' "$(gsettings get org.gnome.desktop.background picture-options 2>/dev/null || echo UNSET)"
        } > "$STATE/previous-wallpaper"
    fi
    run gsettings set org.gnome.desktop.background picture-uri "file://$file"
    run gsettings set org.gnome.desktop.background picture-uri-dark "file://$file"
    run gsettings set org.gnome.desktop.background picture-options zoom
    info "wallpaper set (the previous one is written in $STATE/previous-wallpaper)"
}

restore_wallpaper() {
    [[ -f "$STATE/previous-wallpaper" ]] || return 0
    command -v gsettings >/dev/null || return 0
    local key value
    while IFS=$'\t' read -r key value; do
        [[ "$value" == UNSET ]] && continue
        run gsettings set org.gnome.desktop.background "$key" "$value"
    done < "$STATE/previous-wallpaper"
    run mv "$STATE/previous-wallpaper" "$STATE/previous-wallpaper.restored-$(stamp)"
    info "wallpaper back as it was"
}

if ((remove)); then
    for h in blackice gnomac; do
        t="$CONFIG/$h/themes/$ID"
        if [[ -d "$t" ]]; then
            run mv "$t" "$t.removed-$(stamp)"
            info "$t moved aside (delete it yourself if you want it gone)"
        fi
    done
    restore_wallpaper
    if [[ -d "$FONT_DIR" ]]; then
        run mv "$FONT_DIR" "$FONT_DIR.removed-$(stamp)"
        command -v fc-cache >/dev/null && ((! dry)) && fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
        info "font moved aside"
    fi
    exit 0
fi

first=""
for h in "${hosts[@]}"; do
    base="$CONFIG/$h/themes"
    target="$base/$ID"
    if [[ -e "$target" ]]; then
        if ((! replace)); then
            echo "== $h: $target already exists: left as it is (--replace to put this one, the old one is kept)"
            [[ -z "$first" ]] && first="$target"
            continue
        fi
        run mv "$target" "$target.old-$(stamp)"
    fi
    run mkdir -p "$base"
    staging="$base/.$ID.installing"
    run rm -rf "$staging"
    run mkdir -p "$staging"
    # only data: the theme, its assets, no script (the wallpaper generator stays in the repository)
    run cp "$HERE/theme.json" "$staging/theme.json"
    run cp -r "$HERE/assets" "$staging/assets"
    ((dry)) || find "$staging" -name '*.py' -delete
    run mv "$staging" "$target"
    info "$h: installed in $target"
    [[ -z "$first" ]] && first="$target"
done

((wallpaper)) && set_wallpaper "${first:-$HERE}"
if ((font)); then
    run mkdir -p "$FONT_DIR"
    run cp "$HERE/assets/fonts/Oxanium-Variable.ttf" "$HERE/assets/fonts/OFL.txt" "$FONT_DIR/"
    command -v fc-cache >/dev/null && ((! dry)) && fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
    info "font Oxanium installed for your user in $FONT_DIR"
fi
info "Done. The theme is a folder of data: it shows up in a host that reads it (BLACK ICE, GNOMAC)."
