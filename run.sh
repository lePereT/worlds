#!/bin/sh
set -eu
cd "$(dirname "$0")"
lua=${LUA:-texlua}
export LUA_PATH="./src/?.lua;./?.lua;;"
tmp=$(mktemp -d ./worlds-test.XXXXXXXX)
trap 'rm -rf "$tmp"' EXIT
"$lua" tests/open.lua
"$lua" tests/discovery.lua
"$lua" tests/implementation.lua
"$lua" tests/bounds.lua
"$lua" tests/logic.lua
"$lua" tests/establish.lua
"$lua" tests/residual.lua
"$lua" tests/geometry.lua
"$lua" tests/native.lua
"$lua" tests/coupled.lua
"$lua" tests/equations.lua
"$lua" tests/review.lua
"$lua" tests/covers.lua
"$lua" tests/repair.lua
"$lua" tests/anchors.lua
"$lua" tests/wide.lua
"$lua" tests/publish.lua "$tmp"
"$lua" tests/release.lua "$tmp"
if [ "$#" -gt 0 ]; then
  "$lua" tests/oracle.lua "$1" "$tmp/reference.smt2"
  python3 "$1/solve.py" "$tmp/reference.smt2"
fi
echo 'PASS'
