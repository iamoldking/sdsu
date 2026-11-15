# SDSU firmware recovery

Install `arm-none-eabi-gcc` and `dfu-util`, then create a Python environment
from the repository root:

```sh
python3 -m venv .venv
.venv/bin/pip install scons pycryptodome libusb1 requests tqdm hexdump
```

Put the board into DFU mode (`STM32 BOOTLOADER` in the USB device list), then run:

```sh
./board/smart_dsu/recover.sh
```

The scripts automatically use the repository's `.venv` and work from any
working directory. Recovery builds with `GATEWAY=1 SDSU=1`, writes the SDSU
application and bootstub, and requests a restart. Successful downloads confirm
the writes; normal startup must be checked separately after releasing BOOT
and power cycling the board.

`flash_can.sh` requires `tests/gateway/enter_canloader.py`, which is absent
from this checkout. Use DFU recovery instead.
