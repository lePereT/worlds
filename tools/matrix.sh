#!/bin/sh
# Multi-flavour Lua test matrix runner for Worlds.
# Usage:
#   tools/matrix.sh [--strict] [--full] [--jobs N|auto] [--targets "check"] [--lua "..."]

set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

STRICT=0
JOBS=1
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
  -j, --jobs <N|auto> Run up to N Lua flavours concurrently (default: 1)
  --strict            Fail if any requested Lua runtime is missing
  -h, --help          Show this help
EOF
}

detect_jobs() {
  if command -v nproc >/dev/null 2>&1; then
    nproc
  elif command -v getconf >/dev/null 2>&1; then
    getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1
  else
    echo 1
  fi
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --strict) STRICT=1; shift ;;
    --full) TARGETS="full-check relay-check"; shift ;;
    -j|--jobs)
      [ "$#" -ge 2 ] || { echo "matrix.sh: $1 requires an argument" >&2; exit 2; }
      if [ "$2" = "auto" ]; then
        JOBS=$(detect_jobs)
      else
        JOBS="$2"
      fi
      case "$JOBS" in
        ''|*[!0-9]*|0) echo "matrix.sh: invalid --jobs value: $2" >&2; exit 2 ;;
      esac
      shift 2
      ;;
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

WALL_START=$(date +%s)
SUMMARY=""
RAN=0
FAILED=0

append_row() {
  SUMMARY="${SUMMARY}$(printf '  %-10s %-6s %5s  %s\n' "$1" "$2" "$3" "$4")
"
}

if [ "$JOBS" -le 1 ]; then
  for cmd in $LUAS; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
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
else
  TMPDIR_RUN=$(mktemp -d "${TMPDIR:-/tmp}/worlds-matrix.XXXXXX")
  trap 'rm -rf "$TMPDIR_RUN"' EXIT INT TERM

  PIDS=""
  ACTIVE=0
  IDX=0

  wait_one() {
    while true; do
      NEW_PIDS=""
      NEW_ACTIVE=0
      REAPED=0
      for p in $PIDS; do
        if kill -0 "$p" 2>/dev/null; then
          NEW_PIDS="$NEW_PIDS $p"
          NEW_ACTIVE=$((NEW_ACTIVE + 1))
        else
          wait "$p" 2>/dev/null || true
          REAPED=1
        fi
      done
      PIDS="$NEW_PIDS"
      ACTIVE=$NEW_ACTIVE
      [ "$REAPED" -eq 1 ] && break
      sleep 1
    done
  }

  for cmd in $LUAS; do
    IDX=$((IDX + 1))
    if ! command -v "$cmd" >/dev/null 2>&1; then
      if [ "$STRICT" -eq 1 ]; then
        printf 'MISS\t-\tnot found on PATH (--strict)\n' > "$TMPDIR_RUN/$IDX.status"
      else
        printf 'SKIP\t-\tnot found on PATH\n' > "$TMPDIR_RUN/$IDX.status"
      fi
      printf '%s\n' "$cmd" > "$TMPDIR_RUN/$IDX.cmd"
      continue
    fi

    RAN=$((RAN + 1))
    printf '%s\n' "$cmd" > "$TMPDIR_RUN/$IDX.cmd"
    while [ "$ACTIVE" -ge "$JOBS" ]; do
      wait_one
    done

    (
      VER=$("$cmd" -v 2>&1 | head -n 1 || true)
      START=$(date +%s)
      # shellcheck disable=SC2086
      if make LUA="$cmd" $TARGETS > "$TMPDIR_RUN/$IDX.log" 2>&1; then
        END=$(date +%s)
        printf 'PASS\t%ss\t%s\n' "$((END - START))" "$VER" > "$TMPDIR_RUN/$IDX.status"
      else
        END=$(date +%s)
        printf 'FAIL\t%ss\t%s\n' "$((END - START))" "$VER" > "$TMPDIR_RUN/$IDX.status"
      fi
    ) &
    PIDS="$PIDS $!"
    ACTIVE=$((ACTIVE + 1))
  done

  for p in $PIDS; do
    wait "$p" 2>/dev/null || true
  done

  i=1
  while [ "$i" -le "$IDX" ]; do
    cmd=$(cat "$TMPDIR_RUN/$i.cmd")
    IFS='	' read -r st dur ver < "$TMPDIR_RUN/$i.status"
    append_row "$cmd" "$st" "$dur" "$ver"
    if [ "$st" = "FAIL" ] || [ "$st" = "MISS" ]; then
      FAILED=$((FAILED + 1))
      if [ -f "$TMPDIR_RUN/$i.log" ]; then
        printf '=== FAILED [%s] ===\n' "$cmd" >&2
        cat "$TMPDIR_RUN/$i.log" >&2
      fi
    fi
    i=$((i + 1))
  done
fi

WALL_END=$(date +%s)
printf '\n=== Matrix Summary (targets: %s, jobs: %s, wall: %ss) ===\n' \
  "$TARGETS" "$JOBS" "$((WALL_END - WALL_START))"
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
