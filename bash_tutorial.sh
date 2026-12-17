#!/bin/bash
# =====================================================================================
# Script name : bash_tutorial.sh
# Purpose     : Interactive, offline tutorial that teaches beginners the basics of Bash:
#               the Linux file system, manipulating files, text processing and permissions.
# Course      : Bio-Unix and Shell Scripting - Group Project 2026 (MSc Bioinformatics)
# Usage       : chmod +x bash_tutorial.sh   then   ./bash_tutorial.sh
#
# GROUP MEMBERS (replace the placeholders before submitting)
#   1. Name: Etap Paska        | Student No: <student no> | Reg No: <reg no> | Email: <email>
#   2. Name: <member 2 name>   | Student No: <student no> | Reg No: <reg no> | Email: <email>
#   3. Name: <member 3 name>   | Student No: <student no> | Reg No: <reg no> | Email: <email>
# =====================================================================================

# ---------------------------------- COLOURS ------------------------------------------
if [[ -t 1 ]]; then  # use colours only when the output goes to a real terminal
    BOLD=$'\e[1m'; RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; CYAN=$'\e[36m'; RESET=$'\e[0m'  # ANSI colour codes
else  # output is redirected (file or pipe), so keep it plain
    BOLD=""; RED=""; GREEN=""; YELLOW=""; CYAN=""; RESET=""  # empty codes = no colour
fi  # end of the colour check

LEARN_DIR=""  # will hold the full path of the learner's workspace directory
trap 'echo; echo "Interrupted - returning to the tutorial."' INT  # Ctrl+C stops a running example, not the whole tutorial

# ---------------------------------- HELPERS ------------------------------------------
error_msg() {  # print an error message in red
    echo -e "${RED}${BOLD}Error:${RESET}${RED} $1${RESET}"  # $1 is the text to show
}  # end of error_msg

pause() {  # wait until the learner is ready to move on
    read -r -p "Press Enter to continue... " _ || true  # the typed text is ignored; EOF (Ctrl+D) is tolerated
}  # end of pause

goodbye() {  # friendly exit message
    echo; echo -e "${BOLD}${GREEN}Thank you for learning with bash_tutorial.sh. Keep practising!${RESET}"  # farewell text
    echo "Your practice files remain in: ${LEARN_DIR}"  # remind the learner where their files are
    exit 0  # leave the script successfully
}  # end of goodbye

intro() {  # print the title and a short description of a command lesson
    echo; echo -e "${BOLD}${GREEN}##### Learning the '$1' command #####${RESET}"  # $1 = command name
    echo -e "$2"  # $2 = what the command does, in plain words
}  # end of intro

