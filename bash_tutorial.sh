#!/bin/bash
###############################################################################
# Script name : bash_tutorial.sh
# Course      : MSB7103 Bio-Unix and Shell Scripting (MSc Bioinformatics)
# Lecturer    : Hakiimu Kawalya
# Purpose     : An interactive, offline tutorial that walks a beginner through
#               the Linux file system, manipulating files and directories,
#               text processing and file permissions. The learner types each
#               command themselves, the script runs it and shows the output.
#
# GROUP MEMBERS
#   1. Name       : Etap Paska
#      Student No : 2600723459
#      Reg No     : 2026/HD07/23459U
#      Email      : etapaska@gmail.com

#   2. Name       : Ayuro Hope Martha
#      Student No : 2600723453
#      Reg No     : 2026/HD07/23453U
#      Email      : ayuroh83@gmail.com

#   3. Name       : Ibudi Oscar
#     Student No  : 
#      Reg No     : 
#      Email      : 
#
# How to run  : chmod +x bash_tutorial.sh   then   ./bash_tutorial.sh
###############################################################################

# ---------------------------- Colours for output -----------------------------
# bright green, used for success messages
GREEN='\033[1;32m'
# bright red, used for error messages
RED='\033[1;31m'
# bright yellow, used for the command the learner should type
YELLOW='\033[1;33m'
# bright cyan, used for headings
CYAN='\033[1;36m'
# switches the colour back to the terminal default
RESET='\033[0m'

# store the learner's username, used in the chown lesson
ME=$(whoami)
# make a temporary file (outside the practice folder) to hold each command's output
TMPOUT=$(mktemp)
# delete that temporary file automatically when the tutorial ends
trap 'rm -f "$TMPOUT"' EXIT

# ---------------------------- Helper functions -------------------------------

# Prints a coloured heading surrounded by a line, to separate screens
# start of the heading function
heading() {
    # blank line for spacing
    echo
    # top border
    echo -e "${CYAN}==========================================================${RESET}"
    # the heading text passed to the function
    echo -e "${CYAN}  $1${RESET}"
    # bottom border
    echo -e "${CYAN}==========================================================${RESET}"
# end of the heading function
}

# Prints a red error message passed in as the first argument
# start of the error_msg function
error_msg() {
    # show the message in red
    echo -e "${RED}ERROR: $1${RESET}"
# end of the error_msg function
}

# Ends the tutorial politely (also used if the learner presses Ctrl+D)
# start of the exit_tutorial function
exit_tutorial() {
    # blank line for spacing
    echo
    # tell learner where their files are
    echo -e "${GREEN}Well done! Your practice files are kept in: $WORKDIR${RESET}"
    # farewell message
    echo -e "${GREEN}Goodbye and happy scripting!${RESET}"
    # stop the script with a success status
    exit 0
# end of the exit_tutorial function
}

# Waits for the learner to press Enter before moving on
# start of the pause function
pause() {
    # wait for Enter; quit cleanly on Ctrl+D
    read -r -p "Press Enter to continue..." || exit_tutorial
# end of the pause function
}

# Checks a typed command for things that are not safe to run in a lesson.
# Prints the reason and returns 0 (true) if the command must be refused.
#   $1 = the command the learner typed
# start of the unsafe_cmd function
unsafe_cmd() {
    # store the typed command
    local cmd="$1"
    # ; & and > chain commands, run them in the background or overwrite files
    if [[ "$cmd" == *";"* || "$cmd" == *"&"* || "$cmd" == *">"* ]]; then
        # explain the problem
        error_msg "Please type just the one command shown. The symbols ; & and > are not used here."
        # refuse the command
        return 0
    # end of the symbol check
    fi
    # backticks and $( ) run a hidden second command inside the first
    if [[ "$cmd" == *'`'* || "$cmd" == *'$('* ]]; then
        # explain the problem
        error_msg "Backticks and \$( ) are not used in this lesson."
        # refuse the command
        return 0
    # end of the hidden-command check
    fi
    # commands that delete, move or affect the whole computer are refused anywhere
    if [[ " $cmd " =~ [[:space:]\|](rm|rmdir|mv|sudo|su|dd|mkfs|shutdown|reboot|kill)[[:space:]] ]]; then
        # explain the problem
        error_msg "The command '${BASH_REMATCH[1]}' is not allowed in this tutorial."
        # refuse the command
        return 0
    # end of the blocked-command check
    fi
    # find can delete or run other commands, so those options are refused too
    if [[ " $cmd" =~ [[:space:]]-(delete|exec|execdir|ok|okdir)([[:space:]]|$) ]]; then
        # explain the problem
        error_msg "The find option '-${BASH_REMATCH[1]}' is not allowed in this tutorial."
        # refuse the command
        return 0
    # end of the find-option check
    fi
    # nothing unsafe was found
    return 1
# end of the unsafe_cmd function
}

