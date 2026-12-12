#!/usr/bin/env bash
set -euo pipefail

image=${1:-light:test}
work=$(mktemp -d)
container=

stop_container() {
  if [[ -n "$container" ]]; then
    docker rm -f "$container" >/dev/null
    container=
  fi
}

cleanup() {
  if [[ $? != 0 && -n "$container" ]]; then docker logs "$container" >&2 || true; fi
  stop_container
  rm -rf -- "$work"
}
trap cleanup EXIT

start_container() {
  container=$(docker run -d -p 127.0.0.1::80 "$@" "$image")
  base="http://$(docker port "$container" 80/tcp)"
  curl -fsS --retry 10 --retry-delay 1 --retry-all-errors --max-time 5 "$base/healthz" -o "$work/health"
  grep -qx ok "$work/health"
}

check_file() {
  curl -fsS --max-time 5 "$base/$1" -o "$work/response"
  cmp "$2" "$work/response"
}

echo "Checking the image without a configuration directory"
start_container
check_file "" dist/index.html
check_file site.config.js dist/site.config.js
check_file vendor/fluid.js dist/vendor/fluid.js
stop_container

echo "Checking first start with an empty host directory"
mkdir -m 755 "$work/config"
start_container -v "$work/config:/config"
cmp dist/site.config.js "$work/config/site.config.js"
check_file "" dist/index.html
check_file favicon.svg dist/favicon.svg
curl -fsSI "$base/site.config.js" -o "$work/headers"
grep -qi 'cache-control: no-cache' "$work/headers"

echo "Checking live edits and optional public overrides"
sed 's/Light/Example/g' dist/site.config.js > "$work/new.js"
mv -f "$work/new.js" "$work/config/site.config.js"
sed 's/Light/Example/g' dist/index.html > "$work/config/index.html"
printf '<svg xmlns="http://www.w3.org/2000/svg"/>\n' > "$work/config/favicon.svg"
printf 'not a site file\n' > "$work/config/private.txt"
check_file site.config.js "$work/config/site.config.js"
check_file "" "$work/config/index.html"
check_file favicon.svg "$work/config/favicon.svg"
test "$(curl -sS -o /dev/null -w '%{http_code}' "$base/private.txt")" = 404
stop_container

echo "Checking configuration after container replacement"
start_container -v "$work/config:/config:ro"
check_file site.config.js "$work/config/site.config.js"
check_file "" "$work/config/index.html"
