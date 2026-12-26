# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
    *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        # We have color support; assume it's compliant with Ecma-48
        # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
        # a case would tend to support setf rather than setaf.)
        color_prompt=yes
    else
        color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# # if terminal is in distrobox
# if [ -n "$DISTROBOX_ENTER_PATH" ]; then
#     PS1="[distrobox] $PS1"
# fi

PS1_PREFIX=""

if [ -n "$DISTROBOX_ENTER_PATH" ]; then
    PS1_PREFIX="${PS1_PREFIX}[distrobox]"
fi

if [ -f /.dockerenv ]; then
    PS1_PREFIX="${PS1_PREFIX}[docker]"
fi

if [ -n "$SSH_CONNECTION" ]; then
    PS1_PREFIX="${PS1_PREFIX}[ssh]"
fi

if [ -n "$PS1_PREFIX" ] && [[ "$PS1" != *"$PS1_PREFIX"* ]]; then
    PS1="${PS1_PREFIX} $PS1"
fi


# If this is an xterm set the title to user@host:dir
case "$TERM" in
    xterm*|rxvt*)
        PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
        ;;
    *)
        ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto -1'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    #alias grep='grep --color=auto'
    #alias fgrep='fgrep --color=auto'
    #alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'
alias glog="git log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue) <%an>%Creset' --abbrev-commit --branches"
alias cf='cd $(fzf --walker=dir --walker-root=$HOME)'


# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi

#======================   Fayez-Defined Commands   ========================

Color_Reset='\033[0m'       # Text Reset
Black='\033[0;30m'        # Black
Red='\033[0;31m'          # Red
Green='\033[0;32m'        # Green
Yellow='\033[0;33m'       # Yellow
Blue='\033[0;34m'         # Blue
Purple='\033[0;35m'       # Purple
Cyan='\033[0;36m'         # Cyan
White='\033[0;37m'        # White


#echo "
#                     ▒█░▒█ █▀▀ █░░ █░░ █▀▀█ 　 ▒█░░▒█ █▀▀█ █▀▀█ █░░ █▀▀▄ 
#                     ▒█▀▀█ █▀▀ █░░ █░░ █░░█ 　 ▒█▒█▒█ █░░█ █▄▄▀ █░░ █░░█ 
#                     ▒█░▒█ ▀▀▀ ▀▀▀ ▀▀▀ ▀▀▀▀ 　 ▒█▄▀▄█ ▀▀▀▀ ▀░▀▀ ▀▀▀ ▀▀▀░
#"

alias ping='ping -c 5'
alias tree='tree -L 2'
alias lsdir='tree -d -L 2' # list directories upto 2 depth 

vimn()
{
    alacritty -qq --config-file ~/.config/alacritty/vim_config.toml -T "nvim - $@" -e nvim "$@" & 
    # ghostty -e nvim "#@" &
}

mkdirc()
{
    mkdir -p  "$@";
    cd $_;
}