# run_example: one guided, hands-on example.
#   $1 title  $2 explanation  $3 suggested command  $4 command word the learner must start with
#   $5 option the learner must include (or empty)  $6 command the script runs afterwards to show the effect (or empty)
run_example() {  # define the example runner
    local title="$1" explain="$2" suggestion="$3" cmdword="$4" must="$5" follow="$6"  # give the arguments readable names
    local user_cmd status  # the typed command and its exit status
    local unsafe_chars='[;&>`]'  # characters we refuse: command chaining, background jobs, redirection, backticks
    local unsafe_words='(^|[^A-Za-z0-9_.-])(rm|rmdir|sudo|su|dd|mkfs|shutdown|reboot|kill|mv)([^A-Za-z0-9_.-]|$)'  # risky commands we refuse
    echo; echo -e "${BOLD}${CYAN}=== ${title} ===${RESET}"  # show the example heading
    echo -e "${explain}"  # explain the idea in plain words
    echo -e "Type this command: ${YELLOW}${suggestion}${RESET}"  # tell the learner what to type
    echo "(Type 'hint' to see the command again, or 'skip' to leave this example.)"  # mention the helper words
    while true; do  # keep asking until the example is done or skipped
        read -r -e -p '$ ' user_cmd || return  # show a $ prompt; return if input has ended
        if [[ -z "$user_cmd" ]]; then  # nothing was typed
            error_msg "You did not type anything. Please type the command shown above and try again."  # explain the problem
            continue  # ask again
        fi  # end of empty check
        if [[ "$user_cmd" == "hint" ]]; then  # the learner wants help
            echo -e "Try typing: ${YELLOW}${suggestion}${RESET}"  # repeat the suggestion
            continue  # ask again
        fi  # end of hint check
        if [[ "$user_cmd" == "skip" ]]; then  # the learner wants to move on
            echo "Skipping this example."  # confirm the skip
            return  # leave this example
        fi  # end of skip check
        if [[ "${user_cmd%% *}" != "$cmdword" ]]; then  # the first word must be the command being taught
            error_msg "This lesson is about '${cmdword}', so your command must start with '${cmdword}'. Please try again."  # guide the learner
            continue  # ask again
        fi  # end of command-word check
        if [[ "$user_cmd" =~ $unsafe_chars || "$user_cmd" =~ $unsafe_words ]]; then  # block anything that could damage files
            error_msg "For safety, this tutorial does not allow ; & > backticks or commands like rm, mv and sudo. Please try again."  # explain the rule
            continue  # ask again
        fi  # end of safety check
        if [[ -n "$must" && "$user_cmd" != *"$must"* ]]; then  # this example is about a particular option
            error_msg "This example is about the '${must}' option. Please include it in your command and try again."  # point to the option
            continue  # ask again
        fi  # end of option check
        echo -e "${GREEN}${BOLD}Output:${RESET}"  # label the output section
        eval "$user_cmd" < /dev/null 2>&1  # run the learner's command (no keyboard input is fed to it) and show messages too
        status=$?  # remember whether it worked (0 = success)
        if [[ "$cmdword" == "cd" && $status -eq 0 ]]; then  # cd prints nothing, so show where we ended up
            echo "You are now in: $PWD"  # prove that the directory changed
        fi  # end of cd check
        cd "$LEARN_DIR" || exit 1  # always return to the learning directory for the next example
        if [[ $status -ne 0 ]]; then  # the command failed
            error_msg "The command reported a problem (exit code ${status}). Read the message above, check your spelling and try again, or type 'skip'."  # help to fix
            continue  # ask again
        fi  # end of failure check
        echo -e "${GREEN}(Success. Note: many commands print nothing when they work.)${RESET}"  # reassure the learner
        if [[ -n "$follow" ]]; then  # this example has a follow-up display
            echo -e "${BOLD}Let us check the result with:${RESET} ${YELLOW}${follow}${RESET}"  # announce the check
            eval "$follow" 2>&1  # run the script's own check command
        fi  # end of follow-up
        pause  # let the learner read before moving on
        return  # example finished
    done  # end of the retry loop
}  # end of run_example

# ------------------------------ SETUP (BACKGROUND) -----------------------------------
setup_directory() {  # step 1: ask for a directory name, create it if needed, and enter it
    local dir_name  # the name typed by the learner
    echo -e "${BOLD}Step 1: choose a workspace${RESET}"  # heading
    echo "All the files you create while learning will live in one folder. Pick its name."  # explain why
    while true; do  # repeat until a valid name is given
        read -r -p "Enter a directory name (letters, numbers, _ . - only): " dir_name || exit 0  # ask; quit quietly if input ended
        if [[ -z "$dir_name" ]]; then  # empty answer
            error_msg "The name cannot be empty. Please try again."  # explain the problem
            continue  # ask again
        elif [[ ! "$dir_name" =~ ^[A-Za-z0-9_][A-Za-z0-9._-]*$ ]]; then  # spaces, slashes or odd characters
            error_msg "'${dir_name}' is not allowed. Use letters, numbers, _ . - only (no spaces) and do not start with . or -."  # explain the rule
            continue  # ask again
        elif [[ -e "$dir_name" && ! -d "$dir_name" ]]; then  # a plain file already uses the name
            error_msg "A file called '${dir_name}' already exists. Please choose another name."  # explain the clash
            continue  # ask again
        fi  # end of name validation
        [[ -d "$dir_name" ]] || mkdir "$dir_name"  # create the directory only if it does not exist yet
        cd "$dir_name" || continue  # move into it; if that fails ask again
        LEARN_DIR="$PWD"  # store the full path for later use
        break  # a valid directory is ready
    done  # end of the name loop
}  # end of setup_directory