# Runs one practice example.
#   $1 = explanation of the example
#   $2 = the example command the learner should type
#   $3 = the command name that must be used
#   $4 = (optional) a command the tutorial runs afterwards to show the result
#   $5 = (optional) a subdirectory the learner is placed in before typing
# start of the practice function
practice() {
    # store the explanation
    local explanation="$1"
    # store the suggested command
    local example="$2"
    # store the command being taught
    local keyword="$3"
    # store the follow-up check command (may be empty)
    local check="$4"
    # store the starting subdirectory (may be empty)
    local start_dir="$5"
    # will hold what the learner types
    local user_cmd
    # blank line for spacing
    echo
    # show the explanation (-e lets \n work)
    echo -e "$explanation"
    # show the command to type in yellow
    echo -e "Type this command: ${YELLOW}$example${RESET}"
    # remind learner how to skip
    echo "(Type 'skip' to move to the next example)"
    # keep asking until a valid command runs
    while true; do
        # put the learner in the right folder before each try
        cd "$WORKDIR/$start_dir" || exit 1
        # prompt that looks like a real terminal
        read -r -e -p "$ME@bash_tutorial:$(basename "$(pwd)")\$ " user_cmd || exit_tutorial
        # if nothing was typed
        if [[ -z "$user_cmd" ]]; then
            # explain the problem
            error_msg "You did not type anything. Please try again."
            # ask again
            continue
        # end of empty-input check
        fi
        # if the learner wants to skip
        if [[ "$user_cmd" == "skip" ]]; then
            # confirm the skip
            echo "Skipping this example."
            # leave the loop
            break
        # end of skip check
        fi
        # refuse anything unsafe (the helper explains why)
        if unsafe_cmd "$user_cmd"; then
            # ask again
            continue
        # end of safety check
        fi
        # the taught command must appear as a whole word
        if [[ ! " $user_cmd " =~ [[:space:]\|]$keyword[[:space:]] ]]; then
            # explain the problem
            error_msg "This lesson teaches '$keyword', so your command must use '$keyword'."
            # ask the learner to try again
            echo "Please try again."
            # ask again
            continue
        # end of keyword check
        fi
        # label the start of the output
        echo -e "${GREEN}--- Output ---${RESET}"
        # run exactly what the learner typed and save what it prints in the temporary file;
        # input comes from /dev/null so a command with no file (e.g. "tr a-z A-Z") cannot hang
        eval "$user_cmd" < /dev/null > "$TMPOUT" 2>&1
        # save the result code (0 means it worked, any other number means an error)
        local status=$?
        # show the learner what the command printed
        cat "$TMPOUT"
        # examples with no follow-up check (except cd) are meant to print something
        local expects_output=false
        # cd and commands with a follow-up check work silently
        if [[ -z "$check" && "$keyword" != "cd" ]]; then
            # this example should print something
            expects_output=true
        # end of the expects-output check
        fi
        # if the command worked but printed nothing when it should have
        if [[ $status -eq 0 && ! -s "$TMPOUT" && "$expects_output" == true ]]; then
            # label the end of the output
            echo -e "${GREEN}--------------${RESET}"
            # explain the problem
            error_msg "Your command printed nothing, but this one should print something."
            # tell the learner what to check
            echo "Compare it with the yellow command: did you leave out a file name (or the < file)?"
            # let the learner try again
            continue
        # end of the missing-output check
        fi
        # if the command printed nothing at all
        if [[ ! -s "$TMPOUT" ]]; then
            # reassure the learner that a silent command is normal
            echo "(Nothing was printed. That is normal: many commands work"
            # second half of the reassurance
            echo "silently when they succeed.)"
        # end of the empty-output check
        fi
        # label the end of the output
        echo -e "${GREEN}--------------${RESET}"
        # cd prints nothing, so show where we ended up (only if it worked)
        if [[ "$keyword" == "cd" && $status -eq 0 ]]; then
            # print the folder the learner has moved into
            echo -e "You have moved. You are now in this folder: ${YELLOW}$(pwd)${RESET}"
        # end of cd check
        fi
        # if the command failed
        if [[ $status -ne 0 ]]; then
            # explain
            error_msg "That command gave an error (see the message above)."
            # tell the learner what to check
            echo "Check the spelling and spaces, then try again."
            # let the learner try again
            continue
        # end of status check
        fi
        # if there is a follow-up command to show the result
        if [[ -n "$check" ]]; then
            # go back to the starting folder first
            cd "$WORKDIR/$start_dir" || exit 1
            # tell the learner what is being run
            echo -e "To show you what changed, the tutorial now runs: ${YELLOW}$check${RESET}"
            # run the check command
            eval "$check"
        # end of check block
        fi
        # praise a successful command
        echo -e "${GREEN}Great, the command ran successfully!${RESET}"
        # leave the loop
        break
    # end of the while loop
    done
    # always go back to the practice directory
    cd "$WORKDIR" || exit 1
# end of the practice function
}

