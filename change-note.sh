#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 4 ]]; then
    echo "Usage: $0 <username> <password> <note-id> <replacement-text>" >&2
    echo "Example: $0 swiftsoup-lab 'SwiftSoupLab123!' 1 'Changed through the vulnerable endpoint'" >&2
    exit 64
fi

base_url="${BASE_URL:-http://127.0.0.1:8000}"
username="$1"
password="$2"
note_id="$3"
replacement_text="$4"

login_payload=$(jq -n \
    --arg username "$username" \
    --arg password "$password" \
    '{username: $username, password: $password}')

login_response=$(curl --fail-with-body --silent --show-error \
    --request POST "$base_url/login" \
    --header 'Content-Type: application/json' \
    --data "$login_payload")

access_token=$(printf '%s' "$login_response" | jq --exit-status --raw-output '.access_token')

update_payload=$(jq -n \
    --arg value "$replacement_text" \
    '{value: $value}')

curl --fail-with-body --silent --show-error \
    --request PUT "$base_url/notes/$note_id" \
    --header "Authorization: Bearer $access_token" \
    --header 'Content-Type: application/json' \
    --data "$update_payload" \
    | jq .
