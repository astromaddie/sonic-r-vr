#!/usr/bin/env bash
# Installs Sonic R VR on a Valve Steam Frame as an ordinary Steam library entry.
#
#   ./install-sonicr.sh                        on the Frame itself (a terminal or SSH)
#   ./install-sonicr.sh --zip ~/Downloads/SonicR.zip
#                                              also imports your PC Sonic R ZIP
#   ./install-sonicr.sh --frame steamos@frame.local [--zip SonicR.zip]
#                                              from a computer that can SSH to the Frame:
#                                              copies this folder (and the ZIP) over and runs it there
#   ./install-sonicr.sh --uninstall            takes the library entry and ~/Games/SonicR away
#                                              (your game data, saves and settings stay)
#
# Options: --title NAME (library name, default "Sonic R VR"), --dir DIR (install folder,
# default ~/Games/SonicR), --data DIR (game data, saves and settings folder, default
# ~/.local/share/sonic-r-vr/data), --no-library (copy the files, skip the Steam entry).
#
# What it does on the Frame:
#   - copies the game into ~/Games/SonicR (running it again upgrades it in place)
#   - imports your own PC Sonic R ZIP into the data folder, if it finds one
#   - adds "Sonic R VR" to the Steam library as a VR title at 120 Hz. Steam restarts
#     once for this, so don't run it while you're playing.
#
# No Sonic R game data is in this download. You need your own copy of the 1998 PC release.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
title="Sonic R VR"
install_dir="$HOME/Games/SonicR"
data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/sonic-r-vr/data"
data_given=0
drop_dir="$HOME/Documents/SonicR"
zip=""
uninstall=0
library=1
steam_root="$HOME/.local/share/Steam"

say() { printf '%s\n' "$*"; }
die() { printf 'install-sonicr: %s\n' "$*" >&2; exit 1; }

frame=""
args=("$@")
while (($#)); do
    case "$1" in
        --frame) frame="${2:-}"; [[ -n "$frame" ]] || die "--frame needs the headset's SSH address, like steamos@frame.local"; shift 2 ;;
        --zip) zip="${2:-}"; [[ -n "$zip" ]] || die "--zip needs the path of your PC Sonic R ZIP"; shift 2 ;;
        --title) title="${2:-}"; [[ -n "$title" ]] || die "--title needs a name"; shift 2 ;;
        --dir) install_dir="${2:-}"; [[ -n "$install_dir" ]] || die "--dir needs a folder"; shift 2 ;;
        --data) data_dir="${2:-}"; data_given=1; [[ -n "$data_dir" ]] || die "--data needs a folder"; shift 2 ;;
        --no-library) library=0; shift ;;
        --uninstall) uninstall=1; shift ;;
        -h|--help) sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) die "don't know $1 (try --help)" ;;
    esac
done

# ---- from a computer: run it on the Frame ------------------------------------
if [[ -n "$frame" ]]; then
    tmp="/tmp/sonicr-install-$$"
    remote_args=()
    skip=0
    for a in "${args[@]}"; do
        if ((skip)); then skip=0; continue; fi
        case "$a" in
            --frame) skip=1 ;;
            --zip) skip=1 ;;
            *) remote_args+=("$a") ;;
        esac
    done
    say "Copying the installer to $frame ..."
    ssh -n "$frame" "mkdir -p $tmp"
    scp -q -r "$here"/. "$frame:$tmp/"
    if [[ -n "$zip" ]]; then
        [[ -f "$zip" ]] || die "no ZIP at $zip"
        say "Copying $(basename "$zip") to the Frame ..."
        scp -q "$zip" "$frame:$tmp/game.zip"
        remote_args+=(--zip "$tmp/game.zip")
    fi
    q=""
    for a in "${remote_args[@]}"; do q+=" $(printf '%q' "$a")"; done
    status=0
    ssh -t "$frame" "bash $tmp/install-sonicr.sh$q" || status=$?
    ssh -n "$frame" "rm -rf $tmp"
    exit $status
fi