# Gives the learner one optional challenge at the end of a lesson.
# The answer is NOT shown. The learner can type 'skip' to move on.
#   $1 = the task the learner must solve
#   $2 = the command name that must be used
#   $3 = one correct answer (shown only if the learner skips)
#   $4 = a hint shown after a wrong attempt
#   $5 = (optional) a test that is true when the task is done; if empty, the
#        learner's output is compared with the output of the correct answer
#   $6 = (optional) a subdirectory the learner is placed in before typing
#   $7 = (optional) a command run silently first, to reset the practice files
# start of the challenge function
challenge() {
    # store the task text
    local task="$1"
    # store the command being tested
    local keyword="$2"
    # store one correct answer
    local answer="$3"
    # store the hint
    local hint="$4"
    # store the test used to mark the answer (may be empty)
    local check="$5"
    # store the starting subdirectory (may be empty)
    local start_dir="$6"
    # store the silent reset command (may be empty)
    local setup="$7"
    # will hold what the learner types
    local user_cmd
    # will hold the output the correct answer gives
    local expected
    # go to the practice folder
    cd "$WORKDIR" || exit 1
    # if there is a reset command
    if [[ -n "$setup" ]]; then
        # run it silently so the challenge always starts the same way
        eval "$setup" > /dev/null 2>&1
    # end of the reset check
    fi
    # only for challenges marked by comparing output (no test given)
    if [[ -z "$check" ]]; then
        # work out the output of the correct answer, without showing it
        expected=$(cd "$WORKDIR/$start_dir" && eval "$answer" < /dev/null 2>&1)
    # end of the expected-output step
    fi
    # blank line for spacing
    echo
    # challenge banner
    echo -e "${CYAN}*** CHALLENGE (optional) - try it on your own ***${RESET}"
    # show the task in yellow
    echo -e "${YELLOW}$task${RESET}"
    # explain that the answer is hidden and skipping is allowed
    echo "The answer is not shown this time. If you are not sure, type 'skip' to go on."
    # keep asking until the learner is right or skips
    while true; do
        # put the learner in the right folder before each try
        cd "$WORKDIR/$start_dir" || exit 1
        # prompt that looks like a real terminal
        read -r -e -p "$ME@bash_tutorial:$(basename "$(pwd)")\$ " user_cmd || exit_tutorial
        # if nothing was typed
        if [[ -z "$user_cmd" ]]; then
            # explain the problem
            error_msg "You did not type anything. Type a command, or 'skip' to go on."
            # ask again
            continue
        # end of empty-input check
        fi
        # if the learner does not know the answer
        if [[ "$user_cmd" == "skip" ]]; then
            # reassure the learner and show one correct answer
            echo -e "No problem. One correct answer is: ${YELLOW}$answer${RESET}"
            # leave the challenge
            break
        # end of skip check
        fi
        # refuse anything unsafe (the helper explains why)
        if unsafe_cmd "$user_cmd"; then
            # ask again
            continue
        # end of safety check
        fi
        # the tested command must appear as a whole word
        if [[ ! " $user_cmd " =~ [[:space:]\|]$keyword[[:space:]] ]]; then
            # explain the problem
            error_msg "This challenge is about '$keyword', so your command must use '$keyword'."
            # ask the learner to try again
            echo "Please try again."
            # ask again
            continue
        # end of keyword check
        fi
        # remember the learner's command so a test can look at it
        LAST_CMD="$user_cmd"
        # label the start of the output
        echo -e "${GREEN}--- Output ---${RESET}"
        # run the learner's command and save what it prints (input from /dev/null so it cannot hang)
        eval "$user_cmd" < /dev/null > "$TMPOUT" 2>&1
        # save the result code (0 means it worked)
        local status=$?
        # show the learner what the command printed
        cat "$TMPOUT"
        # label the end of the output
        echo -e "${GREEN}--------------${RESET}"
        # if the command itself gave an error
        if [[ $status -ne 0 ]]; then
            # explain the problem
            error_msg "That command gave an error (see the message above)."
            # give the hint
            echo "Hint: $hint"
            # ask again
            continue
        # end of status check
        fi
        # if a test was given, use it to mark the answer
        if [[ -n "$check" ]]; then
            # run the test; it is true only when the task was done correctly
            if eval "$check"; then
                # praise the learner
                echo -e "${GREEN}Correct! You solved it on your own. Well done!${RESET}"
                # leave the challenge
                break
            # end of the test
            fi
        # otherwise compare the learner's output with the correct output
        elif [[ "$(cat "$TMPOUT")" == "$expected" ]]; then
            # praise the learner
            echo -e "${GREEN}Correct! You solved it on your own. Well done!${RESET}"
            # leave the challenge
            break
        # end of the marking
        fi
        # tell the learner the answer is not right yet
        error_msg "Not quite right yet."
        # give the hint
        echo "Hint: $hint"
        # remind the learner they can skip
        echo "Try again, or type 'skip' to see an answer and go on."
    # end of the while loop
    done
    # always go back to the practice directory
    cd "$WORKDIR" || exit 1
# end of the challenge function
}

# ------------------- STEP 1: Directory setup ---------------------------------
# clear the screen for a clean start
clear
# show the welcome banner
heading "Welcome to the Interactive Bash Tutorial"
# short introduction
echo "This tutorial lets you practise real bash commands step by step."
# explain what bash and the terminal are
echo "Bash is the language you use to give instructions to a Linux computer by typing."
# explain how each lesson works (step 1)
echo "How each lesson works:"
# step 1 of a lesson
echo "  1. Read the short explanation."
# step 2 of a lesson
echo "  2. Type the command shown in yellow exactly as it appears, then press Enter."
# step 3 of a lesson
echo "  3. Look at the result printed between the '--- Output ---' lines."
# tip about spaces and capital letters
echo "Tip: spaces and capital letters matter in bash, so copy the command carefully."
# explain the first step
echo "First, choose a name for a new folder (also called a directory) for your practice files."
# keep asking until a valid name is given
while true; do
    # ask for the directory name
    read -r -p "Enter a name for your practice directory: " DIRNAME || exit 0
    # if nothing was typed
    if [[ -z "$DIRNAME" ]]; then
        # explain the problem
        error_msg "You did not type a name. Please type a directory name, for example: practice"
    # only letters, numbers, _ . and - are allowed, and the name must not start with . or -
    # (this also refuses "." and "..", which would point at folders that already hold your files)
    elif [[ ! "$DIRNAME" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]*$ ]]; then
        # explain the problem
        error_msg "'$DIRNAME' is not allowed. Use letters, numbers, _ . or - only, and do not start with . or -. For example: practice"
    # if a FILE (not a directory) already has this name
    elif [[ -e "$DIRNAME" && ! -d "$DIRNAME" ]]; then
        # explain the problem
        error_msg "A file called '$DIRNAME' already exists. Choose another name."
    # if a folder exists that this tutorial did not make and that is not empty
    elif [[ -d "$DIRNAME" && ! -e "$DIRNAME/.bash_tutorial_workspace" && -n "$(ls -A "$DIRNAME")" ]]; then
        # explain the problem: the lessons overwrite and delete practice files
        error_msg "The folder '$DIRNAME' already holds files that this tutorial did not make."
        # second half of the explanation
        echo "The lessons change and delete practice files, so please choose a new name."
    # otherwise the name is fine
    else
        # leave the loop
        break
    # end of the checks
    fi
