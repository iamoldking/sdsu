# SDSU 韌體燒錄

有兩種方法：

- **DFU**：要按 BOOT，板子不管什麼狀態都能救。
- **USB**：不用按 BOOT，但板子要能正常開機。

> SDSU 要經過 USB 2.0 hub（或 USB-A to C 線）接電腦。用 C-to-C 直接接，電腦會認不到。

兩個腳本都會先自動編譯（`GATEWAY=1 SDSU=1 scons -u`），再把主程式寫到 `0x08004000`、bootstub 寫到 `0x08000000`。

先進入腳本目錄：

```sh
cd board/smart_dsu
```

## 方法一：DFU（按 BOOT）

1. **按住 BOOT**，透過 hub 插上 SDSU。
2. 確認板子進入 DFU，要看到 `Found DFU: [0483:df11]`：

   ```sh
   dfu-util -l
   ```

3. 燒錄：

   ```sh
   ./recover.sh
   ```

4. 看到兩次 `File downloaded successfully` 後，放開 BOOT，拔掉再插上。

> 燒錄過程中不要拔線，也不要放開 BOOT。
> 如果出現 `Error during download` 或 `ERASE_PAGE`，板子通常還在 DFU，直接再跑一次 `./recover.sh`。

## 方法二：USB（不用按 BOOT）

板子要正常執行，電腦看得到 `panda`（`0xbbaa:0xddcc`）。

```sh
./recover_usb.sh
```

腳本會透過 USB 讓板子切到 bootstub，再進入 STM32 DFU（最多等 10 秒），最後寫入韌體。完成後拔掉再插上。

如果出現 `No STM32 DFU device found`，先確認板子是否已經在 DFU：

```sh
dfu-util -l
```

有看到 `Found DFU`，就改跑 `./recover.sh`，不用按 BOOT。

## 燒完確認

在 repo 根目錄執行：

```sh
.venv/bin/python -c "from python import Panda; p=Panda(); print('bootstub', p.bootstub)"
```

| 結果 | 意思 |
|---|---|
| `bootstub False` | 主程式正常執行 |
| `bootstub True` | 停在 bootstub，請重新燒錄 |
| 找不到裝置 | 板子沒有開機，改用方法一（DFU）重新燒錄 |

## USB 裝置對照

| 裝置 | Vendor:Product | 狀態 |
|---|---|---|
| `panda` | `bbaa:ddcc` | 主程式執行中 |
| `panda` | `bbaa:ddee` | bootstub |
| `STM32 BOOTLOADER` | `0483:df11` | STM32 DFU，可以燒錄 |
