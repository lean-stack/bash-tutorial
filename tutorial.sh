#!/usr/bin/env bash
# =============================================================================
# bash-tutorial: an interactive Bash tutorial that runs in a REAL shell.
#
# Usage:   bash tutorial.sh            start or resume
#          bash tutorial.sh --reset    wipe sandbox + progress, start over
#          bash tutorial.sh --help
#
# How it works:
#   The script starts a real interactive bash with a generated rc file.
#   That rc file sources this script again (with --lib) to get the lesson
#   functions and sets PROMPT_COMMAND, so after EVERY command the learner
#   types, the current lesson's check function runs. If it passes, the next
#   lesson starts.
#
# Compatibility: Bash 4.4+ on a standard Linux system (GNU coreutils).
# No external dependencies.
# =============================================================================

# ---- Configuration ----------------------------------------------------------
SANDBOX="${BASH_TUTORIAL_HOME:-$HOME/bash-tutorial-sandbox}"
STATE_DIR="$SANDBOX/.tutorial"          # progress, rc file, history

c_reset=$'\033[0m';  c_bold=$'\033[1m';   c_dim=$'\033[2m'
c_green=$'\033[32m'; c_yellow=$'\033[33m'; c_cyan=$'\033[36m'

# =============================================================================
# LESSONS
# Each lesson N consists of six functions:
#   lesson_N_name      short name, shown in the prompt
#   lesson_N_setup     create the starting state (must make the check FAIL)
#   lesson_N_task      print the task
#   lesson_N_hint      print a hint
#   lesson_N_solution  print a reference solution as shell code (run from the
#                      sandbox root by test.sh, shown by the 'solution' command)
#   lesson_N_check     return 0 when the task is solved (runs after every command)
# Lessons are discovered automatically: just add lesson_4_*, lesson_5_*, ...
# =============================================================================

# ---- Lesson 1: navigation ---------------------------------------------------
lesson_1_name()  { echo "navigation"; }
lesson_1_setup() {
  mkdir -p "$SANDBOX/projects/alpha/src" "$SANDBOX/projects/beta" "$SANDBOX/documents"
  echo "# Project Alpha" > "$SANDBOX/projects/alpha/README.md"
}
lesson_1_task() {
  echo "You are in your sandbox folder. Look around:"
  echo "  pwd   shows where you are"
  echo "  ls    lists what is here"
  echo
  echo "${c_bold}Task:${c_reset} change into the folder ${c_bold}projects/alpha${c_reset}"
}
lesson_1_hint()  { echo "Use 'cd' followed by the path. Press Tab to complete folder names."; }
lesson_1_solution() { echo "cd projects/alpha"; }
lesson_1_check() { [ "$(pwd -P)" = "$(cd "$SANDBOX" && pwd -P)/projects/alpha" ]; }

# ---- Lesson 2: files and folders --------------------------------------------
lesson_2_name()  { echo "files"; }
lesson_2_setup() { rm -rf "$SANDBOX/notes"; }
lesson_2_task() {
  echo "Back to the sandbox root first: 'cd ..' goes one level up,"
  echo "'cd $SANDBOX' jumps directly there."
  echo
  echo "${c_bold}Task:${c_reset} in the sandbox root, create a folder ${c_bold}notes${c_reset} containing"
  echo "a file ${c_bold}todo.txt${c_reset} with exactly ${c_bold}3 lines${c_reset} of text."
}
lesson_2_hint() {
  echo "mkdir creates folders. 'echo text > file' writes a line (overwrites),"
  echo "'echo text >> file' appends a line. Check with 'cat notes/todo.txt'."
}
lesson_2_solution() {
  cat <<'EOF'
mkdir notes
echo "buy milk" > notes/todo.txt
echo "call Anna" >> notes/todo.txt
echo "learn bash" >> notes/todo.txt
EOF
}
lesson_2_check() {
  local f="$SANDBOX/notes/todo.txt"
  [ -f "$f" ] && [ "$(wc -l < "$f" | tr -d ' ')" = "3" ]
}

# ---- Lesson 3: pipes and redirection ----------------------------------------
lesson_3_name()  { echo "pipes"; }
lesson_3_setup() {
  local log="$SANDBOX/logs/app.log" i=1 level msg
  mkdir -p "$SANDBOX/logs"
  rm -f "$SANDBOX/error-count.txt"
  : > "$log"
  while [ $i -le 40 ]; do
    case $((i % 7)) in
      3) level=ERROR; msg="database timeout on request #$i" ;;
      5) level=WARN;  msg="slow response on request #$i" ;;
      *) level=INFO;  msg="request #$i handled" ;;
    esac
    printf '2026-12-02 10:%02d:%02d %-5s %s\n' $((i / 6)) $((i * 7 % 60)) "$level" "$msg" >> "$log"
    i=$((i + 1))
  done
}
lesson_3_task() {
  echo "The file ${c_bold}logs/app.log${c_reset} is a server log. Peek at it with"
  echo "'head logs/app.log' or 'less logs/app.log' (q to quit less)."
  echo
  echo "${c_bold}Task:${c_reset} count the lines containing ${c_bold}ERROR${c_reset} and write that number"
  echo "into the file ${c_bold}error-count.txt${c_reset} in the sandbox root."
  echo "Try to do it in ONE command line, without typing the number yourself."
}
lesson_3_hint() {
  echo "'grep WORD file' prints matching lines, 'wc -l' counts lines,"
  echo "'|' feeds the output of one command into the next, '>' writes it to a file."
}
lesson_3_solution() { echo "grep ERROR logs/app.log | wc -l > error-count.txt"; }
lesson_3_check() {
  local f="$SANDBOX/error-count.txt"
  [ -f "$f" ] || return 1
  [ "$(tr -d ' \t\n' < "$f")" = "$(grep -c ERROR "$SANDBOX/logs/app.log")" ]
}

