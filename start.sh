#!/bin/bash

YELLOW=$'\033[0;33m'
QUESTION="${YELLOW}[ ? ]${RESET}"

cd "$(dirname "$(readlink -f "$0")")" || exit 1

if [ "$1" = "--reinstall" ]; then
    shift
    exec ./install.sh "$@"
fi

# Loading config
CONFIG="config.json"
encrypted_folder=$(jq -r '.encrypted_folder' "$CONFIG")
decrypted_folder=$(jq -r '.decrypted_folder' "$CONFIG")
browser=$(jq -r '.browser' "$CONFIG")
use_cowsay=$(jq -r '.use_cowsay' "$CONFIG")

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
    rm -rf "$encrypted_folder"
    exit
fi

# "-passwd" Becouse gocryptfs uses that
if [ "$1" = "--reset-password" ]|| [ "$1" = "-passwd" ]; then
    gocryptfs -passwd "$encrypted_folder"
    exit
fi


mkdir -p "$decrypted_folder"
gocryptfs "$encrypted_folder" "$decrypted_folder" || exit 1

"$browser" --no-remote --profile "$decrypted_folder" "$@" 2>/dev/null & PID=$!

if [ "$use_cowsay" = true ]; then
    cowsay $'Browser is running.\nClose it to secure your data.'
else
    printf "Browser is running.\nClose it to secure your data."
fi

wait "$PID"


fusermount3 -u "$decrypted_folder"
rmdir "$decrypted_folder"
exit