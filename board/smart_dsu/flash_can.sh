#!/usr/bin/env sh
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/env.sh"
if [ ! -f "$REPO_DIR/tests/gateway/enter_canloader.py" ]; then
  echo "CAN loader is missing from this checkout. Use $SCRIPT_DIR/recover.sh with SDSU in DFU mode." >&2
  exit 1
fi
cd "$REPO_DIR/board"
GATEWAY=1 SDSU=1 scons -u
cd "$SCRIPT_DIR"

../../tests/gateway/enter_canloader.py ../obj/panda.bin.signed
