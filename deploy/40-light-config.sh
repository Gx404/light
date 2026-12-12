#!/bin/sh
set -eu

# A container without a bind mount serves the files bundled in the image.
[ -d /config ] || exit 0

file=/config/site.config.js
if [ ! -e "$file" ] && [ ! -L "$file" ]; then
    cp /usr/share/nginx/html/site.config.js "$file"
fi

if [ ! -f "$file" ] || [ ! -s "$file" ]; then
    echo "Light: /config/site.config.js must be a non-empty file." >&2
    exit 1
fi
