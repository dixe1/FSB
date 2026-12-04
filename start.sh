#!/bin/bash
cd "$(dirname "$(readlink -f "$0")")" || exit 1

# Loading config
CONFIG="config.json"
encrypted_folder=$(jq -r '.encrypted_folder' "$CONFIG")
decrypted_folder=$(jq -r '.decrypted_folder' "$CONFIG")
browser=$(jq -r '.browser' "$CONFIG")
use_cowsay=$(jq -r '.use_cowsay' "$CONFIG")



mkdir -p "$decrypted_folder"
gocryptfs "$encrypted_folder" "$decrypted_folder" || exit 1

"$browser" --no-remote --profile "$decrypted_folder" "$@" 2>/dev/null & PID=$!

if [ "$use_cowsay" = true ]; then
    cowsay $'Browser is running.\n Close it to secure your data.'
else
    printf "Browser is running.\n Close it to secure your data."
fi

wait "$PID"


fusermount3 -u "$decrypted_folder"
rmdir "$decrypted_folder"
exit