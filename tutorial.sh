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

# ---- Lesson 5: copy, move, delete -------------------------------------------
lesson_5_name()  { echo "copying"; }
lesson_5_setup() {
  local i
  rm -rf "$SANDBOX/inbox" "$SANDBOX/archive" "$SANDBOX/pictures"
  mkdir -p "$SANDBOX/inbox/tmp" "$SANDBOX/archive"
  for ((i = 1; i <= 5; i++)); do
    printf 'Quarter %d: revenue up %d%%\n' "$i" $((i * 4 + 3))
  done > "$SANDBOX/inbox/report.txt"
  echo "(pretend this is a picture)" > "$SANDBOX/inbox/photo.jpg"
  echo "nothing important here" > "$SANDBOX/inbox/old-notes.txt"
}
lesson_5_task() {
  echo "  cp SOURCE TARGET   copy a file"
  echo "  mv SOURCE TARGET   move (or rename) a file or folder"
  echo "  rm FILE            delete a file (there is no trash can!)"
  echo "  rmdir FOLDER       delete an EMPTY folder"
  echo
  echo "${c_bold}Task:${c_reset} tidy up the ${c_bold}inbox${c_reset} folder:"
  echo "  1. copy ${c_bold}inbox/report.txt${c_reset} to ${c_bold}archive/report-backup.txt${c_reset}"
  echo "  2. create a folder ${c_bold}pictures${c_reset} and move ${c_bold}inbox/photo.jpg${c_reset} into it"
  echo "  3. delete ${c_bold}inbox/old-notes.txt${c_reset}"
  echo "  4. delete the empty folder ${c_bold}inbox/tmp${c_reset}"
}
lesson_5_hint() {
  echo "If the target of mv is a folder, the file keeps its name: 'mv inbox/photo.jpg pictures/'."
  echo "Use 'ls inbox archive pictures' to see what is left to do."
}
lesson_5_solution() {
  cat <<'EOF'
cp inbox/report.txt archive/report-backup.txt
mkdir pictures
mv inbox/photo.jpg pictures/
rm inbox/old-notes.txt
rmdir inbox/tmp
EOF
}
lesson_5_check() {
  local s=$SANDBOX
  [ -f "$s/inbox/report.txt" ] && [ -f "$s/archive/report-backup.txt" ] &&
    [ "$(cat "$s/inbox/report.txt")" = "$(cat "$s/archive/report-backup.txt")" ] &&
    [ -f "$s/pictures/photo.jpg" ] && [ ! -e "$s/inbox/photo.jpg" ] &&
    [ ! -e "$s/inbox/old-notes.txt" ] && [ ! -e "$s/inbox/tmp" ]
}

