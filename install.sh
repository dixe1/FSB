#!/bin/bash
cd "$(dirname "$(readlink -f "$0")")" || exit 1

INSTALL_DIR="$HOME/.local/bin"
PROJECT_DIR="$(pwd)"


# ================
# COLOR CONSTANTS
# ================
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
RED=$'\033[0;31m'
RESET=$'\033[0m'

# ==========================================
# LOG PREFIXES
# ==========================================
INFO="${BLUE}[ INFO ]${RESET}"
WARNING="${YELLOW}[ WARNING ]${RESET}"
ERROR="${RED}[ ERROR ]${RESET}"
QUESTION="${YELLOW}[ ? ]${RESET}"
OK="${GREEN}[ OK ]${RESET}"

# ==========================================
# Detect distro
# ==========================================
PKG_INSTALL_CMD=""
source /etc/os-release
case "$ID" in
    ubuntu|debian|linuxmint)
        PKG_INSTALL_CMD=(apt install -y)
        ;;
    fedora|rhel)
        PKG_INSTALL_CMD=(dnf install -y)
        ;;
    centos)
        PKG_INSTALL_CMD=(yum install -y)
        ;;
    opensuse*|sles)
        PKG_INSTALL_CMD=(zypper install -y)
        ;;
    arch|manjaro)
        PKG_INSTALL_CMD=(pacman -S --needed --noconfirm)
        ;;
    *)
        echo "Unsupported distribution: $ID"
        exit 1
        ;;
esac

# Installs a package if it is not already installed
# Handles errors and exits if the installation fails, no need for `exit_if_error`
required_package() {
    if command -v "$1" &> /dev/null; then
        return 0
    fi

    echo "${INFO} $1 is not installed."
    echo "${INFO} Installing $1..."

    sudo "${PKG_INSTALL_CMD[@]}" "$1" || {
        echo "${ERROR} Failed to install $1. Please install it manually."
        exit 1
    }

    echo "${INFO} $1 is not installed."
    echo "${INFO} Installing $1..."

    echo "${OK} $1 has been installed successfully."
    return 0
}

# Downloading dependencies
required_package "jq"
required_package "gocryptfs"

# Loading config
CONFIG="config.json"
use_cowsay=$(jq -r '.use_cowsay' "$CONFIG")
encrypted_folder=$(jq -r '.encrypted_folder' "$CONFIG")

if [ "$use_cowsay" = true ]; then
    required_package "cowsay"
fi
required_package "$(jq -r '.browser' "$CONFIG")"


if [ -d "$encrypted_folder" ]; then
    echo "${INFO} Browser files exist, reinstaling..."
    echo "${WARNING} Data like cookies, browsing history or saved passwords will be deleted"
    read -r -p "${QUESTION} Do you want to continue? (y/N): " answer
    case "$answer" in
    [Yy]|[Yy][Ee][Ss])
        ;;
    [Nn]|[Nn][Oo])
        echo "${INFO} Aborted."
        exit 0
        ;;
    *)
        echo "${INFO} Aborted."
        exit 0
        ;;
    esac
    if ! rm -rf "$encrypted_folder"; then
        echo "${ERROR} Failed to delete $encrypted_folder."
        exit 1
    fi
fi

mkdir "$encrypted_folder"
if ! gocryptfs -init "$encrypted_folder"; then  
    echo "${ERROR} Failed to initialize folder $encrypted_folder."
    exit 1
fi


# Post installation steps
mkdir -p "$INSTALL_DIR"
chmod +x "$PROJECT_DIR/start.sh"
ln -sf "$PROJECT_DIR/start.sh" "$INSTALL_DIR/feb"
echo "${OK} FEB installed successfully!"