#!/bin/bash


# ================
# COLOR CONSTANTS
# ================
YELLOW=$'\033[0;33m'
RESET=$'\033[0m'
BLUE=$'\033[0;34m'
RED=$'\033[0;31m'

# ================
# LOG PREFIXES
# ================
QUESTION="${YELLOW}[ ? ]${RESET}"
ERROR="${RED}[ ERROR ]${RESET}"
WARNING="${YELLOW}[ WARNING ]${RESET}"
INFO="${BLUE}[ INFO ]${RESET}"

cd "$(dirname "$(readlink -f "$0")")" || exit 1

# ======================
# Reinstall attribute
# ======================
if [ "$1" = "--reinstall" ]; then
    shift
    exec ./install.sh "$@"
fi


# ================
# Load config
# ================
CONFIG="config.json"
encrypted_folder=$(jq -r '.encrypted_folder' "$CONFIG")
decrypted_folder=$(jq -r '.decrypted_folder' "$CONFIG")
browser=$(jq -r '.browser' "$CONFIG")
use_cowsay=$(jq -r '.use_cowsay' "$CONFIG")


# ================
# Wipe attribute
# ================
if [ "$1" = "--wipe" ]; then
    read -r -p "${QUESTION} Do you want to delete all encrypted data? (y/N): " answer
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
    exit 0
fi


# ===========================
# Change password attribute
# ===========================
# "-passwd" Becouse gocryptfs uses that
if [ "$1" = "--reset-password" ]|| [ "$1" = "-passwd" ]; then
    if ! gocryptfs -passwd "$encrypted_folder"; then
        echo "${ERROR} Failed to reset password for $encrypted_folder."
        exit 1
    fi
    exit 0
fi


# ================
# Main script
# ================

if [ ! -d "$encrypted_folder" ]; then
    echo "${ERROR} Encrypted folder $encrypted_folder does not exist. Please run fsb --reinstall."
    exit 1
fi


mkdir -p "$decrypted_folder"
if ! gocryptfs "$encrypted_folder" "$decrypted_folder"; then
    echo "${ERROR} Failed to decrypt data from $encrypted_folder to $decrypted_folder."
    exit 1
fi

"$browser" --no-remote --profile "$decrypted_folder" "$@" 2>/dev/null & PID=$!

if [ "$use_cowsay" = true ]; then
    cowsay $'Browser is running.'
else
    printf "Browser is running."
fi
echo ""
echo "${WARNING} Data is decrypted and stored in $decrypted_folder, do not close this terminal or your data will stay decrypted."
echo "${INFO} Close the browser to secure your data."

wait "$PID"


if ! fusermount3 -u "$decrypted_folder"; then
    echo "${ERROR} Failed to unmount $decrypted_folder. Data is not secure!!!"
    exit 1
fi
rmdir "$decrypted_folder"
exit