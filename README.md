# bash-tutorial

An interactive Bash tutorial that runs in a **real shell**: no simulation and no dependencies, just one script.

## Run

```bash
bash tutorial.sh            # start or resume
bash tutorial.sh --reset    # wipe sandbox + progress, start over
```

Learners work in a sandbox folder (default `~/bash-tutorial-sandbox`; override with `BASH_TUTORIAL_HOME=/some/path`).
Progress is saved there, so quitting and restarting resumes at the current lesson.

Commands available inside the tutorial shell:

| Command    | What it does                               |
|------------|--------------------------------------------|
| `task`     | show the current task again                |
| `hint`     | show a hint                                |
| `solution` | show one possible solution                 |
| `skip`     | skip to the next lesson                    |
| `retry`    | rebuild the current lesson's files         |
| `lessons`  | list all lessons with progress             |
| `lesson N` | jump to lesson N                           |
| `quit`     | leave (progress is kept)                   |

## How it works

1. `tutorial.sh` writes a small rc file into the sandbox and starts `bash --rcfile <it> -i`.
2. That rc file sources `tutorial.sh --lib`, which defines the lessons, the helper commands, `PS1` and `PROMPT_COMMAND`.
3. `PROMPT_COMMAND` runs after **every** command the learner types and calls the current lesson's `check` function.
   When it passes, progress is saved and the next lesson starts.

Checks are **state-based** (they inspect files and the current directory, not the typed command), so any valid solution counts.

## Adding a lesson

Add five functions with the next number. They're discovered automatically:

```bash
lesson_4_name()  { echo "wildcards"; }
lesson_4_setup() { ...create files; make sure the check FAILS initially... }
lesson_4_task()  { echo "Task: ..."; }
lesson_4_hint()  { echo "..."; }
lesson_4_check() { [ some condition ]; }   # return 0 = solved
```

Rules of thumb:
- Use `$SANDBOX` for all paths.
- `setup` must make `check` fail at the start (remove leftover results), or the lesson completes instantly.
- Keep it Bash 3.2 compatible (no associative arrays, `mapfile`, `${var,,}`), so it also runs on macOS's default bash.
- Strip whitespace from `wc` output (`| tr -d ' '`): BSD `wc` pads numbers.

## Safety

It's a real shell: commands really execute. The tutorial starts inside the sandbox and warns when the learner `cd`s out of it.
For classrooms, a separate user account or a container makes it bulletproof.
