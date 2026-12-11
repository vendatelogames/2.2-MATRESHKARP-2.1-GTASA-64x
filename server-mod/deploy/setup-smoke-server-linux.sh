#!/usr/bin/env bash
set -Eeuo pipefail

VERSION="v1.6.7.3218"
ASSET="open.mp-linux-x86.tar.gz"
EXPECTED_SHA256="0f7bfe70bb68ea780fe24a910b69412046e53d10feb65a9d4a9de8ff1f7f1329"
DOWNLOAD_URL="https://github.com/openmultiplayer/open.mp/releases/download/$VERSION/$ASSET"

usage() {
    echo "Usage: $0 <empty-destination-directory> <path-to-launcher_smoke.amx>" >&2
    exit 2
}

if [ "$#" -ne 2 ]; then
    usage
fi

DESTINATION_PATH=$1
AMX_PATH=$2
SCRIPT_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
CONFIG_SOURCE="$SCRIPT_DIR/config.smoke.json"

for command_name in curl sha256sum tar find cp chmod; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "ERROR: required command is missing: $command_name" >&2
        exit 1
    fi
done

if [ ! -f "$AMX_PATH" ]; then
    echo "ERROR: compiled smoke-test AMX not found: $AMX_PATH" >&2
    echo "Download launcher_smoke.amx from the rodnoi-pawn-amx GitHub Actions artifact." >&2
    exit 1
fi

if [ ! -f "$CONFIG_SOURCE" ]; then
    echo "ERROR: smoke-test config not found: $CONFIG_SOURCE" >&2
    exit 1
fi

mkdir -p "$DESTINATION_PATH"
DESTINATION_PATH=$(cd -- "$DESTINATION_PATH" && pwd)

if [ -n "$(find "$DESTINATION_PATH" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
    echo "ERROR: destination must be empty: $DESTINATION_PATH" >&2
    echo "Use a separate isolated test folder. Nothing was overwritten." >&2
    exit 1
fi

TEMP_DIR=$(mktemp -d)
cleanup() {
    rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

ARCHIVE_PATH="$TEMP_DIR/$ASSET"
EXTRACT_PATH="$TEMP_DIR/extracted"
mkdir -p "$EXTRACT_PATH"

echo "Downloading official open.mp $VERSION Linux package..."
curl --fail --location --retry 3 --retry-delay 1 "$DOWNLOAD_URL" --output "$ARCHIVE_PATH"

echo "$EXPECTED_SHA256  $ARCHIVE_PATH" | sha256sum --check -
echo "PASS: official Linux release archive SHA-256 verified."

tar -tzf "$ARCHIVE_PATH" >/dev/null
tar -xzf "$ARCHIVE_PATH" -C "$EXTRACT_PATH"
cp -a "$EXTRACT_PATH/." "$DESTINATION_PATH/"

SERVER_BINARY=$(find "$DESTINATION_PATH" -type f -name omp-server -print -quit)
if [ -z "$SERVER_BINARY" ]; then
    echo "ERROR: omp-server was not found in the extracted official package." >&2
    exit 1
fi

SERVER_ROOT=$(dirname -- "$SERVER_BINARY")
GAMEMODES_DIRECTORY="$SERVER_ROOT/gamemodes"
TARGET_CONFIG="$SERVER_ROOT/config.json"
TARGET_AMX="$GAMEMODES_DIRECTORY/launcher_smoke.amx"

if [ ! -d "$GAMEMODES_DIRECTORY" ]; then
    echo "ERROR: gamemodes directory is missing beside omp-server: $GAMEMODES_DIRECTORY" >&2
    exit 1
fi

if [ -e "$TARGET_CONFIG" ]; then
    BACKUP_PATH="$TARGET_CONFIG.rodnoi-backup-$(date +%Y%m%d-%H%M%S)"
    cp -p "$TARGET_CONFIG" "$BACKUP_PATH"
    echo "Existing config backed up to: $BACKUP_PATH"
fi

cp "$CONFIG_SOURCE" "$TARGET_CONFIG"
cp "$AMX_PATH" "$TARGET_AMX"
chmod +x "$SERVER_BINARY"

echo
echo "RODNOI isolated Linux smoke-test package is prepared."
echo "Server folder: $SERVER_ROOT"
echo "Gamemode:     $TARGET_AMX"
echo "Config:       $TARGET_CONFIG"
echo "Runtime:      open.mp $VERSION"
echo "Game port:    UDP 2093"
echo
echo "Review config.json and open UDP 2093 in both the OS and VPS firewalls."
echo "Install the 32-bit runtime libraries required by open.mp if they are absent."
echo "Start manually with:"
echo "  cd '$SERVER_ROOT' && ./omp-server"
echo
echo "The server was NOT started and no launcher/JNI files were changed."
