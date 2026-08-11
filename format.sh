#!/bin/sh
set -eu

cd "$(dirname "$0")"

elm-format --yes browser-tests src tests
nixfmt flake.nix package.nix
