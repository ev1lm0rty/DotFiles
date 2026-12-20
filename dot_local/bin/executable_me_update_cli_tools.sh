#!/usr/bin/env bash

set -u

# Terminal styling
COLOR_TITLE="\033[1;36m"
COLOR_SUCCESS="\033[1;32m"
COLOR_WARN="\033[1;33m"
COLOR_DIM="\033[0;90m"
COLOR_RESET="\033[0m"

# Use sudo when available (OS package managers need it; Termux does not).
SUDO=""; command -v sudo >/dev/null 2>&1 && SUDO="sudo"

TOOL_NAMES=()
TOOL_CHECKS=()
TOOL_UPDATES=()

# Register each tool definition (Name, Existence Check, Update Command)
register_tool() {
    TOOL_NAMES+=("$1")
    TOOL_CHECKS+=("$2")
    TOOL_UPDATES+=("$3")
}

# ==========================================
# TOOL DEFINITIONS (macOS & CLI Toolchains)
# ==========================================

# macOS Package Managers
register_tool "Homebrew" \
    "command -v brew" \
    "brew update && brew upgrade && brew cleanup"

register_tool "Mac App Store (mas)" \
    "command -v mas" \
    "mas upgrade"

register_tool "MacPorts" \
    "command -v port" \
    "sudo port selfupdate && sudo port upgrade outdated"

register_tool "Nix Profile" \
    "command -v nix" \
    "nix profile upgrade '.*' 2>/dev/null || nix-env -u"

# Linux & Termux OS Package Managers
register_tool "APT (Debian/Ubuntu/WSL)" \
    "command -v apt-get" \
    "$SUDO apt-get update && $SUDO apt-get upgrade -y && $SUDO apt-get autoremove -y"

register_tool "Pacman (Arch)" \
    "command -v pacman" \
    "$SUDO pacman -Syu --noconfirm"

register_tool "DNF (Fedora/RHEL)" \
    "command -v dnf" \
    "$SUDO dnf upgrade -y"

register_tool "Snap" \
    "command -v snap" \
    "$SUDO snap refresh"

register_tool "Flatpak" \
    "command -v flatpak" \
    "flatpak update -y"

register_tool "Termux (pkg)" \
    "[ -d '/data/data/com.termux' ] && command -v pkg" \
    "pkg upgrade -y"

# CLI Extensions & Plugin Managers
register_tool "GitHub CLI Extensions" \
    "command -v gh" \
    "gh extension upgrade --all"

register_tool "Kubectl Plugins (Krew)" \
    "command -v kubectl && kubectl krew version" \
    "kubectl krew upgrade"

# Python Toolchains
register_tool "pipx" \
    "command -v pipx" \
    "pipx upgrade-all"

register_tool "uv Tools" \
    "command -v uv" \
    "uv tool upgrade --all"

register_tool "Conda" \
    "command -v conda" \
    "conda update -n base -c defaults conda -y && conda update --all -y"

# JS / TS Runtimes
register_tool "npm (Global)" \
    "command -v npm" \
    "npm update -g"

register_tool "pnpm (Global)" \
    "command -v pnpm" \
    "pnpm update -g"

register_tool "Yarn (Global)" \
    "command -v yarn" \
    "yarn global upgrade"

register_tool "Bun" \
    "command -v bun" \
    "bun upgrade && bun update -g"

register_tool "Deno" \
    "command -v deno" \
    "deno upgrade"

# Compiled Languages & Ecosystems
register_tool "Cargo Crates" \
    "command -v cargo-install-update" \
    "cargo install-update -a"

register_tool "dotnet Tools" \
    "command -v dotnet" \
    'dotnet tool list -g | awk "NR>2 {print \$1}" | xargs -I {} dotnet tool update -g {}'

# Version & Runtime Managers
register_tool "mise" \
    "command -v mise" \
    "mise self-update -y 2>/dev/null; mise upgrade -y"

register_tool "asdf" \
    "command -v asdf" \
    "asdf plugin update --all"

register_tool "proto" \
    "command -v proto" \
    "proto upgrade"

register_tool "aqua" \
    "command -v aqua" \
    "aqua update-all"

register_tool "Ruby Gems" \
    "command -v gem" \
    "gem update --system && gem update"

register_tool "Composer (Global)" \
    "command -v composer" \
    "composer global update"

register_tool "SDKMAN!" \
    "[ -s '$HOME/.sdkman/bin/sdkman-init.sh' ]" \
    "source '$HOME/.sdkman/bin/sdkman-init.sh' && sdk selfupdate && sdk upgrade"

# ==========================================
# PHASE 1: PRE-FLIGHT CHECK
# ==========================================
printf "\n%b=== [ Phase 1: Pre-flight System Scan ] ===%b\n" "$COLOR_TITLE" "$COLOR_RESET"

ACTIVE_INDICES=()

for i in "${!TOOL_NAMES[@]}"; do
    name="${TOOL_NAMES[$i]}"
    check="${TOOL_CHECKS[$i]}"

    if eval "$check" >/dev/null 2>&1; then
        printf " %b[✔] Found:%b        %s\n" "$COLOR_SUCCESS" "$COLOR_RESET" "$name"
        ACTIVE_INDICES+=("$i")
    else
        printf " %b[·] Not found:%b    %s\n" "$COLOR_DIM" "$COLOR_RESET" "$name"
    fi
done

total_found="${#ACTIVE_INDICES[@]}"

if [ "$total_found" -eq 0 ]; then
    printf "\n%bNo matching CLI tools or managers detected on this system.%b\n" "$COLOR_WARN" "$COLOR_RESET"
    exit 0
fi

# ==========================================
# PHASE 2: RUN UPDATES
# ==========================================
printf "\n%b=== [ Phase 2: Updating %d Detected Tools ] ===%b\n" "$COLOR_TITLE" "$total_found" "$COLOR_RESET"

for idx in "${ACTIVE_INDICES[@]}"; do
    name="${TOOL_NAMES[$idx]}"
    update_cmd="${TOOL_UPDATES[$idx]}"

    printf "\n%b▶ Running update for %s...%b\n" "$COLOR_TITLE" "$name" "$COLOR_RESET"

    if eval "$update_cmd"; then
        printf "%b✔ %s updated successfully.%b\n" "$COLOR_SUCCESS" "$name" "$COLOR_RESET"
    else
        printf "%b⚠ Warning: %s encountered issues during update.%b\n" "$COLOR_WARN" "$name" "$COLOR_RESET"
    fi
done

printf "\n%bAll detected tools processed.%b\n" "$COLOR_SUCCESS" "$COLOR_RESET"
