#!/bin/sh
# Install the in-this-town skill (macOS, Linux; on Windows use: python install.py).
#
#   ./install.sh                  from inside a clone of this repository
#   ./install.sh --deps           also install the Python packages and the voice model
#   REPO=<git url> ./install.sh   clone that repository first, then install from it
#
# Everything is passed on to install.py, so --project, --claude, --opencode, --link and --uninstall work too.
set -eu

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ ! -f "$dir/install.py" ]; then
	# started outside a clone (for example piped from curl): fetch the repository first
	: "${REPO:?Set REPO to this repository's git URL, or run ./install.sh from inside a clone.}"
	tmp=$(mktemp -d)
	trap 'rm -rf "$tmp"' EXIT INT TERM
	echo "cloning $REPO ..."
	git clone --depth 1 "$REPO" "$tmp/skill" >/dev/null
	dir="$tmp/skill"
fi

python=$(command -v python3 || command -v python) || {
	echo "Python 3.10 or newer is needed: https://www.python.org/downloads/" >&2
	exit 1
}

exec "$python" "$dir/install.py" "$@"
