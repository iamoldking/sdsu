#!/usr/bin/env sh
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/env.sh"
cd "$REPO_DIR/board"
GATEWAY=1 SDSU=1 scons -u
PYTHONPATH=.. python3 -c "from python import Panda; Panda().reset(enter_bootstub=True); Panda().reset(enter_bootloader=True)" || true
# The board needs about a second to reset into the STM32 bootloader; wait up to 10 s.
i=0
while [ $i -lt 10 ] && ! "$DFU_UTIL" -l -d 0483:df11 2>/dev/null | grep -q 'Found DFU'; do
  sleep 1
  i=$((i+1))
done
require_dfu
cd "$SCRIPT_DIR"

"$DFU_UTIL" -d 0483:df11 -a 0 -s 0x08004000 -D ../obj/panda.bin.signed
"$DFU_UTIL" -d 0483:df11 -a 0 -s 0x08000000:leave -D ../obj/bootstub.panda.bin
