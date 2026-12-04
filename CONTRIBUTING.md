# Contributing

Thanks for helping! Bug reports, wording fixes for the lessons and new lessons are all welcome.
Please open an issue or a pull request on GitHub.

## Ground rules

- **One file, no dependencies.** `tutorial.sh` is the whole product. It must run with only Bash and the GNU
  basics (coreutils, grep, sed, find). No Python, no `jq`, no network access.
- **Bash 4.4+ on Linux.** Modern Bash features (`[[ ]]`, `(( ))`, arrays, `mapfile`) are fine.
- **Never touch anything outside the sandbox** (`$SANDBOX`) from lesson or engine code.
- **Lesson text is for beginners:** English, short and friendly. Explain a command briefly before a task uses
  it, and only use commands that earlier lessons have taught.

## How it works

1. `tutorial.sh` writes a small rc file into the sandbox (`$SANDBOX/.tutorial/bashrc`) and starts
   `bash --rcfile <it> -i`.
2. That rc file sources `tutorial.sh --lib`, which only defines functions (the lessons, the learner commands,
   the engine) and calls `__tut_init`. It sets `PS1` and `PROMPT_COMMAND`.
3. `PROMPT_COMMAND` runs after **every** command the learner types and calls the current lesson's `check`
   function. When it passes, progress is saved and the next lesson starts.

Checks are **state-based**: they look at files, their contents, permissions or the current directory, never at
the typed command. That way any valid solution counts.

Internal names start with `__tut_` / `__TUT_`. State lives in `$SANDBOX/.tutorial/` (`progress`, `bashrc`,
`history`).

## Adding a lesson

A lesson is six functions with the same number. They are discovered automatically and must be numbered
1, 2, 3, … without gaps:

```bash
# ---- Lesson 21: archives -----------------------------------------------------
lesson_21_name()     { echo "archives"; }    # one lowercase word, shown in the prompt
lesson_21_setup()    { ...; }                # create the starting state under $SANDBOX
lesson_21_task()     { echo "Task: ..."; }   # explain the new commands, then the task
lesson_21_hint()     { echo "..."; }         # a nudge, not the solution
lesson_21_solution() { echo "tar czf notes.tgz notes"; }  # one reference solution
lesson_21_check()    { [ -f "$SANDBOX/notes.tgz" ]; }     # return 0 = solved
```

To put a lesson **between** existing ones, renumber all later lessons (functions and banner comments).
Keep the lesson table in `README.md` in sync.

Rules:

- Use `$SANDBOX` for every path. Compare directories with `pwd -P`.
- `setup` must make `check` **fail** (remove results from earlier attempts), or the lesson completes instantly.
- `setup` must be **idempotent**: `retry` and `lesson N` run it again.
- `check` runs after every command, so it must be **fast and silent**.
- `solution` prints shell code that works when run from the sandbox root. Use a heredoc for several lines.
- Generate the lesson data with loops and `printf`, and compute expected values in `check`
  (e.g. with `grep -c`) instead of hard-coding them.
- If the task text contains `$` or backticks, print it with single-quoted `echo` lines.
- Use the color variables (`$c_bold`, `$c_cyan`, …), 2-space indentation, and one banner comment per lesson.

## Testing

After every change:

```bash
bash -n tutorial.sh && bash test.sh
shellcheck tutorial.sh test.sh   # if you have shellcheck
```

`test.sh` runs every lesson in a throw-away sandbox: setup → check must fail → solution → check must pass.

For changes to the engine or the learner commands, also run a quick smoke test with piped input:

```bash
BASH_TUTORIAL_HOME=/tmp/tut-smoke bash tutorial.sh --reset <<< $'ls\nhint\nsolution\ncd projects/alpha\nlessons\nquit'
```

(The "no job control" warnings are expected with piped input.)

Finally, play through your lesson in a real terminal: `bash tutorial.sh`, then `lesson N`.