create_examples() {  # step 2: build the practice files and folders silently
    : > file1.txt  # create file1.txt as an empty file
    printf '%s\n' lion elephant zebra giraffe tiger monkey rabbit horse dolphin kangaroo > file2.txt  # 10 animals, one per line
    mkdir -p dir1 dir2  # create dir1 (left empty) and dir2
    printf '%s\n' rose tulip fern bamboo cactus orchid sunflower lily mint basil > dir2/file3.txt  # 10 plants, one per line
}  # end of create_examples

# ----------------------- TOPIC 1: LINUX FILE SYSTEM AND PATHS ------------------------
learn_pwd() {  # lesson for pwd
    intro "pwd" "pwd means 'print working directory'. It shows the folder you are currently standing in."  # introduce the command
    run_example "Example 1 of 2: Where am I?" "Running pwd with nothing else prints the full path of your current folder, starting from the root '/'." "pwd" "pwd" "" ""  # plain use
    run_example "Example 2 of 2: pwd with an option" "The -P option shows the real, physical path, ignoring any shortcut (symbolic link) on the way." "pwd -P" "pwd" "-P" ""  # use with an option
}  # end of learn_pwd

learn_ls() {  # lesson for ls
    intro "ls" "ls lists what is inside a folder: files and other folders."  # introduce the command
    run_example "Example 1 of 3: Simple listing" "ls on its own lists the visible items in the current folder. You should see file1.txt, file2.txt, dir1 and dir2." "ls" "ls" "" ""  # plain use
    run_example "Example 2 of 3: ls with options" "-l gives a detailed (long) view with permissions, owner, size and date. -a also reveals hidden items that start with a dot. Together: -la." "ls -la" "ls" "-l" ""  # use with options
    run_example "Example 3 of 3: List another folder" "You can give ls a path to look inside a different folder without moving there. Here we peek into dir2." "ls dir2" "ls" "" ""  # use with an argument
}  # end of learn_ls

learn_cd() {  # lesson for cd
    intro "cd" "cd means 'change directory'. It moves you from one folder to another."  # introduce the command
    run_example "Example 1 of 2: Go into a folder" "Give cd the name of a folder to step inside it. dir2 sits in your workspace, so the path is short (a relative path)." "cd dir2" "cd" "" ""  # relative path
    run_example "Example 2 of 2: Go up one level" "Two dots (..) always mean 'the parent folder', so cd .. takes you one step up from where you stand." "cd .." "cd" "" ""  # parent folder
}  # end of learn_cd

learn_find() {  # lesson for find
    intro "find" "find searches through folders (and everything inside them) for files that match your conditions."  # introduce the command
    run_example "Example 1 of 3: Search by name" "Start at '.' (this folder) and look for names matching file*.txt. The * is a wildcard; keep the pattern in quotes so find, not the shell, uses it." "find . -name \"file*.txt\"" "find" "-name" ""  # search by name
    run_example "Example 2 of 3: Search by type" "-type d means 'directories only'. This lists every folder from here downwards." "find . -type d" "find" "-type" ""  # directories only
    run_example "Example 3 of 3: Files only" "-type f means 'regular files only'. Starting at dir2 limits the search to that folder." "find dir2 -type f" "find" "-type" ""  # files only
}  # end of learn_find

# ----------------------- TOPIC 2: MANIPULATING FILES AND DIRECTORIES -----------------
learn_mkdir() {  # lesson for mkdir
    intro "mkdir" "mkdir (make directory) creates new folders."  # introduce the command
    run_example "Example 1 of 2: Make one folder" "Give mkdir a name and it builds a folder with that name in the current location." "mkdir dir3" "mkdir" "" "ls -d dir3"  # plain use
    run_example "Example 2 of 2: Nested folders with -p" "-p creates every missing folder in the path in one go, so you can build projects/data/raw without making each level first." "mkdir -p projects/data/raw" "mkdir" "-p" "find projects"  # use with an option
}  # end of learn_mkdir

learn_touch() {  # lesson for touch
    intro "touch" "touch creates an empty file if it does not exist, or refreshes the time stamp of one that does."  # introduce the command
    run_example "Example 1 of 2: Create an empty file" "Name a file that does not exist yet and touch will create it with nothing inside." "touch notes.txt" "touch" "" "ls -l notes.txt"  # plain use
    run_example "Example 2 of 2: Set a chosen date with -t" "-t lets you set the time stamp yourself. The format is YYYYMMDDhhmm, so 202601011200 means 1 Jan 2026 at 12:00." "touch -t 202601011200 old_file.txt" "touch" "-t" "ls -l old_file.txt"  # use with an option
}  # end of learn_touch

