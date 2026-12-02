#!/usr/bin/env bash
# =============================================================================
# Automated lesson test. For every lesson N it verifies:
#   1. all six lesson_N_* functions exist
#   2. lesson_N_check FAILS right after lesson_N_setup
#   3. lesson_N_check PASSES after running lesson_N_solution (from sandbox root)
# Runs in a throw-away sandbox; never touches the real one.
#
# Usage: bash test.sh
# =============================================================================
set -u

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export BASH_TUTORIAL_HOME
BASH_TUTORIAL_HOME="$(mktemp -d)"
trap 'rm -rf "$BASH_TUTORIAL_HOME"' EXIT

# shellcheck source=tutorial.sh
source "$here/tutorial.sh" --lib
mkdir -p "$STATE_DIR"

total=$(__tut_total)
failed=0

fail() { echo "FAIL  lesson $1: $2"; failed=$((failed + 1)); }

for ((i = 1; i <= total; i++)); do
  missing=""
  for part in name setup task hint solution check; do
    declare -F "lesson_${i}_${part}" >/dev/null || missing+=" lesson_${i}_${part}"
  done
  if [[ -n $missing ]]; then fail "$i" "missing function(s):$missing"; continue; fi

  name=$(lesson_"${i}"_name)

  # Run each lesson in a subshell so 'cd' etc. don't leak into the next one.
  (
    cd "$SANDBOX" || exit 3
    lesson_"${i}"_setup >/dev/null 2>&1 || exit 4
    lesson_"${i}"_check 2>/dev/null && exit 5
    eval "$(lesson_"${i}"_solution)" >/dev/null 2>&1
    # Some lessons (processes) settle asynchronously: retry for up to 2 seconds.
    for ((try = 0; try < 20; try++)); do
      lesson_"${i}"_check 2>/dev/null && exit 0
      sleep 0.1
    done
    exit 6
  )
  case $? in
    0) echo "ok    lesson $i: $name" ;;
    4) fail "$i" "$name: setup returned an error" ;;
    5) fail "$i" "$name: check already passes right after setup" ;;
    6) fail "$i" "$name: check does not pass after running the solution" ;;
    *) fail "$i" "$name: unexpected error" ;;
  esac
done

echo
if ((failed)); then
  echo "$failed of $total lesson(s) failed."
  exit 1
fi
echo "All $total lessons passed."
