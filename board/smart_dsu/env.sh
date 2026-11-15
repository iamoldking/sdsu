# Shared setup for SDSU flashing scripts (source after setting SCRIPT_DIR).
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)
if [ -d "$REPO_DIR/.venv/bin" ]; then
  PATH="$REPO_DIR/.venv/bin:$PATH"
  export PATH
fi
for tool in scons python3 arm-none-eabi-gcc dfu-util; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Missing tool: $tool. See $SCRIPT_DIR/README.md" >&2
    exit 1
  fi
done
DFU_UTIL=${DFU_UTIL:-dfu-util}

require_dfu() {
  if ! "$DFU_UTIL" -l -d 0483:df11 | grep -q 'Found DFU:'; then
    echo "No STM32 DFU device found. Put SDSU into DFU mode (STM32 BOOTLOADER), then retry." >&2
    exit 1
  fi
}
