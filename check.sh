#!/bin/sh
set -eu

cd "$(dirname "$0")"

docs="${TMPDIR:-/tmp}/elm-chadcn-docs-$$.json"
trap 'rm -f "$docs"' EXIT

elm-format --validate browser-tests src tests
elm make --docs="$docs"
elm-test
elm make browser-tests/Main.elm --optimize --output=browser-tests/elm.js
# Reprint escaped selectors before Tailwind scans the compiled application.
esbuild browser-tests/elm.js --outfile=browser-tests/app.js
tailwindcss -i browser-tests/input.css -o browser-tests/app.css --minify

if [ "${ELM_CHADCN_SKIP_BROWSER:-0}" != 1 ]; then
  python3 ./browser-tests/browser_test.py
fi
