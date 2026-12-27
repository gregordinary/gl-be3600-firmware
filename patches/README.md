# The patches

`scripts/prepare.sh` applies these with `git am`, in order, to the OpenWrt commit in `source.conf`.
Most of them add kernel patch files to the OpenWrt tree. Each of those files names its own author and
often its upstream series.

| Patch | What it does | Origin |
|---|---|---|
| 0001-0008 | Add the IPQ53xx family: Ethernet, clocks, PCIe and the build target | Til Kaiser, [OpenWrt pull request 23161](https://github.com/openwrt/openwrt/pull/23161), as carried in [JiaY-shi's tree](https://github.com/JiaY-shi/openwrt) |
| 0009 | Complete the platform: the Wi-Fi processor's loader, SPI NAND and the clock source | JiaY-shi |
| 0010 | Update the `ath12k` Wi-Fi driver to mainline's, with support for the QCN6432 | Mostly mainline Linux. The board-specific files come from the ports named in the patch |
| 0011 | Retry the Wi-Fi setup if a radio appears late | JiaY-shi |
| 0012 | Fix 0011, which left the 5 GHz radio off after some restarts | This repository |
| 0013 | Tell the Wi-Fi processor where the 5 GHz radio is | This repository |
| 0014 | Make the Ethernet driver's memory handling safer | JiaY-shi |
| 0015 | Use the factory Ethernet addresses, and fix the transmit mode | JiaY-shi's pull request 10 by Beaverfffan, and SkeLLLa |
| 0016 | Add USB 3 | SkeLLLa's tree, from Qualcomm's upstream series |
| 0017 | Download Qualcomm's Wi-Fi firmware | This repository |
| 0018 | Download GL.iNet's image, and take the radio data out of it | This repository |
| 0019 | Add the GL-BE3600: device tree, image format, update script and screen driver | fivefold3, SkeLLLa and Beaverfffan, reduced to this router |

The kernel patches inside 0010 numbered `0001` to `0143` are mainline commits. The ones with
other numbers are OpenWrt's, or come from the ports.

These patches exist only until OpenWrt supports the router itself.
