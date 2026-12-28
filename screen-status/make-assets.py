#!/usr/bin/env python3
"""Make files/usr/share/screen-status/assets.json: the icons and the two font sizes.

Each image is a list of rows, with one hex digit per pixel. The digit is the opacity, from
0 (black) to f (the full color). Needs Pillow and the DejaVu fonts, which are the packages
`python3-pil` and `fonts-dejavu-core` on Debian and Ubuntu."""
import json, os
from PIL import Image, ImageDraw, ImageFont
S, N = 8, 30        # draw at 8 times the size, then scale down to 30x30 pixels
CHARS = ''.join(map(chr, range(32, 127)))
FONT = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'

def rows(img):
    return [''.join('%x' % ((img.getpixel((x, y)) + 8) // 17) for x in range(img.width))
            for y in range(img.height)]

def icon(draw):
    img = Image.new('L', (N * S, N * S), 0)
    draw(ImageDraw.Draw(img), lambda *v: [int(i * S) for i in v])
    return rows(img.resize((N, N), Image.LANCZOS))

def power(d, p):
    d.arc(p(3, 4, 27, 28), -52, 232, 255, 3 * S + S // 2)
    d.rounded_rectangle(p(13.2, 1, 16.8, 15), 2 * S, 255)

def globe(d, p):
    d.ellipse(p(2, 2, 28, 28), outline=255, width=5 * S // 2)
    d.ellipse(p(9, 2, 21, 28), outline=255, width=2 * S)
    d.rectangle(p(3, 14, 27, 16), 255)
    d.rectangle(p(6, 7.5, 24, 9.5), 255)
    d.rectangle(p(6, 20.5, 24, 22.5), 255)

def jack(d, p):     # an Ethernet socket
    d.rounded_rectangle(p(2, 3, 28, 27), 3 * S, 255)
    d.polygon(p(6, 7, 24, 7, 24, 18, 20, 18, 20, 22, 10, 22, 10, 18, 6, 18), 0)
    for x in (8.5, 12, 15.5, 19):
        d.rectangle(p(x, 7, x + 2, 12), 255)

def wifi(d, p):
    for r in (21, 14.2, 7.4):
        d.arc(p(15 - r, 25 - r, 15 + r, 25 + r), 225, 315, 255, 7 * S // 2)
    d.ellipse(p(12.4, 21.4, 17.6, 26.6), 255)

def font(size):
    f = ImageFont.truetype(FONT, size)
    top, bottom = f.getbbox('H')[1] - 1, f.getbbox('H')[3] + 4     # room for g, p and y
    out = {}
    for c in CHARS:
        w = max(1, round(f.getlength(c)))
        img = Image.new('L', (w, bottom - top), 0)
        ImageDraw.Draw(img).text((0, -top), c, 255, f)
        out[c] = rows(img)
    return out

out = {'icon': {k: icon(v) for k, v in dict(power=power, wan=globe, lan=jack, wifi=wifi).items()},
       'label': font(12), 'value': font(14)}
here = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(here, 'files/usr/share/screen-status/assets.json'), 'w') as f:
    json.dump(out, f, separators=(',', ':'))
