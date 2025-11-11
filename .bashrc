#!/bin/bash
# ~/.bashrc - Robust Shell Configuration

# Source global definitions safely
[ -f "/etc/bashrc" ] && source "/etc/bashrc"

# Run nerdfetch on shell initialization
nerdfetch

# ----------------------------------------
# Enhanced Safety Options
# ----------------------------------------
set -o noclobber    # Prevent accidental file overwrites
set -o pipefail     # Capture pipeline errors
shopt -s failglob
shopt -s cmdhist    # Save multi-line commands as single entry
shopt -s histappend # Append to history rather than overwrite

# ----------------------------------------
# PATH Configuration with Validation
# ----------------------------------------
path_dirs=(
  "$HOME/.local/bin"
  "$HOME/bin"
  "$HOME/Projects/go/bin" # Go binaries
  "$HOME/.cargo/bin"      # Rust binaries
  "$HOME/.local/bin/env"
  "/opt/nvim-linux-x86_64/bin"
  "/opt/zig"              # Zig compiler
)

# Add directories to PATH if they exist and aren't already there
for dir in "${path_dirs[@]}"; do
  if [ -d "$dir" ]; then
    case ":${PATH}:" in
    *":${dir}:"*) ;; # Already in PATH
    *) export PATH="${PATH}:${dir}" ;;
    esac
  fi
done

# Source emsdk environment if it exists
if [ -f "/opt/emsdk/emsdk_env.sh" ]; then
  source "/opt/emsdk/emsdk_env.sh" >/dev/null 2>&1
fi

# Clean up duplicate PATH entries
export PATH=$(echo "$PATH" | awk -v RS=':' '!a[$1]++ {if (NR>1) printf(":"); printf("%s", $1)}')

# ----------------------------------------
# Environment Variables with Validation
# ----------------------------------------

# Wayland-specific toolkit hints (only when in Wayland)
if [ "$XDG_SESSION_TYPE" = "wayland" ]; then
  export MOZ_ENABLE_WAYLAND=1
fi

# History configuration
export HISTCONTROL="ignoreboth:erasedups"
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTIGNORE="ls:cd:cd -:pwd:exit:date:* --help"

# Editor preferences
export EDITOR="nvim"
export VISUAL="code"

# Tool configurations
export BAT_THEME="TwoDark"
export CGO_ENABLED=1
export GPG_TTY=$(tty)
export EMSDK_QUIET=1

# Intel Vulkan
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json

# fzf stuffs
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --preview "batcat --color=always {}"'
export FZF_DEFAULT_COMMAND='fdfind --type f --hidden --follow --exclude .git'

# Key bindings
eval "$(fzf --bash)"  # Enables Ctrl+R for history, Ctrl+T for files, Alt+C for cd
eval "$(starship init bash)"

# Source environment files
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"
[ -f "$HOME/.ghcup/env" ] && source "$HOME/.ghcup/env"

# ----------------------------------------
# Robust Prompt Configuration
# ----------------------------------------
parse_git_branch() {
  git symbolic-ref --short HEAD 2>/dev/null | sed 's/^/ /' || true
}

# Enhanced prompt with error code display
export PS1="\[\e[32m\]\u@\h \[\e[33m\]\w\[\e[36m\]\$(parse_git_branch)\[\e[0m\]\[\e[31m\][\$?]\[\e[0m\] \$ "

# Preserve existing PROMPT_COMMAND
export PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND;} echo -ne \"\033]0;${USER}@${HOSTNAME}: \${PWD/#\$HOME/\~}\007\""

# ----------------------------------------
# Enhanced Aliases and Functions
# ----------------------------------------

