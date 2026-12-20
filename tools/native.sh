#!/bin/sh
set -eu
dest=$1
src=$(cd "$(dirname "$0")/../src" && pwd)
test ! -e "$dest/worlds.lua"
mkdir -p "$dest"
cp -R "$src/worlds" "$src/worlds.lua" "$dest/"