# end of the while loop
done
# check whether the directory does NOT exist yet (! means "not")
if [[ ! -d "$DIRNAME" ]]; then
    # create it silently, hiding any output
    mkdir "$DIRNAME" > /dev/null 2>&1
# end of the existence check (an existing folder is simply reused)
fi
# move into it, or stop if that fails
cd "$DIRNAME" || { error_msg "Could not enter $DIRNAME"; exit 1; }
# remember the full path of the practice directory
WORKDIR=$(pwd)
# leave a hidden marker so a later run knows this folder is safe to reuse
touch .bash_tutorial_workspace

# ------------- STEP 2: Example files and subdirectories (silent) -------------
# create file1.txt as an empty file
touch file1.txt > /dev/null 2>&1
# write the first 5 animals into file2.txt, one per line (> starts a fresh file)
printf "%s\n" Lion Elephant Giraffe Zebra Cheetah > file2.txt 2>/dev/null
# add the next 5 animals to the end of file2.txt (>> adds without erasing)
printf "%s\n" Hippo Leopard Buffalo Gorilla Crocodile >> file2.txt 2>/dev/null
# create the two subdirectories
mkdir -p dir1 dir2 > /dev/null 2>&1
# write the first 5 plants into dir2/file3.txt, one per line
printf "%s\n" Mango Banana Cassava Coffee Papyrus > dir2/file3.txt 2>/dev/null
# add the next 5 plants to the end of dir2/file3.txt
printf "%s\n" Sugarcane Maize Jackfruit Avocado Sorghum >> dir2/file3.txt 2>/dev/null


# =============================================================================
#                  TOPIC 1: THE LINUX FILE SYSTEM AND FILE PATHS
# =============================================================================

# Lesson for pwd
# start of the learn_pwd function
learn_pwd() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "pwd - show where you are"
    # concept
    echo "Linux arranges folders like an upside-down tree that starts at / (the root)."
    # concept
    echo "The folder you are working in right now is called your 'current directory'."
    # explanation the learner will read
    msg="Example 1: pwd prints the address (path) of the folder you are in. A path lists\n"
    # add line 2 of the text
    msg+="the folders you pass through, starting from /, separated by /."
    # first example
    practice "$msg" "pwd" "pwd"
    # explanation the learner will read
    msg="Example 2: The tutorial has now placed you inside dir2. Type pwd again\n"
    # add line 2 of the text
    msg+="and notice that /dir2 has been added to the end of the path."
    # second example, run from dir2
    practice "$msg" "pwd" "pwd" "" "dir2"
    # the task the learner must solve
    task="You have been placed inside dir1. Show the full path of the directory you are in."
    # the hint shown after a wrong attempt
    hint="It is the same command you just practised, with nothing after it."
    # optional challenge: the learner solves a pwd task without seeing the answer
    challenge "$task" "pwd" "pwd" "$hint" "" "dir1"
    # wait before returning to the menu
    pause
# end of the learn_pwd function
}

# Lesson for ls
# start of the learn_ls function
learn_ls() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "ls - see what is inside a directory"
    # explanation the learner will read
    msg="Example 1: ls with no options shows the names of the files and directories\n"
    # add line 2 of the text
    msg+="in your current directory. You should see dir1, dir2, file1.txt and file2.txt."
    # basic example
    practice "$msg" "ls" "ls"
    # explanation the learner will read
    msg="Example 2 (with an option): An option is an extra setting that starts with -.\n"
    # add line 2 of the text
    msg+="-l gives a 'long' list with more detail: who may use each item (permissions),\n"
    # add line 3 of the text
    msg+="its owner, its size and the date it was last changed."
    # -l option example
    practice "$msg" "ls -l" "ls"
    # explanation the learner will read
    msg="Example 3 (with an option): -a shows ALL items, including hidden ones whose names\n"
    # add line 2 of the text
    msg+="start with a dot. '.' means this folder and '..' means the directory above it."
    # -a option example
    practice "$msg" "ls -a" "ls"
    # the task the learner must solve
    task="Without moving, list what is inside the directory dir2."
    # the hint shown after a wrong attempt
    hint="Type ls followed by a space and the name of the directory you want to look inside."
    # optional challenge: the learner solves a ls task without seeing the answer
    challenge "$task" "ls" "ls dir2" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_ls function
}

