#!/bin/sh
# Builds bloodfinder, installs it in ~/Applications and opens it.
#   ./install.sh             install and open
#   ./install.sh --uninstall remove the app and what it remembers; your settings stay
set -eu
cd "$(dirname "$0")"
dest="$HOME/Applications/Bloodfinder.app"
bin="$dest/Contents/MacOS/bloodfinder"
conf="$HOME/.config/bloodfinder/bloodfinder.conf"
state="$HOME/Library/Application Support/bloodfinder"

# Asks the app to quit. It refuses while it changes files, and then nothing here goes on.
stop() {
    [ -x "$bin" ] || return 0
    "$bin" quit || exit 1
    sleep 1
}

case "${1:-}" in
    --uninstall)
        stop
        rm -rf "$dest"
        rm -f "$state/toured" "$state/agent.sock"
        rmdir "$state" 2>/dev/null || :
        echo "removed; your settings are still in $conf"
        exit 0 ;;
    "") ;;
    *) echo "usage: $0 [--uninstall]" >&2; exit 2 ;;
esac

./build.sh
stop
mkdir -p "$HOME/Applications" "$(dirname "$conf")"
rm -rf "$dest"
cp -R build/Bloodfinder.app "$dest"
[ -e "$conf" ] || cp bloodfinder.conf "$conf"
open "$dest"
echo "settings: $conf"
echo "for Claude Code: claude mcp add bloodfinder -- \"$bin\" mcp"
