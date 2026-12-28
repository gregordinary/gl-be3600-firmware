# Change what the screen shows

The [status lights](README.md) are one script of about 250 lines, written in
[ucode](https://ucode.mein.io/), a small language that comes with OpenWrt. This page starts with a
single command that draws on the screen, and ends with a light of your own.

You need SSH access to the router and a text editor. Everything here only changes files that belong
to the add-on, so [installing it again](README.md#install) brings the original back.

## Draw on the screen

First, stop the status lights so that they don't draw over your work. Then fill the screen with
green:

```sh
/etc/init.d/screen-status stop
echo 6 > /sys/class/backlight/backlight/brightness
ucode -e 'import { writefile } from "fs"; let s = ""; for (let i = 0; i < 284 * 76; i++) s += chr(0xe0, 0x07); writefile("/dev/fb0", s);'
```

Linux shows the screen as a file, `/dev/fb0`, called the framebuffer. Whatever you write to it
appears on the screen, starting at the top left and going row by row. The backlight is separate. If
it's at 0, the screen stays dark whatever you draw.

| Property | Value |
|---|---|
| Size | 284 pixels wide, 76 high |
| Bytes per pixel | 2 |
| Size of a full picture | 43,168 bytes |
| Backlight | 0 (off) to 11 |

### Pixel colors

Each pixel packs red, green and blue into 16 bits, a format called RGB565. Red gets 5 bits, green
gets 6 and blue gets 5. The low byte comes first in the file, which is why green, `0x07e0`, is
written as `chr(0xe0, 0x07)` above.

| Color | Value | In ucode |
|---|---|---|
| Red | `0xf800` | `chr(0x00, 0xf8)` |
| Green | `0x07e0` | `chr(0xe0, 0x07)` |
| Blue | `0x001f` | `chr(0x1f, 0x00)` |
| White | `0xffff` | `chr(0xff, 0xff)` |

Put another pair of bytes into the command to see that color. The script does this conversion in
`palette()`, so in the rest of this page colors are plain red, green and blue from 0 to 255.

## Edit the script

Work on a copy, so that the original stays in place until yours does what you want:

```sh
cp /usr/sbin/screen-status /tmp/my-screen
vi /tmp/my-screen
```

If you'd rather use an editor on your computer, copy the file back and forth with `scp -O`.

To try the copy, run it with a brightness:

```sh
ucode /tmp/my-screen 6
```

Mistakes in the script show up right there, with the line number. Press Ctrl+C to stop it, which also
turns the screen off. When you're happy with it, put it in place:

```sh
cp /tmp/my-screen /usr/sbin/screen-status
/etc/init.d/screen-status start
```

> [!NOTE]
> `/tmp` is in memory, so a restart erases your copy. Save it somewhere else if you want to continue
> later.

### Colors and blinking

The settings are at the top of the script:

- `GREEN`, `CYAN`, `AMBER`, `GREY` and `WHITE` are the colors, as red, green and blue.
- `TICK` is the length of a blink, in milliseconds. A larger number blinks more slowly, and also makes
  the script do less work.

For example, this makes everything that was green purple:

```js
const GREEN = [ 180, 90, 255 ], CYAN = [ 40, 190, 255 ], AMBER = [ 255, 165, 0 ],
```

### The five lights

The list called `cells` describes the lights from left to right:

```js
	{ icon: "power", label: "PWR", color: GREEN, value: "ON", devs: [] },
	{ icon: "wan", label: "WAN", color: GREY, value: "-", port: "wan", devs: [ "wan" ] },
```

| Field | Meaning |
|---|---|
| `icon` | `power`, `wan`, `lan` or `wifi` |
| `label` | The white text under the icon |
| `color`, `value` | The color of the icon, and the text at the bottom. These are the starting values |
| `devs` | The network devices whose traffic makes the icon blink |
| `port` | For an Ethernet port, the device to read the link speed from |
| `band` | For Wi-Fi, `2g` or `5g` |

To reorder the lights, reorder the lines. Five lights of 56 pixels fill the screen, so replace one to
show something new. Text that's too wide is cut off. A light has room for about five characters.

## Example: show the temperature

This turns the power light into a thermometer that goes from green to amber at 75 °C. It takes three
changes.

First, give the light another label. Replace the line for `PWR` with:

```js
	{ icon: "power", label: "CPU", color: GREEN, value: "-", devs: [] },
```

Next, add a function that reads the sensor and updates the light. Put it right above the line
`let ticks = 0;`:

```js
function check_temperature() {
	let degrees = int(readfile("/sys/class/thermal/thermal_zone3/temp")) / 1000;

	show(cells[0], degrees < 75 ? GREEN : AMBER, `${degrees} C`);
}
```

The sensor reports thousandths of a degree, so the function divides by 1000. `cells[0]` is the first
light, and `show()` sets its color and text.

Finally, call the function now and then. In `tick()`, add the second line below under the first:

```js
	if (ticks % WIFI_TICKS == 0)
		check_wifi();
	if (ticks % WIFI_TICKS == 0)
		check_temperature();
```

`tick()` runs 10 times a second, and `WIFI_TICKS` is 20, so the temperature updates every 2 seconds.
The script only redraws the screen when something changed.

## Find something to show

Anything you can read on the router can go on the screen. Try these over SSH:

| To show | Look at |
|---|---|
| Uptime and memory | `ubus call system info` |
| The internet connection and its address | `ubus call network.interface.wan status` |
| Wi-Fi networks and their state | `ubus call network.wireless status` |
| Devices connected to one Wi-Fi network | `ubus call hostapd.phy0-ap0 get_clients` |
| Traffic counters | `cat /proc/net/dev` |
| Temperatures | `cat /sys/class/thermal/thermal_zone3/temp` |

`ubus` is how OpenWrt's services talk to each other, and `ubus list` shows everything that answers.
The script already uses it: `check_wifi()` makes the third call in the table. A call for the internet
connection looks like this:

```js
let status = bus?.call("network.interface.wan", "status");
```

The answer is an object. For example, `status?.up` is `true` while the connection is up. The `?.`
keeps the script running when there's no answer, such as right after a restart.

## Draw your own icons

[`make-assets.py`](make-assets.py) draws the icons and the font on your computer and saves them as
`assets.json`. It needs Python with the Pillow library. On Debian or Ubuntu:

```sh
sudo apt install python3-pil fonts-dejavu-core
python3 screen-status/make-assets.py
```

An icon is a function that draws on a 30 by 30 grid. This one is a simple box:

```python
def box(d, p):
    d.rounded_rectangle(p(3, 6, 27, 24), 2 * S, 255)
```

Add its name to the list at the end of the script, as in `dict(box=box, power=power, ...)`. Then run
the script again, copy `assets.json` to the router and use `icon: "box"` in a light.

To install your version on another router, run `screen-status/make-archive.sh` and restore the archive
there.

## Touch

The screen also senses touch, which the status lights don't use. Linux reports it as a standard input
device, `/dev/input/event0`, with positions in the same pixels as the screen. Swiping left or right
sends an arrow key. Input devices can be renumbered, for example by a USB keyboard, so check
`/proc/bus/input/devices` for the one called `Hynitron CST816x Series Touchscreen`.

The [hardware reference](https://github.com/gregordinary/device-ref/blob/main/ipq5332/gl-be3600/hardware-reference.md#screen-and-touch)
has the details of the screen and the touch controller.