# Lesson for cd
# start of the learn_cd function
learn_cd() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "cd - move to another directory"
    # concept
    echo "You can give cd a full address that starts with / (it works from anywhere), or"
    # second half of the path explanation
    echo "a short address that starts from the folder you are in now."
    # explanation the learner will read
    msg="Example 1: Move into the directory dir2, which is inside the directory you are in now."
    # relative path example
    practice "$msg" "cd dir2" "cd"
    # explanation the learner will read
    msg="Example 2: '..' means the directory that contains the one you are in,\n"
    # add line 2 of the text
    msg+="so this moves you one level up."
    # parent directory example
    practice "$msg" "cd .." "cd"
    # explanation the learner will read
    msg="Example 3: '~' is a shortcut for your home directory, your personal directory on the computer."
    # home directory example
    practice "$msg" "cd ~" "cd"
    # explain the reset
    echo "Note: after each example the tutorial brings you back to your practice directory."
    # the task the learner must solve
    task="Move into the directory dir1."
    # the hint shown after a wrong attempt
    hint="Type cd, a space, then the name of the directory."
    # the test that is true when the task is done
    test='[[ "$(pwd)" == "$WORKDIR/dir1" ]]'
    # optional challenge: the learner solves a cd task without seeing the answer
    challenge "$task" "cd" "cd dir1" "$hint" "$test"
    # wait before returning to the menu
    pause
# end of the learn_cd function
}

# Lesson for find
# start of the learn_find function
learn_find() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "find - locate files and directories"
    # concept
    echo "find searches a directory, and every directory inside it,"
    # second half of the concept
    echo "for items that match what you ask for."
    # explanation the learner will read
    msg="Example 1 (with an option): '.' means start searching here. -name looks for a name.\n"
    # add line 2 of the text
    msg+="'*' stands for any characters, so '*.txt' means any name ending in .txt."
    # -name example
    practice "$msg" "find . -name \"*.txt\"" "find"
    # explanation the learner will read
    msg="Example 2 (with an option): -type d keeps only directories (folders)."
    # -type example
    practice "$msg" "find . -type d" "find"
    # the task the learner must solve
    task="Starting from here, find the file called file3.txt."
    # the hint shown after a wrong attempt
    hint="Use find, then . (start here), then -name and the file name."
    # optional challenge: the learner solves a find task without seeing the answer
    challenge "$task" "find" "find . -name file3.txt" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_find function
}

# =============================================================================
#                 TOPIC 2: MANIPULATING FILES AND DIRECTORIES
# =============================================================================

# Lesson for mkdir
# start of the learn_mkdir function
learn_mkdir() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "mkdir - make new directories"
    # explanation the learner will read
    msg="Example 1: Give mkdir a name and it creates a directory with that name."
    # basic example
    practice "$msg" "mkdir results" "mkdir" "ls"
    # explanation the learner will read
    msg="Example 2 (with an option): -p creates a directory inside a directory inside a directory\n"   
    # add line 2 of the text
    msg+="in one step, and gives no error if some of them already exist."
    # -p example
    practice "$msg" "mkdir -p projects/malaria/data" "mkdir" "find projects -type d"
    # the task the learner must solve
    task="Make a new directory called data."
    # the hint shown after a wrong attempt
    hint="Type mkdir, a space, then the new directory name."
    # the test that is true when the task is done
    test='[[ -d "$WORKDIR/data" ]]'
    # optional challenge: the learner solves a mkdir task without seeing the answer
    challenge "$task" "mkdir" "mkdir data" "$hint" "$test" "" "rm -rf data"
    # wait before returning to the menu
    pause
# end of the learn_mkdir function
}

# Lesson for touch
# start of the learn_touch function
learn_touch() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "touch - make new empty files"
    # explanation the learner will read
    msg="Example 1: touch followed by a name creates an empty file with that name."
    # single file example
    practice "$msg" "touch notes.txt" "touch" "ls"
    # explanation the learner will read
    msg="Example 2: Type several names, separated by spaces, to create many files at once."
    # multiple files example
    practice "$msg" "touch sample1.txt sample2.txt sample3.txt" "touch" "ls"
    # the task the learner must solve
    task="Make a new empty file called results.txt."
    # the hint shown after a wrong attempt
    hint="Type touch, a space, then the new file name."
    # the test that is true when the task is done
    test='[[ -f "$WORKDIR/results.txt" && ! -s "$WORKDIR/results.txt" ]]'
    # optional challenge: the learner solves a touch task without seeing the answer
    challenge "$task" "touch" "touch results.txt" "$hint" "$test" "" "rm -f results.txt"
    # wait before returning to the menu
    pause
# end of the learn_touch function
}

# Lesson for cat
# start of the learn_cat function
learn_cat() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "cat - show what is written in a file"
    # explanation the learner will read
    msg="Example 1: cat prints everything in a file to the screen.\n"
    # add line 2 of the text
    msg+="file2.txt holds the 10 animal names."
    # basic example
    practice "$msg" "cat file2.txt" "cat"
    # explanation the learner will read
    msg="Example 2 (with an option): -n puts a line number in front of every line."
    # -n option example
    practice "$msg" "cat -n dir2/file3.txt" "cat"
    # explanation the learner will read
    msg="Example 3: Give cat two files and it prints one after the other, joined together."
    # joining files example
    practice "$msg" "cat file2.txt dir2/file3.txt" "cat"
    # the task the learner must solve
    task="Show everything in dir2/file3.txt with a number in front of each line."
    # the hint shown after a wrong attempt
    hint="Remember the option that adds line numbers, and the file is inside dir2."
    # optional challenge: the learner solves a cat task without seeing the answer
    challenge "$task" "cat" "cat -n dir2/file3.txt" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_cat function
}

