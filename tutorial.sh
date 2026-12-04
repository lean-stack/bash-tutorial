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
# Lessons are discovered automatically: just add lesson_21_*, lesson_22_*, ...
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

# ---- Lesson 2: paths --------------------------------------------------------
lesson_2_name()  { echo "paths"; }
lesson_2_setup() { mkdir -p "$SANDBOX/projects/alpha/src" "$SANDBOX/projects/beta" "$SANDBOX/documents"; }
lesson_2_task() {
  echo "A path says where a file or folder is:"
  echo "  ..          the folder one level up: 'cd ..' goes up one level"
  echo "  ../beta     up one level, then into beta"
  echo "  /usr/bin    a path that starts with / is absolute: it starts at the very top"
  echo "Type 'pwd' after each cd to see where you are."
  echo
  echo "${c_bold}Task:${c_reset} starting from ${c_bold}projects/alpha${c_reset}, go to the folder ${c_bold}documents${c_reset}"
  echo "in the sandbox root. Use .. to climb up instead of starting over."
  echo "(Not in projects/alpha? Then 'cd projects/alpha' first.)"
}
lesson_2_hint() {
  echo "Count the levels: from alpha, the first .. brings you to projects,"
  echo "the second one to the sandbox root. 'ls' shows where you can go from there."
}
lesson_2_solution() {
  cat <<'EOF'
cd projects/alpha   # where lesson 1 ended (skip this line if you are already there)
cd ../..
cd documents
EOF
}
lesson_2_check() { [ "$(pwd -P)" = "$(cd "$SANDBOX" && pwd -P)/documents" ]; }

# ---- Lesson 3: folders ------------------------------------------------------
lesson_3_name()  { echo "folders"; }
lesson_3_setup() { rm -rf "$SANDBOX/notes"; }
lesson_3_task() {
  echo "  mkdir NAME        create a folder"
  echo "  mkdir A B         create several folders at once"
  echo "  ls NAME           show what is inside a folder"
  echo
  echo "${c_bold}Task:${c_reset} go back to the sandbox root and create a folder ${c_bold}notes${c_reset}"
  echo "with two folders inside: ${c_bold}notes/work${c_reset} and ${c_bold}notes/private${c_reset}."
}
lesson_3_hint() {
  echo "'cd ..' brings you from documents back to the sandbox root. Create notes"
  echo "first, then the folders inside it. Check with 'ls notes'."
}
lesson_3_solution() {
  cat <<'EOF'
mkdir notes
mkdir notes/work notes/private
EOF
}
lesson_3_check() { [ -d "$SANDBOX/notes/work" ] && [ -d "$SANDBOX/notes/private" ]; }

# ---- Lesson 4: writing to a file --------------------------------------------
lesson_4_name()  { echo "writing"; }
lesson_4_setup() { mkdir -p "$SANDBOX/notes"; rm -f "$SANDBOX/notes/todo.txt"; }
lesson_4_task() {
  echo "  echo TEXT           print some text"
  echo "  echo TEXT > FILE    write the text into a file instead (creates or OVERWRITES it)"
  echo "  cat FILE            show what is in a file"
  echo
  echo "${c_bold}Task:${c_reset} create the file ${c_bold}notes/todo.txt${c_reset} with ${c_bold}one line${c_reset}: something you want to do."
}
lesson_4_hint() {
  echo "Put your text in quotes after echo, then '>' and the file name."
  echo "Check the result with 'cat notes/todo.txt'."
}
lesson_4_solution() { echo 'echo "learn bash" > notes/todo.txt'; }
lesson_4_check() {
  local f="$SANDBOX/notes/todo.txt"
  [ -f "$f" ] && [ "$(wc -l < "$f")" = "1" ] && [ "$(grep -c '[^[:space:]]' "$f")" = "1" ]
}

# ---- Lesson 5: appending ----------------------------------------------------
lesson_5_name()  { echo "appending"; }
lesson_5_setup() {
  local f="$SANDBOX/notes/todo.txt" first="learn bash"
  mkdir -p "$SANDBOX/notes"
  # Keep the learner's line from the previous lesson, but start with exactly one line.
  [ -s "$f" ] && first=$(head -n 1 "$f")
  echo "$first" > "$f"
}
lesson_5_task() {
  echo "'>' always starts the file from scratch. '>>' adds a line at the end instead:"
  echo "  echo TEXT >> FILE   append a line"
  echo
  echo "${c_bold}Task:${c_reset} add two more lines to ${c_bold}notes/todo.txt${c_reset}, so it has ${c_bold}exactly 3 lines${c_reset}."
}
lesson_5_hint() {
  echo "Use >> (two arrows). Look with 'cat notes/todo.txt' after each step."
  echo "Used > by mistake? Then there is only one line again: just keep appending."
}
lesson_5_solution() {
  cat <<'EOF'
echo "call Anna" >> notes/todo.txt
echo "buy milk" >> notes/todo.txt
EOF
}
lesson_5_check() {
  local f="$SANDBOX/notes/todo.txt"
  [ -f "$f" ] && [ "$(wc -l < "$f")" = "3" ] && [ "$(grep -c '[^[:space:]]' "$f")" = "3" ]
}

