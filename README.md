# bash_tutorial.sh — Interactive Bash Tutorial

![Shell](https://img.shields.io/badge/shell-bash-green) ![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20WSL-blue) ![Offline](https://img.shields.io/badge/runs-offline-lightgrey)

## Overview

`bash_tutorial.sh` is an interactive, offline tutorial that teaches beginners the basics of Bash by having them type real commands and see the results.

The learner picks a **topic**, then a **command**, and works through 2–3 guided examples for that command. Each example explains the idea in plain words, suggests a command to type, checks what the learner typed, runs it, and shows the output.

Everything happens inside a **practice workspace folder** that the script creates and fills with sample files, so learners can experiment without touching their own files.

The tutorial covers four topics and 18 commands:

1. The Linux file system and file paths
2. Manipulating files and directories
3. Text processing
4. File permissions

**Course:** Bio-Unix and Shell Scripting, Group Project 2026  
**Programme:** MSc Bioinformatics, Makerere University

---

## Group Name: Group 2

| # | Name | Student No. | Reg. No. | Email |
|---|------|-------------|----------|-------|
| 1 | Etap Paska | 2600723459 | 2026/HD07/23459U | etapaska@gmail.com |
| 2 | Ayuro Hope Martha | 2600723453 | 2026/HD07/23453U | ayuroh83@gmail.com |
---

## Requirements

- **Operating system:** Linux or Windows with WSL (Windows Subsystem for Linux)
- **Shell:** Bash. Check your version with:
  ```bash
  bash --version
  ```
- **Standard GNU utilities** (pre-installed on most Linux systems): `pwd`, `ls`, `find`, `mkdir`, `touch`, `cat`, `less`, `cp`, `grep`, `sed`, `awk`, `tr`, `cut`, `chmod`, `chown`, `stat`, `id`, `whoami`
- **No internet connection** and **no administrator (sudo) rights** are needed

> **macOS note:** most lessons work, but macOS uses BSD tools rather than GNU tools. For example, `stat -c` is not available on macOS (it uses `stat -f`), so that example will report an error there. Linux or WSL is recommended.

---

## How to Run

1. **Download the project**
   ```bash
   git clone https://github.com/etapaska-byte/Bash_tutorial.git
   cd Bash_tutorial
   ```

2. **Make the script executable** (first time only)
   ```bash
   chmod +x bash_tutorial.sh
   ```

3. **Start the tutorial**
   ```bash
   ./bash_tutorial.sh
   ```

4. **Choose a workspace name** when asked, e.g. `my_practice`. It may contain letters, numbers and `_ . -` only, with no spaces, and must not start with `.` or `-`. The folder is created in the directory you ran the script from. If it already exists, the script reuses it.

5. **Follow the menus**

   | Where you are | What to type |
   |---------------|--------------|
   | Topic menu | `1`–`4` to choose a topic, `q` to quit |
   | Command menu | the number of a command, `b` to go back |
   | Inside an example | the suggested command, `hint` to see it again, `skip` to move on |
   | Inside `less` | `SPACE` next page, `b` back, `/word` search, `q` quit |

---

## Learning Flow

```
bash_tutorial.sh
├── Welcome message
├── Step 1: Choose a workspace
│   ├── Enter a directory name (letters, numbers, _ . - only)
│   ├── Name checked ──► invalid? error shown, asked again
│   └── Folder created (or reused) and entered
├── Step 2: Practice files created automatically
│   ├── file1.txt          (empty)
│   ├── file2.txt          (10 animals)
│   ├── dir1/              (empty)
│   └── dir2/file3.txt     (10 plants)
└── Step 3: TOPIC MENU
    ├── 1) The Linux file system and file paths
    │   ├── pwd   ── print the current working directory
    │   ├── ls    ── list the contents of a directory
    │   ├── cd    ── change the working directory
    │   └── find  ── search for files and directories
    ├── 2) Manipulating files and directories
    │   ├── mkdir ── create a new directory
    │   ├── touch ── create an empty file
    │   ├── cat   ── display the contents of small files
    │   ├── less  ── display huge files page by page
    │   └── cp    ── copy files and directories
    ├── 3) Text processing
    │   ├── grep  ── search for matching lines
    │   ├── sed   ── stream editor for transforming text
    │   ├── awk   ── pattern scanning and processing
    │   ├── tr    ── translate or delete characters
    │   └── cut   ── cut out sections of each line
    ├── 4) File permissions
    │   ├── chmod ── change file permissions
    │   ├── chown ── change file ownership
    │   ├── stat  ── show file details
    │   └── id    ── show your user and groups
    └── q) Quit ──► goodbye message + workspace location

Each command lesson
├── Introduction: what the command does
├── Example 1, 2 (and 3)
│   ├── Explanation in plain words
│   ├── Suggested command to type
│   ├── Learner types the command
│   │   ├── hint ──► suggestion shown again
│   │   └── skip ──► move to the next example
│   ├── Command checked
│   │   ├── not empty
│   │   ├── starts with the lesson's command
│   │   ├── no unsafe characters or commands
│   │   └── includes the required option
│   ├── Command runs and output is shown
│   ├── Follow-up check (where relevant)
│   └── Press Enter to continue
└── b) Back to the topic menu
```

**How each typed command is checked before it runs:**

1. It must not be empty
2. It must start with the command being taught (e.g. `grep` in the grep lesson)
3. It must not contain unsafe characters or commands (see [Safety Notes](#safety-notes))
4. It must include the option the example is about (e.g. `-i` in the "ignore case" example)

If a check fails, the script explains why in red and asks again. If the command runs but fails, the script shows the exit code and lets the learner retry or skip. After every example the learner is returned to the workspace folder.

---

## Topics and Commands

### Topic 1: The Linux File System and File Paths

| Command | What it does | Examples covered |
|---------|--------------|------------------|
| `pwd` | Print the current working directory | `pwd`, `pwd -P` |
| `ls` | List the contents of a directory | `ls`, `ls -la`, `ls dir2` |
| `cd` | Change the working directory | `cd dir2`, `cd ..` |
| `find` | Search for files and directories | `find . -name "file*.txt"`, `find . -type d`, `find dir2 -type f` |

### Topic 2: Manipulating Files and Directories

| Command | What it does | Examples covered |
|---------|--------------|------------------|
| `mkdir` | Create a new directory | `mkdir dir3`, `mkdir -p projects/data/raw` |
| `touch` | Create an empty file or update its time stamp | `touch notes.txt`, `touch -t 202601011200 old_file.txt` |
| `cat` | Display the contents of small files | `cat file2.txt`, `cat -n file2.txt`, `cat file2.txt dir2/file3.txt` |
| `less` | Display large files page by page | `less file2.txt`, `less -N dir2/file3.txt` |
| `cp` | Copy files and directories | `cp file2.txt file2_backup.txt`, `cp -r dir2 dir2_copy` |

### Topic 3: Text Processing

| Command | What it does | Examples covered |
|---------|--------------|------------------|
| `grep` | Search for matching lines | `grep "o" file2.txt`, `grep -i "TIGER" file2.txt`, `grep -c "a" file2.txt` |
| `sed` | Stream editor for transforming text | `sed 's/lion/LION/' file2.txt`, `sed -n '1,3p' file2.txt` |
| `awk` | Pattern scanning and processing | `awk '{print NR": "$0}' file2.txt`, `awk 'NR % 2 == 0' file2.txt`, `awk -F, '{print $2}' <<< "red,green,blue"` |
| `tr` | Translate or delete characters | `tr 'a-z' 'A-Z' < file2.txt`, `tr -d 'aeiou' < dir2/file3.txt` |
| `cut` | Cut out sections of each line | `cut -c1-3 file2.txt`, `cut -d, -f2 <<< "red,green,blue"` |

### Topic 4: File Permissions

| Command | What it does | Examples covered |
|---------|--------------|------------------|
| `chmod` | Change file permissions | `chmod 600 file1.txt`, `chmod u+x file2.txt`, `chmod -R 755 dir2` |
| `chown` | Change file ownership | `chown $(whoami) file1.txt`, `chown -v $(whoami):$(id -gn) file2.txt` |
| `stat` | Show full file details | `stat file2.txt`, `stat -c "%A %U %n" file2.txt` |
| `id` | Show your user and groups | `id`, `id -Gn` |

**Permission numbers used in the lessons:** read = 4, write = 2, execute = 1. The three digits are for owner, group and others (e.g. `755` = owner `rwx`, group `r-x`, others `r-x`).

### Practice Data

| File | Contents |
|------|----------|
| `file1.txt` | Empty file (used for permission and ownership lessons) |
| `file2.txt` | 10 animals, one per line: lion, elephant, zebra, giraffe, tiger, monkey, rabbit, horse, dolphin, kangaroo |
| `dir1/` | Empty directory |
| `dir2/file3.txt` | 10 plants, one per line: rose, tulip, fern, bamboo, cactus, orchid, sunflower, lily, mint, basil |

---

## Safety Notes

- **Workspace only:** all practice files are created inside the workspace folder you name, and after every example the script returns you to it.
- **Blocked characters:** `;` `&` `>` and backticks are refused, which prevents chaining several commands, running jobs in the background, and overwriting files with redirection.
- **Blocked commands:** `rm`, `rmdir`, `mv`, `sudo`, `su`, `dd`, `mkfs`, `shutdown`, `reboot` and `kill` are refused anywhere in the typed command.
- **Lesson command only:** a typed command must start with the command being taught, so learners cannot run unrelated commands.
- **No keyboard input to commands:** learner commands run with input from `/dev/null`, so nothing waits for typing and hangs the tutorial.
- **No admin rights needed:** do **not** run the script with `sudo`. The `chown` lesson only uses your own user name and group, which never needs administrator rights.
- **Ctrl+C:** pressing Ctrl+C stops a running example and returns you to the tutorial instead of closing your terminal. To leave the tutorial, use `q` at the topic menu.
- **Basic, not a full sandbox:** the filters protect against common mistakes, not deliberate misuse. Commands such as `chmod` or `find` can still be pointed at paths outside the workspace, so stick to the suggested commands.
- **Re-running in the same workspace:** the sample files `file1.txt`, `file2.txt` and `dir2/file3.txt` are recreated at start-up, which resets them to their original contents.
- **Cleaning up:** your practice files remain after you quit. Delete the workspace folder yourself when you no longer need it.

---

## Testing

### Automated checks

```bash
bash -n bash_tutorial.sh        # syntax check: no output means no syntax errors
shellcheck bash_tutorial.sh     # optional lint check (install: sudo apt install shellcheck)
```

### Manual test cases

| # | Test | Input | Expected result | Result |
|---|------|-------|-----------------|--------|
| 1 | Valid workspace name | `my_practice` | Folder created, practice files added, topic menu shown | `<Pass/Fail>` |
| 2 | Empty workspace name | *(press Enter)* | "The name cannot be empty" and asked again | `<Pass/Fail>` |
| 3 | Invalid workspace name | `my folder`, `../x`, `-abc` | "is not allowed" message and asked again | `<Pass/Fail>` |
| 4 | Name clashes with a file | name of an existing file | "A file called ... already exists" | `<Pass/Fail>` |
| 5 | Existing folder reused | name of an existing folder | Folder entered without error | `<Pass/Fail>` |
| 6 | Invalid topic choice | `7`, `abc` | "is not a valid topic" and menu shown again | `<Pass/Fail>` |
| 7 | Invalid command choice | `0`, `99`, `x` | "is not a valid choice" and menu shown again | `<Pass/Fail>` |
| 8 | Back and quit | `b`, then `q` | Returns to topic menu, then goodbye message | `<Pass/Fail>` |
| 9 | Empty command | *(press Enter in an example)* | "You did not type anything" | `<Pass/Fail>` |
| 10 | `hint` and `skip` | `hint`, `skip` | Suggestion repeated; example skipped | `<Pass/Fail>` |
| 11 | Wrong command word | `cat file2.txt` in the grep lesson | "must start with 'grep'" | `<Pass/Fail>` |
| 12 | Missing required option | `grep "TIGER" file2.txt` in the `-i` example | "This example is about the '-i' option" | `<Pass/Fail>` |
| 13 | Unsafe characters blocked | `ls; rm file1.txt`, `cat file2.txt > x` | Safety message, nothing run | `<Pass/Fail>` |
| 14 | Unsafe commands blocked | `find . -exec rm {} +` | Safety message, nothing run | `<Pass/Fail>` |
| 15 | Command that fails | `cat missing.txt` | Error output and exit code shown, retry allowed | `<Pass/Fail>` |
| 16 | `cd` returns to workspace | `cd dir2`, then next example | Shows new location, then returns to workspace | `<Pass/Fail>` |
| 17 | Follow-up check | `mkdir dir3` | `ls -d dir3` shown automatically | `<Pass/Fail>` |
| 18 | Ctrl+C during an example | Ctrl+C inside `less` or a prompt | "Interrupted - returning to the tutorial." | `<Pass/Fail>` |
| 19 | Plain output when redirected | `./bash_tutorial.sh \| cat` | No colour codes in the output | `<Pass/Fail>` |
| 20 | All 18 lessons | every command in every topic | All examples run with the suggested commands | `<Pass/Fail>` |

**Tested on:** `<e.g. Ubuntu 22.04, Bash 5.1 / WSL Ubuntu>`

---

## Project Layout

### Repository

```
Bash_tutorial/
├── README.md            # Project documentation (this file)
└── bash_tutorial.sh     # The interactive tutorial script
```

### Script structure (`bash_tutorial.sh`)

```
bash_tutorial.sh
├── Header             # name, purpose, course, usage, group members
├── Colours            # ANSI colours, turned off when output is not a terminal
├── Helpers
│   ├── error_msg()        # print errors in red
│   ├── pause()            # wait for Enter
│   ├── goodbye()          # exit message and workspace location
│   ├── intro()            # lesson title and description
│   └── run_example()      # guided example: validate, run, show output
├── Setup
│   ├── setup_directory()  # ask for, validate, create and enter the workspace
│   └── create_examples()  # create the practice files and folders
├── Topic 1 lessons    # learn_pwd, learn_ls, learn_cd, learn_find
├── Topic 2 lessons    # learn_mkdir, learn_touch, learn_cat, learn_less, learn_cp
├── Topic 3 lessons    # learn_grep, learn_sed, learn_awk, learn_tr, learn_cut
├── Topic 4 lessons    # learn_chmod, learn_chown, learn_stat, learn_id
├── Menus
│   ├── command_menu()     # generic per-topic command menu
│   └── main_menu()        # top-level topic menu
└── Main               # welcome → setup_directory → create_examples → main_menu
```

### Workspace created at run time

```
<your-workspace-name>/
├── file1.txt            # empty file
├── file2.txt            # 10 animals
├── dir1/                # empty folder
├── dir2/
│   └── file3.txt        # 10 plants
│
│   # Created by the learner during the lessons (if the suggested commands are used):
├── dir3/                # mkdir lesson
├── projects/data/raw/   # mkdir -p lesson
├── notes.txt            # touch lesson
├── old_file.txt         # touch -t lesson
├── file2_backup.txt     # cp lesson
└── dir2_copy/           # cp -r lesson
```

---

## License

Created for academic purposes as part of the Bio-Unix and Shell Scripting course unit, MSc Bioinformatics, Makerere University.
