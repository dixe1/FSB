#!/bin/bash
cd "$(dirname "$(readlink -f "$0")")" || exit 1

# Loading config
CONFIG="config.jsonc"
encrypted_folder=$(jq -r '.encrypted_folder' "$CONFIG")
decrypted_folder=$(jq -r '.decrypted_folder' "$CONFIG")
browser=$(jq -r '.browser' "$CONFIG")
use_cowsay=$(jq -r '.use_cowsay' "$CONFIG")



mkdir -p "$decrypted_folder"
gocryptfs "$encrypted_folder" "$decrypted_folder" || exit 1

"$browser" --no-remote --profile "$decrypted_folder" "$@" 2>/dev/null & PID=$!

if [ "$use_cowsay" = true ]; then
    read -p "$(cowsay Press ENTER to secure browser)"
else
    read -p "Press ENTER to secure browser"
fi

kill "$PID"
wait "$PID" 2>/dev/null

fusermount3 -u "$decrypted_folder"
rmdir "$decrypted_folder"
exit