learn_cat() {  # lesson for cat
    intro "cat" "cat prints the contents of a file straight to the screen. Best for small files."  # introduce the command
    run_example "Example 1 of 3: Show a file" "Give cat a file name and it prints every line. file2.txt holds ten animals." "cat file2.txt" "cat" "" ""  # plain use
    run_example "Example 2 of 3: Number the lines with -n" "-n puts a line number in front of every line, handy when you need to refer to a particular line." "cat -n file2.txt" "cat" "-n" ""  # use with an option
    run_example "Example 3 of 3: Join two files" "Give cat more than one file and it prints them one after the other (this is where its name, 'concatenate', comes from)." "cat file2.txt dir2/file3.txt" "cat" "dir2" ""  # several files
}  # end of learn_cat

learn_less() {  # lesson for less
    intro "less" "less shows a file one screen at a time, so it suits very large files.\nKeys inside less: SPACE = next page, b = back a page, /word = search, q = QUIT."  # introduce the command and its keys
    run_example "Example 1 of 2: Page through a file" "Open file2.txt in the pager. When you are done reading, press q to return to the tutorial." "less file2.txt" "less" "" ""  # plain use
    run_example "Example 2 of 2: Show line numbers with -N" "-N adds line numbers on the left while you scroll. Press q to leave." "less -N dir2/file3.txt" "less" "-N" ""  # use with an option
}  # end of learn_less

learn_cp() {  # lesson for cp
    intro "cp" "cp copies files and folders. The original stays where it is."  # introduce the command
    run_example "Example 1 of 2: Copy a file" "The first name is the source and the second is the new copy. Here we back up file2.txt." "cp file2.txt file2_backup.txt" "cp" "" "ls -l file2.txt file2_backup.txt"  # plain use
    run_example "Example 2 of 2: Copy a folder with -r" "Folders need -r (recursive) so cp also copies everything inside them." "cp -r dir2 dir2_copy" "cp" "-r" "ls dir2_copy"  # use with an option
}  # end of learn_cp

# ----------------------- TOPIC 3: TEXT PROCESSING ------------------------------------
learn_grep() {  # lesson for grep
    intro "grep" "grep searches inside files and prints only the lines that contain the text you ask for."  # introduce the command
    run_example "Example 1 of 3: Find lines with a letter" "This prints every animal whose name contains the letter o." "grep \"o\" file2.txt" "grep" "" ""  # plain use
    run_example "Example 2 of 3: Ignore case with -i" "-i makes the search case-insensitive, so TIGER still matches tiger." "grep -i \"TIGER\" file2.txt" "grep" "-i" ""  # use with an option
    run_example "Example 3 of 3: Count matches with -c" "-c does not print the lines, only how many lines matched." "grep -c \"a\" file2.txt" "grep" "-c" ""  # use with another option
}  # end of learn_grep

learn_sed() {  # lesson for sed
    intro "sed" "sed is a stream editor: it reads text line by line and changes it as it flows past. It does not alter the original file unless told to."  # introduce the command
    run_example "Example 1 of 2: Replace a word" "The pattern 's/old/new/' means substitute. Here lion is swapped for LION in the output only." "sed 's/lion/LION/' file2.txt" "sed" "" ""  # substitution
    run_example "Example 2 of 2: Print chosen lines with -n" "-n silences the automatic printing and '1,3p' prints only lines 1 to 3." "sed -n '1,3p' file2.txt" "sed" "-n" ""  # use with an option
}  # end of learn_sed

learn_awk() {  # lesson for awk
    intro "awk" "awk is a small programming language for text. It splits each line into fields and lets you act on them."  # introduce the command
    run_example "Example 1 of 3: Number every line" "NR is awk's line counter and \$0 is the whole line. We print both with a colon in between." "awk '{print NR\": \"\$0}' file2.txt" "awk" "" ""  # built-in variables
    run_example "Example 2 of 3: Pick lines by a condition" "The test NR % 2 == 0 is true for even-numbered lines, and awk prints the lines where the test is true." "awk 'NR % 2 == 0' file2.txt" "awk" "NR" ""  # condition
    run_example "Example 3 of 3: Choose the separator with -F" "-F sets the field separator. With a comma as separator, \$2 is the second item. The <<< part feeds a short text to awk." "awk -F, '{print \$2}' <<< \"red,green,blue\"" "awk" "-F" ""  # use with an option
}  # end of learn_awk

