# CLAUDE.md: bash-tutorial

Instructions for Claude Code when working on this project.

## What this is

An interactive Bash tutorial for **beginners** that runs in a **real interactive bash shell**, not a simulation.
Learners download one script and run `bash tutorial.sh`. After every command they type, the current lesson's
check runs. When it passes, the next lesson starts. The author is a web developer and teacher who uses it for
teaching beginners.

## Files

| File          | Purpose                                                            |
|---------------|--------------------------------------------------------------------|
| `tutorial.sh` | The whole product: lessons + engine + launcher, in one file        |
| `test.sh`     | Automated test for all lessons (setup → check fails → solution → check passes) |
| `README.md`   | For learners and teachers: download, run, commands, lesson list    |
| `CONTRIBUTING.md` | For contributors: architecture, lesson contract, testing       |
| `LICENSE`     | MIT license                                                        |
| `CLAUDE.md`   | This file                                                          |

## Hard constraints

- **Single file, zero dependencies.** `tutorial.sh` must stay one self-contained file that runs on a standard Linux
  system with only Bash and GNU coreutils/grep/sed/find. No Python, no `jq`, no `dialog`, no network access.
- **Target: Bash 4.4+ on Linux.** Modern Bash features are fine (`[[ ]]`, `(( ))`, arrays, `mapfile`, `local -n`).
  The launcher refuses older versions.
- **Never touch anything outside the sandbox** (`$SANDBOX`) from setup/check/engine code. `--reset` only deletes
  the sandbox if it contains `.tutorial/` (a marker that the tutorial created it). Keep that guard.
- **Learner-facing text is English**, short, friendly, beginner-level. Explain new commands briefly in the task
  text before asking for them.

## Architecture (in `tutorial.sh`)

1. **Launcher** (bottom of file, runs on `bash tutorial.sh`): checks the Bash version, handles `--help` and `--reset`,
   writes `$SANDBOX/.tutorial/bashrc`, then `exec bash --rcfile … -i`.
2. **rc file** sets `BASH_TUTORIAL_HOME`, sources `tutorial.sh --lib` (defines functions only, then `return`s) and
   calls `__tut_init`.
3. **`__tut_init`** sets `PS1`, `PROMPT_COMMAND='__tut_after'`, `HISTFILE` (inside the sandbox), an EXIT trap,
   loads progress and starts the current lesson.
4. **`__tut_after`** (after every command): warns once if the learner left the sandbox, runs
   `lesson_${__TUT_CUR}_check`, and advances on success. It must preserve `$?`.
5. **Learner commands**: `task`, `hint`, `solution`, `skip`, `retry`, `lessons`, `lesson N`, `quit`.
   Avoid names that shadow real commands (that's why it's `retry`, not `reset`).

Internal names start with `__tut_` / `__TUT_`. State lives in `$SANDBOX/.tutorial/` (`progress`, `bashrc`, `history`).

## Lesson contract

Each lesson N has exactly six functions. They're discovered automatically via `declare -F` and must be numbered
consecutively without gaps:

```bash
lesson_N_name()      # one lowercase word, shown in the prompt: [3/12 pipes]
lesson_N_setup()     # create the starting state under $SANDBOX
lesson_N_task()      # print the task (explain, then a bold "Task:" line)
lesson_N_hint()      # nudge toward the solution, don't give it away
lesson_N_solution()  # print one reference solution as shell code (a heredoc for several lines)
lesson_N_check()     # return 0 if solved; runs after EVERY command, so it must be fast and silent
```

Rules:
- **Checks are state-based**: inspect files, contents, permissions or `$PWD`, not the typed command. Any valid
  solution should pass.
- **`setup` must make `check` fail** (remove leftover results from earlier runs), or the lesson completes instantly.
- **`setup` must be idempotent**: `retry` and `lesson N` call it again.
- Use `$SANDBOX` for every path. Compare directories with `pwd -P`.
- The `solution` code runs from the sandbox root (`test.sh` evals it there).
- Use generated, deterministic data (loops + printf), not fixed numbers in the task text. Compute expected values
  in `check` (e.g. `grep -c`), never hard-code them.
- When the task text contains `$`, backticks or the sandbox path, use `echo` lines rather than unquoted heredocs.

## Curriculum (status)

1. ✅ navigation: `pwd`, `ls`, `cd`
2. ✅ paths: `..`, relative and absolute paths
3. ✅ folders: `mkdir`
4. ✅ writing: `echo >`, `cat`
5. ✅ appending: `>>`
6. ✅ reading files: `cat`, `head`, `tail`, `less`
7. ✅ searching: `grep`, `grep > file`
8. ✅ pipes: `wc -l`, `|`
9. ✅ copying: `cp`, `mv` (move and rename)
10. ✅ deleting: `rm`, `rmdir`, `rm -r`
11. ✅ wildcards and globbing: `*`, `?`, `[...]`, brace expansion
12. ✅ more filters: `sort`, `uniq`, `cut`, `tr`
13. ✅ `find` and `xargs`
14. ✅ permissions: `ls -l`, `chmod`, executable files
15. ✅ processes: `ps`, `&`, `jobs`, `kill`
16. ✅ variables, quoting, `$(...)`
17. ✅ loops: `for`
18. ✅ conditions: exit status, `$?`, `grep -q`, `if`, `&&`
19. ✅ first script: shebang, `$1`, `if`, `for`, `chmod +x`
20. ✅ boss level: a task that combines several topics

Update the status here when a lesson is added. Each lesson may only use commands taught in earlier lessons.
To insert a lesson in the middle, renumber all later lessons (functions and banners) so there are no gaps.

## Workflow and verification

After every change, run:

```bash
bash -n tutorial.sh && bash test.sh
shellcheck tutorial.sh test.sh     # if shellcheck is installed
```

`test.sh` uses a throw-away sandbox, so it never affects a real one.

For engine or UX changes, also run an interactive smoke test with piped input, in a temporary sandbox:

```bash
BASH_TUTORIAL_HOME=/tmp/tut-smoke bash tutorial.sh --reset <<< $'ls\nhint\nsolution\ncd projects/alpha\nlessons\nquit'
```

(The "no job control" warnings in that mode are expected; they come from piped stdin.)

Finally, tell the user to try new lessons in a real terminal: `bash tutorial.sh` (and `lesson N` to jump there).

## Style

- 2-space indentation; one section-comment banner per lesson (`# ---- Lesson N: topic ----`).
- Use the color variables (`$c_bold`, `$c_cyan`, …) and keep output compact.
- Keep the docs in sync: `README.md` when learner commands or the lesson list change,
  `CONTRIBUTING.md` when the lesson contract, rules or test workflow change.