# ---- Lesson 6: reading files ------------------------------------------------
lesson_6_name()  { echo "reading"; }
lesson_6_setup() {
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
lesson_6_task() {
  echo "Four ways to read the file ${c_bold}books/journal.txt${c_reset}:"
  echo "  cat books/journal.txt         print the whole file"
  echo "  head -n 5 books/journal.txt   print the first 5 lines (default: 10)"
  echo "  tail -n 5 books/journal.txt   print the last 5 lines (default: 10)"
  echo "  less books/journal.txt        scroll with arrows/space, '/word' searches, q quits"
  echo
  echo "${c_bold}Task:${c_reset} create the file ${c_bold}excerpt.txt${c_reset} in the sandbox root. It must contain"
  echo "the ${c_bold}first 3 lines${c_reset} of the journal, followed by its ${c_bold}last 3 lines${c_reset} (6 lines in total)."
}
lesson_6_hint() {
  echo "Use head and tail with '-n 3'. Write the first part with '>' and"
  echo "append the second part with '>>'. Check your result with 'cat excerpt.txt'."
}
lesson_6_solution() {
  cat <<'EOF'
head -n 3 books/journal.txt > excerpt.txt
tail -n 3 books/journal.txt >> excerpt.txt
EOF
}
lesson_6_check() {
  local f="$SANDBOX/excerpt.txt" j="$SANDBOX/books/journal.txt"
  [ -f "$f" ] && [ -f "$j" ] || return 1
  [ "$(cat "$f")" = "$(head -n 3 "$j"; tail -n 3 "$j")" ]
}

# ---- Lesson 7: searching ----------------------------------------------------
# Server log used by the searching and pipes lessons.
__tut_make_log() {
  local log="$SANDBOX/logs/app.log" i level msg
  mkdir -p "$SANDBOX/logs"
  for ((i = 1; i <= 40; i++)); do
    case $((i % 7)) in
      3) level=ERROR; msg="database timeout on request #$i" ;;
      5|6) level=WARN; msg="slow response on request #$i" ;;
      *) level=INFO;  msg="request #$i handled" ;;
    esac
    printf '2026-12-02 10:%02d:%02d %-5s %s\n' $((i / 6)) $((i * 7 % 60)) "$level" "$msg"
  done > "$log"
}
lesson_7_name()  { echo "searching"; }
lesson_7_setup() { __tut_make_log; rm -f "$SANDBOX/errors.txt"; }
lesson_7_task() {
  echo "${c_bold}logs/app.log${c_reset} is a server log. Have a look: 'head logs/app.log'."
  echo "  grep WORD FILE     print only the lines that contain WORD"
  echo "  grep -i WORD FILE  the same, but ignore upper/lower case"
  echo
  echo "${c_bold}Task:${c_reset} write all lines that contain ${c_bold}ERROR${c_reset} into the file ${c_bold}errors.txt${c_reset}"
  echo "in the sandbox root."
}
lesson_7_hint() {
  echo "Run 'grep ERROR logs/app.log' first. When the output looks right,"
  echo "add '> errors.txt' to the same command."
}
lesson_7_solution() { echo "grep ERROR logs/app.log > errors.txt"; }
lesson_7_check() {
  local f="$SANDBOX/errors.txt"
  [ -f "$f" ] && [ "$(cat "$f")" = "$(grep ERROR "$SANDBOX/logs/app.log")" ]
}

# ---- Lesson 8: pipes --------------------------------------------------------
lesson_8_name()  { echo "pipes"; }
lesson_8_setup() { __tut_make_log; rm -f "$SANDBOX/warn-count.txt"; }
lesson_8_task() {
  echo "  wc -l FILE    count the lines of a file"
  echo "  A | B         the pipe: the output of A becomes the input of B"
  echo "  grep INFO logs/app.log | head -n 3    shows only the first 3 INFO lines"
  echo
  echo "${c_bold}Task:${c_reset} count the lines in ${c_bold}logs/app.log${c_reset} that contain ${c_bold}WARN${c_reset} and write that number"
  echo "into the file ${c_bold}warn-count.txt${c_reset} in the sandbox root."
  echo "Do it in ONE command line, without typing the number yourself."
}
lesson_8_hint() {
  echo "Without a file name, wc -l counts the lines coming in through the pipe."
  echo "Build it step by step: grep first, then '| wc -l', then '> warn-count.txt'."
}
lesson_8_solution() { echo "grep WARN logs/app.log | wc -l > warn-count.txt"; }
lesson_8_check() {
  local f="$SANDBOX/warn-count.txt"
  [ -f "$f" ] || return 1
  [ "$(tr -d ' \t\n' < "$f")" = "$(grep -c WARN "$SANDBOX/logs/app.log")" ]
}

