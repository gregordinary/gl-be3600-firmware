# GL.iNet GL-BE3600 (Slate 7) firmware, built from OpenWrt

This is an unofficial build of **OpenWrt** for the GL.iNet GL-BE3600, a Wi-Fi 7 travel router also
sold as the Slate 7. It aims to be plain OpenWrt, plus the patches this router needs until OpenWrt
supports it directly.

GitHub builds the image from the files in this repository, so you can see exactly what goes into it.
You can also [build it yourself](BUILDING.md).

> [!NOTE]
> This project is not affiliated with **OpenWrt** or GL.iNet, and neither endorses it. OpenWrt is a
> registered trademark owned by Software Freedom Conservancy (SFC). The official project is at
> <https://openwrt.org>.

> [!WARNING]
> This is test firmware, and it has been tested on one unit. Please read
> [Before you install](#before-you-install) first.

## Image contents

- OpenWrt's development version from December 28, 2026, with Linux 6.18
- [Patches](patches/README.md) that add support for the GL-BE3600
- Qualcomm's Wi-Fi firmware, version 1.6 (`WLAN.WBE.1.6-01342`)
- LuCI, OpenWrt's web interface
- Wi-Fi debug counters, which help with bug reports

Everything else uses OpenWrt's defaults. After installing, open `http://192.168.1.1`, log in as `root`
with an empty password, and set your own. Wi-Fi is off until you set it up, as on any new OpenWrt
install.

## What works

| Feature | Status |
|---|---|
| WAN and LAN ports | Work at 1G. 2.5G is untested |
| 2.4 GHz and 5 GHz Wi-Fi | Work with WPA2 and WPA3, including after restarts and power loss. 160 MHz is untested |
| Updating from the web interface | Works, and keeps your settings |
| Going back to GL.iNet's firmware | Works, tested with version 4.10.3 |
| Touchscreen | Works, and stays off until a program uses it. See [Use the screen](#use-the-screen) |
| Slide switch | Works, and does nothing until a program uses it |
| USB 3 drives | Untested |
| Long-term use | Untested |

If you try one of the untested ones, please
[open an issue](https://github.com/gregordinary/gl-be3600-firmware/issues) and say how it went.

Most OpenWrt packages install as usual. The exception is anything that needs its own kernel module,
such as WireGuard or SQM. You can add those by [building your own image](BUILDING.md#add-packages).
Updating the package list shows two "unavailable" warnings, which you can ignore: OpenWrt doesn't
publish packages for this router's processor family yet.

## Before you install

Back up your router while it still runs GL.iNet's firmware. GL.iNet's download only has the main
system in it. The bootloader and your unit's own Wi-Fi calibration and addresses aren't included, so
keep this backup in case they're ever damaged. Installing this firmware doesn't change them, but a
mistake with a flash command could.

To make the backup:

1. Connect your computer to the router and copy partitions 0 to 14 over SSH, using the commands for
   your system below. Run them one line at a time. SSH asks for the router's admin password for every
   file, and the files take about 19 MB.

   **Linux or macOS**, in a terminal:

   ```sh
   mkdir be3600-backup && cd be3600-backup
   ssh root@192.168.8.1 cat /proc/mtd > proc-mtd.txt
   for n in $(seq 0 14); do ssh root@192.168.8.1 cat /dev/mtd$n > mtd$n.bin; done
   ```

   Then check the calibration partition, `mtd11`. This prints `OK` if your copy matches the router:

   ```sh
   ssh root@192.168.8.1 cat /dev/mtd11 | cmp - mtd11.bin && echo OK
   ```

   **Windows 10 or 11**, in Command Prompt (`cmd`). Don't use PowerShell for this, because some
   versions damage binary files when saving them this way.

   ```bat
   mkdir be3600-backup && cd be3600-backup
   ssh root@192.168.8.1 cat /proc/mtd > proc-mtd.txt
   for /L %n in (0,1,14) do ssh root@192.168.8.1 cat /dev/mtd%n > mtd%n.bin
   ```

   Then check the calibration partition, `mtd11`. Your copy is good if both commands print the
   same long checksum:

   ```bat
   ssh root@192.168.8.1 sha256sum /dev/mtd11
   certutil -hashfile mtd11.bin SHA256
   ```

   If Windows can't find `ssh`, add **OpenSSH Client** under **Optional features** in Settings.

   The remaining partition, `mtd15`, is GL.iNet's system and your settings. To keep a copy of that too,
   run this in the same window. It works on all three systems and takes another 516 MB:

   ```sh
   ssh root@192.168.8.1 cat /dev/mtd15 > mtd15.bin
   ```

2. Store the backup somewhere safe and private. It contains your unit's serial number and addresses.
3. Download GL.iNet's firmware for the GL-BE3600 from <https://dl.gl-inet.com>, in case you want to
   go back.

## Install

You install through the router's built-in recovery page, so there is no need to open the case. The
steps are:

1. Download the file ending in `squashfs-factory.bin` from the
   [releases page](https://github.com/gregordinary/gl-be3600-firmware/releases), and
   [check it](#check-your-download).
2. Connect your computer to the LAN port.
3. Follow GL.iNet's [recovery guide](https://docs.gl-inet.com/router/en/4/faq/debrick/) to open the
   `FIRMWARE UPDATE` page.
4. Choose the file and start the update.
5. When the router has restarted, open `http://192.168.1.1` and set a password.

> [!CAUTION]
> Use only the `FIRMWARE UPDATE` page. The recovery server also has pages named `/uboot.html` and
> `/art.html`, which overwrite the bootloader and your Wi-Fi calibration.

### Update

*For routers already running OpenWrt. Coming from GL.iNet's firmware? See [Install](#install).*

In the web interface, go to **System > Backup / Flash Firmware** and choose the file ending in
`squashfs-sysupgrade.bin`. The factory file is only for the recovery page.

### Go back to GL.iNet's firmware

Use the same recovery page with the firmware you downloaded from GL.iNet. The page is still there,
because installing this image leaves the bootloader and calibration as they were. GL.iNet's firmware
starts with its default settings, at `http://192.168.8.1`.

## Use the screen

The screen is off by default. The optional [status lights](screen-status/README.md) show the state of
the WAN, LAN and Wi-Fi, and blink when data moves:

![Five icons in a row: power, WAN at 2.5G, LAN at 1G, 2.4 GHz and 5 GHz](screen-status/preview.png)

They install from the web interface, with a file from the releases page. The same folder has a guide
to [changing what the screen shows](screen-status/CUSTOMIZING.md).

## New releases

Routers don't update themselves, so it's worth hearing about new releases, which also bring OpenWrt's
security fixes. On GitHub, choose **Watch > Custom > Releases** at the top of this page. Then follow
[Update](#update).

GitHub also builds the latest OpenWrt with these patches once a week, to show early when something
needs fixing. Nobody has tried those builds on a router. One becomes a release only after it has been
tested.

### Official OpenWrt support

OpenWrt doesn't support this router yet. The first step is
[pull request 23161](https://github.com/openwrt/openwrt/pull/23161), which adds its processor family,
the IPQ53xx. The GL-BE3600 itself would come after that, in a pull request of its own. Once OpenWrt has
both, you won't need this project anymore.

## Check your download

GitHub signs a record for each release file that says which version of this repository it was built
from. You can check it with the [GitHub CLI](https://cli.github.com), version 2.49 or newer:

```sh
gh attestation verify FILE --repo gregordinary/gl-be3600-firmware
```

You need to be signed in to a GitHub account (`gh auth login`). If the check ends in an error such as
`HTTP 404: Not Found`, there is no record for that file, so don't install it.

This confirms that the file came from the public build here and hasn't been changed since. You are
still trusting GitHub, OpenWrt, the authors of the patches, and the closed Wi-Fi files described
below.

## Closed-source Wi-Fi files

The radios need a few files that aren't open source. The build downloads them from their makers and
checks that they are exactly the expected ones:

- **Wi-Fi firmware** comes from
  [Qualcomm's public repository](https://git.codelinaro.org/clo/ath-firmware/ath12k-firmware).
  Qualcomm's license allows sharing it unchanged, and each release includes that license.
- **Radio settings for this model** come from GL.iNet's own firmware, version 4.10.3. These four files
  carry no license statement, and they are included unchanged.

## More about the hardware

The [GL-BE3600 pages in device-ref](https://github.com/gregordinary/device-ref/tree/main/ipq5332/gl-be3600)
cover the router's chips, flash layout and boot process.

## Credits

This image builds on the work of others:

- Til Kaiser, who added [support for the processor](https://github.com/openwrt/openwrt/pull/23161)
- [JiaY-shi](https://github.com/JiaY-shi/openwrt) and Beaverfffan, for the Wi-Fi and Ethernet work
- [fivefold3](https://github.com/fivefold3/openwrt-gl-be3600) and
  [SkeLLLa](https://github.com/SkeLLLa/openwrt-gl-be3600), who brought OpenWrt to this router
- The Linux `ath12k` developers, who wrote the Wi-Fi driver

The [patch list](patches/README.md) shows what came from whom.

## License

The patches and scripts use the same license as OpenWrt, [GPL-2.0](LICENSE), unless a file says
otherwise. The closed-source Wi-Fi files keep their own terms.
