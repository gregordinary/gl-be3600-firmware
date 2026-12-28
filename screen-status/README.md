# Status lights for the GL-BE3600's screen

The firmware leaves the router's screen off. This optional add-on turns it into a row of status
lights:

![Five icons in a row: power, WAN at 2.5G, LAN at 1G, 2.4 GHz and 5 GHz](preview.png)

| Light | What it shows |
|---|---|
| PWR | Green while the router is running |
| WAN, LAN | The speed of the cable link: blue for `2.5G`, green for `1G`, amber for `100M` or `10M`. A gray `-` means no link |
| 2.4 GHz, 5 GHz | Green `ON`, amber `WAIT` if the band is enabled but not up yet, gray `OFF` |

An icon blinks when its link carries data. A little background traffic is normal, so expect a blink
now and then even when nobody is using the network.

> [!NOTE]
> The WAN light shows the cable link. It can be green while your internet provider is down.

Once the lights work, [Change what the screen shows](CUSTOMIZING.md) explains how to make them your
own.

## Install

Both ways install the same files and keep the rest of your settings. They need a GL-BE3600 that
already runs [this firmware](../README.md#install).

### In the web interface

1. Download `gl-be3600-screen-status.tar.gz` from the
   [releases page](https://github.com/gregordinary/gl-be3600-firmware/releases).
2. In LuCI, go to **System > Backup / Flash Firmware**.
3. Under **Restore backup**, select **Upload archive...** and choose the file.
4. Compare the list that LuCI shows with [the files below](#the-files), and select **Continue**.

The router restarts, and the lights come on. The page talks about a backup because LuCI installs the
archive the way it restores one: it unpacks the files over the system.

> [!NOTE]
> Release `v2026.12.27` doesn't have this file. If there's no newer release yet, make the archive
> yourself with `screen-status/make-archive.sh`, or copy the files by hand.

### By hand

These steps show everything the archive does. Run the first block on your computer:

```sh
git clone https://github.com/gregordinary/gl-be3600-firmware.git
cd gl-be3600-firmware/screen-status/files
ssh root@192.168.1.1 mkdir -p /usr/share/screen-status
scp -O usr/sbin/screen-status root@192.168.1.1:/usr/sbin/
scp -O usr/share/screen-status/assets.json root@192.168.1.1:/usr/share/screen-status/
scp -O etc/init.d/screen-status root@192.168.1.1:/etc/init.d/
scp -O etc/config/screen-status root@192.168.1.1:/etc/config/
scp -O lib/upgrade/keep.d/screen-status root@192.168.1.1:/lib/upgrade/keep.d/
```

The `-O` makes `scp` use the older protocol, which is the one OpenWrt supports by default.

Then run these on the router, after `ssh root@192.168.1.1`:

```sh
chmod 755 /usr/sbin/screen-status /etc/init.d/screen-status
/etc/init.d/screen-status enable   # start at every boot
/etc/init.d/screen-status start    # start now
```

## Set the brightness

The brightness goes from 0 (off) to 11, and starts at 6. To change it, run this on the router:

```sh
uci set screen-status.main.brightness=3
uci commit screen-status
reload_config
```

The screen changes within a few seconds. Installing the add-on again sets the brightness back to 6.

## Turn the lights off

In LuCI, go to **System > Startup** and find `screen-status`. **Stop** turns the screen off until the
next restart, and **Enabled** switches between starting at boot and staying off.

To remove the add-on completely, run this on the router:

```sh
/etc/init.d/screen-status stop
/etc/init.d/screen-status disable
rm /usr/sbin/screen-status /etc/init.d/screen-status /etc/config/screen-status
rm /usr/share/screen-status/assets.json /lib/upgrade/keep.d/screen-status
rmdir /usr/share/screen-status
```

## The files

The [`files`](files) folder mirrors the router's file system, so each file's path here is also its
path on the router:

| File | What it does |
|---|---|
| [`/usr/sbin/screen-status`](files/usr/sbin/screen-status) | The program. It's a script, so you can read and edit it |
| [`/usr/share/screen-status/assets.json`](files/usr/share/screen-status/assets.json) | The icons and the font |
| [`/etc/init.d/screen-status`](files/etc/init.d/screen-status) | Starts the program, and restarts it if it stops or its settings change |
| `/etc/rc.d/S15screen-status` | The link that `enable` creates, which starts it at every boot |
| [`/etc/config/screen-status`](files/etc/config/screen-status) | The brightness setting |
| [`/lib/upgrade/keep.d/screen-status`](files/lib/upgrade/keep.d/screen-status) | Tells OpenWrt to keep these files when you update the firmware |

Two scripts stay on your computer. [`make-archive.sh`](make-archive.sh) packs the files into the
archive, and [`make-assets.py`](make-assets.py) draws the icons and the font.

## Font license

The letters are drawn from DejaVu Sans Bold. The fonts and
[their license](https://dejavu-fonts.github.io/License.html) are on the DejaVu site.
