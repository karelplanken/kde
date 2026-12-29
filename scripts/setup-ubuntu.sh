#!/usr/bin/env bash
# Set up the Ubuntu (WSL 2) side of this development environment.
#
# Safe to run more than once: installed tools and existing ~/.bashrc entries
# are left alone. ~/.profile is only checked, never changed.
set -euo pipefail

readonly BIN_DIR="$HOME/.local/bin"
readonly BASHRC="$HOME/.bashrc"
readonly PROFILE="$HOME/.profile"
readonly APT_PACKAGES=(curl git keychain unzip usbutils)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

info() { printf '==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }

install_apt_packages() {
    local package missing=()
    for package in "${APT_PACKAGES[@]}"; do
        dpkg -s "$package" >/dev/null 2>&1 || missing+=("$package")
    done
    if ((${#missing[@]} == 0)); then
        info "apt packages already installed"
        return
    fi
    info "Installing apt packages: ${missing[*]}"
    sudo apt-get update
    sudo apt-get install -y "${missing[@]}"
}

install_oh_my_posh() {
    if command -v oh-my-posh >/dev/null; then
        info "Oh My Posh already installed"
        return
    fi
    info "Installing Oh My Posh"
    curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d "$BIN_DIR"
}

install_uv() {
    if command -v uv >/dev/null; then
        info "uv already installed"
        return
    fi
    info "Installing uv"
    curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
}

install_uv_tools() {
    command -v copier >/dev/null || uv tool install copier
    command -v just >/dev/null || uv tool install rust-just
}

install_winbrowser() {
    if [[ -e "$BIN_DIR/winbrowser" ]]; then
        info "winbrowser already installed"
        return
    fi
    info "Installing winbrowser"
    install -m 755 "$SCRIPT_DIR/winbrowser" "$BIN_DIR/winbrowser"
}

# Usage: add_to_bashrc <marker> <comment> <line>
# Appends the line unless the marker already occurs in ~/.bashrc.
add_to_bashrc() {
    local marker="$1" comment="$2" line="$3"
    if grep -qF -- "$marker" "$BASHRC" 2>/dev/null; then
        return
    fi
    info "Adding to ~/.bashrc: $comment"
    printf '\n# %s\n%s\n' "$comment" "$line" >>"$BASHRC"
}

# The lines below are written literally and expand when ~/.bashrc runs.
# shellcheck disable=SC2016
configure_bashrc() {
    add_to_bashrc 'oh-my-posh init bash' 'Use Oh My Posh with atomic theme' \
        'eval "$(oh-my-posh init bash --config ~/.cache/oh-my-posh/themes/atomic.omp.json)"'
    add_to_bashrc 'uv generate-shell-completion bash' 'Shell completion for uv' \
        'eval "$(uv generate-shell-completion bash)"'
    add_to_bashrc 'uvx --generate-shell-completion bash' 'Shell completion for uvx' \
        'eval "$(uvx --generate-shell-completion bash)"'
    add_to_bashrc 'keychain --eval' 'Load the GitHub SSH key into a shared ssh-agent' \
        'if [ -f ~/.ssh/github ]; then eval "$(keychain --eval --quiet github)"; fi'
}

# Print the number of the first line in ~/.profile containing the given text.
profile_line() { grep -nF -m1 -- "$1" "$PROFILE" 2>/dev/null | cut -d: -f1 || true; }

# shellcheck disable=SC2016,SC2088
check_profile() {
    local text line bashrc_line
    bashrc_line="$(profile_line '# if running bash')"
    for text in 'PATH="$HOME/.local/bin' 'export UV_NO_MODIFY_PATH=1' 'export BROWSER=winbrowser'; do
        line="$(profile_line "$text")"
        if [[ -z "$line" ]]; then
            warn "~/.profile is missing: $text"
        elif [[ -n "$bashrc_line" ]] && ((line > bashrc_line)); then
            warn "~/.profile should have this above '# if running bash': $text"
        else
            continue
        fi
        PROFILE_OK=false
    done
}

main() {
    mkdir -p "$BIN_DIR"
    export PATH="$BIN_DIR:$PATH"

    install_apt_packages
    install_oh_my_posh
    install_uv
    install_uv_tools
    install_winbrowser
    configure_bashrc

    PROFILE_OK=true
    check_profile
    if [[ "$PROFILE_OK" == false ]]; then
        warn "Edit ~/.profile by hand: see additional-info/profile-vs-bashrc-wsl2.md"
    fi

    info "Done. Open a new terminal, then set up Git and your SSH key: see git/git-config-ubuntu.md"
}

main "$@"