[[ "$(uname -m)" == "aarch64" && -d "$steam_root" ]] \
    || die "run this on the Steam Frame (or use --frame steamos@<headset> from a computer)"

game_running() { pgrep -f '[r]eaper SteamLaunch' >/dev/null 2>&1; }

# ---- uninstall ---------------------------------------------------------------
if ((uninstall)); then
    if ((library)); then
        game_running && die "a game is running; quit it first (Steam restarts to drop the entry)"
        python3 "$here/steam/steam_shortcut.py" remove "$title"
    fi
    rm -rf "$install_dir"
    rmdir "$drop_dir" 2>/dev/null || true   # only goes if it's empty
    say "$title is gone. Your game data, saves and settings are still in $data_dir."
    exit 0
fi

[[ -x "$here/sonic-r/sonicr" ]] || die "no sonic-r/sonicr next to this script"
((library)) && game_running && die "a game is running; quit it first (Steam restarts once during the install)"

# ---- files -------------------------------------------------------------------
# The install folder only holds the program. Game data, saves and settings live in the
# data folder, so an upgrade replaces this folder and leaves those alone.
say "Installing to $install_dir ..."
mkdir -p "$(dirname "$install_dir")"
new="$install_dir.new.$$"
rm -rf "$new"
cp -a "$here/sonic-r" "$new"
if ((data_given)); then
    printf '%s\n' "$data_dir" > "$new/data-dir"
elif [[ -f "$install_dir/data-dir" ]]; then
    cp "$install_dir/data-dir" "$new/data-dir"
    data_dir="$(head -n 1 "$new/data-dir")"
fi
rm -rf "$install_dir.old"
[[ -e "$install_dir" ]] && mv "$install_dir" "$install_dir.old"
mv "$new" "$install_dir"
rm -rf "$install_dir.old"
mkdir -p "$data_dir"

# ---- your Sonic R data -------------------------------------------------------
have_data() { [[ -f "$data_dir/GENERAL/SONICR.BIT" ]]; }

import_zip() {
    say "Importing your Sonic R files from $1 ..."
    python3 "$install_dir/import_sonicr_data.py" "$1" --dest "$data_dir"
}

if [[ -n "$zip" ]]; then
    [[ -f "$zip" ]] || die "no ZIP at $zip"
    import_zip "$zip" || die "couldn't import $zip (it needs to be a ZIP of your PC Sonic R folder, with SONICR as its top folder)"
elif have_data; then
    say "Found your Sonic R files in $data_dir."
else
    mkdir -p "$drop_dir"
    shopt -s nullglob nocaseglob
    for candidate in "$drop_dir"/*.zip "$HOME"/Downloads/*sonic*r*.zip; do
        if import_zip "$candidate"; then break; fi
        say "That one didn't work, trying the next ZIP."
    done
    shopt -u nullglob nocaseglob
fi

# ---- the library entry -------------------------------------------------------
if ((library)); then
    say "Adding $title to the Steam library (Steam restarts for a moment) ..."
    python3 "$here/steam/steam_shortcut.py" add "$title" "$install_dir/run-sonicr" "$install_dir" \
        --vr --refresh 120 --eye 2160
fi

echo
if have_data; then
    say "Done. Start $title from your Steam library."
else
    cat <<MSG
Done, but the game has no Sonic R files yet. It needs your own copy of the 1998 PC release:

  1. On a PC with Sonic R installed, make a ZIP of the install folder (the one holding
     the GENERAL, BIN, CITY, ISLAND, RUIN, FACTORY, EMERALD, AI and SOUND folders).
     Name the folder SONICR, so the ZIP's top folder is SONICR.
  2. Copy the ZIP to the Frame, into $drop_dir (or anywhere you like).
  3. Run ./install-sonicr.sh again. It finds ZIPs in $drop_dir, or you can name
     one with ./install-sonicr.sh --zip /path/to/SonicR.zip (works with --frame too).

The importer only takes the game folders and music it needs. It leaves your ZIP alone.
MSG
fi
say ""
say "Game data, saves and settings: $data_dir"
