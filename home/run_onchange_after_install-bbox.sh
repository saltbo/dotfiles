#!/bin/sh
set -eu

# Shell configuration has not necessarily been loaded by chezmoi.
. "$HOME/.config/shell/path.sh"

# Keep existing installations, including local editable checkouts.
if ! uv tool list | grep -q '^saltbo-bbox '; then
    uv tool install git+https://github.com/saltbo/bbox.git
fi

mkdir -p "$HOME/.pi/agent/extensions"
bbox="$("$(uv tool dir)/saltbo-bbox/bin/python" -c 'import bbox, os; print(os.path.dirname(bbox.__file__))')"
ln -sfn "$bbox/pi/tend.ts" "$HOME/.pi/agent/extensions/tend.ts"
