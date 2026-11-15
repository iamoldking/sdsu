#!/usr/bin/env sh
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/env.sh"
require_dfu
cd "$REPO_DIR/board"
GATEWAY=1 SDSU=1 scons -u
cd "$SCRIPT_DIR"

"$DFU_UTIL" -d 0483:df11 -a 0 -s 0x08004000 -D ../obj/panda.bin.signed
"$DFU_UTIL" -d 0483:df11 -a 0 -s 0x08000000:leave -D ../obj/bootstub.panda.bin
