#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
phc="${PHC_BIN:-$PWD/../../PHC/target/release/phc}"
xao="${XAO_ROOT:-$PWD/../../Xao}"
port="${XAO_SITE_SMOKE_PORT:-18221}"
stage="$(mktemp -d)"
server=""
config="$(mktemp ./.smoke-XXXXXX.toml)"
cleanup() {
    if [[ -n "$server" ]]; then kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true; fi
    rm -f "$config"
    rm -rf "$stage"
}
trap cleanup EXIT
mkdir -p "$stage/Xao" "$stage/app"
cp -R "$xao/src" "$stage/Xao/"
cp -R src public tests "$stage/app/"
"$phc" check "$stage"
"$phc" check --config phc.toml >/dev/null
"$phc" run tests/home_test.php
for mode in checked immutable; do
    cache="$stage/cache-$mode"
    mkdir "$cache"
    preload_line='preload = []'
    workers=2
    if [[ "$mode" == "immutable" ]]; then
        preload_line='preload = ["src/autoload.php"]'
        workers=1
    fi
    sed -e "s|\"var/cache\"|\"$cache\"|" -e "s/:8081/:$port/" -e "s/validation = \"checked\"/validation = \"$mode\"/" -e "s|^preload = .*|$preload_line|" -e "s/workers = 2/workers = $workers/" phc.toml > "$config"
    "$phc" check --config "$config" >/dev/null
    XAO_CACHE_DIR="$cache" XAO_CACHE_TTL=60 "$phc" serve "$config" > "$stage/serve.log" 2>&1 &
    server=$!
    for _ in {1..60}; do
        if ! kill -0 "$server" 2>/dev/null; then cat "$stage/serve.log"; exit 1; fi
        if curl -fsS "http://127.0.0.1:$port/_phc/health" >/dev/null 2>&1; then break; fi
        sleep .2
    done
    url="http://127.0.0.1:$port"
    curl -fsS "$url/" > "$stage/home"
    grep -Fq 'From Markdown' "$stage/home"
    entries=("$cache"/*.page)
    test "${#entries[@]}" = 1
    printf '<!-- warm-control -->' >> "${entries[0]}"
    curl -fsS "$url/" > "$stage/hit"
    grep -Fq 'warm-control' "$stage/hit"
    touch -d '2 minutes ago' "${entries[0]}"
    curl -fsS "$url/" > "$stage/regenerated"
    cmp "$stage/home" "$stage/regenerated"
    curl -fsS "$url/xml/example" > "$stage/example.xml"
    for view in atlas folio console reader handbook; do
        curl -fsS "$url/?theme=$view" > "$stage/$view.html"
        python3 tests/check_example.py "$view" "$stage/$view.html" "$stage/example.xml" content/example.md
    done
    test "$(curl -sS -o /dev/null -w '%{http_code}' "$url/?theme=missing")" = 400
    sed 's/class="atlas-example"/class="wrong-example"/' "$stage/atlas.html" > "$stage/wrong.html"
    if python3 tests/check_example.py atlas "$stage/wrong.html" "$stage/example.xml" content/example.md >"$stage/control.log" 2>&1; then
        echo "The structural control accepted a wrong Atlas view" >&2
        exit 1
    fi
    grep -Fq 'Missing atlas structure' "$stage/control.log"
    curl -fsS "$url/assets/site.css" > /dev/null
    test "$(curl -sS -o /dev/null -w '%{http_code}' "$url/missing")" = 404
    test "$(curl --path-as-is -sS -o /dev/null -w '%{http_code}' "$url/%2e%2e/private")" = 403
    curl -fsS "$url/" > "$stage/repeated"
    cmp "$stage/home" "$stage/repeated"
    kill "$server"
    wait "$server" || true
    server=""
    echo "$mode home, assets, route rejection and request isolation passed"
done
