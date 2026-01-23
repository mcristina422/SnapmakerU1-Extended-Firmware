#!/bin/bash

ROOT_DIR="$(realpath "$(dirname "$0")/../../../..")"

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <rootfs-dir>"
  exit 1
fi

set -exo pipefail

GIT_URL=https://github.com/Clon1998/mobileraker_companion.git
GIT_SHA=1e866ae25278d574d38e779c1a31a9780a130761

TARGET_DIR="$ROOT_DIR/tmp/mobileraker_companion"

if [[ ! -d "$TARGET_DIR" ]]; then
  git clone "$GIT_URL" "$TARGET_DIR" --recursive
  if ! git -C "$TARGET_DIR" checkout "$GIT_SHA"; then
    git fetch origin "$GIT_SHA"
    git -C "$TARGET_DIR" checkout "$GIT_SHA"
  fi
fi

echo ">> copying mobileraker to /home/lava/mobileraker_companion"
cp -v -n -r $TARGET_DIR $1/home/lava/

# TODO: setup venv? 
echo ">> Installing Python dependencies for mobileraker"
"$ROOT_DIR/scripts/helpers/chroot_firmware.sh" "$1" /usr/bin/python3 -m venv /home/lava/mobileraker-env
"$ROOT_DIR/scripts/helpers/chroot_firmware.sh" "$1" /home/lava/mobileraker-env/bin/python3 -m pip install $(cat $TARGET_DIR/scripts/mobileraker-requirements.txt)
