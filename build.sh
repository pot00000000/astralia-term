#!/usr/bin/env bash

# Build script for astralia-term
# Use:
# <empty>: build the release binary
# setup: install dependencies
# test: run the unit tests
# install: build and deploy system-wide
# restart: kill the running astralia-term, wait 1s, start it; extra arguments are passed to it
# run: install and restart
# uninstall: remove the system-wide install
# ASTRALIA_TERM_BUILD_JOBS=N: parallel compile jobs (default: all cores)

set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

BIN=astralia-term
JOBS="${ASTRALIA_TERM_BUILD_JOBS:-$(nproc)}"

configure() { [[ -f build/build.ninja ]] || meson setup build; }
update_desktop_db() {
    command -v update-desktop-database >/dev/null || return 0
    sudo update-desktop-database /usr/share/applications
}

cmd_default() { configure; meson compile -C build -j "$JOBS"; }
cmd_setup() {
    sudo pacman -Syu --needed base-devel fcft tllist libspng libxcb libxkbcommon libxkbcommon-x11 meson ninja pixman wayland wayland-protocols xcb-util-cursor zlib
}

cmd_test() { configure; meson test -C build --print-errorlogs; }
cmd_install() { cmd_default; sudo meson install -C build --no-rebuild; update_desktop_db; }
cmd_restart() { pkill -x "$BIN" || true; sleep 1; "$BIN" "$@"; }
cmd_run() { cmd_install; cmd_restart "$@"; }
cmd_uninstall() { sudo ninja -C build uninstall; update_desktop_db; }

main() {
    local cmd="${1:-default}"
    case "$cmd" in
    default | setup | test | install | restart | run | uninstall) shift || true; "cmd_$cmd" "$@" ;;
    *) echo "unknown command: $cmd" >&2; exit 2 ;;
    esac
}

main "$@"