# General aliases with safety checks
alias ll='eza -la --icons'
alias la='eza -A --icons'
alias l='eza --icons'
alias ls='eza --icons'
alias c='clear'
alias h='history'
alias q='exit'
alias p='cd ~/Projects/ 2>/dev/null || mkdir -p ~/Projects && cd ~/Projects'
alias cat='batcat'
alias icat="kitten icat"
alias tree='eza --tree'
alias fd='fdfind'
alias networkips='nmap -sn'
alias vcat='mpv --profile=high-quality --vo=gpu-next --gpu-api=vulkan --hwdec=vaapi --scale=ewa_lanczos --scale-blur=0.981251 --dscale=catmull_rom --cscale=ewa_lanczos --scale-antiring=0.8 --dscale-antiring=0.8 --cscale-antiring=0.8 --deband=yes --deband-iterations=4 --deband-threshold=48 --deband-range=24 --deband-grain=16 --dither=fruit --correct-downscaling=yes --linear-downscaling=yes --interpolation=yes --tscale=oversample --video-sync=display-resample --target-colorspace-hint=yes --blend-subtitles=yes'
alias webserver='php -S 0.0.0.0:8000'
alias install='sudo apt install'
alias remove='sudo apt remove'
alias update='sudo apt update && sudo apt upgrade -y'
alias nf='nerdfetch'
alias ff='fastfetch'
alias A-JOB='icat ~/Pictures/job/A-JOB.png'
alias 67='echo "not funny"'

# Git aliases with validation
alias gd='git diff'
alias gp='git push'
alias gpu='git push --set-upstream origin master'
alias gi='git init'
alias gl='git log --oneline --graph --decorate --all'
alias gt='git status -sb'
alias gu='git pull'
alias gsm='git submodule add'
alias gsmu='git submodule update --init --recursive'
alias gcl='git clone'

