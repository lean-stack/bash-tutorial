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

Add six functions with the next number (no gaps). They're discovered automatically:

```bash
lesson_21_name()     { echo "archives"; }  # one lowercase word, shown in the prompt
lesson_21_setup()    { ...create files; make sure the check FAILS initially... }
lesson_21_task()     { echo "Task: ..."; }
lesson_21_hint()     { echo "..."; }
lesson_21_solution() { echo "tar czf a.tgz notes"; }   # runs from the sandbox root
lesson_21_check()    { [ some condition ]; }      # return 0 = solved
```

Rules of thumb:
- Use `$SANDBOX` for all paths.
- `setup` must make `check` fail at the start (remove leftover results), or the lesson completes instantly.
- `setup` must be idempotent: `retry` and `lesson N` run it again.
- Run `bash test.sh` afterwards: it checks setup → check fails → solution → check passes for every lesson.
- Target is Bash 4.4+ on Linux with GNU coreutils.

## Safety

It's a real shell: commands really execute. The tutorial starts inside the sandbox and warns when the learner `cd`s out of it.
For classrooms, a separate user account or a container makes it bulletproof.
