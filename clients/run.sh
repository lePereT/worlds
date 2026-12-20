#!/bin/sh
set -eu
cd "$(dirname "$0")"
lua=${LUA:-texlua}
publisher=${PUBLISHER:-texlua}
work=$(mktemp -d ./trial.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
mkdir "$work"/packages "$work"/tests "$work"/build
if [ "$#" -gt 0 ]; then
  # The historical publisher alone uses its own vendored dependency.
  mkdir "$work/compiler"
  cp -R "$1/relay" "$1/relay.lua" "$work/compiler/"
  test "$(cat "$1/vendor/worlds-0.6.6/VERSION")" = 0.6.6
  mkdir "$work/compiler/vendor"
  cp -R "$1/vendor/worlds-0.6.6" "$work/compiler/vendor/"
  set -- "$work/compiler"
  for file in source/*.relay; do
    name=$(basename "$file" .relay)
    "$publisher" publish.lua "$1" "$name" "$work/packages"
  done
  "$publisher" publish_affine.lua "$1" "$work/packages"
  "$publisher" publish_affine.lua "$1" "$work/packages" variable
  for wire in packages/*.pkg; do cmp "$wire" "$work/$wire"; done
  "$publisher" tests/original.lua "$1" "$work/packages"
else
  cp packages/*.pkg "$work/packages/"
fi
"$lua" publish_native.lua "$work/packages"
"$lua" publish_receiver.lua "$work/packages"
"$lua" publish_rules.lua "$work/packages"
mkdir "$work/clients"
cp process.lua check.lua "$work/clients/"
cp -R relay bridge "$work/"
sh ../tools/native.sh "$work"
cp tests/emit.lua tests/receive.lua tests/runner.c tests/probe.S "$work/tests/"
(
  cd "$work"
  export LUA_PATH='./?.lua;./?/init.lua'
  test ! -e worlds/_kernel.lua
  test ! -e worlds/legacy.lua
  export TMPDIR="$PWD/build"
  "$lua" tests/emit.lua packages build make_biased_add make_offsets make_revised
  "${CC:-gcc}" -std=c11 -O2 -Wall -Wextra -Werror -Ibuild \
    tests/runner.c tests/probe.S build/leaves.S -o build/probe
  "$lua" tests/receive.lua packages build/probe
)
echo PASS
