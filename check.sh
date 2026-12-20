#!/bin/sh
# Full in-package run. Supply reference directories through the environment.
set -eu
cd "$(dirname "$0")"
export LUA="${LUA:-texlua}"
if [ -n "${ORACLE:-}" ]; then ./run.sh "$ORACLE"; else ./run.sh; echo "SKIP historical oracle (set ORACLE)"; fi
if [ -n "${RELAY:-}" ]; then ./clients/run.sh "$RELAY"; else ./clients/run.sh; echo "SKIP Relay recompilation and original evaluator (set RELAY)"; fi
python3 succession/run.py
./speculations/run.sh --strict