# ---- Lesson 4: reading files ------------------------------------------------
lesson_4_name()  { echo "reading"; }
lesson_4_setup() {
  local f="$SANDBOX/books/journal.txt" i
  local -a weather=(sunny rainy cloudy windy foggy) \
           activity=("learned about pipes" "fixed a bug" "read a book" "went hiking" "wrote a script" "cleaned the desk" "met a friend")
  mkdir -p "$SANDBOX/books"
  rm -f "$SANDBOX/excerpt.txt"
  : > "$f"
  for ((i = 1; i <= 60; i++)); do
    printf 'Day %02d: %s, %s\n' "$i" "${weather[i % 5]}" "${activity[i * 3 % 7]}" >> "$f"
  done
}
lesson_4_task() {
  echo "Four ways to read the file ${c_bold}books/journal.txt${c_reset}:"
  echo "  cat books/journal.txt         print the whole file"
  echo "  head -n 5 books/journal.txt   print the first 5 lines (default: 10)"
  echo "  tail -n 5 books/journal.txt   print the last 5 lines (default: 10)"
  echo "  less books/journal.txt        scroll with arrows/space, '/word' searches, q quits"
  echo
  echo "${c_bold}Task:${c_reset} create the file ${c_bold}excerpt.txt${c_reset} in the sandbox root. It must contain"
  echo "the ${c_bold}first 3 lines${c_reset} of the journal, followed by its ${c_bold}last 3 lines${c_reset} (6 lines in total)."
}
lesson_4_hint() {
  echo "Use head and tail with '-n 3'. Write the first part with '>' and"
  echo "append the second part with '>>'. Check your result with 'cat excerpt.txt'."
}
lesson_4_solution() {
  cat <<'EOF'
head -n 3 books/journal.txt > excerpt.txt
tail -n 3 books/journal.txt >> excerpt.txt
EOF
}
lesson_4_check() {
  local f="$SANDBOX/excerpt.txt" j="$SANDBOX/books/journal.txt"
  [ -f "$f" ] && [ -f "$j" ] || return 1
  [ "$(cat "$f")" = "$(head -n 3 "$j"; tail -n 3 "$j")" ]
}

# =============================================================================
# ENGINE: runs inside the learner's interactive shell
# =============================================================================

__tut_total() { declare -F | grep -c ' lesson_[0-9]*_check$'; }

__tut_load_progress() {
  __TUT_CUR=1
  [ -f "$STATE_DIR/progress" ] && read -r __TUT_CUR < "$STATE_DIR/progress"
  case "$__TUT_CUR" in ''|*[!0-9]*) __TUT_CUR=1 ;; esac
}
__tut_save_progress() { echo "$__TUT_CUR" > "$STATE_DIR/progress"; }

__tut_start_lesson() {
  if [ "$__TUT_CUR" -gt "$__TUT_TOTAL" ]; then
    __TUT_LABEL="complete"
    printf '\n%s🎉 You finished all %d lessons!%s\n' "$c_green$c_bold" "$__TUT_TOTAL" "$c_reset"
    echo "Keep playing in the sandbox, use 'lessons' / 'lesson N' to repeat one, or 'quit'."
    echo
    return
  fi
  local name; name=$(lesson_${__TUT_CUR}_name)
  __TUT_LABEL="$__TUT_CUR/$__TUT_TOTAL $name"
  lesson_${__TUT_CUR}_setup
  printf '\n%s── Lesson %d/%d: %s ──%s\n' "$c_bold$c_cyan" "$__TUT_CUR" "$__TUT_TOTAL" "$name" "$c_reset"
  lesson_${__TUT_CUR}_task
  printf '%s(commands: task · hint · solution · skip · retry · lessons · lesson N · quit)%s\n\n' "$c_dim" "$c_reset"
}