# ---- Lesson 9: copy and move ------------------------------------------------
lesson_9_name()  { echo "copying"; }
lesson_9_setup() {
  local i
  rm -rf "$SANDBOX/inbox" "$SANDBOX/archive" "$SANDBOX/pictures"
  mkdir -p "$SANDBOX/inbox" "$SANDBOX/archive"
  for ((i = 1; i <= 4; i++)); do
    printf 'Quarter %d: revenue up %d%%\n' "$i" $((i * 4 + 3))
  done > "$SANDBOX/inbox/report.txt"
  echo "(pretend this is a picture)" > "$SANDBOX/inbox/photo.jpg"
  printf 'Dear Anna,\nthanks for the bash course!\n' > "$SANDBOX/inbox/draft.txt"
}
lesson_9_task() {
  echo "  cp SOURCE TARGET   copy a file"
  echo "  mv SOURCE FOLDER/  move a file into a folder (it keeps its name)"
  echo "  mv OLD NEW         give a file a new name: renaming is moving, too"
  echo
  echo "${c_bold}Task:${c_reset} sort out the ${c_bold}inbox${c_reset} folder:"
  echo "  1. copy ${c_bold}inbox/report.txt${c_reset} to ${c_bold}archive/report-backup.txt${c_reset}"
  echo "  2. create a folder ${c_bold}pictures${c_reset} and move ${c_bold}inbox/photo.jpg${c_reset} into it"
  echo "  3. rename ${c_bold}inbox/draft.txt${c_reset} to ${c_bold}inbox/letter.txt${c_reset}"
}
lesson_9_hint() {
  echo "cp and mv both take the source first, then the target."
  echo "'ls inbox archive pictures' shows what is left to do."
}
lesson_9_solution() {
  cat <<'EOF'
cp inbox/report.txt archive/report-backup.txt
mkdir pictures
mv inbox/photo.jpg pictures/
mv inbox/draft.txt inbox/letter.txt
EOF
}
lesson_9_check() {
  local s=$SANDBOX
  [ -f "$s/inbox/report.txt" ] && [ -f "$s/archive/report-backup.txt" ] &&
    [ "$(cat "$s/inbox/report.txt")" = "$(cat "$s/archive/report-backup.txt")" ] &&
    [ -f "$s/pictures/photo.jpg" ] && [ ! -e "$s/inbox/photo.jpg" ] &&
    [ -f "$s/inbox/letter.txt" ] && [ ! -e "$s/inbox/draft.txt" ]
}

# ---- Lesson 10: deleting ----------------------------------------------------
lesson_10_name()  { echo "deleting"; }
lesson_10_setup() {
  local c="$SANDBOX/cleanup" i
  rm -rf "$c"
  mkdir -p "$c/empty" "$c/old-project/src"
  echo "important, keep me" > "$c/keep.txt"
  for ((i = 1; i <= 3; i++)); do echo "junk $i" > "$c/junk$i.txt"; done
  echo "# Old project" > "$c/old-project/README.md"
  echo 'echo "old code"' > "$c/old-project/src/main.sh"
}
lesson_10_task() {
  echo "  rm FILE ...      delete one or more files. There is no trash can: gone is gone!"
  echo "  rmdir FOLDER     delete an EMPTY folder"
  echo "  rm -r FOLDER     delete a folder with everything inside. Read twice before you press Enter!"
  echo
  echo "${c_bold}Task:${c_reset} clean up the ${c_bold}cleanup${c_reset} folder:"
  echo "  1. delete ${c_bold}junk1.txt${c_reset}, ${c_bold}junk2.txt${c_reset} and ${c_bold}junk3.txt${c_reset} (keep.txt stays!)"
  echo "  2. delete the empty folder ${c_bold}cleanup/empty${c_reset}"
  echo "  3. delete ${c_bold}cleanup/old-project${c_reset} with everything inside it"
}
lesson_10_hint() {
  echo "'ls -R cleanup' lists everything, also inside subfolders. rmdir refuses"
  echo "folders that are not empty: that is what rm -r is for."
}
lesson_10_solution() {
  cat <<'EOF'
rm cleanup/junk1.txt cleanup/junk2.txt cleanup/junk3.txt
rmdir cleanup/empty
rm -r cleanup/old-project
EOF
}
lesson_10_check() {
  local c="$SANDBOX/cleanup" i
  [ -f "$c/keep.txt" ] && [ ! -e "$c/empty" ] && [ ! -e "$c/old-project" ] || return 1
  for ((i = 1; i <= 3; i++)); do [ ! -e "$c/junk$i.txt" ] || return 1; done
}

