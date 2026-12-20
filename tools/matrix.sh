#!/bin/sh
# Multi-flavour Lua test matrix runner for Worlds.
# Usage:
#   tools/matrix.sh [--strict] [--full] [--targets "check"] [--lua "luajit lua5.1 ..."]

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

STRICT=0
TARGETS="check"
LUAS="luajit lua5.1 lua5.2 lua5.3 lua5.4 lua5.5 texlua"

usage() {
  cat <<'EOF'
Usage: tools/matrix.sh [options]

Options:
  --targets "<list>"  Space- or comma-separated Make targets (default: "check")
  --full              Shorthand for --targets "full-check relay-check"
  --lua "<list>"      Space- or comma-separated Lua commands/paths
                      (default: "luajit lua5.1 lua5.2 lua5.3 lua5.4 lua5.5 texlua")
  --strict            Fail if any requested Lua runtime is missing
  -h, --help          Show this help
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --strict) STRICT=1; shift ;;
    --full) TARGETS="full-check relay-check"; shift ;;
    --targets)
      [ "$#" -ge 2 ] || { echo "matrix.sh: --targets requires an argument" >&2; exit 2; }
      TARGETS=$(printf '%s' "$2" | tr ',' ' ')
      shift 2
      ;;
    --lua)
      [ "$#" -ge 2 ] || { echo "matrix.sh: --lua requires an argument" >&2; exit 2; }
      LUAS=$(printf '%s' "$2" | tr ',' ' ')
      shift 2
      ;;
    -h|--help) usage; exit 0 ;;
    *) echo "matrix.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

SUMMARY=""
RAN=0
FAILED=0
SKIPPED=0

append_row() {
  SUMMARY="${SUMMARY}$(printf '  %-10s %-6s %5s  %s\n' "$1" "$2" "$3" "$4")
"
}

for cmd in $LUAS; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    SKIPPED=$((SKIPPED + 1))
    if [ "$STRICT" -eq 1 ]; then
      FAILED=$((FAILED + 1))
      append_row "$cmd" "MISS" "-" "not found on PATH (--strict)"
    else
      append_row "$cmd" "SKIP" "-" "not found on PATH"
    fi
    continue
  fi

  RAN=$((RAN + 1))
  VER=$("$cmd" -v 2>&1 | head -n 1 || true)
  printf '=== [%s] %s ===\n' "$cmd" "$VER"
  START=$(date +%s)
  # shellcheck disable=SC2086
  if make LUA="$cmd" $TARGETS; then
    END=$(date +%s)
    append_row "$cmd" "PASS" "$((END - START))s" "$VER"
  else
    END=$(date +%s)
    FAILED=$((FAILED + 1))
    append_row "$cmd" "FAIL" "$((END - START))s" "$VER"
  fi
done

printf '\n=== Matrix Summary (targets: %s) ===\n' "$TARGETS"
printf '%s' "$SUMMARY"

if [ "$RAN" -eq 0 ]; then
  echo "matrix.sh: no requested Lua runtimes were found" >&2
  exit 1
fi

if [ "$FAILED" -gt 0 ]; then
  echo "matrix.sh: $FAILED runtime(s) failed" >&2
  exit 1
fi

exit 0