# Lesson for cp
# start of the learn_cp function
learn_cp() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "cp - make duplicates of files and folders"
    # explanation the learner will read
    msg="Example 1: cp ORIGINAL NEW-NAME makes a copy. If a file with the new name already\n"
    # add line 2 of the text
    msg+="exists, it is overwritten (replaced), so be careful."
    # file copy example
    practice "$msg" "cp file2.txt animals_copy.txt" "cp" "cat animals_copy.txt"
    # explanation the learner will read
    msg="Example 2 (with an option): To copy a folder you must add -r, which tells cp to\n"
    # add line 2 of the text
    msg+="copy the folder AND everything inside it."
    # -r example
    practice "$msg" "cp -r dir2 dir2_backup" "cp" "ls dir2_backup"
    # the task the learner must solve
    task="Make a copy of file2.txt and call the copy animals_backup.txt."
    # the hint shown after a wrong attempt
    hint="cp needs the original name first, then the new name."
    # the test that is true when the task is done
    test='cmp -s "$WORKDIR/file2.txt" "$WORKDIR/animals_backup.txt"'
    # command that removes any old copy so the challenge starts fresh
    local reset="rm -f animals_backup.txt"
    # optional challenge: the learner solves a cp task without seeing the answer
    challenge "$task" "cp" "cp file2.txt animals_backup.txt" "$hint" "$test" "" "$reset"
    # wait before returning to the menu
    pause
# end of the learn_cp function
}

# =============================================================================
#                          TOPIC 3: TEXT PROCESSING
# =============================================================================

# Lesson for sed
# start of the learn_sed function
learn_sed() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "sed - find and change text"
    # concept
    echo "sed reads a file one line at a time and changes the text before printing it."
    # important warning
    echo "Your file itself is NOT changed: only what is printed on screen changes."
    # explanation the learner will read
    msg="Example 1: 's/old/new/' means swap the old word for the new word.\n"
    # add line 2 of the text
    msg+="Here 'Lion' is replaced by 'LION'."
    # substitution example
    practice "$msg" "sed 's/Lion/LION/' file2.txt" "sed"
    # explanation the learner will read
    msg="Example 2 (with an option): -n tells sed to print nothing unless asked, and\n"
    # add line 2 of the text
    msg+="'2,4p' asks it to print (p) lines 2 to 4. So only lines 2 to 4 appear."
    # -n option example
    practice "$msg" "sed -n '2,4p' file2.txt" "sed"
    # explanation the learner will read
    msg="Example 3: 'd' means delete. '/Maize/d' removes any line containing Maize\n"
    # add line 2 of the text
    msg+="from what is printed."
    # delete example
    practice "$msg" "sed '/Maize/d' dir2/file3.txt" "sed"
    # the task the learner must solve
    task="Print ONLY line 5 of file2.txt."
    # the hint shown after a wrong attempt
    hint="Use -n so nothing prints by itself, and 'Np' where N is the line number."
    # optional challenge: the learner solves a sed task without seeing the answer
    challenge "$task" "sed" "sed -n '5p' file2.txt" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_sed function
}

# Lesson for awk
# start of the learn_awk function
learn_awk() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "awk - work with lines and columns"
    # concept
    echo "awk breaks each line into words or columns: \$1 is the 1st, \$2 the 2nd, and so on."
    # concept
    echo "\$0 means the whole line, and NR means the line number."
    # explanation the learner will read
    msg="Example 1: Print each line number (NR) followed by the whole line (\$0)."
    # NR example
    practice "$msg" "awk '{print NR, \$0}' file2.txt" "awk"
    # explanation the learner will read
    msg="Example 2: A test placed before the { } decides which lines are printed.\n"
    # add line 2 of the text
    msg+="NR==3 means 'only when the line number is 3'."
    # condition example
    practice "$msg" "awk 'NR==3 {print}' dir2/file3.txt" "awk"
    # explanation the learner will read
    msg="Example 3 (with an option): -v gives a name to a piece of text\n"
    # add the example name to the text
    msg+="(here title = Animal list).\n"
    # add line 2 of the text
    msg+="BEGIN means 'do this once, before reading the file', so the title is printed\n"
    # add line 3 of the text
    msg+="first, followed by every line of the file."
    # -v option example
    practice "$msg" "awk -v title=\"Animal list\" 'BEGIN {print title} {print}' file2.txt" "awk"
    # the task the learner must solve
    task="Print ONLY line 7 of dir2/file3.txt."
    # the hint shown after a wrong attempt
    hint="NR is the line number. Put a test like NR==3 before {print}, but use 7."
    # optional challenge: the learner solves a awk task without seeing the answer
    challenge "$task" "awk" "awk 'NR==7 {print}' dir2/file3.txt" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_awk function
}

# Lesson for tr
# start of the learn_tr function
learn_tr() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "tr - swap or remove single characters"
    # concept
    echo "tr changes or removes single letters. It cannot open a file by itself, so we feed it one:"
    # concept
    echo "  <  means 'take the input from this file'."
    # explain the pipe symbol
    echo "  |  (the pipe) means 'pass the output of the first command into the second'."
    # explanation the learner will read
    msg="Example 1: Change every lowercase letter into its uppercase partner."
    # translate example
    practice "$msg" "tr 'a-z' 'A-Z' < file2.txt" "tr"
    # explanation the learner will read
    msg="Example 2 (with an option): -d means delete. cat prints the plant list, the pipe |\n"
    # add line 2 of the text
    msg+="passes it to tr, and tr removes every letter 'a'."
    # -d option example
    practice "$msg" "cat dir2/file3.txt | tr -d 'a'" "tr"
    # the task the learner must solve
    task="Print the animals in file2.txt with every letter 'e' removed."
    # the hint shown after a wrong attempt
    hint="Use the option that deletes, and feed the file in with < or a pipe."
    # optional challenge: the learner solves a tr task without seeing the answer
    challenge "$task" "tr" "tr -d 'e' < file2.txt" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_tr function
}