learn_tr() {  # lesson for tr
    intro "tr" "tr translates or deletes characters. It reads from the keyboard or a file given with '<', never from a file name argument."  # introduce the command
    run_example "Example 1 of 2: Change to capitals" "This swaps every lowercase letter a-z for its capital A-Z. The < sends file2.txt into tr." "tr 'a-z' 'A-Z' < file2.txt" "tr" "A-Z" ""  # translate
    run_example "Example 2 of 2: Delete characters with -d" "-d removes the listed characters. Here every vowel is deleted from the plant names." "tr -d 'aeiou' < dir2/file3.txt" "tr" "-d" ""  # use with an option
}  # end of learn_tr

learn_cut() {  # lesson for cut
    intro "cut" "cut slices out part of every line, either by character position or by field."  # introduce the command
    run_example "Example 1 of 2: Cut by position" "-c1-3 keeps characters 1 to 3 of each line, so every animal is shortened to its first three letters." "cut -c1-3 file2.txt" "cut" "-c" ""  # characters
    run_example "Example 2 of 2: Cut by field with -d" "-d sets the delimiter (here a comma) and -f2 keeps field number 2. The <<< part feeds a short text to cut." "cut -d, -f2 <<< \"red,green,blue\"" "cut" "-d" ""  # use with an option
}  # end of learn_cut

# ----------------------- TOPIC 4: FILE PERMISSIONS -----------------------------------
learn_chmod() {  # lesson for chmod
    intro "chmod" "chmod changes who may read (r), write (w) or execute (x) a file.\nNumbers: read = 4, write = 2, execute = 1. Three digits = owner, group, others."  # introduce the command
    run_example "Example 1 of 3: Numeric mode" "600 gives the owner read+write (4+2) and nobody else anything. We apply it to file1.txt." "chmod 600 file1.txt" "chmod" "" "ls -l file1.txt"  # numeric mode
    run_example "Example 2 of 3: Add a permission" "u+x means 'for the user (owner), add execute'. Letters are u (owner), g (group), o (others)." "chmod u+x file2.txt" "chmod" "+" "ls -l file2.txt"  # symbolic mode
    run_example "Example 3 of 3: Recursive change with -R" "-R applies the change to the folder and everything inside it. 755 = owner full access, others read and enter." "chmod -R 755 dir2" "chmod" "-R" "ls -ld dir2 dir2/file3.txt"  # use with an option
}  # end of learn_chmod

learn_chown() {  # lesson for chown
    intro "chown" "chown changes the owner (and optionally the group) of a file.\nGiving files to another user needs administrator rights, so here we use your own name, which is always safe."  # introduce the command
    run_example "Example 1 of 2: Set the owner" "\$(whoami) is replaced by your own user name, so you become the owner of file1.txt." "chown \$(whoami) file1.txt" "chown" "" "ls -l file1.txt"  # plain use
    run_example "Example 2 of 2: Owner and group with -v" "owner:group sets both in one go (id -gn gives your main group). -v (verbose) reports what was done." "chown -v \$(whoami):\$(id -gn) file2.txt" "chown" "-v" ""  # use with an option
}  # end of learn_chown

learn_stat() {  # lesson for stat
    intro "stat" "stat shows the full details of a file: size, permissions, owner, and access and change times."  # introduce the command
    run_example "Example 1 of 2: Full details" "Prints everything the system knows about file2.txt." "stat file2.txt" "stat" "" ""  # plain use
    run_example "Example 2 of 2: Custom format with -c" "-c lets you choose the output. %A = permissions, %U = owner, %n = file name." "stat -c \"%A %U %n\" file2.txt" "stat" "-c" ""  # use with an option
}  # end of learn_stat

learn_id() {  # lesson for id
    intro "id" "id tells you who you are for the system: your user, your main group and every group you belong to. Permissions depend on this."  # introduce the command
    run_example "Example 1 of 2: Who am I?" "Prints your user id (uid), group id (gid) and groups." "id" "id" "" ""  # plain use
    run_example "Example 2 of 2: Group names with -Gn" "-G lists all your groups and -n shows them as names instead of numbers." "id -Gn" "id" "-G" ""  # use with an option
}  # end of learn_id

