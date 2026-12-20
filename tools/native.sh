#!/bin/sh
# Install the native profile in a directory with no previous Worlds files.
set -eu
dest=$1
src=$(cd "$(dirname "$0")/../src/worlds" && pwd)
test ! -e "$dest/worlds.lua"
mkdir -p "$dest"
mkdir "$dest/worlds"
cp "$src/core.lua" "$dest/worlds.lua"
for module in geometry relation data logic incidence junction graph equation cover residual native track judgement host; do
  cp "$src/$module.lua" "$dest/worlds/"
done