# Warn (once) when the learner leaves the sandbox.
__tut_check_location() {
  case "$PWD/" in
    "$SANDBOX"/*) __TUT_WARNED=0 ;;
    *) if [ "${__TUT_WARNED:-0}" = 0 ]; then
         printf '%s⚠ You left the sandbox. Commands here affect your real files.%s\n' "$c_yellow" "$c_reset"
         printf '%s  "cd %s" brings you back.%s\n' "$c_yellow" "$SANDBOX" "$c_reset"
         __TUT_WARNED=1
       fi ;;
  esac
}

# Runs after every command (PROMPT_COMMAND).
__tut_after() {
  local status=$?
  __tut_check_location
  if [ "$__TUT_CUR" -le "$__TUT_TOTAL" ] && lesson_${__TUT_CUR}_check 2>/dev/null; then
    printf '\n%s✔ Well done!%s\n' "$c_green$c_bold" "$c_reset"
    __TUT_CUR=$((__TUT_CUR + 1))
    __tut_save_progress
    __tut_start_lesson
  fi
  return $status
}

__tut_bye() { printf '\n%sProgress saved. Run the tutorial again to continue.%s\n' "$c_dim" "$c_reset"; }

# ---- Learner commands -------------------------------------------------------
task() { [ "$__TUT_CUR" -le "$__TUT_TOTAL" ] && lesson_${__TUT_CUR}_task; }
hint() { [ "$__TUT_CUR" -le "$__TUT_TOTAL" ] && printf '%s💡 %s%s\n' "$c_yellow" "$(lesson_${__TUT_CUR}_hint)" "$c_reset"; }
solution() {
  [ "$__TUT_CUR" -le "$__TUT_TOTAL" ] || return
  printf '%sOne possible solution (run from the sandbox root):%s\n' "$c_yellow" "$c_reset"
  lesson_${__TUT_CUR}_solution | sed 's/^/  /'
}
skip() { __TUT_CUR=$((__TUT_CUR + 1)); __tut_save_progress; __tut_start_lesson; }
retry() { [ "$__TUT_CUR" -le "$__TUT_TOTAL" ] && cd "$SANDBOX" && __tut_start_lesson; }
quit() { exit 0; }
lessons() {
  local i=1 mark
  while [ $i -le "$__TUT_TOTAL" ]; do
    if   [ $i -lt "$__TUT_CUR" ]; then mark="${c_green}✔${c_reset}"
    elif [ $i -eq "$__TUT_CUR" ]; then mark="${c_cyan}▶${c_reset}"
    else mark=" "; fi
    printf ' %s %2d  %s\n' "$mark" "$i" "$(lesson_${i}_name)"
    i=$((i + 1))
  done
}
lesson() {
  case "$1" in ''|*[!0-9]*) echo "Usage: lesson N (1-$__TUT_TOTAL)"; return 1 ;; esac
  if [ "$1" -lt 1 ] || [ "$1" -gt "$__TUT_TOTAL" ]; then echo "Usage: lesson N (1-$__TUT_TOTAL)"; return 1; fi
  __TUT_CUR=$1; __tut_save_progress; cd "$SANDBOX" && __tut_start_lesson
}

# Called from the generated rc file.
__tut_init() {
  mkdir -p "$STATE_DIR"
  HISTFILE="$STATE_DIR/history"       # keep the learner's real history clean
  __TUT_TOTAL=$(__tut_total)
  __tut_load_progress
  PS1='\[$c_cyan\][${__TUT_LABEL}]\[$c_reset\] \w \$ '
  PROMPT_COMMAND='__tut_after'
  trap '__tut_bye' EXIT
  cd "$SANDBOX" || return

  printf '%s\n' "${c_bold}Welcome to the interactive Bash tutorial!${c_reset}"
  echo "This is a real bash shell. Everything you type is really executed."
  echo "You work inside the sandbox folder: $SANDBOX"
  __tut_start_lesson
}

# =============================================================================
# LAUNCHER: runs when the script is executed directly
# =============================================================================

# Sourced from the rc file: only provide the functions above.
if [ "${1:-}" = "--lib" ]; then return 0 2>/dev/null || exit 0; fi

if [ "${BASH_VERSINFO[0]}" -lt 4 ] || { [ "${BASH_VERSINFO[0]}" -eq 4 ] && [ "${BASH_VERSINFO[1]}" -lt 4 ]; }; then
  echo "This tutorial needs Bash 4.4 or newer (found $BASH_VERSION)." >&2
  exit 1
fi

case "${1:-}" in
  -h|--help)
    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
    exit 0 ;;
  --reset)
    if [ -d "$STATE_DIR" ]; then   # only delete folders this tutorial created
      rm -rf "$SANDBOX"
      echo "Sandbox and progress reset."
    fi ;;
esac

SCRIPT_PATH="${BASH_SOURCE[0]}"
if [ ! -f "$SCRIPT_PATH" ]; then
  echo "Please download tutorial.sh and run it as a file: bash tutorial.sh" >&2
  exit 1
fi
SCRIPT_PATH="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)/$(basename "$SCRIPT_PATH")"

mkdir -p "$STATE_DIR"
RC_FILE="$STATE_DIR/bashrc"
{
  printf 'BASH_TUTORIAL_HOME=%q\n' "$SANDBOX"
  printf 'source %q --lib\n' "$SCRIPT_PATH"
  echo '__tut_init'
} > "$RC_FILE"

exec "$BASH" --rcfile "$RC_FILE" -i
