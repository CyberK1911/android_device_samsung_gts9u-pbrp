# PitchBlack Recovery Project (PBRP 4.0) Device Tree for Galaxy Tab S9 Ultra 5G (`gts9u`)

Device configuration for building **PBRP 4.0** (`android-12.1`) for the **Samsung Galaxy Tab S9 Ultra 5G** (`SM-X916B` / `gts9u`, Qualcomm `kalama` / SM8550).

Based on [TeamWin/android_device_samsung_gts9u](https://github.com/TeamWin/android_device_samsung_gts9u) (`android-12.1`).

## Screenshots
| Main | Settings |
| :---: | :---: |
| ![Main](screenshots/main.png) | ![Settings](screenshots/settings.png) |

| Themes (Customizations) |
| :---: |
| ![Themes](screenshots/themes.png) |

## Features & Fixes
- **Landscape touch fixed** (`RECOVERY_TOUCHSCREEN_SWAP_XY` + `RECOVERY_TOUCHSCREEN_FLIP_Y`), wired into Soong `libminuitwrp_defaults.go`
- **Odin-compatible image** — AVB hash footer (`SHA256_RSA4096`) padded to exact `/dev/block/by-name/recovery` size (`109,576,192` bytes) and `ustar`-formatted `recovery.tar`
- **`adb reboot` / BCB fixed** — `/etc/recovery.fstab` included so `init` locates `/misc` properly
- **Flashlight fixed** — `PB_TORCH_PATH="/sys/class/leds/led:torch_0"` (PM8550) + fixed `torch_` autodetect bug in `action.cpp`
- **UI scaling & layout fixes** — `retainaspect="1"` for nav/button icons, fixed repeating slider handle, centered Settings/Wipe tab indicators, expanded Settings tab touch targets (`548 × 160 px`)
- **Storage auto-mount** — `/data` auto-mounts on boot and bind-mounts `/data/media/0` → `/sdcard` (external SD moved to `/external_sd` to avoid collision)
- **MTP auto-enabled on boot** — `ffs.mtp` as `f1`, `ffs.adb` as `f2`, waits for `sys.usb.ffs.mtp.ready=1`, uses standard `18D1:4EE2` USB ID (fixes Linux `libmtp`/`kiod6` crash)
- **5 Built-in Themes** (under **Customizations**): **Default**, **Blue**, **AMOLED Black**, **White**, and **Yellow** (persisted via `pb_ui_theme`)

## Building Locally
```bash
repo init --depth=1 -u https://github.com/PitchBlackRecoveryProject/manifest_pb -b android-12.1 --no-repo-verify
repo sync -c --no-clone-bundle --no-tags --optimized-fetch --prune --force-sync -j$(nproc)

git clone https://github.com/CyberK1911/android_device_samsung_gts9u-pbrp.git device/samsung/gts9u
git -C bootable/recovery apply device/samsung/gts9u/patches/0001-pbrp-gts9u-fixes.patch

export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch pb_gts9u-eng
mka -j$(nproc) pbrp
```

To make `recovery.img` Odin-compatible:
```bash
OUT=out/target/product/gts9u
python3 external/avb/avbtool.py add_hash_footer \
  --image "$OUT/recovery.img" \
  --partition_size 109576192 \
  --partition_name recovery \
  --algorithm SHA256_RSA4096 \
  --hash_algorithm sha256 \
  --key external/avb/test/data/testkey_rsa4096.pem \
  --rollback_index 0 \
  --rollback_index_location 0
tar --format=ustar -C "$OUT" -cf "$OUT/recovery.tar" recovery.img
```

## Flashing
- **Odin:** Flash `recovery.tar` in the `AP` slot.
- **Root ADB / Existing Recovery:**
  ```bash
  adb push recovery.img /tmp/pbrp.img
  adb shell "dd if=/tmp/pbrp.img of=/dev/block/by-name/recovery bs=4096 && sync && rm -f /tmp/pbrp.img"
  adb reboot recovery
  ```

## Known Notes
- `TW_INCLUDE_CRYPTO := false` (carried over from upstream TeamWin tree; `/data` decryption is disabled).
