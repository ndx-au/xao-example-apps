#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
app=$(pwd)
phc=${PHC_BIN:-"$app/../../PHC/target/release/phc"}
xao=${XAO_ROOT:-"$app/../../Xao"}
port=${XAOMAILFORMS_SMOKE_PORT:-18103}
tmp=$(mktemp -d)
pid=
config=$(mktemp "$app/.smoke.XXXXXX.toml")
cleanup() {
  if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
  rm -f "$config"
  rm -rf "$tmp"
}
trap cleanup EXIT
mkdir -p "$tmp/stage/Xao" "$tmp/stage/app"
cp -r "$xao/src" "$tmp/stage/Xao/"
cp -r public src tests "$tmp/stage/app/"
"$phc" check "$tmp/stage"
"$phc" check --config phc.toml >/dev/null
"$phc" run tests/mail_form_test.php
for mode in checked immutable; do
  preload_line='preload = []'
  workers=2
  if [[ "$mode" == "immutable" ]]; then
    preload_line='preload = ["src/autoload.php"]'
    workers=1
  fi
  sed -e "s/:8083/:$port/" -e "s/validation = \"checked\"/validation = \"$mode\"/" -e "s|^preload = .*|$preload_line|" -e "s/workers = 2/workers = $workers/" phc.toml > "$config"
  "$phc" check --config "$config" >/dev/null
  "$phc" serve "$config" > "$tmp/$mode.log" 2>&1 &
  pid=$!
  for _ in {1..80}; do
    if ! kill -0 "$pid" 2>/dev/null; then cat "$tmp/$mode.log" >&2; exit 1; fi
    if curl -fsS "http://127.0.0.1:$port/_phc/health" >/dev/null 2>&1; then break; fi
    sleep .1
  done
  python3 tests/live.py "http://127.0.0.1:$port"
  kill "$pid"
  wait "$pid" || true
  pid=
  echo "PASS: $mode"
done
