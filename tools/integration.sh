#!/bin/sh
# Use absolute external fixture paths. No test runs in the original trees.
set -eu
cd "$(dirname "$0")/.."
export WORLDS_DIR="$PWD" LUA="${LUA:-texlua}"
tmp=$(mktemp -d "$PWD/.integration.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
kind=$1
source=$(cd "$2" && pwd)
cd "$tmp"
case "$kind" in
legacy)
  cp -R "$source/tests" "$source/compat" .
  ln -s "$WORLDS_DIR/src" src
  export LUA_PATH='./src/?.lua;./tests/historical/?.lua;;'
  for t in lua51-compat run query closure-query construction presentation history trust adversarial work mechanical-work centre differential restricted-differential partial-differential nested-differential branching-differential closure-differential advance-differential; do
    echo "Historical tests/$t"
    "$LUA" "tests/$t.lua"
  done
  export WORLDS_SRC=src/worlds.lua LUA_PATH='./compat/?.lua;./tests/historical/?.lua;./src/?.lua;;'
  for f in tests/historical/*.lua; do
    case "$f" in *worlds.lua|*support.lua|*prng.lua) continue;; esac
    "$LUA" "$f"
  done ;;
fibers)
  cp -R "$source"/src "$source"/tests "$source"/tools "$source"/bench .
  cp "$source"/*.md .
  export LUA_PATH="./src/?.lua;./src/?/init.lua;$WORLDS_DIR/src/?.lua;;"
  if [ "${NO_FFI:-0}" = 1 ]; then
    echo 'EXCLUDED host, socket and process suites (no ffi)'
    sed -i '/tests\/host\.lua/d;/tests\/socket\.lua/d;/tests\/process\.lua/d' tests/run.lua
  fi
  "$LUA" tests/run.lua
  "$LUA" "$WORLDS_DIR/tools/fibers.lua"
  for trial in always buffered joint; do "$LUA" bench/run.lua "$trial" 500; done ;;
relay|atlas)
  cp -R "$source"/relay "$source"/relay.lua "$source"/speculation "$source"/tests "$source"/tools "$source"/docs .
  cp "$source"/*.md .
  export LUA_PATH="./?.lua;./?/init.lua;$WORLDS_DIR/src/?.lua;;"
  if [ "${SINGLE_REQUIRE:-0}" = 1 ]; then
    echo 'Lua 5.4 fixture adjustment in disposable Relay copy. Take first result of require in builtins.'
    sed -i -E 's/^  (require\(.*\)),/  (\1),/' relay/internal/theory/builtins.lua
  fi
  if [ "$kind" = atlas ]; then
    sh speculation/x86_atlas/run_lab.sh
  else
    "$LUA" tests/run.lua
    for t in tests/front speculation/value_boundary speculation/concurrency speculation/supervision speculation/looping tests/kernel speculation/packages speculation/abstraction speculation/constitution_front speculation/types tests/proof tests/back tests/targets; do
      echo "Running $t"
      sh "$t/run_lab.sh"
    done
  fi ;;
*) echo 'Expected legacy, fibers, relay or atlas' >&2; exit 2 ;;
esac
echo "PASS $kind with $("$LUA" "$WORLDS_DIR/tools/version.lua")"
