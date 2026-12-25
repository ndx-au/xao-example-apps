#!/usr/bin/env bash
set -euo pipefail
app=$(cd "$(dirname "$0")/.." && pwd)
cd "$app"
phc=${PHC_BIN:-"$app/../../PHC/target/release/phc"}
xao=${XAO_ROOT:-"$app/../../Xao"}
port=${TRAIL_SMOKE_PORT:-18344}
tmp=$(mktemp -d)
conf=$(mktemp "$app/.smoke-XXXXXX.toml")
pid=""
cleanup() {
    if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
    rm -rf "$tmp"
    rm -f "$conf"
}
trap cleanup EXIT
mkdir -p "$tmp/stage/app" "$tmp/stage/Xao"
cp -R src public tests "$tmp/stage/app"
cp -R "$xao/src" "$tmp/stage/Xao"
"$phc" check "$tmp/stage"
"$phc" check --config phc.toml >/dev/null
"$phc" run tests/trail_test.php
for mode in checked immutable; do
    preload_line='preload = []'
    workers=2
    if [[ "$mode" == "immutable" ]]; then
        preload_line='preload = ["src/autoload.php"]'
        workers=1
    fi
    sed -e "s/127.0.0.1:8084/127.0.0.1:$port/" -e "s/validation = \"checked\"/validation = \"$mode\"/" -e "s|^preload = .*|$preload_line|" -e "s/workers = 2/workers = $workers/" phc.toml > "$conf"
    "$phc" check --config "$conf" >/dev/null
    "$phc" serve "$conf" > "$tmp/server.log" 2>&1 &
    pid=$!
    for _ in {1..50}; do
        kill -0 "$pid" || { cat "$tmp/server.log"; exit 1; }
        if curl -fs "http://127.0.0.1:$port/_phc/health" >/dev/null; then break; fi
        sleep .1
    done
    for route in tunnel-loop meadow-walk; do
        curl -fsS "http://127.0.0.1:$port/trail/$route" > "$tmp/page"
        curl -fsS "http://127.0.0.1:$port/xml/$route" > "$tmp/aggregate"
        python3 scripts/check-route.py "$tmp/page" "$tmp/aggregate" "$route"
    done
    curl -fsS "http://127.0.0.1:$port/" >/dev/null
    curl -fsS "http://127.0.0.1:$port/assets/trail.css" >/dev/null
    kill "$pid"
    wait "$pid" || true
    pid=""
    echo "$mode: XML and HTML route checks passed"
done
