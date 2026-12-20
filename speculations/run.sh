#!/bin/sh
# Exercise only an installed copy of the six library files.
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
echo 'Worlds 0.7.0 speculations'
for casefile in rendezvous feedback choice retry return elimination discovery wrapper progress continuing ring capture; do
  "$lua" "speculations/$casefile.lua" "$@"
done
echo 'All controls passed. BOUND records the distinction between partial and complete evidence.'