# Lesson for cut
# start of the learn_cut function
learn_cut() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "cut - pull out part of each line"
    # explanation the learner will read
    msg="Example 1 (with an option): -c picks characters by position. -c1-3 keeps the\n"
    # add line 2 of the text
    msg+="1st to 3rd characters, so only the first three letters of each animal show."
    # -c option example
    practice "$msg" "cut -c1-3 file2.txt" "cut"
    # explanation the learner will read
    msg="Example 2 (with options): -d' ' says the columns are separated by spaces, and -f1\n"
    # add line 2 of the text
    msg+="keeps only the 1st column. ls -l describes file2.txt, the pipe | passes that\n"
    # add line 3 of the text
    msg+="line to cut, and cut keeps only the first column: the permissions."
    # -d and -f example
    practice "$msg" "ls -l file2.txt | cut -d' ' -f1" "cut"
    # the task the learner must solve
    task="Print only the FIRST letter of each plant in dir2/file3.txt."
    # the hint shown after a wrong attempt
    hint="Use -c with the position of the character you want."
    # optional challenge: the learner solves a cut task without seeing the answer
    challenge "$task" "cut" "cut -c1 dir2/file3.txt" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_cut function
}

# =============================================================================
#                          TOPIC 4: FILE PERMISSIONS
# =============================================================================

# Lesson for reading permissions with ls -l
# start of the learn_ls_perm function
learn_ls_perm() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "ls -l - read the permissions of a file"
    # concept
    echo "In 'ls -l' output, the first character is '-' for a file or 'd' for a directory."
    # concept
    echo "After it come nine letters or dashes, e.g. rw-r--r--, split into three sets of three:"
    # concept
    echo "  user (owner) | group | others,  where r = read, w = write, x = execute."
    # concept
    echo "The next columns show the owner of the file and its group."
    # single file example
    practice "Example 1 (with an option): Show the permissions of one file." "ls -l file2.txt" "ls"
    # explanation the learner will read
    msg="Example 2 (with an option): Show the permissions of everything in the folder.\n"
    # add line 2 of the text
    msg+="Lines starting with 'd' are directories."
    # whole folder example
    practice "$msg" "ls -l" "ls"
    # the task the learner must solve
    task="Show the permissions of file1.txt only."
    # the hint shown after a wrong attempt
    hint="Use the long-list option, then the file name."
    # optional challenge: the learner solves a ls -l task without seeing the answer
    challenge "$task" "ls" "ls -l file1.txt" "$hint"
    # wait before returning to the menu
    pause
# end of the learn_ls_perm function
}

# Lesson for chmod
# start of the learn_chmod function
learn_chmod() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "chmod - change who can read, write or run a file"
    # concept
    echo "Letters: u = user (owner), g = group, o = others, a = all."
    # concept
    echo "Signs:   + adds a permission, - removes it, = sets it exactly."
    # explanation the learner will read
    msg="Example 1: 'u+x' adds (+) execute (x) for the user (u).\n"
    # add line 2 of the text
    msg+="Execute means permission to run the file as a program."
    # symbolic add example
    practice "$msg" "chmod u+x file1.txt" "chmod" "ls -l file1.txt"
    # explanation the learner will read
    msg="Example 2: Several changes at once, separated by a comma. Read and write are\n"
    # add line 2 of the text
    msg+="added for user and group, and execute is removed from others."
    # combined example
    practice "$msg" "chmod ug+rw,o-x file1.txt" "chmod" "ls -l file1.txt"
    # explanation the learner will read
    msg="Example 3: Using numbers instead of letters. read=4, write=2, execute=1.\n"
    # add line 2 of the text
    msg+="Add them up for each of user, group and others. 644 means the owner gets\n"
    # add line 3 of the text
    msg+="read+write (4+2=6), and the group and others get read only (4)."
    # octal example
    practice "$msg" "chmod 644 file1.txt" "chmod" "ls -l file1.txt"
    # the task the learner must solve
    task="Give EVERYONE (user, group and others) permission to run (execute) file2.txt."
    # the hint shown after a wrong attempt
    hint="Use a (all) or ugo, then + and the letter for execute."
    # the test that is true when the task is done
    test='[[ "$(ls -l "$WORKDIR/file2.txt" | cut -c4,7,10)" == "xxx" ]]'
    # optional challenge: the learner solves a chmod task without seeing the answer
    challenge "$task" "chmod" "chmod a+x file2.txt" "$hint" "$test" "" "chmod 644 file2.txt"
    # wait before returning to the menu
    pause
# end of the learn_chmod function
}

