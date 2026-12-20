#!/bin/sh
# Deliberately outside check.sh. Exercise only an installed native library.
set -eu
case "$#" in
  0) ;;
  1) test "$1" = --strict || exit 2 ;;
  *) exit 2 ;;
esac
cd "$(dirname "$0")/.."
work=$(mktemp -d ./speculations/run.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
sh tools/native.sh "$work"
export LUA_PATH="$work/?.lua"
lua=${LUA:-texlua}
echo 'Worlds native speculations'
for casefile in rendezvous feedback choice retry return elimination capture; do
  "$lua" "speculations/$casefile.lua" "$@"
done
echo 'All controls passed. LIMIT, BOUND and COST are open observations.'
