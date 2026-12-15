# Xiaomi Redmi Note 9 Pro Max (`excalibur`)

Runs Ubuntu Touch 24.04 (official port) and postmarketOS v26.06 (unsupported variant, with two fixes). On postmarketOS there is no charger driver yet: it charges at about 0.75 A from a USB-C charger once its device tree makes the USB-C port dual-role ([charging](charging/)), with no fast charging. Of the five cameras two work, the 8 MP ultrawide and the 5 MP macro, with a device tree of its own, a kernel module fix and a ported sensor driver ([below](#cameras-on-postmarketos)).

## Contents

- [Facts](#facts)
- [Which system](#which-system)
- [Installing Ubuntu Touch](#installing-ubuntu-touch)
- [Installing postmarketOS](#installing-postmarketos)
- [Hardware status](#hardware-status)
- [Going back](#going-back)
- [Notes from testing](#notes-from-testing)
- [Last checked](#last-checked)

## Facts

| | |
|---|---|
| Phone | Redmi Note 9 Pro Max, India model `M2003J6B1I` |
| Codename | `excalibur`, in the `miatoll` family with `curtana` (Note 9S), `joyeuse` (Note 9 Pro global) and `gram` (Poco M2 Pro) |
| SoC | Qualcomm Snapdragon 720G (`SM7125`), Adreno 618 GPU |
| Panel | Huaxing FT8756 (`dsi_ft8756_huaxing_vid_display`) with FocalTech touch; 1080 × 2400, rounded corners, camera hole at the top centre |
| Partitions | A-only (one system slot), dynamic partitions; `boot` 128 MiB, `cache` 384 MiB, `dtbo` 24 MiB, `super` 8 GiB, `userdata` ~105 GiB |
| Bootloader | Unlockable from Linux with MiUnlockTool ([guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/xiaomi-unlock-from-linux.md)). Never relock it while anything but stock MIUI is installed |
| Anti-rollback | Index 1; reported as not enforced on this family |

With one system slot, Linux replaces Android: dual boot isn't practical.

## Which system

| | Ubuntu Touch 24.04 | postmarketOS v26.06 |
|---|---|---|
| Support | Official port, runs over Android 10's hardware drivers (Halium) | Unsupported variant of a supported family; boots with the `joyeuse` device tree and two fixes |
| Hardware | Most complete: charging works; UBports lists calls and the camera as working | Display, touch, GPU, Wi-Fi, 4G data and SMS work; no charger driver (it charges, without fast charging), two of five cameras, call audio untested |
| Browser and GPU | Only Qt WebEngine (Chromium 140) gets the GPU | Any current Chromium (156) on any Wayland compositor gets the GPU |
| System | Read-only image, updated by UBports | Alpine-based, writable, packages with `apk` |

Choose Ubuntu Touch for a phone that just works; postmarketOS for a current Linux stack, a custom UI or a kiosk.

## Installing Ubuntu Touch

1. **Unlock the bootloader** ([guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/xiaomi-unlock-from-linux.md)). Unlocking wipes the phone.
2. **Flash the stock Android 10 ROM** (MIUI 12, `excalibur_in_global_images_V12.0.4.0.QJXINXM`, about 3.1 GB): the port runs over Android 10's drivers, and the installer doesn't downgrade for you. Verify it first and use `flash_all.sh`, never `flash_all_lock.sh` ([Safe flashing](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/safe-flashing.md)). The ROM's anti-rollback index is 1, the same as the phone's.
3. **Run the UBports Installer** (0.11.2) with channel `24.04-2.x` stable and **Wipe Userdata, Partitioning and Bootstrap** on ([Ubuntu Touch](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/ubuntu-touch.md)). Use the 2.x series: from 24.04-2.0, the status bar avoids the rounded corners and the camera hole.

   <img src="../../docs/images/ubuntu-touch-status-bar-fix.png" width="540" alt="Status bar before and after: on 24.04-1.x the clock runs into the rounded corner; on 24.04-2.x it sits clear and the icons part around the camera hole">

   *Top: 24.04-1.x. Bottom: 24.04-2.x, which reads the phone's cutouts.*

## Installing postmarketOS

The full technique is in [postmarketOS on an unsupported variant](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/postmarketos-unsupported-variant.md). What this phone needs:

| Fix | Why |
|---|---|
| U-Boot `hwname` match patch | The family's U-Boot picks a device tree by matching `androidboot.hwname=curtana` or `joyeuse` in the command line the phone's bootloader passes; this phone passes `excalibur`. Changing the two `androidboot.hwname=joyeuse` strings in U-Boot's placeholder device tree to `androidboot.hwname=excalib` (same length, a prefix of `excalibur`) makes it match the `joyeuse-huaxing` tree. [`uboot-match-patch.py`](https://github.com/trycarlos/carlos/tree/main/skills/carlos/scripts/uboot-match-patch.py) does it; from the 2025-06-02 release (SHA-256 `6878802d…`) the result has SHA-256 `1909a3d3…`. |
| pmbootstrap `boot_size = 256` | The kernel's boot partition goes into `cache` (384 MiB); pmbootstrap refuses less than 512 MiB unless patched ([`pmbootstrap-small-boot.patch`](https://github.com/trycarlos/carlos/tree/main/skills/carlos/scripts/pmbootstrap-small-boot.patch), then `PMB_ALLOW_SMALL_BOOT=1`). |
| `plymouth.enable=0` | The boot splash is reported to hang this family's display driver. Add it to `device-xiaomi-miatoll`'s `kernel-cmdline.conf` in a local pmaports checkout and bump `pkgrel`. |
| Upstream `tqftpserv` ≥ 1.3 | The modem stays offline with the packaged 1.1.1 ([Qualcomm modem debugging](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/qualcomm-modem-debugging.md)). [`tqftpserv-upstream.sh install`](https://github.com/trycarlos/carlos/tree/main/skills/carlos/scripts/tqftpserv-upstream.sh) builds it and adds the systemd override. |

Flash from fastboot, U-Boot last:

```sh
fastboot -s <serial> flash cache    xiaomi-miatoll-boot.img
fastboot -s <serial> flash userdata xiaomi-miatoll-root.img
fastboot -s <serial> erase dtbo
fastboot -s <serial> flash boot     u-boot-sm7125-excalibur.img
fastboot -s <serial> reboot
```

After the first boot, for Chromium and web apps: `gsettings set sm.puri.phoc scale-to-fit true` and the other settings in [Chromium kiosk, and Chromium in Phosh](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/chromium-kiosk.md).

## Hardware status

"Works" means it was tested and works; "partial" works with gaps; "broken" does not work; "reported" is listed as working by the port's project but not tested here; "untested" wasn't tried, not that it fails.

<!-- HARDWARE:START -->
| | Ubuntu Touch 24.04-2.2 | postmarketOS v26.06, Phosh |
|---|---|---|
| Display, backlight | works | works |
| Touch | works | works: FocalTech FT8756 |
| GPU | works: Android drivers via Halium | works: freedreno, firmware `a630_sqe.fw`, `a630_gmu.bin`; Phosh and WebGL render on the Adreno |
| Wi-Fi | works | works |
| Bluetooth | untested | partial: the WCN399x's Bluetooth, which shares the chip with Wi-Fi, works once it is set up after the Wi-Fi firmware is up; set up at its first chance (about 6 s into a boot), its first command timed out on about one boot in three (`Opcode 0x0c03 failed: -110`), its firmware crashed a minute later and it stayed off, failing every suspend, until a reboot (carlOS loads `hci_uart` once `wlan0` exists: 8 boots of 8); with no Bluetooth stack driving it, it also crashes a minute after its setup |
| Modem (data, SMS, calls) | works: mobile data works; SMS not tested; UBports lists calls as working | partial: data works with upstream `tqftpserv`: LTE, IPv4 and IPv6, ~28 Mbit/s down, reconnects after reboot; SMS works both ways; calls connect, call audio not tested (`q6voiced` is probably needed); the IPA's runtime suspend can hang (6.14.7), mobile data then carrying nothing and every network change (NetworkManager, `ip`) waiting on it until a forced restart, so carlOS keeps the IPA from runtime suspend (`92-carlos-xiaomi-excalibur-ipa.rules`); the phone's own suspend still works with it With carlOS's kernel (linux-postmarketos-qcom-sm7125 r12: the q6voice drivers and the VoiceMMode1 link) and q6voiced on hw:0,6, call audio works both ways on the loudspeaker (2026-12-11), once the uplink's DSP chain is the plain one (`VoiceMMode1 TX Topology` 0x10F70; the default echo canceller sends silence without calibration) and the call routes are on before the call is active; the earpiece is not routed yet. ([guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/qualcomm-modem-debugging.md)) |
| Audio (speaker, microphones, earpiece, headphones) | untested | partial: speaker (TAS2562 amplifier) and bottom microphone work in 16-bit samples; in 24-bit, PipeWire's default, this kernel's ADSP path plays and records silence, so carlOS opens the card in 16-bit (a WirePlumber rule); the UCM boot sequence must run (alsa-utils' udev rule), or the amplifier stays at -110 dB; the bottom microphone records zeros until its SoundWire port (`ADC1 Switch`) is on, which PipeWire never switches (a udev rule does); earpiece, headphones, top microphone not tested |
| Charging | works: Android's `qpnp-smb5` driver | partial: charges from a USB-C charger at about 0.75 A once the device tree makes the USB-C port dual-role (with the stock tree, only USB-A sources reach the charger, slowly); no charger driver, so no fast charging and no charging status ([guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/charging-without-a-driver.md)) ([fix](charging/)) |
| Battery gauge | untested | partial: capacity and voltage; status always "Unknown" |
| Suspend | untested | partial: `s2idle`, with four things in the way, each fixed in carlOS: the ADSP crashes at resume, taking the sound card until a reboot, unless its FastRPC daemons (`hexagonrpcd`) are stopped before the suspend; once the Bluetooth controller's firmware has crashed (on some boots), its driver's suspend step times out and every suspend fails, unless the driver is detached first; ModemManager started without `--test-quick-suspend-resume` (D-Bus activation runs it bare) turns the modem off before each suspend and loses it at resume; and nothing wakes the phone for a call or a text, as the modem's link interrupt is never a wake source (`IRQF_NO_SUSPEND`) and not routed through the PDC, which carlOS's kernel patch works around in QRTR (messages from the modem's voice and SMS services wake the system); with all four, a call wakes the phone and rings |
| USB (networking, roles) | untested | works: USB networking and SSH work (tested with the stock source-only port, not yet with the dual-role tree); dual-role with the excalibur device tree ([fix](devicetree/)) |
| Cameras | reported: listed as working by UBports | partial: the 8 MP ultrawide on GC8034 units and the 5 MP macro work; main, depth and front don't ([guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/mainline-camera.md)) ([fix](camera/)) |
| Sensors, rotation | untested | untested: sensor service runs; rotation not tested |
| GPS, NFC, fingerprint | untested | partial: GPS works, indoors too, once the modem's GNSS engine is unlocked (carlos-gnss); fingerprint can't: the sensor (FPC or Goodix, by unit) is read by TrustZone, and Linux only powers it; NFC untested |
| Buttons, vibration, headset jack | untested | works: detected (drv2624 haptics) |
<!-- HARDWARE:END -->

### Cameras on postmarketOS

The kernel picks the `joyeuse-huaxing` device tree (the U-Boot match patch above), which describes the Redmi Note 9 Pro's cameras: a front `ovti,ov16a1q` and a macro `samsung,s5k5e9` with a `dongwoon,dw9714` focus motor. With it, both fail at boot (`ov16a1q: Cannot read register 12299`, `s5k5e9: Cannot read register 0` after a CCI timeout), and because a sensor never binds, `qcom-camss` never registers `/dev/media0`: no app sees any camera.

**In carlOS** nothing has to be built: carlOS's kernel package (`linux-postmarketos-qcom-sm7125` from its repository, release 10 and later) carries the changes below, the GC8034 driver and this phone's tree, and `carlos-xiaomi-excalibur` names the tree in the boot entry and runs `camera-reprobe` at boot as an OpenRC service (`carlos-camera-reprobe`). Both sensors bind, and carlOS's camera lists them. The rest of this section is how they were made to work, on postmarketOS's own kernel.

The Pro Max's cameras ([camera guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/mainline-camera.md) for how to find them):

| Camera | Sensor | Driver |
|---|---|---|
| Main, 64 MP | Samsung S5KGW1 | none anywhere |
| Ultrawide, 8 MP | OmniVision OV8856 or GalaxyCore GC8034, by unit | OV8856 in mainline; GC8034 [ported here](camera/gc8034/) from Rockchip's kernel |
| Macro, 5 MP | Samsung S5K5E9 | in the sm7125 kernel (out of tree) |
| Depth, 2 MP | GalaxyCore GC02M1 | none |
| Front, 32 MP | OmniVision OV32A1Q (not joyeuse's OV16A1Q) | none |

**The macro works** with three changes, all in [`camera/`](camera/) and [`devicetree/`](devicetree/):

- [`sm7125-xiaomi-excalibur.dts`](devicetree/sm7125-xiaomi-excalibur.dts): joyeuse's tree with the front sensor and its CAMSS endpoint disabled, the macro's clock at 24 MHz and a second 2.8 V analog rail (TLMM GPIO 43), as Xiaomi's own excalibur kernel has them.
- [`camss-csiphy-fix.patch`](camera/camss-csiphy-fix.patch): the CSIPHY lane table and PHY-enable writes for this SoC, from [asidko/qcom-camss-mainline](https://github.com/asidko/qcom-camss-mainline).
- [`s5k5e9-probe-retry.patch`](camera/s5k5e9-probe-retry.patch): a retry in the sensor driver. On about a third of boots the first read gets no answer, and the CCI controller stays in that state until it suspends and resumes (its autosuspend delay is 1 s); the driver now power-cycles the sensor, waits 2 s and tries again, four tries in all. Eight boots in a row found the camera (four of them on the third try). The device tree also gives the sensor the camera block's power domain (`TITAN_TOP_GDSC`), without which a second try failed with `Failed to enable xvclk` (EBUSY).

Build both on the phone, against the kernel package's own source (tag `sm7125-6.14.7` for `linux-postmarketos-qcom-sm7125` 6.14.7-r0) and its config, and boot the tree from a second boot entry, so the original stays one menu choice away. The steps are in the [camera guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/mainline-camera.md#build-on-the-phone). Then `dmesg` shows `s5k5e9 13-002d: Detected s5k5e9 sensor`, `cam -l` (libcamera 0.7.1) lists it as "Internal back camera", and `cam -c1 --capture=8 --stream role=still --file=frame#.ppm` writes 2584 × 1944 frames at 19 to 38 fps. The image is real and in focus but pale: libcamera has no tuning file for this sensor yet.

The first changes went in together, so which of them the macro needs isn't separated yet; removing the front sensor (so `qcom-camss` can register) is the likely one. Giving the rails a 5 ms start-up delay made no difference and isn't in the tree.

**The ultrawide works** on units with the GalaxyCore GC8034:

- **Which sensor.** Xiaomi's excalibur kernel wires the ultrawide like mainline curtana's OV8856: on the macro's CCI bus (CCI0, master 1), clock MCLK4, reset on TLMM GPIO 30, CSIPHY 0 with two lanes, the macro's 2.8 V and 1.2 V rails. Units ship an OV8856 (at `0x36`) or a GC8034 (at `0x37`). The OV8856 driver at `0x36` got no answer (`-5`); pointed at `0x37` it read a wrong chip ID (`chip id mismatch: 885a!=0`, `-6`). Something answered there, so the unit tested has the GC8034. The [camera guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/mainline-camera.md#which-variant-a-unit-has) has the method.
- **The driver.** Mainline has none. [`gc8034/gc8034.c`](camera/gc8034/gc8034.c) ports Rockchip's (rockchip-linux/kernel `develop-6.1`, GPL-2.0): its register tables, exposure and gain programming and power sequence, without Rockchip's module ioctls and OTP calibration, for kernel 6.14. Rockchip's 30 fps two-lane tables streamed garbled frames here: every line arrived 3856 bytes long instead of 4080, so the picture sheared and ran short of the frame. Its 15 fps set (336 MHz link, 672 Mbps a lane) is right: 3264 × 2448 RAW10 at 15 fps. The tables expect a 24 MHz input clock, so the tree runs MCLK4 at 24 MHz rather than Xiaomi's 19.2. Build it on the phone like the other modules (`make -C <kernel tree> M=$PWD modules` in that folder) and put `gc8034.ko` in `/lib/modules/$(uname -r)/updates/`.
- **The tree.** [`sm7125-xiaomi-excalibur.dts`](devicetree/sm7125-xiaomi-excalibur.dts) has its node, `galaxycore,gc8034` at `0x37`, on CSIPHY 0 at a 336 MHz link. On an OV8856 unit, use mainline curtana's `ov8856@36` node instead; it isn't tested here. A sensor whose node probes but never binds keeps `qcom-camss` from registering, which hides the macro too. So test a changed tree for one boot first ([camera guide](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/mainline-camera.md#boot-it-from-a-second-entry)).
- **Boot.** The GC8034 also missed its first read once (a `-110` timeout on the shared bus): the driver retries like the macro's. On about one boot in twelve the macro still missed all four tries. [`camera-reprobe`](camera/camera-reprobe), a script run by [`camera-reprobe.service`](camera/camera-reprobe.service) (in carlOS, by the OpenRC service `carlos-camera-reprobe`), binds either driver again, up to five times 10 s apart, until both sensors are found.

`cam -l` then lists two cameras, `/base/soc@0/cci@ac4a000/i2c-bus@1/gc8034@37` and `…/s5k5e9@2d`. The ultrawide's picture is wider than the macro's and focuses at a distance; its colours look right, though it comes out brighter than the macro with libcamera's uncalibrated defaults.

**In apps**, through PipeWire: WirePlumber lists it as "Built-in Back Camera" (libcamera) and the desktop portal reports a camera. Chromium reaches it with `--enable-features=WebRtcPipeWireCamera` once the session runs `graphical-session.target` (the portal's service needs it; a bare sway session doesn't start it). In a tab, `getUserMedia` gives the camera at 640 × 480 and 30 fps. libcamera's formats reach Chromium without a frame rate, and it uses them anyway.

**With GStreamer** (`gstreamer-tools`, `libcamera-gstreamer`, `gst-plugins-good`), a program can run the camera itself:

```sh
gst-launch-1.0 libcamerasrc camera-name=/base/soc@0/cci@ac4a000/i2c-bus@1/gc8034@37 \
  ! video/x-raw,width=1632,height=1224 ! videoconvert ! videoflip method=clockwise \
  ! jpegenc ! multipartmux ! fdsink fd=1
```

- **Size.** The macro's full size is 2584 × 1944; 2592 fails to negotiate.
- **Rotation.** Both sensors are mounted a quarter turn from portrait (rotation 270), and `method=clockwise` makes the picture upright.
- **Frame count.** `libcamerasrc` has no `num-buffers`; read frames and stop.
- **Exposure.** The automatic exposure settles in about seven frames.
- **One process.** While one process holds a camera, another can't even list it: `cam -l` comes back empty.

## Going back

All through fastboot; read [Safe flashing](https://github.com/trycarlos/carlos/tree/main/skills/carlos/references/guides/safe-flashing.md) first.

- **To stock MIUI 12 (Android 10):** flash `excalibur_in_global_images_V12.0.4.0.QJXINXM` with its `flash_all.sh`. It refuses any device but `excalibur` and rewrites every partition, U-Boot included. Never run `flash_all_lock.sh`: relocking with anything but stock MIUI bricks the phone.
- **To Ubuntu Touch:** flash that ROM, then follow [Installing Ubuntu Touch](#installing-ubuntu-touch) from step 3.
- Never flash a ROM for `curtana`, `joyeuse` or `gram`, nor one from another region: a wrong-variant flash is the usual way to hard-brick this family.
- Community reports describe a free EDL recovery for this family (`bkerler/edl` with a patched loader); it's untested here, so don't rely on it.

## Notes from testing

Measurements behind the tables above, from 2026-11-20 and 2026-11-21.

**Charging.** 2026-11-28, with a Mac USB-C power adapter: with the stock tree's source-only USB-C port the battery drained (the gauge read about +60 mA); with the dual-role tree, about −0.75 A with the screen on, and 46 % → 72 % in about 85 minutes. Earlier, 2026-11-21, wall charger, screen off: 75 % → 83 % in 30 minutes, voltage 4152 → 4228 mV. From a PC's USB port the battery still supplied about 55–240 mA (200–350 mA unplugged). The gauge's `current_now` read only about −200 mA while charging; capacity and voltage are more reliable. Full brightness with Firefox open drew about 540 mA, roughly 10 % an hour on the 5,020 mAh battery. `s2idle` suspend and resume work, with a harmless kernel warning on resume.

**Chromium.** In a `cage` kiosk at scale 3: viewport 360 × 800, `devicePixelRatio` 3, WebGL `ANGLE (…, FD618, OpenGL ES 3.2)`, 58–60 fps with WebGL and CSS animations; no hardware video decoding. Safe area: the top 101 px (≈ 34 CSS px) for the camera hole and corners, corner radius about 29 px (≈ 10 CSS px), camera hole at x 491–581 px (≈ 164–194 CSS px).

**Modem.** With `tqftpserv` 1.1.1, its log showed about 30 `RRQ … rsize=0 seek=0` per boot and the `/readwrite` files stayed at 0 bytes. With upstream `v1.3-4-geb4b9a0` the modem registered by itself about 27 seconds after boot. The phone's own modem firmware (from the ROM's `NON-HLOS.bin`, joined with [`squash-mdt.py`](https://github.com/trycarlos/carlos/tree/main/skills/carlos/scripts/squash-mdt.py), `MPSS.AT.4.4.c2-00030`) behaves the same as the packaged one, so the packaged one is fine.

**Ubuntu Touch.** On the 2.x series the status bar is 101 px tall and its icons split around the camera hole. The StevenBlack hosts list misses Taboola's `tblcontent.com`; add it to block that feed.

## Last checked

Ubuntu Touch install: 2026-11-20. postmarketOS install and hardware: 2026-11-20 and 2026-11-21 (modem, SMS, data, charging, Chromium). Charging, the USB-C port and UPower: 2026-11-28. Cameras: 2026-11-23 (the macro and the ultrawide capture; main, depth and front not tried).
