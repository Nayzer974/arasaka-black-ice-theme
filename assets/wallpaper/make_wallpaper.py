#!/usr/bin/env python3
# BLACK ICE wallpaper, 1920x1080 (and 2560x1440 by scaling): an industrial
# surface that continues the panels. Graphite plates with seams and rivets, a
# cut-corner frame, faint circuit traces in steel, a hex-code column on each side,
# a red floor light at the bottom and a vignette. Dark enough for the nodes to read.
import random, sys
random.seed(5)
W, H = 1920, 1080
o = []
a = o.append
INK, STEEL, RED, NEON = '#E8E5DF', '#777D80', '#E50925', '#FF263F'
a(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">')
a('''<defs>
<linearGradient id="base" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0a0b0c"/><stop offset="0.6" stop-color="#08090a"/><stop offset="1" stop-color="#0b0708"/></linearGradient>
<radialGradient id="floor" cx="50%" cy="104%" r="62%"><stop offset="0" stop-color="#E50925" stop-opacity="0.20"/><stop offset="0.5" stop-color="#E50925" stop-opacity="0.07"/><stop offset="1" stop-color="#E50925" stop-opacity="0"/></radialGradient>
<radialGradient id="vig" cx="50%" cy="48%" r="78%"><stop offset="0.5" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity="0.72"/></radialGradient>
<linearGradient id="plate" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffffff" stop-opacity="0.014"/><stop offset="1" stop-color="#ffffff" stop-opacity="0.002"/></linearGradient>
<pattern id="grain" width="3" height="3" patternUnits="userSpaceOnUse"><rect width="1" height="1" x="0" y="0" fill="#fff" fill-opacity="0.035"/><rect width="1" height="1" x="2" y="1" fill="#000" fill-opacity="0.25"/></pattern>
<pattern id="mesh" width="12" height="12" patternUnits="userSpaceOnUse"><path d="M0 12 L12 0" stroke="#fff" stroke-opacity="0.018" stroke-width="1"/></pattern>
</defs>''')
a(f'<rect width="{W}" height="{H}" fill="url(#base)"/>')
a(f'<rect width="{W}" height="{H}" fill="url(#mesh)"/>')
# armour plates: a grid of big panels with seams
xs = [0, 330, 700, 1010, 1330, 1640, W]
ys = [0, 240, 520, 790, H]
for i in range(len(xs) - 1):
    for j in range(len(ys) - 1):
        x, y, w, h = xs[i] + 3, ys[j] + 3, xs[i + 1] - xs[i] - 6, ys[j + 1] - ys[j] - 6
        c = 18
        a(f'<polygon points="{x},{y} {x + w - c},{y} {x + w},{y + c} {x + w},{y + h} {x + c},{y + h} {x},{y + h - c}" fill="url(#plate)" stroke="#000" stroke-opacity="0.35" stroke-width="2"/>')
        a(f'<polyline points="{x + 1},{y + h - c} {x + 1},{y + 1} {x + w - c},{y + 1}" fill="none" stroke="#fff" stroke-opacity="0.045"/>')
        for (rx, ry) in [(x + 14, y + 14), (x + w - 14, y + 14 + c // 2), (x + 14, y + h - 14), (x + w - 14, y + h - 14)]:
            a(f'<circle cx="{rx}" cy="{ry}" r="2.4" fill="#000" fill-opacity="0.6"/><circle cx="{rx}" cy="{ry - 0.6}" r="1.4" fill="#fff" fill-opacity="0.06"/>')
# circuit traces in steel (45/90 degrees only), very faint
def trace(x, y, steps):
    pts = [(x, y)]
    for dx, dy in steps:
        x, y = x + dx, y + dy
        pts.append((x, y))
    a(f'<polyline points="{" ".join(f"{p},{q}" for p, q in pts)}" fill="none" stroke="{STEEL}" stroke-opacity="0.16" stroke-width="1.2"/>')
    a(f'<rect x="{pts[-1][0] - 3}" y="{pts[-1][1] - 3}" width="6" height="6" fill="none" stroke="{STEEL}" stroke-opacity="0.3"/>')
for (x, y, st) in [(20, 700, [(0, 60), (40, 40), (0, 120)]), (1900, 300, [(0, 80), (-40, 40), (0, 140)]), (150, 1020, [(180, 0), (40, -40), (200, 0)]),
                   (1750, 1030, [(-200, 0), (-40, -40), (-120, 0)]), (960, 1070, [(0, -18), (60, 0)]), (30, 330, [(70, 0), (30, 30)]), (1890, 780, [(-70, 0), (-30, -30)])]:
    trace(x, y, st)
# the frame: a cut-corner outline inside the screen
fx, fy, fw, fh, c = 34, 92, W - 68, H - 160, 28
a(f'<polygon points="{fx},{fy} {fx + fw - c},{fy} {fx + fw},{fy + c} {fx + fw},{fy + fh} {fx + c},{fy + fh} {fx},{fy + fh - c}" fill="none" stroke="{NEON}" stroke-opacity="0.16" stroke-width="1.5"/>')
# hex codes in a column on each side
HEX = ['1C', '55', 'BD', 'E9', '7A', 'FF']
for k, x in enumerate([22, 46, W - 62, W - 38]):
    for j in range(34):
        a(f'<text x="{x}" y="{120 + j * 27}" font-family="DejaVu Sans Mono" font-size="9" fill="{STEEL}" fill-opacity="{0.10 + 0.10 * ((j + k) % 3 == 0)}">{random.choice(HEX)}</text>')
# a very large, faint hexagon behind the centre: the core
import math
cx, cy, r = W / 2, 560, 380
pts = ' '.join(f'{cx + r * math.cos(math.radians(60 * i + 30)):.1f},{cy + r * math.sin(math.radians(60 * i + 30)):.1f}' for i in range(6))
a(f'<polygon points="{pts}" fill="none" stroke="{NEON}" stroke-opacity="0.05" stroke-width="2"/>')
r2 = 300
pts = ' '.join(f'{cx + r2 * math.cos(math.radians(60 * i + 30)):.1f},{cy + r2 * math.sin(math.radians(60 * i + 30)):.1f}' for i in range(6))
a(f'<polygon points="{pts}" fill="none" stroke="{STEEL}" stroke-opacity="0.06" stroke-width="1.5"/>')
# a red light along the floor, and the bottom seam
a(f'<rect width="{W}" height="{H}" fill="url(#floor)"/>')
a(f'<rect x="0" y="{H - 6}" width="{W}" height="2" fill="{NEON}" fill-opacity="0.22"/>')
a(f'<rect width="{W}" height="{H}" fill="url(#vig)"/><rect width="{W}" height="{H}" fill="url(#grain)"/>')
a('</svg>')
open('black-ice.svg', 'w').write('\n'.join(o))
