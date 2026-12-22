
#!/usr/bin/env bash

set -Eeuo pipefail

# ============================================================
# Arch Linux Post Installation Script
# Author: fayez
# ============================================================

# -------------------- Configuration -------------------------

GIT_NAME="fayez"
GIT_EMAIL="faizurrahman.fayez@gmail.com"
GIT_EDITOR="vim"

DOTFILES_REPO="https://github.com/attheratefayez/dotfiles.git"

SSH_EMAIL="faizurrahman.fayez@gmail.com"

WIFI_SSID="ABCD"

PUBLIC_DIR="$HOME/Public"
DOTFILES_DIR="$HOME/dotfiles"

# Toggle optional operations
INSTALL_DOTFILES=false
CONNECT_WIFI=false
CONFIGURE_IWD=false

# -------------------- Helper Functions ----------------------

info() {
    printf '\n\033[1;34m[INFO]\033[0m %s\n' "$1"
}

success() {
    printf '\n\033[1;32m[SUCCESS]\033[0m %s\n' "$1"
}

warn() {
    printf '\n\033[1;33m[WARNING]\033[0m %s\n' "$1"
}

error() {
    printf '\n\033[1;31m[ERROR]\033[0m %s\n' "$1" >&2
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

package_installed() {
    pacman -Q "$1" >/dev/null 2>&1
}

install_packages() {
    local packages=("$@")
    local missing=()

    for package in "${packages[@]}"; do
        if ! package_installed "$package"; then
            missing+=("$package")
        fi
    done

    if ((${#missing[@]})); then
        sudo pacman -S --needed --noconfirm "${missing[@]}"
    else
        info "All requested packages are already installed."
    fi
}

# -------------------- Basic Packages ------------------------

info "Installing man-db..."

install_packages man-db

info "Installing essential packages..."

PACKAGES=(
    base-devel
    bash-completion
    btop
    clang
    curl
    docker
    docker-compose
    docker-buildx
    fastfetch
    fd
    firefox
    fzf
    gcc
    git
    ghostty
    gparted
    gnome-keyring
    libsecret
    neovim
    networkmanager
    noto-fonts
    npm
    nvidia-container-toolkit
    os-prober
    polkit-gnome
    reflector
    ripgrep
    stow
    timeshift
    tmux
    tree
    wget
    ueberzugpp
    unzip
    viewnior
    vlc
    vlc-plugins-all
    wl-clipboard
    xcb-util-cursor
    xorg-xhost
    yazi
    zoxide
    zathura
    zathura-pdf-mupdf
    7zip
)

install_packages "${PACKAGES[@]}"

success "Basic packages installed."

# -------------------- Git Configuration ---------------------

info "Configuring Git..."

git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global core.editor "$GIT_EDITOR"

success "Git configured."

# -------------------- Docker Configuration ------------------

info "Configuring Docker..."

if ! getent group docker >/dev/null; then
    sudo groupadd docker
fi

if ! id -nG "$USER" | grep -qw docker; then
    sudo usermod -aG docker "$USER"
    warn "Added $USER to docker group. Log out and back in to apply."
else
    info "User already belongs to docker group."
fi

sudo systemctl enable --now docker.service

if command_exists nvidia-ctk; then
    info "Configuring NVIDIA Docker runtime..."

    sudo nvidia-ctk runtime configure --runtime=docker

    sudo systemctl restart docker.service

    success "NVIDIA Docker runtime configured."
else
    warn "nvidia-ctk not found. Skipping NVIDIA runtime configuration."
fi

# -------------------- Font Cache -----------------------------

info "Refreshing font cache..."

fc-cache -f -v

success "Font cache refreshed."

# -------------------- UV Installation -----------------------

info "Installing UV..."

if ! command_exists uv; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
else
    info "UV already installed. Skipping."
fi

# -------------------- Rust Installation ---------------------

info "Installing Rust..."

if ! command_exists cargo; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
        | sh -s -- -y
else
    info "Rust already installed. Skipping."
fi

# -------------------- Xwayland Satellite --------------------

info "Installing xwayland-satellite..."

if ! command_exists xwayland-satellite; then

    mkdir -p "$PUBLIC_DIR"

    if [[ ! -d "$PUBLIC_DIR/xwayland-satellite/.git" ]]; then
        git clone https://github.com/Supreeeme/xwayland-satellite.git \
            "$PUBLIC_DIR/xwayland-satellite"
    fi

    (
        cd "$PUBLIC_DIR/xwayland-satellite"

        cargo build --release

        sudo install -Dm755 \
            target/release/xwayland-satellite \
            /usr/bin/xwayland-satellite
    )

else
    info "xwayland-satellite already installed. Skipping."
fi

# -------------------- Dark Theme ----------------------------

info "Setting GTK/GNOME dark theme..."

if command_exists gsettings; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
else
    warn "gsettings unavailable. Skipping dark theme."
fi

# -------------------- TPM Installation ----------------------

info "Installing TPM..."

TPM_DIR="$HOME/.tmux/plugins/tpm"

if [[ ! -d "$TPM_DIR/.git" ]]; then
    mkdir -p "$HOME/.tmux/plugins"

    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
else
    info "TPM already installed. Skipping."
fi

# -------------------- Paru Installation ---------------------

info "Installing Paru..."

if ! command_exists paru; then

    mkdir -p "$PUBLIC_DIR"

    if [[ ! -d "$PUBLIC_DIR/paru/.git" ]]; then
        git clone https://aur.archlinux.org/paru.git \
            "$PUBLIC_DIR/paru"
    fi

    (
        cd "$PUBLIC_DIR/paru"
        makepkg -si --noconfirm
    )

else
    info "Paru already installed. Skipping."
fi

# -------------------- AUR Packages ---------------------------

info "Installing AUR packages..."

AUR_PACKAGES=(
    brave-bin
    ttf-firacode-nerd
    noctalia-shell
)

for package in "${AUR_PACKAGES[@]}"; do

    if paru -Q "$package" >/dev/null 2>&1; then
        info "$package already installed. Skipping."
    else
        paru -S --needed --noconfirm "$package"
    fi

done

success "AUR packages installed."

# -------------------- SSH Configuration ---------------------

info "Configuring SSH..."

SSH_DIR="$HOME/.ssh"
SSH_KEY="$SSH_DIR/id_rsa"

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

if [[ ! -f "$SSH_KEY" ]]; then

    ssh-keygen \
        -t rsa \
        -b 4096 \
        -C "$SSH_EMAIL" \
        -f "$SSH_KEY"

else
    info "SSH key already exists. Skipping generation."
fi

chmod 600 "$SSH_KEY"
chmod 644 "$SSH_KEY.pub"

# -------------------- NetworkManager -------------------------

info "Configuring NetworkManager..."

sudo systemctl enable --now NetworkManager.service

if systemctl is-active --quiet systemd-networkd.service; then
    warn "systemd-networkd is active."
    warn "Not disabling it automatically to avoid disrupting networking."
fi

# -------------------- Optional IWD Backend -------------------

if [[ "$CONFIGURE_IWD" == true ]]; then

    info "Configuring IWD backend..."

    install_packages iwd

    sudo mkdir -p /etc/NetworkManager/conf.d

    sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf >/dev/null <<EOF
[device]
wifi.backend=iwd
EOF

    sudo systemctl restart NetworkManager.service

    success "NetworkManager configured to use IWD."
fi

# -------------------- Optional Wi-Fi Connection -------------

if [[ "$CONNECT_WIFI" == true ]]; then

    info "Connecting to Wi-Fi: $WIFI_SSID"

    nmcli device wifi connect "$WIFI_SSID" --ask

fi

# -------------------- Dotfiles ------------------------------

if [[ "$INSTALL_DOTFILES" == true ]]; then

    info "Installing dotfiles..."

    if [[ ! -d "$DOTFILES_DIR/.git" ]]; then
        git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
    else
        info "Dotfiles repository already exists."
    fi

    (
        cd "$DOTFILES_DIR"
        stow .
    )

    success "Dotfiles installed."
fi

# -------------------- Remove KWallet ------------------------

info "Removing KWallet..."

if package_installed kwallet; then

    warn "Removing KWallet packages..."

    sudo pacman -Rc --noconfirm kwallet kwallet-pam || \
        warn "KWallet removal failed or dependencies prevent removal."

else
    info "KWallet not installed. Skipping."
fi

# -------------------- Completion ----------------------------

success "Post-installation script completed."

cat <<'EOF'

============================================================
POST INSTALLATION TODOs
============================================================

1. Configure NetworkManager with IWD (if desired)

   Edit:
       /etc/NetworkManager/NetworkManager.conf

   Or create:
       /etc/NetworkManager/conf.d/wifi_backend.conf

   Add:
       [device]
       wifi.backend=iwd

   Install iwd first if needed, then restart NetworkManager.

   NOTE:
       NetworkManager manages IWD itself.
       Do not independently enable iwd.service when using
       NetworkManager's IWD backend.

2. Configure GRUB OS Prober

   Edit:
       /etc/default/grub

   Uncomment:
       GRUB_DISABLE_OS_PROBER=false

   Backup:
       sudo cp /boot/grub/grub.cfg /boot/grub/grub.cfg.bak

   Regenerate:
       sudo grub-mkconfig -o /boot/grub/grub.cfg

3. Fix PAM configuration for Ly Display Manager

   Check:
       /etc/pam.d/ly

   Comment out pam_kwallet entries for auth and session.

   Configure pam_gnome_keyring entries appropriately.

   Check:
       systemctl --user enable gnome-keyring-daemon

4. Refresh mirror list

   sudo reflector --latest 5 \
       --protocol https \
       --sort rate \
       --save /etc/pacman.d/mirrorlist

5. NVIDIA DKMS maintenance

   If needed, rebuild NVIDIA DKMS module for the
   appropriate kernel version.

   Check installed kernel and NVIDIA module versions
   before running dkms remove/install commands.

   Example:
       dkms status

   Rebuild the appropriate module and reboot.

6. Docker

   Log out and back in for docker group changes.

   Test:
       docker run hello-world

   NVIDIA test (requires working NVIDIA drivers):
       docker run --rm --gpus all ubuntu nvidia-smi

7. Verify SSH

   Display public key:
       cat ~/.ssh/id_rsa.pub

   Add the public key to GitHub if needed.

============================================================

EOF

success "All done. Review the TODOs above."