# ---- Lesson 11: wildcards and globbing --------------------------------------
__tut_jpgs() { local i; for ((i = 1001; i <= 1015; i++)); do echo "IMG_$i.jpg"; done; }
lesson_11_name()  { echo "wildcards"; }
lesson_11_setup() {
  local p="$SANDBOX/photos" f i
  rm -rf "$p" "$SANDBOX/trip"
  mkdir -p "$p"
  for f in $(__tut_jpgs); do echo "jpg data" > "$p/$f"; done
  for ((i = 1; i <= 4; i++)); do echo "png data" > "$p/screenshot_$i.png"; done
  for ((i = 1; i <= 12; i++)); do echo "draft $i" > "$p/draft$i.txt"; done
}
lesson_11_task() {
  echo "The shell expands patterns into matching file names before running a command:"
  echo "  *          any text:             ls photos/*.jpg"
  echo "  ?          exactly one character: ls photos/draft?.txt"
  echo "  [...]      one of these characters: ls photos/IMG_100[1-3].jpg"
  echo "  {a,b}      brace expansion, no files needed: echo day{1..3} gives day1 day2 day3"
  echo
  echo "${c_bold}Task:${c_reset} in the ${c_bold}photos${c_reset} folder:"
  echo "  1. create ${c_bold}photos/jpg${c_reset} and move ${c_bold}all .jpg files${c_reset} into it (the .png files stay)"
  echo "  2. delete ${c_bold}draft1.txt to draft9.txt${c_reset}, but keep draft10.txt and up"
  echo "  3. create the folders ${c_bold}trip/day1${c_reset} to ${c_bold}trip/day7${c_reset} with ONE short mkdir command"
}
lesson_11_hint() {
  echo "'mv photos/*.jpg photos/jpg/' moves all jpgs at once. 'draft?.txt' matches only one"
  echo "character after 'draft'. 'mkdir -p trip/day{1..7}' creates parent and children."
}
lesson_11_solution() {
  cat <<'EOF'
mkdir photos/jpg
mv photos/*.jpg photos/jpg/
rm photos/draft?.txt
mkdir -p trip/day{1..7}
EOF
}
lesson_11_check() {
  local p="$SANDBOX/photos" f i
  for f in $(__tut_jpgs); do
    [ -f "$p/jpg/$f" ] && [ ! -e "$p/$f" ] || return 1
  done
  for ((i = 1; i <= 4; i++)); do [ -f "$p/screenshot_$i.png" ] || return 1; done
  for ((i = 1; i <= 9; i++)); do [ ! -e "$p/draft$i.txt" ] || return 1; done
  for ((i = 10; i <= 12; i++)); do [ -f "$p/draft$i.txt" ] || return 1; done
  for ((i = 1; i <= 7; i++)); do [ -d "$SANDBOX/trip/day$i" ] || return 1; done
}

# ---- Lesson 12: more filters ------------------------------------------------
lesson_12_name()  { echo "filters"; }
lesson_12_setup() {
  local i
  local -a customers=(alice bob carol dave erin) products=(banana apple mango kiwi cherry plum)
  mkdir -p "$SANDBOX/data"
  rm -f "$SANDBOX/products.txt"
  for ((i = 1; i <= 40; i++)); do
    printf '%d,%s,%s,%d\n' $((1000 + i)) "${customers[i * 3 % 5]}" "${products[i * 7 % 11 % 6]}" $((i % 4 + 1))
  done > "$SANDBOX/data/orders.csv"
}
lesson_12_task() {
  echo "${c_bold}data/orders.csv${c_reset} has one order per line: id,customer,product,quantity"
  echo "  cut -d, -f3 FILE   take field 3, with ',' as the separator"
  echo "  sort               sort lines alphabetically (sort -n: by number)"
  echo "  uniq               drop repeated lines, but only if they are next to each other"
  echo "  tr a-z A-Z         translate characters, here: lowercase to uppercase"
  echo
  echo "${c_bold}Task:${c_reset} write every product name ${c_bold}once${c_reset}, ${c_bold}sorted alphabetically${c_reset} and in"
  echo "${c_bold}UPPERCASE${c_reset}, one per line, into ${c_bold}products.txt${c_reset} in the sandbox root."
}
lesson_12_hint() {
  echo "Build a pipe step by step and look at the output each time: start with"
  echo "'cut -d, -f3 data/orders.csv', then add '| sort', then '| uniq', and so on."
}
lesson_12_solution() { echo "cut -d, -f3 data/orders.csv | sort | uniq | tr a-z A-Z > products.txt"; }
lesson_12_check() {
  local f="$SANDBOX/products.txt"
  [ -f "$f" ] || return 1
  [ "$(cat "$f")" = "$(cut -d, -f3 "$SANDBOX/data/orders.csv" | sort -u | tr '[:lower:]' '[:upper:]')" ]
}

# ---- Lesson 13: find and xargs ----------------------------------------------
__tut_find_md()   { printf '%s\n' project/README.md project/docs/guide.md project/docs/api/reference.md project/tests/notes.md; }
__tut_find_logs() { printf '%s\n' project/src/app.log project/src/lib/debug.log project/build/build.log project/tests/test.log project/.cache/old.log; }
__tut_find_rest() { printf '%s\n' project/src/main.sh project/src/lib/util.sh project/build/output.txt; }
lesson_13_name()  { echo "find"; }
lesson_13_setup() {
  local f
  rm -rf "$SANDBOX/project"
  rm -f "$SANDBOX/md-files.txt"
  for f in $(__tut_find_md; __tut_find_logs; __tut_find_rest); do
    mkdir -p "$SANDBOX/$(dirname "$f")"
    echo "content of $(basename "$f")" > "$SANDBOX/$f"
  done
}
lesson_13_task() {
  echo "${c_bold}find${c_reset} searches a folder and all its subfolders (also hidden ones):"
  echo '  find project -name "*.md"     quote the pattern, so find gets the *, not the shell'
  echo '  find project -type d          only folders'
  echo "${c_bold}xargs${c_reset} turns lines of input into arguments for a command:"
  echo '  find project -name "*.tmp" | xargs rm'
  echo
  echo "${c_bold}Task:${c_reset} run these from the sandbox root:"
  echo "  1. write the paths of all ${c_bold}.md${c_reset} files in project into ${c_bold}md-files.txt${c_reset}"
  echo "  2. delete ${c_bold}all .log files${c_reset} anywhere in project, using find and xargs"
}
lesson_13_hint() {
  echo "Look first: 'find project' lists everything. Then filter with -name. Run the"
  echo "find for .log files without xargs first, to see what would be deleted."
}
lesson_13_solution() {
  cat <<'EOF'
find project -name "*.md" > md-files.txt
find project -name "*.log" | xargs rm
EOF
}
lesson_13_check() {
  local f="$SANDBOX/md-files.txt" line
  [ -f "$f" ] || return 1
  [ -z "$(find "$SANDBOX/project" -name '*.log' 2>/dev/null)" ] || return 1
  for line in $(__tut_find_md; __tut_find_rest); do [ -f "$SANDBOX/$line" ] || return 1; done
  # Accept "project/x.md", "./project/x.md" and absolute paths.
  [ "$(while IFS= read -r line; do
         line=${line#"$SANDBOX"/}; line=${line#"$(cd "$SANDBOX" && pwd -P)"/}; echo "${line#./}"
       done < "$f" | sort)" = "$(__tut_find_md | sort)" ]
}

# ---- Lesson 14: permissions -------------------------------------------------
lesson_14_name()  { echo "permissions"; }
lesson_14_setup() {
  mkdir -p "$SANDBOX/scripts"
  rm -f "$SANDBOX/scripts/hello.log"
  cat > "$SANDBOX/scripts/hello.sh" <<'EOF'
#!/usr/bin/env bash
echo "Hello from a script!"
date >> "$(dirname "$0")/hello.log"
EOF
  echo "my diary password: correct-horse-battery" > "$SANDBOX/secret.txt"
  chmod 644 "$SANDBOX/scripts/hello.sh" "$SANDBOX/secret.txt"
}
lesson_14_task() {
  echo "'ls -l' shows permissions like ${c_bold}-rw-r--r--${c_reset}: r(ead) w(rite) x(ecute),"
  echo "three times: for you (the owner), your group, and everybody else."
  echo "  chmod +x FILE   make a file executable, then run it with ./FILE"
  echo "  chmod 600 FILE  numbers: r=4 w=2 x=1, so 6=rw for you, 0=nothing for group and others"
  echo
  echo "${c_bold}Task:${c_reset}"
  echo "  1. make ${c_bold}scripts/hello.sh${c_reset} executable and run it as ${c_bold}./scripts/hello.sh${c_reset}"
  echo "  2. make ${c_bold}secret.txt${c_reset} readable and writable ${c_bold}only by you${c_reset} (mode 600)"
}
lesson_14_hint() {
  echo "Try './scripts/hello.sh' before chmod: you get 'Permission denied'."
  echo "After each chmod, look at 'ls -l scripts secret.txt' to see the change."
}
lesson_14_solution() {
  cat <<'EOF'
chmod +x scripts/hello.sh
./scripts/hello.sh
chmod 600 secret.txt
EOF
}
lesson_14_check() {
  [ -x "$SANDBOX/scripts/hello.sh" ] && [ -s "$SANDBOX/scripts/hello.log" ] &&
    [ "$(stat -c %a "$SANDBOX/secret.txt")" = "600" ]
}

# ---- Lesson 15: processes ---------------------------------------------------
lesson_15_name()  { echo "processes"; }
lesson_15_setup() {
  local p
  # Stop a worker left over from an earlier attempt (only if it really is ours).
  if read -r p 2>/dev/null < "$SANDBOX/worker.pid" && [[ $p =~ ^[0-9]+$ ]] &&
     ps -p "$p" -o args= 2>/dev/null | grep -q 'worker\.sh'; then
    kill "$p" 2>/dev/null
  fi
  rm -f "$SANDBOX/worker.pid"
  cat > "$SANDBOX/worker.sh" <<'EOF'
#!/usr/bin/env bash
# A pretend server: runs until you stop it (gives up by itself after 10 minutes).
cd "$(dirname "$0")" || exit 1
echo $$ > worker.pid
for ((i = 0; i < 600; i++)); do sleep 1; done
rm -f worker.pid
EOF
  chmod +x "$SANDBOX/worker.sh"
}
lesson_15_task() {
  echo "Every running program is a ${c_bold}process${c_reset} with a number, its PID."
  echo "  ps -f         list your processes with their PIDs and full command lines"
  echo "  COMMAND &     run a command in the background, so you can keep typing"
  echo "  jobs          list this shell's background jobs ('jobs -l' adds PIDs)"
  echo "  kill PID      stop a process ('kill %1' stops job number 1)"
  echo
  echo "${c_bold}worker.sh${c_reset} is a pretend server that runs until you stop it."
  echo "${c_bold}Task:${c_reset} start ${c_bold}./worker.sh${c_reset} in the ${c_bold}background${c_reset}, find it with jobs and ps -f,"
  echo "then stop it with ${c_bold}kill${c_reset}. Run ${c_bold}jobs${c_reset} once more to see that it is gone."
}
lesson_15_hint() {
  echo "'./worker.sh &' prints the job number [1] and the PID. Then 'kill %1' or 'kill PID'."
  echo "If you started it without &, Ctrl+C stops the foreground program."
}
lesson_15_solution() {
  cat <<'EOF'
./worker.sh &
sleep 1
jobs -l
kill %1
jobs
EOF
}
lesson_15_check() {
  local p
  read -r p 2>/dev/null < "$SANDBOX/worker.pid" && [[ $p =~ ^[0-9]+$ ]] || return 1
  ! kill -0 "$p" 2>/dev/null
}

# ---- Lesson 16: variables, quoting, $(...) ----------------------------------
lesson_16_name()  { echo "variables"; }
lesson_16_setup() { rm -f "$SANDBOX/greeting.txt"; }
lesson_16_task() {
  echo '  name="Ada Lovelace"   set a variable (no spaces around =, quotes because of the space)'
  echo '  echo "$name"          use it: $ gets the value'
  echo '  echo "$(date +%A)"    $(...) inserts the output of a command, here the weekday'
  echo "Double quotes \"...\" expand \$ inside, single quotes '...' keep it literally."
  echo
  echo "${c_bold}Task:${c_reset}"
  echo "  1. set the variable ${c_bold}name${c_reset} to a first AND last name (so it contains a space)"
  echo "  2. create ${c_bold}greeting.txt${c_reset} with exactly this line, using the variable and date:"
  echo '       Hello, <your name>! Today is <weekday>.'
}
lesson_16_hint() {
  echo "Compare echo 'Hi \$name' with echo \"Hi \$name\". The weekday comes from \$(date +%A)."
}
lesson_16_solution() {
  cat <<'EOF'
name="Ada Lovelace"
echo "Hello, $name! Today is $(date +%A)." > greeting.txt
EOF
}
lesson_16_check() {
  local f="$SANDBOX/greeting.txt"
  [ -f "$f" ] && [[ ${name:-} == *?" "?* ]] &&
    [ "$(cat "$f")" = "Hello, $name! Today is $(date +%A)." ]
}

# ---- Lesson 17: loops -------------------------------------------------------
lesson_17_name()  { echo "loops"; }
lesson_17_setup() { rm -rf "$SANDBOX/week"; }
lesson_17_task() {
  echo "A for loop repeats commands once for every value in a list:"
  echo '  for fruit in apple kiwi plum; do echo "I like $fruit"; done'
  echo '  for i in {1..3}; do echo "Round $i"; done'
  echo 'Inside the loop, $fruit (or $i) holds the current value.'
  echo
  echo "${c_bold}Task:${c_reset} create a folder ${c_bold}week${c_reset} with the seven files ${c_bold}day1.txt${c_reset} to ${c_bold}day7.txt${c_reset}."
  echo "Each file contains one line with its own number: ${c_bold}This is day 1${c_reset}, ${c_bold}This is day 2${c_reset}, ..."
  echo "Use ONE loop instead of seven commands."
}
lesson_17_hint() {
  echo 'mkdir week first. Then loop over {1..7} and use $i twice inside:'
  echo 'once in the text and once in the file name after >.'
}
lesson_17_solution() {
  cat <<'EOF'
mkdir week
for i in {1..7}; do echo "This is day $i" > "week/day$i.txt"; done
EOF
}
lesson_17_check() {
  local i f
  for ((i = 1; i <= 7; i++)); do
    f="$SANDBOX/week/day$i.txt"
    [ -f "$f" ] && [ "$(cat "$f")" = "This is day $i" ] || return 1
  done
}

# ---- Lesson 18: conditions --------------------------------------------------
__tut_is_urgent() { (($1 % 3 == 1)); }
lesson_18_name()  { echo "conditions"; }
lesson_18_setup() {
  local m="$SANDBOX/mail" i
  rm -rf "$m"
  mkdir -p "$m/urgent"
  for ((i = 1; i <= 20; i++)); do
    if __tut_is_urgent $i; then
      printf 'Subject: URGENT: server %d is down\n\nPlease fix it now.\n' $((i % 5 + 1))
    else
      printf 'Subject: newsletter #%d\n\nNews of the week.\n' "$i"
    fi > "$m/msg$(printf %02d $i).txt"
  done
}
lesson_18_task() {
  echo 'Every command ends with an exit status: 0 means success. "echo $?" shows the last one.'
  echo '  grep -q WORD FILE                  quiet: prints nothing, status 0 if WORD was found'
  echo '  if grep -q WORD FILE; then echo yes; fi    runs "echo yes" only on success'
  echo '  grep -q WORD FILE && echo yes      the short form: && also means "only on success"'
  echo
  echo "${c_bold}Task:${c_reset} ${c_bold}mail/${c_reset} holds 20 messages. Move every message that contains ${c_bold}URGENT${c_reset}"
  echo "into ${c_bold}mail/urgent/${c_reset}. Use a for loop with if (or &&) instead of checking each file."
}
lesson_18_hint() {
  echo 'Loop over mail/*.txt. For each "$f": if grep -q URGENT "$f", then mv it to mail/urgent/.'
  echo 'Try the loop with echo instead of mv first, to see what would happen.'
}
lesson_18_solution() {
  cat <<'EOF'
for f in mail/*.txt; do
  if grep -q URGENT "$f"; then mv "$f" mail/urgent/; fi
done
EOF
}
lesson_18_check() {
  local m="$SANDBOX/mail" i f
  for ((i = 1; i <= 20; i++)); do
    printf -v f 'msg%02d.txt' "$i"
    if __tut_is_urgent $i; then [ -f "$m/urgent/$f" ] && [ ! -e "$m/$f" ] || return 1
    else [ -f "$m/$f" ] && [ ! -e "$m/urgent/$f" ] || return 1; fi
  done
}

# ---- Lesson 19: first script ------------------------------------------------
lesson_19_name()  { echo "scripts"; }
lesson_19_setup() { rm -f "$SANDBOX/greet.sh"; }
lesson_19_task() {
  echo "A script is a text file full of commands. The building blocks:"
  echo '  #!/usr/bin/env bash        first line ("shebang"): which program runs the file'
  echo '  $1                         the first argument: in ./greet.sh Ada, $1 is Ada'
  echo '  if [ -z "$1" ]; then ... fi    -z is true if the text is empty'
  echo '  for i in 1 2 3; do ... done    repeat for each value'
  echo '  exit 1                     stop the script and report failure'
  echo "Write the file with an editor, e.g. ${c_bold}nano greet.sh${c_reset} (Ctrl+O saves, Ctrl+X quits)."
  echo
  echo "${c_bold}Task:${c_reset} create an executable script ${c_bold}greet.sh${c_reset} in the sandbox root:"
  echo '  ./greet.sh Ada   prints three greeting lines that contain the name, e.g. "Hello, Ada! (1)"'
  echo '  ./greet.sh       (no name) prints a usage message and exits with status 1'
}
lesson_19_hint() {
  echo "Test it as you go: './greet.sh Ada', then './greet.sh; echo \$?' shows the exit status."
  echo "Don't forget 'chmod +x greet.sh'."
}
lesson_19_solution() {
  cat <<'EOF'
cat > greet.sh <<'SCRIPT'
#!/usr/bin/env bash
if [ -z "$1" ]; then
  echo "Usage: ./greet.sh NAME"
  exit 1
fi
for i in 1 2 3; do
  echo "Hello, $1! ($i)"
done
SCRIPT
chmod +x greet.sh
EOF
}
lesson_19_check() {
  local f="$SANDBOX/greet.sh" first out n
  [ -f "$f" ] && [ -x "$f" ] || return 1
  IFS= read -r first < "$f"
  [[ $first == '#!'* ]] || return 1
  for n in Ada Linus; do
    out=$(cd "$SANDBOX" && timeout 2 ./greet.sh "$n" </dev/null 2>/dev/null) || return 1
    [ "$(grep -c -- "$n" <<< "$out")" = 3 ] && [ "$(grep -c '' <<< "$out")" = 3 ] || return 1
  done
  ! (cd "$SANDBOX" && timeout 2 ./greet.sh </dev/null >/dev/null 2>&1)
}

# ---- Lesson 20: boss level --------------------------------------------------
__tut_boss_expected() {
  find "$SANDBOX/boss/logs" -name '*.log' -exec cat {} + | grep ERROR | cut -d' ' -f4 |
    sort | uniq -c | sort -rn | head -n 3 | __tut_squeeze
}
__tut_squeeze() { sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s/[[:space:]]\{1,\}/ /g'; }
lesson_20_name()  { echo "boss"; }
lesson_20_setup() {
  local b="$SANDBOX/boss" f=0 n k month server user level msg
  local -a users=(alice bob carol dave erin frank) \
           culprits=(carol erin carol bob erin carol dave erin carol bob frank carol erin)
  rm -rf "$b"
  for month in 2026-10 2026-11; do
    for server in web1 web2; do
      mkdir -p "$b/logs/$month"
      for ((n = 1; n <= 30; n++)); do
        k=$((f * 30 + n))
        if ((k % 4 == 1)); then level=ERROR; user=${culprits[k / 4 % 13]}; msg="request failed"
        else level=INFO; user=${users[k % 6]}; msg="page viewed"; fi
        printf '%s-%02d 1%d:%02d %s %s %s\n' "$month" $((n % 28 + 1)) $((k % 10)) $((k * 7 % 60)) \
          "$level" "$user" "$msg"
      done > "$b/logs/$month/$server.log"
      f=$((f + 1))
    done
  done
  echo "Server logs, one folder per month." > "$b/logs/README.txt"
}
lesson_20_task() {
  echo "Time to combine what you learned. ${c_bold}boss/logs${c_reset} holds server logs in subfolders."
  echo "Each line: date time LEVEL user message"
  echo
  echo "${c_bold}Task:${c_reset}"
  echo "  1. find the ${c_bold}3 users${c_reset} with the ${c_bold}most ERROR lines${c_reset} across ALL .log files and write"
  echo "     them, most errors first, into ${c_bold}boss/report.txt${c_reset}. One user per line, with"
  echo "     the count in front, the way 'uniq -c' prints it (e.g. '42 zoe')"
  echo "  2. make the report ${c_bold}read-only${c_reset} for everybody (mode 444), so nobody changes it by accident"
}
lesson_20_hint() {
  echo "Build the pipe step by step: find (or a */*.log wildcard) → cat → grep → cut -d' ' -f4"
  echo "→ sort → uniq -c → sort -rn → head. Look at the output after every step."
}
lesson_20_solution() {
  cat <<'EOF'
cat boss/logs/*/*.log | grep ERROR | cut -d' ' -f4 | sort | uniq -c | sort -rn | head -n 3 > boss/report.txt
chmod 444 boss/report.txt
EOF
}
lesson_20_check() {
  local f="$SANDBOX/boss/report.txt"
  [ -f "$f" ] && [ "$(stat -c %a "$f")" = "444" ] &&
    [ "$(__tut_squeeze < "$f")" = "$(__tut_boss_expected)" ]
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
