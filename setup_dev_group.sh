#!/usr/bin/env bash

set -Eeuo pipefail

LOG_FILE="${LOG_FILE:-./setup_dev_group.log}"

touch "$LOG_FILE"

exec > >(tee -a "$LOG_FILE") 2>&1

usage() {
    echo "Usage: sudo $0 [-d DIRECTORY]"
    echo
    echo "Options:"
    echo "  -d DIRECTORY   Path where <user_name>_workdir directories will be created"
}

WORKDIR_BASE=""

while getopts ":d:h" opt; do
    case "$opt" in
        d)
            WORKDIR_BASE="$OPTARG"
            ;;
        h)
            usage
            exit 0
            ;;
        \?)
            echo "Unknown option: -$OPTARG"
            usage
            exit 1
            ;;
        :)
            echo "Option -$OPTARG requires an argument"
            usage
            exit 1
            ;;
    esac
done

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: script must be run as root. Use sudo."
    exit 1
fi

if [[ -z "$WORKDIR_BASE" ]]; then
    read -r -p "Enter directory path for user workdirs: " WORKDIR_BASE
fi

if [[ -z "$WORKDIR_BASE" ]]; then
    echo "ERROR: directory path cannot be empty"
    exit 1
fi

if ! command -v setfacl >/dev/null 2>&1; then
    echo "ERROR: setfacl is not installed."
    echo "Install it with:"
    echo "  sudo apt install acl"
    exit 1
fi

if ! command -v visudo >/dev/null 2>&1; then
    echo "ERROR: visudo command not found."
    exit 1
fi

echo "========================================"
echo "DevOps HW1 Bash script started"
echo "Log file: $LOG_FILE"
echo "Workdir base path: $WORKDIR_BASE"
echo "========================================"

echo
echo "Creating group dev if it does not exist..."

if getent group dev >/dev/null 2>&1; then
    echo "Group dev already exists"
else
    groupadd dev
    echo "Group dev created"
fi

echo
echo "Configuring sudo without password for dev group..."

SUDOERS_FILE="/etc/sudoers.d/dev-nopasswd"
TMP_SUDOERS_FILE="$(mktemp)"

echo "%dev ALL=(ALL:ALL) NOPASSWD:ALL" > "$TMP_SUDOERS_FILE"
chmod 0440 "$TMP_SUDOERS_FILE"

if visudo -cf "$TMP_SUDOERS_FILE"; then
    install -o root -g root -m 0440 "$TMP_SUDOERS_FILE" "$SUDOERS_FILE"
    echo "Sudoers file created: $SUDOERS_FILE"
else
    echo "ERROR: sudoers file syntax is invalid"
    rm -f "$TMP_SUDOERS_FILE"
    exit 1
fi

rm -f "$TMP_SUDOERS_FILE"

echo
echo "Creating base directory if it does not exist..."

mkdir -p "$WORKDIR_BASE"
echo "Base directory is ready: $WORKDIR_BASE"

echo
echo "Searching non-system users..."

mapfile -t USERS < <(awk -F: '($3 >= 1000 && $3 != 65534) {print $1}' /etc/passwd)

if [[ "${#USERS[@]}" -eq 0 ]]; then
    echo "No non-system users found"
    exit 0
fi

echo "Found users:"
printf ' - %s\n' "${USERS[@]}"

echo
echo "Processing users..."

for USERNAME in "${USERS[@]}"; do
    echo
    echo "----------------------------------------"
    echo "Processing user: $USERNAME"

    USER_INFO="$(getent passwd "$USERNAME")"
    USER_GID="$(echo "$USER_INFO" | cut -d: -f4)"
    USER_PRIMARY_GROUP="$(getent group "$USER_GID" | cut -d: -f1)"

    echo "Primary group: $USER_PRIMARY_GROUP"

    echo "Adding user $USERNAME to dev group..."
    usermod -aG dev "$USERNAME"

    USER_WORKDIR="$WORKDIR_BASE/${USERNAME}_workdir"

    echo "Creating directory: $USER_WORKDIR"
    mkdir -p "$USER_WORKDIR"

    echo "Setting owner: $USERNAME:$USER_PRIMARY_GROUP"
    chown "$USERNAME:$USER_PRIMARY_GROUP" "$USER_WORKDIR"

    echo "Setting permissions: 660"
    chmod 660 "$USER_WORKDIR"

    echo "Adding read ACL for dev group..."
    setfacl -m g:dev:r-- "$USER_WORKDIR"

    echo "Result:"
    ls -ld "$USER_WORKDIR"
    getfacl "$USER_WORKDIR"
done

echo
echo "========================================"
echo "Script completed successfully"
echo "========================================"