activateenv()
{
    venvs=()

    # add .venv/bin/ if it exists
    if [ -f ./.venv/bin/activate ]; then
        venvs+=("./.venv/bin/activate")
    fi

    # check if there is multiple venv exists
    while IFS= read -r f; do
        [ "$f" = "./.venv/bin/activate" ] && continue
        venvs+=("$f")
    done < <(find ./.venv -maxdepth 3 -type f -name activate 2>/dev/null)

    # if not environment is available, show error message and return 
    if [ ${#venvs[@]} -eq 0 ]; then
        echo -e "${Red}Environment activate script not available.${Color_Reset}"
        return
    fi

    # in case there is only one environment found, activate it
    if [ ${#venvs[@]} -eq 1 ]; then
        source "${venvs[0]}"
        return
    fi

    # If multiple venvs found, ask user to choose
    echo "Multiple virtual environments found:"
    select v in "${venvs[@]}"; do
        if [ -n "$v" ]; then
            echo "env $v"
            source "$v"
            break
        else 
            echo -e "${Yellow}No environment activated. Select from list.${Color_Reset}"
        fi

    done
}


createEnv()
{
    if [ $# -eq 0 ] 
    then
        echo -e "${Yellow}Environment name required.${Color_Reset}"
        return
    fi

    python3 -m venv --clear ./.venv/$1;
    activateenv;

    if [ -f ./requirements.txt ]
    then
        echo -e "\n\033[1;32mINSTALLING REQUIREMENTS\n\033[0m"
        pip3 install --requirement ./requirements.txt
    fi

}



bldx() 
{
    # Description:
    #   Configure and build a CMake project from its root directory.
    #   Optionally perform a fresh build or run the generated executable.

    # Usage:
    #   bldx             Build the project
    #   bldx run         Build and run
    #   bldx clean       Fresh configure and build
    #   bldx clean run   Fresh configure, build, and run
    #   bldx debug       Build with debug symbols
    #   bldx -DVAR=VALUE Pass a cache option to cmake (repeatable)
    #
    # Arguments:
    #   clean   Remove existing CMake configuration and regenerate it
    #   run     Execute the generated program after a successful build
    #   debug   Shorthand for -DCMAKE_BUILD_TYPE=Debug
    #   -D...   Forwarded to cmake. Options persist until changed or 'clean'
    #
    # Returns:
    #   0       Success
    #   Nonzero  Failure

    local clean=false
    local run=false
    local -a cmake_args=()

    for arg in "$@"; do
        case "$arg" in
            clean) clean=true ;;
            run)   run=true ;;
            debug) cmake_args+=(-DCMAKE_BUILD_TYPE=Debug) ;;
            -D?*)  cmake_args+=("$arg") ;;
            *)
                echo "[Error] Unknown argument: $arg" >&2
                return 1
                ;;
        esac
    done

    if [[ ! -f CMakeLists.txt ]]; then
        echo "[Error] CMakeLists.txt not found in current directory." >&2
        return 1
    fi

    if ! command -v cmake >/dev/null 2>&1; then
        echo "[Error] cmake is not available." >&2
        return 1
    fi

    if $clean; then
        echo "Cleaning build..."
        cmake --fresh -S . -B build "${cmake_args[@]}" || return 1
    else
        cmake -S . -B build "${cmake_args[@]}" || return 1
    fi

    cmake --build build --parallel || return 1

    echo -e "${Green}<----- Build Finished ----->${Color_Reset}"

    if $run; then
        local -a executables=()

        while IFS= read -r -d '' file; do
            executables+=("$file")
        done < <(find build -maxdepth 1 -type f -executable -print0)

        if ((${#executables[@]} != 1)); then
            echo "[Error] Expected exactly one executable in build/." >&2
            return 1
        fi

        echo -e "${Green}<----- Running ${executables[0]} ----->${Color_Reset}"
        "${executables[0]}"
    fi
}




cpclip() {

    # Description:
    #   Copies the contents of a file to the system clipboard.
    #
    # Usage:
    #   cpclip <filename>
    #
    # Requirements:
    #   - wl-copy (Wayland) or xclip (X11)
    #
    # Behavior:
    #   - Prefers wl-copy when available.
    #   - Falls back to xclip.
    #   - Reports missing files or clipboard utilities.

    if [[ $# -ne 1 ]]; then
        echo "Usage: cpclip <filename>" >&2
        return 1
    fi

    local file="$1"

    if [[ ! -f "$file" || ! -r "$file" ]]; then
        echo "[Error] File not found or unreadable: $file" >&2
        return 1
    fi

    if command -v wl-copy >/dev/null 2>&1; then
        wl-copy < "$file"
    elif command -v xclip >/dev/null 2>&1; then
        xclip -selection clipboard < "$file"
    else
        echo "[Error] Neither wl-copy nor xclip is installed." >&2
        return 1
    fi
}



fzo() 
{

    # Description:
    #   Fuzzy-find a file under the home directory using fzf
    #   and open the selected file in Neovim in read-only mode.
    #
    # Usage:
    #   fzo
    #
    # Behavior:
    #   - Searches from $HOME.
    #   - Opens the selected file using nvim -R.
    #   - Does not modify the current working directory.
    #   - Exits gracefully if no file is selected.
    #
    # Requirements:
    #   - fzf
    #   - Neovim
    local result

    result="$(cd -- "$HOME" && fzf)" || {
        echo "No file selected."
        return 0
    }

    [[ -n "$result" ]] || {
        echo "No file selected."
        return 0
    }

    nvim -R -- "$HOME/$result"
}



createProject() {
    # Description:
    #   Creates a new C++ project with a CMake build system.
    #   Generates the standard project directory structure,
    #   a CMakeLists.txt, and a main.cpp source file.
    #
    # Structure:
    #   project/
    #   ├── build/
    #   ├── src/
    #   ├── include/
    #   │   └── project/
    #   ├── main.cpp
    #   ├── CMakeLists.txt
    #   └── .clang-format
    #
    # Usage:
    #   createProject project_name
    #
    # Behavior:
    #   - Creates the project directory and its files.
    #   - Uses ~/Templates/mainfile.temp if available.
    #   - Generates .clang-format if clang-format is installed.
    #   - Changes the current directory to the new project.
    #
    # Returns:
    #   0       Success
    #   Nonzero  Failure

    local project_name="${1:-}"

    # Validate arguments
    if [[ -z "$project_name" ]]; then
        echo -e "${Red}[ERROR] Project name is required.${Color_Reset}" >&2
        return 1
    fi

    # Validate project name for CMake
    if [[ ! "$project_name" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
        echo -e "${Red}[ERROR] Invalid project name: $project_name${Color_Reset}" >&2
        echo "Use letters, digits, and underscores. Must not start with a digit." >&2
        return 1
    fi

    # Avoid overwriting an existing project
    if [[ -e "$project_name/CMakeLists.txt" || -e "$project_name/main.cpp" ]]; then
        echo -e "${Yellow}[WARN] Project already exists. Aborting...${Color_Reset}" >&2
        return 1
    fi

    # Create directory structure
    mkdir -p "$project_name"/{build,src,include/"$project_name"} || return 1

    # Generate CMakeLists.txt
    cat > "$project_name/CMakeLists.txt" <<EOF
# Generated by createProject
# Modify as required.

cmake_minimum_required(VERSION 3.20)

project(${project_name}
    DESCRIPTION "C++ project"
    VERSION 0.0.1
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

file(GLOB PROJECT_SOURCES CONFIGURE_DEPENDS
    "\${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp"
)

add_executable(\${PROJECT_NAME}
    main.cpp
    \${PROJECT_SOURCES}
)

target_include_directories(\${PROJECT_NAME} PRIVATE
    "\${CMAKE_CURRENT_SOURCE_DIR}/include/\${PROJECT_NAME}"
)
EOF

# Generate main.cpp
cat > "$project_name/main.cpp" <<'EOF'
#include <iostream>

int main() {
    std::cout << "Hello, World!\n";
    return 0;
}
EOF

# Generate clang-format configuration
if command -v clang-format >/dev/null 2>&1; then
    clang-format --style=WebKit --dump-config > "$project_name/.clang-format"
else
    echo -e "${Yellow}[WARN] clang-format is not installed.${Color_Reset}"
fi

# Enter project directory
cd "$project_name" || return 1

echo -e "${Green}[CREATED PROJECT] $project_name${Color_Reset}"
}

# Open Project in Tmux Session
opts()
{
    # usage: 
    # opts <project_name> : try to open folder <project_name>, 
    #                       else fallback to default
    # opts : default behavior -> open fzf in $HOME/Bugs
    #        and let user select the project to open
    # in either case, if there is already a tmux session with the project, 
    # attach to it, 
    # else, creates new tmux session

    local dir

    # check length of arg0 is non-zero and file exists & is a directory
    if [ -n "$1" ] && [ -d "$1" ]; then
        dir="$1"
    else
        # run fzf and select. in case we exit fzf without selecting anything, return
        dir=$(fzf --walker=dir --walker-root="$HOME/Bugs")
        [ -z "$dir" ] && return
    fi

    dir=$(realpath "$dir")

    local session
    session=$(basename "$dir" | tr '.' '_')

    if ! tmux has-session -t="$session" 2>/dev/null; then
        tmux new-session -ds "$session" -c "$dir"
    fi

    tmux attach-session -t "$session"
}

check_git_changes() {
    local dir repo found=0

    for dir in "$@"; do
        [[ -d "$dir" ]] || continue

        # If parent itself is a Git repo, check only that
        if git -C "$dir" rev-parse --is-inside-work-tree &>/dev/null; then
            repo="$dir"

            if ! git -C "$repo" diff --quiet ||
               ! git -C "$repo" diff --cached --quiet ||
               [[ -n "$(git -C "$repo" ls-files --others --exclude-standard)" ]]; then

                printf '\033[1;33m[CHANGED]\033[0m %s\n' "$repo"
                found=1
            fi

            continue
        fi

        # Otherwise, check immediate subdirectories
        for repo in "$dir"/*/; do
            [[ -d "$repo" ]] || continue
            git -C "$repo" rev-parse --is-inside-work-tree &>/dev/null || continue

            if ! git -C "$repo" diff --quiet ||
               ! git -C "$repo" diff --cached --quiet ||
               [[ -n "$(git -C "$repo" ls-files --others --exclude-standard)" ]]; then

                printf '\033[1;33m[CHANGED]\033[0m %s\n' "$repo"
                found=1
            fi
        done
    done

    (( found )) || echo "All repositories are clean."
}

# keyboard shortcut for yazi in ghostty
# ghostty --title=Yazi --window-height=40 --window-width=160 --background-opacity=0.95 -e yazi
#
# to launch default terminal use: x-terminal-emulator

# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> END <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
if ! command -v vim 2>&1 >/dev/null; then
    export EDITOR=vim
fi

# >>>>>>>>>> CUSTOM <<<<<<<<<<
. "$HOME/.cargo/env"
[ -f ~/.fzf.bash ] && source ~/.fzf.bash
export PATH="/home/fayez/.pixi/bin:$PATH"
. "$HOME/.local/bin/env" # for uv

eval "$(fzf --bash)"
eval "$(pixi completion --shell bash)"
eval "$(zoxide init bash)"

# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