# ---------------------------------- MENUS --------------------------------------------
# command_menu: show the commands of a topic and start the chosen lesson.
#   $1 topic title; the remaining arguments look like "command|short description"
command_menu() {  # define the generic command menu
    local topic="$1"; shift  # take the title, keep the remaining arguments
    local items=("$@") choice i  # store the command entries in an array
    while true; do  # keep showing the menu until the learner goes back
        echo; echo -e "${BOLD}${CYAN}--- ${topic}: choose a command to learn ---${RESET}"  # menu heading
        for i in "${!items[@]}"; do  # go through every entry by index
            echo "  $((i + 1))) ${items[$i]%%|*} - ${items[$i]#*|}"  # print number, command and description
        done  # end of the listing loop
        echo "  b) Back to the topic menu"  # offer a way back
        read -r -p "Your choice: " choice || return  # read the choice; go back if input ended
        if [[ "$choice" =~ ^[bB]$ ]]; then  # learner asked to go back
            return  # leave this menu
        elif [[ "$choice" =~ ^[0-9]+$ ]] && (( 10#$choice >= 1 && 10#$choice <= ${#items[@]} )); then  # a valid number
            "learn_${items[$((10#$choice - 1))]%%|*}"  # call the matching lesson, e.g. learn_pwd
        else  # anything else is wrong
            error_msg "'${choice}' is not a valid choice. Type a number from 1 to ${#items[@]}, or b to go back."  # explain the problem
        fi  # end of the choice check
    done  # end of the menu loop
}  # end of command_menu

main_menu() {  # the top-level topic menu
    local choice  # the learner's choice
    while true; do  # keep going until the learner quits
        echo; echo -e "${BOLD}${CYAN}=========== TOPIC MENU ===========${RESET}"  # menu heading
        echo "  1) The Linux file system and file paths"  # topic 1
        echo "  2) Manipulating files and directories"  # topic 2
        echo "  3) Text processing"  # topic 3
        echo "  4) File permissions"  # topic 4
        echo "  q) Quit"  # exit option
        read -r -p "Choose a topic: " choice || goodbye  # read the choice; leave if input ended
        case "$choice" in  # decide what to do
            1) command_menu "The Linux file system and file paths" "pwd|print the current working directory" "ls|list the contents of a directory" "cd|change the working directory" "find|search for files and directories" ;;  # topic 1 commands
            2) command_menu "Manipulating files and directories" "mkdir|create a new directory" "touch|create an empty file" "cat|display the contents of small files" "less|display huge files page by page" "cp|copy files and directories" ;;  # topic 2 commands
            3) command_menu "Text processing" "grep|search for matching lines" "sed|stream editor for transforming text" "awk|pattern scanning and processing" "tr|translate or delete characters" "cut|cut out sections of each line" ;;  # topic 3 commands
            4) command_menu "File permissions" "chmod|change file permissions" "chown|change file ownership" "stat|show file details" "id|show your user and groups" ;;  # topic 4 commands
            q|Q) goodbye ;;  # the learner wants to leave
            *) error_msg "'${choice}' is not a valid topic. Please type 1, 2, 3, 4 or q." ;;  # wrong choice: explain and loop again
        esac  # end of the case
    done  # end of the main loop
}  # end of main_menu

# ---------------------------------- MAIN ---------------------------------------------
echo -e "${BOLD}${GREEN}Welcome to bash_tutorial.sh - learn Bash by doing!${RESET}"  # welcome banner
echo "You will pick a topic, pick a command, then type real commands and see their output."  # explain how it works
echo "Everything runs offline in your own practice folder, so you cannot break anything important."  # reassure the learner
echo  # blank line for spacing
setup_directory  # step 1: ask for, create and enter the workspace
create_examples  # step 2: silently create file1.txt, file2.txt, dir1, dir2 and dir2/file3.txt
echo -e "${GREEN}Your workspace '${LEARN_DIR}' is ready with practice files and folders.${RESET}"  # tell the learner it is ready
main_menu  # step 3 onwards: topics, commands, examples
