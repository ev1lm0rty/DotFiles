#!/usr/bin/env bash
# Audit every CLI tool / package manager installed on this machine.

COLOR_TITLE="\033[1;36m"
COLOR_WARN="\033[1;33m"
COLOR_RESET="\033[0m"

run_check() {
    local title="$1"
    local check_cmd="$2"
    local list_cmd="$3"

    if eval "$check_cmd" >/dev/null 2>&1; then
        printf "\n%b=== [ %s ] ===%b\n" "$COLOR_TITLE" "$title" "$COLOR_RESET"
        eval "$list_cmd" 2>/dev/null || echo "Unable to read entries."
    fi
}

echo "Starting system-wide tool & CLI audit..."

# ==========================================
# 1. STANDALONE CLI DIRECTORIES (Manual installs)
# ==========================================
run_check "User Binaries (~/.local/bin)" "[ -d '$HOME/.local/bin' ]" "ls -1 '$HOME/.local/bin'"
run_check "User Binaries (~/bin)"        "[ -d '$HOME/bin' ]"        "ls -1 '$HOME/bin'"
run_check "Local System Binaries (/usr/local/bin)" "[ -d '/usr/local/bin' ]" "ls -1 /usr/local/bin"

# ==========================================
# 2. CLI EXTENSIONS & PLUGIN REGISTRIES
# ==========================================
run_check "GitHub CLI Extensions" "command -v gh" "gh extension list"
run_check "Kubectl Plugins"       "command -v kubectl" "kubectl plugin list --name-only"
run_check "Git External Commands" "command -v git" "git --list-cmds=others"
run_check "Docker Plugins"        "command -v docker" "docker info --format '{{range .ClientInfo.Plugins}}{{.Name}} ({{.Version}}) {{end}}'"

# ==========================================
# 3. LANGUAGE RUNTIMES & PACKAGE MANAGERS
# ==========================================
# Python
run_check "pipx (Isolated CLI Apps)" "command -v pipx"  "pipx list --short"
run_check "uv tools"                 "command -v uv"    "uv tool list"
run_check "pip (User Packages)"      "command -v pip3"  "pip3 list --user"
run_check "Conda / Mamba"            "command -v conda" "conda list"

# Node / JS / TS
run_check "npm (Global Packages)"    "command -v npm"   "npm list -g --depth=0"
run_check "pnpm (Global Packages)"   "command -v pnpm"  "pnpm list -g --depth=0"
run_check "Yarn (Global Packages)"   "command -v yarn"  "yarn global list --depth=0"
run_check "Bun (Global Tools)"       "command -v bun"   "bun pm ls -g 2>/dev/null || ls -1 ~/.bun/bin"
run_check "Deno (Binaries)"          "[ -d '$HOME/.deno/bin' ]" "ls -1 '$HOME/.deno/bin'"

# Rust, Go, C# (.NET)
run_check "Cargo (Rust Crates)"      "command -v cargo"  "cargo install --list"
run_check "Go (Global Binaries)"     "command -v go"     "ls -1 \"$(go env GOPATH 2>/dev/null || echo $HOME/go)/bin\""
run_check "dotnet Tools (Global)"    "command -v dotnet" "dotnet tool list -g"

# Multi-Runtime & Version Managers
run_check "mise"                     "command -v mise"  "mise ls"
run_check "asdf"                     "command -v asdf"  "asdf current"
run_check "proto"                    "command -v proto" "proto status"
run_check "aqua"                     "command -v aqua"  "aqua list"

# Ruby, PHP, JVM
run_check "Ruby Gems"                "command -v gem"      "gem list --local"
run_check "Composer (PHP Global)"    "command -v composer" "composer global show"
run_check "SDKMAN! Candidates"       "[ -d '$HOME/.sdkman/candidates' ]" "ls -1 '$HOME/.sdkman/candidates'"

# ==========================================
# 4. OS & UNIVERSAL PACKAGE MANAGERS
# ==========================================
run_check "Homebrew (Formulae)"      "command -v brew"     "brew list --formula"
run_check "Homebrew (Casks)"         "command -v brew"     "brew list --cask"
run_check "MacPorts"                 "command -v port"     "port installed"
run_check "Mac App Store (mas)"      "command -v mas"      "mas list"
run_check "Nix Profiles"             "command -v nix"      "nix profile list 2>/dev/null || nix-env -q"
run_check "Snap Packages"            "command -v snap"     "snap list"
run_check "Flatpak Packages"         "command -v flatpak"  "flatpak list --app --columns=name,application,version"
run_check "APT (Manual Packages)"    "command -v apt-mark" "apt-mark showmanual"
run_check "Pacman (Explicit)"        "command -v pacman"   "pacman -Qe"
run_check "DNF (User Installed)"     "command -v dnf"      "dnf repoquery --userinstalled --qf '%{name}'"
run_check "Termux (pkg)"             "[ -d '/data/data/com.termux' ] && command -v pkg" "pkg list-installed"

# ==========================================
# 5. ALL EXECUTABLE CLI TOOLS IN $PATH
# ==========================================
printf "\n%b=== [ Complete Deduplicated CLI Binaries in \$PATH ] ===%b\n" "$COLOR_TITLE" "$COLOR_RESET"
(
    IFS=':'
    for dir in $PATH; do
        [ -d "$dir" ] || continue
        for bin in "$dir"/*; do
            [ -f "$bin" ] && [ -x "$bin" ] && printf '%s\n' "${bin##*/}"
        done
    done
) | sort -u

printf "\n\033[1;32mAudit complete.\033[0m\n"