# Git staging with guardrails
gs() {
  if [ $# -eq 0 ]; then
    git add -A
  else
    git add "$@"
  fi
}

# Git commit with validation
gc() {
  if [ $# -eq 0 ]; then
    echo "Usage: gc \"commit message\"" >&2
    return 1
  fi
  git commit -m "$*"
}

# Basic Go commands
alias gob='go build'
alias gor='go run'
alias got='go test'
alias gom='go mod'
alias gof='go fmt'
alias gov='go vet'
alias goc='go clean'
alias goi='go install'
alias gog='go get'
alias god='go doc'

# Go module commands
alias gomi='go mod init'
alias gomt='go mod tidy'
alias gomv='go mod vendor'
alias gomd='go mod download'
alias goms='go mod graph'

# Go build with automatic output naming
gobb() {
  local output_name="${1:-$(basename "$PWD")}"
  mkdir -p bin
  go build -o "bin/$output_name" "${2:-.}"
}

# Go cross-compilation helpers
gobuild_all() {
  local app_name="${1:-$(basename "$PWD")}"
  mkdir -p bin

  echo "Building for multiple platforms..."

  # Linux
  GOOS=linux GOARCH=amd64 go build -o "bin/${app_name}_linux_amd64" .
  GOOS=linux GOARCH=arm64 go build -o "bin/${app_name}_linux_arm64" .

  # macOS
  GOOS=darwin GOARCH=amd64 go build -o "bin/${app_name}_darwin_amd64" .
  GOOS=darwin GOARCH=arm64 go build -o "bin/${app_name}_darwin_arm64" .

  # Windows
  GOOS=windows GOARCH=amd64 go build -o "bin/${app_name}_windows_amd64.exe" .

  echo "Built binaries:"
  ls -la bin/
}

# Go dependency management
goclean_deps() {
  echo "Cleaning Go dependencies..."
  go clean -modcache
  go mod tidy
  go mod download
}

# Basic Zig commands
alias zb='zig build'
alias zr='zig run'
alias zt='zig test'
alias zf='zig fmt'
alias zc='zig cc'
alias zi='zig init'
alias zv='zig version'
alias zbr='zig build run'

# Zig cross-compilation helpers
zbuild_all() {
  local app_name="${1:-$(basename "$PWD")}"
  mkdir -p dist

  echo "Building for multiple targets..."

  # Common targets
  local targets=(
    "x86_64-linux"
    "aarch64-linux"
    "x86_64-macos"
    "aarch64-macos"
    "x86_64-windows"
  )

  for target in "${targets[@]}"; do
    local output_name="dist/${app_name}_${target}"
    [[ "$target" == *"windows"* ]] && output_name="${output_name}.exe"

    echo "Building for $target..."
    if zig build -Dtarget="$target" -Doptimize=ReleaseSafe; then
      # Copy the built binary to dist with proper naming
      if [ -f "zig-out/bin/$app_name" ]; then
        cp "zig-out/bin/$app_name" "$output_name"
      fi
    fi
  done

  echo "Built binaries:"
  ls -la dist/
}

# Zig clean build artifacts
zclean() {
  echo "Cleaning Zig build artifacts..."
  rm -rf zig-out/ zig-cache/ .zig-cache/
}

# Show Zig targets
ztargets() {
  echo "Available Zig targets:"
  zig targets | head -20
  echo "..."
  echo "Use 'zig targets' for complete list"
}

# Python aliases
alias pyserver='python -m http.server 8000'

# Manim aliases
alias mql='manim -pql'     # Preview quality low
alias mqm='manim -pqm'     # Preview quality medium
alias mqh='manim -pqh'     # Preview quality high
alias ml='manim -ql'       # Low quality (no preview)
alias mm='manim -qm'       # Medium quality (no preview)
alias mh='manim -qh'       # High quality (no preview)
alias mk='manim -qk'       # 4K quality
alias mrender='manim -pqh' # Default high quality with preview

# Virtual environment activation with existence check
vact() {
  if [ -f ".venv/bin/activate" ]; then
    source .venv/bin/activate
  elif [ -f "venv/bin/activate" ]; then
    source venv/bin/activate
  else
    echo "Virtual environment not found. Run 'pyinit' first." >&2
    return 1
  fi
}

# Deactivate with confirmation
vdeact() {
  if [ -n "$VIRTUAL_ENV" ]; then
    deactivate
  else
    echo "Not in a virtual environment" >&2
    return 1
  fi
}

# Basic C commands
alias ccd='mkdir -p build && clang -g -Og -Wall -Wextra -Wpedantic -Wformat=2 -Wno-unused-parameter -Wshadow -Wwrite-strings -Wstrict-prototypes -Wold-style-definition -Wredundant-decls -Wnested-externs -Wmissing-include-dirs -fsanitize=address -fsanitize=undefined -fno-sanitize-recover=all -fstack-protector-strong -D_FORTIFY_SOURCE=2 -std=c18'
alias ccr='mkdir -p build && gcc -O3 -DNDEBUG -march=native -mtune=native -flto -ffast-math -funroll-loops -fprefetch-loop-arrays -fomit-frame-pointer -pipe -std=c18'

# Basic valgrind commands
vg() {
    valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes "$@" 2>&1 | batcat
}

vgv() {
    valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --verbose "$@" 2>&1 | batcat
}

vgq() {
    valgrind --leak-check=summary "$@" 2>&1 | batcat -l log
}

vgs() {
    valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --gen-suppressions=all "$@" 2>&1 | batcat
}

# Basic ASM commands

# ----------------------------------------
# Templates
# ----------------------------------------

# zig raylib
rlzig() {
  tar -xzf /home/rye/Templates/zig/zig-raylib.tar.gz --strip-components=1
}

# c
cinit() {
  tar -xzf /home/rye/Templates/c/C18.tar.gz --strip-components=1
}

# python
pyinit() {
  tar -xzf /home/rye/Templates/python/python.tar.gz --strip-components=1
}

# asm
asminit() {
  tar -xzf /home/rye/Templates/asm/asm.tar.gz --strip-components=1
}

# php
phpinit() {
  tar -xzf /home/rye/Templates/php/php.tar.gz --strip-components=1
}
alias twatch='npx @tailwindcss/cli -i input.css -o output.css --watch'
alias tbuild='npx @tailwindcss/cli -i input.css -o output.css'
alias wdev='webserver & twatch'

# Modular Configuration
# ----------------------------------------
# Source additional configs safely
if [ -d "$HOME/.bashrc.d" ]; then
  for rc in "$HOME/.bashrc.d/"*; do
    if [ -f "$rc" ] && [ -r "$rc" ]; then
      source "$rc"
    fi
  done
fi

# GPG TTY configuration
export GPG_TTY=$(tty)

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

# ----------------------------------------
# SDKMAN Initialization (must be last)
# ----------------------------------------
export SDKMAN_DIR="$HOME/.sdkman"
if [ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]; then
  source "$SDKMAN_DIR/bin/sdkman-init.sh"
fi
