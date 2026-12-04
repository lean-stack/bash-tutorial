# bash-tutorial

Learn the Bash command line by **doing it**, in a real terminal.

This tutorial is a single script. It opens a real Bash shell with a small practice folder, gives you a
task, and checks your work after every command you type. Solve the task and the next lesson starts.
No simulation, no browser, nothing to install.

```text
── Lesson 7/20: searching ──
logs/app.log is a server log. Have a look: 'head logs/app.log'.
  grep WORD FILE     print only the lines that contain WORD
  grep -i WORD FILE  the same, but ignore upper/lower case

Task: write all lines that contain ERROR into the file errors.txt
in the sandbox root.

[7/20 searching] ~/bash-tutorial-sandbox $ grep ERROR logs/app.log > errors.txt

✔ Well done!
```

## What you need

- **Linux** (any distribution) or **Windows with WSL** (Windows Subsystem for Linux)
- **Bash 4.4 or newer**. Check with `bash --version`. Every current Linux has it.

macOS is not supported: its Bash (3.2) is too old, and some lessons use the Linux versions of commands
like `stat`. On a Mac, use a Linux virtual machine or container.

## Download and start

Open a terminal and run:

```bash
curl -O https://raw.githubusercontent.com/lean-stack/bash-tutorial/main/tutorial.sh
bash tutorial.sh
```

No `curl`? Use `wget https://raw.githubusercontent.com/lean-stack/bash-tutorial/main/tutorial.sh` instead,
or download the repository with `git clone https://github.com/lean-stack/bash-tutorial.git`.

Download the file first and then run it. Piping it straight into Bash (`curl … | bash`) does not work,
because the tutorial needs to find its own file.

## How to use it

When the tutorial starts, you are in a normal Bash shell inside a practice folder. Read the task, type commands,
and watch the prompt: it shows your lesson, e.g. `[3/20 folders]`.

These extra commands work inside the tutorial:

| Command    | What it does                                |
|------------|---------------------------------------------|
| `task`     | show the current task again                 |
| `hint`     | give me a hint                              |
| `solution` | show one possible solution                  |
| `retry`    | start the current lesson over (fresh files) |
| `skip`     | skip to the next lesson                     |
| `lessons`  | list all lessons and your progress          |
| `lesson N` | jump to lesson N                            |
| `quit`     | leave the tutorial (progress is saved)      |

Any correct solution counts. The tutorial checks the result (files, folders, where you are), not the exact
command you typed.

**Stop and continue later:** type `quit` (or press Ctrl+D). Run `bash tutorial.sh` again to continue where you
left off. To start over from lesson 1, run `bash tutorial.sh --reset`.

## Lessons

| #  | Lesson      | You learn                                        |
|----|-------------|--------------------------------------------------|
| 1  | navigation  | `pwd`, `ls`, `cd`                                |
| 2  | paths       | `..`, relative and absolute paths                |
| 3  | folders     | `mkdir`                                          |
| 4  | writing     | `echo`, `>`, `cat`                               |
| 5  | appending   | `>>`                                             |
| 6  | reading     | `cat`, `head`, `tail`, `less`                    |
| 7  | searching   | `grep`                                           |
| 8  | pipes       | `\|`, `wc -l`                                    |
| 9  | copying     | `cp`, `mv` (move and rename)                     |
| 10 | deleting    | `rm`, `rmdir`, `rm -r`                           |
| 11 | wildcards   | `*`, `?`, `[...]`, `{1..7}`                      |
| 12 | filters     | `sort`, `uniq`, `cut`, `tr`                      |
| 13 | find        | `find`, `xargs`                                  |
| 14 | permissions | `ls -l`, `chmod`, running your own programs      |
| 15 | processes   | `ps`, `&`, `jobs`, `kill`                        |
| 16 | variables   | variables, quoting, `$(...)`                     |
| 17 | loops       | `for`                                            |
| 18 | conditions  | exit status, `$?`, `grep -q`, `if`, `&&`         |
| 19 | scripts     | your first script: shebang, `$1`, `if`, `for`   |
| 20 | boss        | one bigger task that combines what you learned   |

## Where your files go

Everything happens in a practice folder, the **sandbox**: `~/bash-tutorial-sandbox`.
Your progress and command history are stored there too, in the hidden folder `.tutorial`.

To use a different folder, set `BASH_TUTORIAL_HOME`:

```bash
BASH_TUTORIAL_HOME=~/my-bash-practice bash tutorial.sh
```

To remove everything, delete the sandbox folder: `rm -r ~/bash-tutorial-sandbox`.

## Is it safe?

The tutorial is a **real shell**: every command really runs. The lessons only create and change files inside the
sandbox, and the tutorial warns you if you `cd` out of it. Still, commands like `rm` work everywhere, so read
before you press Enter, especially outside the sandbox.

**For teachers:** in a classroom, a separate user account, a virtual machine or a container keeps the
learners' real files completely out of reach.

## Contributing

Ideas, bug reports and new lessons are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for how the tutorial
works and how to add a lesson.

## License

MIT, see [LICENSE](LICENSE).