# Lesson for chown
# start of the learn_chown function
learn_chown() {
    # short-lived variables that hold the longer texts of this lesson
    local msg task hint test
    # lesson title
    heading "chown - set who a file belongs to"
    # concept
    echo "Every file has an owner. Only the computer's administrator can give"
    # second line of the concept
    echo "a file to ANOTHER person,"
    # explain the safe example
    echo "so here you practise by setting the owner to yourself ($ME), which needs no password."
    # explanation the learner will read
    msg="Example 1: chown OWNER FILE sets the owner. The 3rd column of ls -l shows it."
    # basic example
    practice "$msg" "chown $ME file2.txt" "chown" "ls -l file2.txt"
    # explanation the learner will read
    msg="Example 2 (with an option): -R changes the owner of a folder AND everything inside it."
    # -R option example
    practice "$msg" "chown -R $ME dir2" "chown" "ls -l dir2"
    # the task the learner must solve
    task="Make yourself ($ME) the owner of the folder dir1 AND everything inside it."
    # the hint shown after a wrong attempt
    hint="You need the option that also changes everything inside the folder."
    # the test that is true when the task is done
    test='[[ "$LAST_CMD" == *"-R"* && "$LAST_CMD" == *dir1* ]]'
    # optional challenge: the learner solves a chown task without seeing the answer
    challenge "$task" "chown" "chown -R $ME dir1" "$hint" "$test"
    # wait before returning to the menu
    pause
# end of the learn_chown function
}

# ---------------------- STEP 4: Command menus --------------------------------

# Shows the command menu for whichever topic number is passed in ($1)
# start of the command_menu function
command_menu() {
    # the topic number chosen by the learner
    local topic="$1"
    # will hold the topic title
    local title
    # array of command descriptions for the menu
    local -a names
    # array of lesson function names (same order)
    local -a funcs
    # choose the commands that belong to the topic
    case "$topic" in
        # title for topic 1
        1) title="The Linux file system and file paths"
           # start an empty list of menu lines
           names=()
           # add the menu line for pwd
           names+=("pwd   - show which folder you are in")
           # add the menu line for ls
           names+=("ls    - see the files and folders inside a folder")
           # add the menu line for cd
           names+=("cd    - move from one folder to another")
           # add the menu line for find
           names+=("find  - hunt for a file or folder by its name or type")
           # matching lessons
           funcs=(learn_pwd learn_ls learn_cd learn_find) ;;
        # title for topic 2
        2) title="Manipulating files and directories"
           # start an empty list of menu lines
           names=()
           # add the menu line for mkdir
           names+=("mkdir - make a brand-new folder")
           # add the menu line for touch
           names+=("touch - make a new file with nothing in it")
           # add the menu line for cat
           names+=("cat   - show everything written in a short file")
           # add the menu line for cp
           names+=("cp    - make a duplicate of a file or folder")
           # matching lessons
           funcs=(learn_mkdir learn_touch learn_cat learn_cp) ;;
        # title for topic 3
        3) title="Text processing"
           # start an empty list of menu lines
           names=()
           # add the menu line for sed
           names+=("sed   - swap words, pick lines or hide lines")
           # add the menu line for awk
           names+=("awk   - pick out lines and columns that you choose")
           # add the menu line for tr
           names+=("tr    - change or remove single letters")
           # add the menu line for cut
           names+=("cut   - keep only part of every line")
           # matching lessons
           funcs=(learn_sed learn_awk learn_tr learn_cut) ;;
        # title for topic 4
        4) title="File permissions"
           # start an empty list of menu lines
           names=()
           # add the menu line for ls
           names+=("ls -l - check who may read, change or run a file")
           # add the menu line for chmod
           names+=("chmod - give or take away read, write and run rights")
           # add the menu line for chown
           names+=("chown - set which user a file belongs to")
           # matching lessons
           funcs=(learn_ls_perm learn_chmod learn_chown) ;;
    # end of the case statement
    esac
    # the 'back' option comes after the last command
    local back=$(( ${#names[@]} + 1 ))
    # keep showing the menu until the learner goes back
    while true; do
        # show the topic name
        heading "Topic: $title"
        # instruction
        echo "Choose a command to learn:"
        # loop over every command in the list
        for i in "${!names[@]}"; do
            # print its number and description
            echo "  $((i + 1)). ${names[$i]}"
        # end of the loop
        done
        # print the back option
        echo "  $back. Back to the topic menu"
        # read the learner's choice
        read -r -p "Enter your choice [1-$back]: " choice || exit_tutorial
        # a valid command number
        if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice < back )); then
            # run the matching lesson function
            "${funcs[$((choice - 1))]}"
        # the learner chose to go back
        elif [[ "$choice" == "$back" ]]; then
            # leave this function and go back to topics
            return
        # anything else is not allowed
        else
            # explain
            error_msg "'$choice' is not a valid choice. Please enter a number from 1 to $back."
        # end of the checks
        fi
    # end of the while loop
    done
# end of the command_menu function
}

# ---------------------- STEP 3: Topic menu -----------------------------------
# main loop: show the topic menu until the learner exits
while true; do
    # menu title
    heading "Main Menu - Choose a Topic"
    # topic 1
    echo "  1. The Linux file system and file paths"
    # topic 2
    echo "  2. Manipulating files and directories"
    # topic 3
    echo "  3. Text processing"
    # topic 4
    echo "  4. File permissions"
    # exit option
    echo "  5. Exit the tutorial"
    # read the topic choice
    read -r -p "Enter your choice [1-5]: " topic_choice || exit_tutorial
    # act on the choice
    case "$topic_choice" in
        # valid topic: open its command menu
        1|2|3|4) command_menu "$topic_choice" ;;
        # exit cleanly
        5) exit_tutorial ;;
        # anything else is an error
        *) error_msg "'$topic_choice' is not a valid choice. Please enter a number from 1 to 5." ;;
    # end of the case statement
    esac
# end of the main loop
done