# ---- Lesson 6: wildcards and globbing ---------------------------------------
__tut_l6_jpgs() { local i; for ((i = 1001; i <= 1015; i++)); do echo "IMG_$i.jpg"; done; }
lesson_6_name()  { echo "wildcards"; }
lesson_6_setup() {
  local p="$SANDBOX/photos" f i
  rm -rf "$p" "$SANDBOX/trip"
  mkdir -p "$p"
  for f in $(__tut_l6_jpgs); do echo "jpg data" > "$p/$f"; done
  for ((i = 1; i <= 4; i++)); do echo "png data" > "$p/screenshot_$i.png"; done
  for ((i = 1; i <= 12; i++)); do echo "draft $i" > "$p/draft$i.txt"; done
}
lesson_6_task() {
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
lesson_6_hint() {
  echo "'mv photos/*.jpg photos/jpg/' moves all jpgs at once. 'draft?.txt' matches only one"
  echo "character after 'draft'. 'mkdir -p trip/day{1..7}' creates parent and children."
}
lesson_6_solution() {
  cat <<'EOF'
mkdir photos/jpg
mv photos/*.jpg photos/jpg/
rm photos/draft?.txt
mkdir -p trip/day{1..7}
EOF
}
lesson_6_check() {
  local p="$SANDBOX/photos" f i
  for f in $(__tut_l6_jpgs); do
    [ -f "$p/jpg/$f" ] && [ ! -e "$p/$f" ] || return 1
  done
  for ((i = 1; i <= 4; i++)); do [ -f "$p/screenshot_$i.png" ] || return 1; done
  for ((i = 1; i <= 9; i++)); do [ ! -e "$p/draft$i.txt" ] || return 1; done
  for ((i = 10; i <= 12; i++)); do [ -f "$p/draft$i.txt" ] || return 1; done
  for ((i = 1; i <= 7; i++)); do [ -d "$SANDBOX/trip/day$i" ] || return 1; done
}

# ---- Lesson 7: more filters -------------------------------------------------
lesson_7_name()  { echo "filters"; }
lesson_7_setup() {
  local i
  local -a customers=(alice bob carol dave erin) products=(banana apple mango kiwi cherry plum)
  mkdir -p "$SANDBOX/data"
  rm -f "$SANDBOX/products.txt"
  for ((i = 1; i <= 40; i++)); do
    printf '%d,%s,%s,%d\n' $((1000 + i)) "${customers[i * 3 % 5]}" "${products[i * 7 % 11 % 6]}" $((i % 4 + 1))
  done > "$SANDBOX/data/orders.csv"
}
lesson_7_task() {
  echo "${c_bold}data/orders.csv${c_reset} has one order per line: id,customer,product,quantity"
  echo "  cut -d, -f3 FILE   take field 3, with ',' as the separator"
  echo "  sort               sort lines alphabetically (sort -n: by number)"
  echo "  uniq               drop repeated lines, but only if they are next to each other"
  echo "  tr a-z A-Z         translate characters, here: lowercase to uppercase"
  echo
  echo "${c_bold}Task:${c_reset} write every product name ${c_bold}once${c_reset}, ${c_bold}sorted alphabetically${c_reset} and in"
  echo "${c_bold}UPPERCASE${c_reset}, one per line, into ${c_bold}products.txt${c_reset} in the sandbox root."
}
lesson_7_hint() {
  echo "Build a pipe step by step and look at the output each time: start with"
  echo "'cut -d, -f3 data/orders.csv', then add '| sort', then '| uniq', and so on."
}
lesson_7_solution() { echo "cut -d, -f3 data/orders.csv | sort | uniq | tr a-z A-Z > products.txt"; }
lesson_7_check() {
  local f="$SANDBOX/products.txt"
  [ -f "$f" ] || return 1
  [ "$(cat "$f")" = "$(cut -d, -f3 "$SANDBOX/data/orders.csv" | sort -u | tr '[:lower:]' '[:upper:]')" ]
}

# ---- Lesson 8: find and xargs -----------------------------------------------
__tut_l8_md()   { printf '%s\n' project/README.md project/docs/guide.md project/docs/api/reference.md project/tests/notes.md; }
__tut_l8_logs() { printf '%s\n' project/src/app.log project/src/lib/debug.log project/build/build.log project/tests/test.log project/.cache/old.log; }
__tut_l8_rest() { printf '%s\n' project/src/main.sh project/src/lib/util.sh project/build/output.txt; }
lesson_8_name()  { echo "find"; }
lesson_8_setup() {
  local f
  rm -rf "$SANDBOX/project"
  rm -f "$SANDBOX/md-files.txt"
  for f in $(__tut_l8_md; __tut_l8_logs; __tut_l8_rest); do
    mkdir -p "$SANDBOX/$(dirname "$f")"
    echo "content of $(basename "$f")" > "$SANDBOX/$f"
  done
}
lesson_8_task() {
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
lesson_8_hint() {
  echo "Look first: 'find project' lists everything. Then filter with -name. Run the"
  echo "find for .log files without xargs first, to see what would be deleted."
}
lesson_8_solution() {
  cat <<'EOF'
find project -name "*.md" > md-files.txt
find project -name "*.log" | xargs rm
EOF
}
lesson_8_check() {
  local f="$SANDBOX/md-files.txt" line
  [ -f "$f" ] || return 1
  [ -z "$(find "$SANDBOX/project" -name '*.log' 2>/dev/null)" ] || return 1
  for line in $(__tut_l8_md; __tut_l8_rest); do [ -f "$SANDBOX/$line" ] || return 1; done
  # Accept "project/x.md", "./project/x.md" and absolute paths.
  [ "$(while IFS= read -r line; do
         line=${line#"$SANDBOX"/}; line=${line#"$(cd "$SANDBOX" && pwd -P)"/}; echo "${line#./}"
       done < "$f" | sort)" = "$(__tut_l8_md | sort)" ]
}

# ---- Lesson 9: permissions --------------------------------------------------
lesson_9_name()  { echo "permissions"; }
lesson_9_setup() {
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
lesson_9_task() {
  echo "'ls -l' shows permissions like ${c_bold}-rw-r--r--${c_reset}: r(ead) w(rite) x(ecute),"
  echo "three times: for you (the owner), your group, and everybody else."
  echo "  chmod +x FILE   make a file executable, then run it with ./FILE"
  echo "  chmod 600 FILE  numbers: r=4 w=2 x=1, so 6=rw for you, 0=nothing for group and others"
  echo
  echo "${c_bold}Task:${c_reset}"
  echo "  1. make ${c_bold}scripts/hello.sh${c_reset} executable and run it as ${c_bold}./scripts/hello.sh${c_reset}"
  echo "  2. make ${c_bold}secret.txt${c_reset} readable and writable ${c_bold}only by you${c_reset} (mode 600)"
}
lesson_9_hint() {
  echo "Try './scripts/hello.sh' before chmod: you get 'Permission denied'."
  echo "After each chmod, look at 'ls -l scripts secret.txt' to see the change."
}
lesson_9_solution() {
  cat <<'EOF'
chmod +x scripts/hello.sh
./scripts/hello.sh
chmod 600 secret.txt
EOF
}
lesson_9_check() {
  [ -x "$SANDBOX/scripts/hello.sh" ] && [ -s "$SANDBOX/scripts/hello.log" ] &&
    [ "$(stat -c %a "$SANDBOX/secret.txt")" = "600" ]
}

# ---- Lesson 10: variables, quoting, $(...) ----------------------------------
lesson_10_name()  { echo "variables"; }
lesson_10_setup() { rm -f "$SANDBOX/greeting.txt"; }
lesson_10_task() {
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
lesson_10_hint() {
  echo "Compare echo 'Hi \$name' with echo \"Hi \$name\". The weekday comes from \$(date +%A)."
}
lesson_10_solution() {
  cat <<'EOF'
name="Ada Lovelace"
echo "Hello, $name! Today is $(date +%A)." > greeting.txt
EOF
}
lesson_10_check() {
  local f="$SANDBOX/greeting.txt"
  [ -f "$f" ] && [[ ${name:-} == *?" "?* ]] &&
    [ "$(cat "$f")" = "Hello, $name! Today is $(date +%A)." ]
}

# ---- Lesson 11: processes ---------------------------------------------------
lesson_11_name()  { echo "processes"; }
lesson_11_setup() {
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
lesson_11_task() {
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
lesson_11_hint() {
  echo "'./worker.sh &' prints the job number [1] and the PID. Then 'kill %1' or 'kill PID'."
  echo "If you started it without &, Ctrl+C stops the foreground program."
}
lesson_11_solution() {
  cat <<'EOF'
./worker.sh &
sleep 1
jobs -l
kill %1
jobs
EOF
}
lesson_11_check() {
  local p
  read -r p 2>/dev/null < "$SANDBOX/worker.pid" && [[ $p =~ ^[0-9]+$ ]] || return 1
  ! kill -0 "$p" 2>/dev/null
}

# ---- Lesson 12: first script ------------------------------------------------
lesson_12_name()  { echo "scripts"; }
lesson_12_setup() { rm -f "$SANDBOX/greet.sh"; }
lesson_12_task() {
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
lesson_12_hint() {
  echo "Test it as you go: './greet.sh Ada', then './greet.sh; echo \$?' shows the exit status."
  echo "Don't forget 'chmod +x greet.sh'."
}
lesson_12_solution() {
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
lesson_12_check() {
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

# ---- Lesson 13: boss level --------------------------------------------------
__tut_l13_expected() {
  find "$SANDBOX/boss/logs" -name '*.log' -exec cat {} + | grep ERROR | cut -d' ' -f4 |
    sort | uniq -c | sort -rn | head -n 3 | __tut_squeeze
}
__tut_squeeze() { sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s/[[:space:]]\{1,\}/ /g'; }
lesson_13_name()  { echo "boss"; }
lesson_13_setup() {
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
lesson_13_task() {
  echo "Time to combine what you learned. ${c_bold}boss/logs${c_reset} holds server logs in subfolders."
  echo "Each line: date time LEVEL user message"
  echo
  echo "${c_bold}Task:${c_reset}"
  echo "  1. find the ${c_bold}3 users${c_reset} with the ${c_bold}most ERROR lines${c_reset} across ALL .log files and write"
  echo "     them, most errors first, into ${c_bold}boss/report.txt${c_reset}. One user per line, with"
  echo "     the count in front, the way 'uniq -c' prints it (e.g. '42 zoe')"
  echo "  2. make the report ${c_bold}read-only${c_reset} for everybody (mode 444), so nobody changes it by accident"
}
lesson_13_hint() {
  echo "Build the pipe step by step: find (or a */*.log wildcard) → cat → grep → cut -d' ' -f4"
  echo "→ sort → uniq -c → sort -rn → head. Look at the output after every step."
}
lesson_13_solution() {
  cat <<'EOF'
cat boss/logs/*/*.log | grep ERROR | cut -d' ' -f4 | sort | uniq -c | sort -rn | head -n 3 > boss/report.txt
chmod 444 boss/report.txt
EOF
}
lesson_13_check() {
  local f="$SANDBOX/boss/report.txt"
  [ -f "$f" ] && [ "$(stat -c %a "$f")" = "444" ] &&
    [ "$(__tut_squeeze < "$f")" = "$(__tut_l13_expected)" ]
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
