#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ -n "${PHC_BIN:-}" ]]; then
    PHC="$PHC_BIN"
elif [[ -x "$ROOT_DIR/../../PHC/target/release/phc" ]]; then
    PHC="$ROOT_DIR/../../PHC/target/release/phc"
elif command -v phc >/dev/null 2>&1; then
    PHC="$(command -v phc)"
else
    echo "ERROR: phc binary not found (set PHC_BIN or build ../../PHC/target/release/phc)" >&2
    exit 1
fi

HTTP_PORT="${XAODOCS_SMOKE_PORT:-18099}"
BASE_URL="http://127.0.0.1:${HTTP_PORT}"

TMP_DIR="$(mktemp -d)"
PHC_PID=""
TMP_TOML=""

cleanup() {
    if [[ -n "${PHC_PID:-}" ]]; then
        kill "$PHC_PID" 2>/dev/null || true
        wait "$PHC_PID" 2>/dev/null || true
    fi
    if [[ -n "${TMP_TOML:-}" ]]; then
        rm -f "$TMP_TOML"
    fi
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

assert_no_php_warnings() {
    local body_file="$1"
    local label="$2"
    if grep -Eqi '(PHP Warning|PHP Notice|PHP Deprecated|Fatal error|Uncaught )' "$body_file"; then
        echo "--- body ($label) ---" >&2
        cat "$body_file" >&2
        fail "PHP warning/error leaked in response for $label"
    fi
}

echo "==> [1/3] phc check (XaoDocs + Xao/src)"
XAO_SRC_DIR="${XAO_ROOT:-$ROOT_DIR/../../Xao}/src"
mkdir -p "$TMP_DIR/check-stage/xao" "$TMP_DIR/check-stage/xaodocs"
cp -r "$XAO_SRC_DIR" "$TMP_DIR/check-stage/xao/src"
cp -r "$ROOT_DIR/public" "$ROOT_DIR/src" "$ROOT_DIR/tests" "$TMP_DIR/check-stage/xaodocs/"
"$PHC" check "$TMP_DIR/check-stage"

echo "==> [2/3] phc run tests/xaodocs_test.php"
"$PHC" run tests/xaodocs_test.php

echo "==> [3/3] Live phc serve smoke tests (checked + immutable preload)"
"$PHC" check --config "$ROOT_DIR/phc.toml" >/dev/null
run_mode_suite() {
    local mode="$1"
    echo "  -> Testing phc serve in validation=${mode}"

    TMP_TOML="$ROOT_DIR/.phc.smoke.${mode}.$$.toml"
    local worker_count=2
    local preload_line='preload = []'
    if [[ "$mode" == "immutable" ]]; then
        worker_count=1
        preload_line='preload = ["src/autoload.php"]'
    fi

    local cache_dir="$TMP_DIR/cache-$mode"
    mkdir "$cache_dir"
    sed -e "s|\"var/cache\"|\"$cache_dir\"|" -e "s/127\.0\.0\.1:8080/127.0.0.1:${HTTP_PORT}/" \
        -e "s/validation = \"checked\"/validation = \"${mode}\"/" \
        -e "s|^preload = .*|${preload_line}|" \
        -e "s/workers = [0-9]\+/workers = ${worker_count}/" \
        "$ROOT_DIR/phc.toml" > "$TMP_TOML"

    "$PHC" check --config "$TMP_TOML" >/dev/null

    XAODOCS_CACHE_DIR="$cache_dir" XAODOCS_CACHE_TTL=60 "$PHC" serve "$TMP_TOML" >"$TMP_DIR/phc-${mode}.log" 2>&1 &
    PHC_PID=$!

    local ready=0
    for _ in $(seq 1 40); do
        if curl -sf "${BASE_URL}/_phc/health" >/dev/null 2>&1; then
            ready=1
            break
        fi
        sleep 0.2
    done
    [[ $ready -eq 1 ]] || { cat "$TMP_DIR/phc-${mode}.log" >&2; fail "phc serve (${mode}) failed to start"; }

    local code body headers

    headers="$TMP_DIR/cache-headers"
    # 1. Health endpoints
    code="$(curl -sS -o "$TMP_DIR/phc-health.out" -w '%{http_code}' "${BASE_URL}/_phc/health")"
    [[ "$code" == "200" ]] || fail "[${mode}] /_phc/health expected 200, got $code"

    code="$(curl -sS -D "$headers" -o "$TMP_DIR/app-health.out" -w '%{http_code}' "${BASE_URL}/health")"
    [[ "$code" == "200" ]] || fail "[${mode}] /health expected 200, got $code"
    grep -Eiq '^cache-control: no-store[[:space:]]*$' "$headers"
    grep -q '"app":"XaoDocs"' "$TMP_DIR/app-health.out" || fail "[${mode}] /health missing XaoDocs marker"
    grep -q '"xsl_native":true' "$TMP_DIR/app-health.out" || fail "[${mode}] /health missing xsl_native:true"
    grep -q '"markdown_xml":true' "$TMP_DIR/app-health.out" || fail "[${mode}] /health missing markdown_xml:true"

    # Verify an actual cache hit and regeneration after expiry without timing thresholds.
    curl -fsS -D "$headers" "$BASE_URL/xml/index?theme=reader" > "$TMP_DIR/cold.xml"
    grep -Eiq '^cache-control: public, max-age=60, must-revalidate[[:space:]]*$' "$headers"
    local entries=("$cache_dir"/*.page)
    [[ ${#entries[@]} -eq 1 && -f "${entries[0]}" ]] || fail "[$mode] expected one cached XML response"
    printf '<!-- cache-hit-control -->' >> "${entries[0]}"
    touch -d '40 seconds ago' "${entries[0]}"
    curl -fsS -D "$headers" "$BASE_URL/xml/index?theme=reader" > "$TMP_DIR/warm.xml"
    grep -Eiq '^cache-control: public, max-age=([1-9]|1[0-9]|20), must-revalidate[[:space:]]*$' "$headers"
    grep -q 'cache-hit-control' "$TMP_DIR/warm.xml" || fail "[$mode] expected cache hit"
    touch -d '2 minutes ago' "${entries[0]}"
    curl -fsS -D "$headers" "$BASE_URL/xml/index?theme=reader" > "$TMP_DIR/refreshed.xml"
    grep -Eiq '^cache-control: public, max-age=60, must-revalidate[[:space:]]*$' "$headers"
    cmp "$TMP_DIR/cold.xml" "$TMP_DIR/refreshed.xml" || fail "[$mode] expired XML was not rebuilt"

    # 2. All 5 themes on /doc/getting-started
    for theme in atlas folio console reader handbook; do
        body="$TMP_DIR/${mode}-${theme}.html"
        code="$(curl -sS -D "$headers" -o "$body" -w '%{http_code}' "${BASE_URL}/doc/getting-started?theme=${theme}")"
        [[ "$code" == "200" ]] || fail "[${mode}] theme=${theme} expected 200, got $code"
        grep -Eiq '^cache-control: public, max-age=60, must-revalidate[[:space:]]*$' "$headers"
        assert_no_php_warnings "$body" "${mode} theme=${theme}"
        grep -q "data-theme=\"${theme}\"" "$body" || fail "[${mode}] theme=${theme} missing data-theme"
    done

    grep -q 'class="atlas-outline"' "$TMP_DIR/${mode}-atlas.html" || fail "[${mode}] atlas missing atlas-outline"
    grep -q 'class="folio-chapter"' "$TMP_DIR/${mode}-folio.html" || fail "[${mode}] folio missing folio-chapter"
    grep -q '<details class="console-module"' "$TMP_DIR/${mode}-console.html" || fail "[${mode}] console missing console-module"
    grep -q 'id="doc-summary"' "$TMP_DIR/${mode}-reader.html" || fail "[${mode}] reader missing doc-summary"
    grep -q '<figure class="code-figure">' "$TMP_DIR/${mode}-reader.html" || fail "[${mode}] reader missing code-figure"
    if grep -q '/assets/app.js' "$TMP_DIR/${mode}-reader.html"; then
        fail "[${mode}] reader theme must not include app.js"
    fi
    grep -q 'class="spec-meta"' "$TMP_DIR/${mode}-handbook.html" || fail "[${mode}] handbook missing spec-meta"

    # 3. Clean slug alias & raw /xml/index
    body="$TMP_DIR/${mode}-gs.html"
    code="$(curl -sS -o "$body" -w '%{http_code}' "${BASE_URL}/getting-started")"
    [[ "$code" == "200" ]] || fail "[${mode}] /getting-started expected 200, got $code"
    grep -q 'Getting Started' "$body" || fail "[${mode}] /getting-started missing title"

    body="$TMP_DIR/${mode}-index.xml"
    headers="$TMP_DIR/${mode}-index.hdr"
    code="$(curl -sS -D "$headers" -o "$body" -w '%{http_code}' "${BASE_URL}/xml/index")"
    [[ "$code" == "200" ]] || fail "[${mode}] /xml/index expected 200, got $code"
    grep -qi '^content-type:.*application/xml' "$headers" || fail "[${mode}] /xml/index missing application/xml"
    grep -q '<xao-docs>' "$body" || fail "[${mode}] /xml/index missing <xao-docs>"
    grep -q 'http://commonmark.org/xml/1.0' "$body" || fail "[${mode}] /xml/index missing CommonMark namespace"

    # 4. Static assets
    for asset in /assets/atlas.css /assets/reader.css /assets/app.js; do
        code="$(curl -sS -o /dev/null -w '%{http_code}' "${BASE_URL}${asset}")"
        [[ "$code" == "200" ]] || fail "[${mode}] static asset ${asset} expected 200, got $code"
    done

    # 5. Security controls
    code="$(curl -sS --path-as-is -o /dev/null -w '%{http_code}' "${BASE_URL}/doc/..%2Fetc%2Fpasswd")"
    [[ "$code" == "403" ]] || fail "[${mode}] traversal expected 403, got $code"

    code="$(curl -sS -o /dev/null -w '%{http_code}' "${BASE_URL}/doc/BAD_SLUG!")"
    [[ "$code" == "400" ]] || fail "[${mode}] invalid slug expected 400, got $code"

    code="$(curl -sS -o /dev/null -w '%{http_code}' "${BASE_URL}/?theme=nonexistent")"
    [[ "$code" == "400" ]] || fail "[${mode}] unknown theme expected 400, got $code"

    code="$(curl -sS -D "$headers" -o /dev/null -w '%{http_code}' "${BASE_URL}/doc/does-not-exist")"
    [[ "$code" == "404" ]] || fail "[${mode}] missing doc expected 404, got $code"

    grep -Eiq '^cache-control: no-store[[:space:]]*$' "$headers"

    # 6. Worker isolation check (reader -> console -> default atlas)
    code="$(curl -sS -o "$TMP_DIR/${mode}-iso1.html" -w '%{http_code}' "${BASE_URL}/?theme=reader")"
    [[ "$code" == "200" ]] || fail "[${mode}] iso1 expected 200, got $code"
    grep -q 'data-theme="reader"' "$TMP_DIR/${mode}-iso1.html" || fail "[${mode}] iso1 missing reader"

    code="$(curl -sS -o "$TMP_DIR/${mode}-iso2.html" -w '%{http_code}' "${BASE_URL}/?theme=console")"
    [[ "$code" == "200" ]] || fail "[${mode}] iso2 expected 200, got $code"
    grep -q 'data-theme="console"' "$TMP_DIR/${mode}-iso2.html" || fail "[${mode}] iso2 missing console"

    code="$(curl -sS -o "$TMP_DIR/${mode}-iso3.html" -w '%{http_code}' "${BASE_URL}/")"
    [[ "$code" == "200" ]] || fail "[${mode}] iso3 expected 200, got $code"
    grep -q 'data-theme="atlas"' "$TMP_DIR/${mode}-iso3.html" || fail "[${mode}] iso3 leaked theme state instead of defaulting to atlas"

    echo "  PASS: phc serve (${mode}) — all 5 themes, XML, assets, security, and isolation checks passed"

    kill "$PHC_PID" 2>/dev/null || true
    wait "$PHC_PID" 2>/dev/null || true
    PHC_PID=""
    rm -f "$TMP_TOML"
    TMP_TOML=""
}

run_mode_suite checked
run_mode_suite immutable

echo "ALL PASS: XaoDocs smoke-serve.sh (checked + immutable preload)"
