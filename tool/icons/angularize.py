#!/usr/bin/env python3
"""Turns the round PlatePal-style sources into the tracker's angular set.

    python3 icons/tools/angularize.py            # icons/svg-round -> icons/svg

Same file names, same 24 px grid, same code points: the result is a drop-in.
- stroke caps become square, joins become mitred (miter limit 3, so very
  sharp tips are bevelled instead of spiking)
- rounded rectangles and quarter-circle corner arcs (radius <= 3.3) become
  45 degree chamfers
- small solid dots become squares
- circles, long curves and organic shapes (heart, drop, leaf) stay curved
- `_off` and knocked-out `_filled` glyphs are re-flattened from the angular
  bases (needs picosvg)
"""
import math, re
from pathlib import Path
HERE = Path(__file__).resolve().parents[1]
SRC, OUT = HERE / 'svg-round', HERE / 'svg'
HEAD = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">\n'
G_ROUND = 'stroke-linecap="round" stroke-linejoin="round"'
G_ANG = 'stroke-linecap="square" stroke-linejoin="miter" stroke-miterlimit="3"'
G = f'  <g fill="none" stroke="#000" stroke-width="2" {G_ANG}>\n'
n = lambda v: ('%.3f' % v).rstrip('0').rstrip('.')

def chamfer_rect(m):
    a = dict(re.findall(r'([\w-]+)="([^"]*)"', m.group(0)))
    x, y, w, h = (float(a.pop(k)) for k in ('x', 'y', 'width', 'height'))
    r = float(a.pop('rx', 0))
    c = min(r * 0.62, w / 2, h / 2)
    if a.get('fill') == '#000' and a.get('stroke') == 'none': c = min(c, 0.6)   # solid details: nearly square
    d = (f'M{n(x+c)} {n(y)}H{n(x+w-c)}L{n(x+w)} {n(y+c)}V{n(y+h-c)}L{n(x+w-c)} {n(y+h)}H{n(x+c)}L{n(x)} {n(y+h-c)}V{n(y+c)}z'
         if c > 0 else f'M{n(x)} {n(y)}h{n(w)}v{n(h)}h{n(-w)}z')
    return f'<path d="{d}"' + ''.join(f' {k}="{v}"' for k, v in a.items()) + '/>'

def square_dot(m):
    a = dict(re.findall(r'([\w-]+)="([^"]*)"', m.group(0)))
    r = float(a['r'])
    if not (a.get('fill') == '#000' and a.get('stroke') == 'none' and r <= 1.8): return m.group(0)
    s = r * 1.8
    return f'<rect x="{n(float(a["cx"]) - s/2)}" y="{n(float(a["cy"]) - s/2)}" width="{n(s)}" height="{n(s)}" fill="#000" stroke="none"/>'

ARGS = dict(M=2, L=2, H=1, V=1, C=6, S=4, Q=4, T=2, A=7, Z=0)
def chamfer_arcs(d):
    """Replaces corner arcs (quarter turn or less, r <= 3.3) with straight chamfers."""
    out, x, y, sx, sy = [], 0.0, 0.0, 0.0, 0.0
    for cmd, body in re.findall(r'([MmLlHhVvCcSsQqTtAaZz])([^MmLlHhVvCcSsQqTtAaZz]*)', d):
        nums = re.findall(r'-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?', body)
        if cmd in 'Aa':   # arc flags may be glued to the next number ("0 0 14-4")
            nums, rest = [], body
            while rest.strip(' ,'):
                mm = re.match(r'[\s,]*(-?(?:\d+\.?\d*|\.\d+))[\s,]*(-?(?:\d+\.?\d*|\.\d+))[\s,]*(-?(?:\d+\.?\d*|\.\d+))[\s,]*([01])[\s,]*([01])[\s,]*(-?(?:\d+\.?\d*|\.\d+))[\s,]*(-?(?:\d+\.?\d*|\.\d+))', rest)
                nums += list(mm.groups()); rest = rest[mm.end():]
        k = ARGS[cmd.upper()]; rel = cmd.islower()
        if k == 0:
            out.append('z'); x, y = sx, sy; continue
        vals = [float(v) for v in nums]
        for i in range(0, len(vals), k):
            v = vals[i:i + k]; c = cmd if i == 0 or cmd not in 'Mm' else ('l' if rel else 'L'); u = c.upper()
            if u == 'H': nx, ny = (x + v[0] if rel else v[0]), y
            elif u == 'V': nx, ny = x, (y + v[0] if rel else v[0])
            else: nx, ny = (x + v[-2], y + v[-1]) if rel else (v[-2], v[-1])
            if u == 'A':
                chord = math.hypot(nx - x, ny - y)
                if abs(v[0] - v[1]) < 1e-6 and v[0] <= 3.3 and v[3] == 0 and chord <= 1.5 * v[0]:
                    out.append(('l' if rel else 'L') + f'{n(v[5])} {n(v[6])}'); x, y = nx, ny; continue
                out.append(c + ' '.join(n(t) for t in v))
            else:
                out.append(c + ' '.join(n(t) for t in v))
            x, y = nx, ny
            if u == 'M': sx, sy = x, y
    return ''.join(out)

def angular(text):
    text = text.replace(G_ROUND, G_ANG)
    text = re.sub(r'<rect [^>]*/>', chamfer_rect, text)
    text = re.sub(r'<circle [^>]*/>', square_dot, text)
    return re.sub(r'(<path [^>]*?\bd=")([^"]+)(")', lambda m: m.group(1) + chamfer_arcs(m.group(2)) + m.group(3), text)

def wrap(shapes): return HEAD + G + ''.join(f'    {s}\n' for s in shapes) + '  </g>\n</svg>\n'
def inner(name): return re.findall(r'^\s{4}(<.*>)\s*$', (OUT / f'{name}.svg').read_text(), re.M)

def flatten(base, cut, add):
    """(base shapes - cut shapes) + add shapes, as one filled path."""
    from picosvg.svg import SVG
    from picosvg.svg_pathops import difference, union
    from picosvg.svg_types import SVGPath
    def cmds(shapes):
        sh = list(SVG.fromstring(wrap(shapes)).topicosvg().shapes())
        return union([s.as_cmd_seq() for s in sh], [s.fill_rule for s in sh])
    body = difference([cmds(base), cmds(cut)], ['nonzero'] * 2)
    if add: body = union([body, cmds(add)], ['nonzero'] * 2)
    d = SVGPath.from_commands(body).round_floats(3).d
    return HEAD + '  <!-- flattened: outline with a knocked-out gap -->\n' + f'  <path fill="#000" d="{d}"/>\n</svg>\n'

SLASH = '<path d="M3.5 3.5L20.5 20.5"/>'
GAP = '<path d="M3.5 3.5L20.5 20.5" stroke-width="5.2"/>'
WIFI = ['<path d="M2.5 9.2a14 14 0 0 1 19 0"/>', '<path d="M5.8 12.8a9.2 9.2 0 0 1 12.4 0"/>', '<path d="M9 16.3a4.6 4.6 0 0 1 6 0"/>',
        '<rect x="10.7" y="18.4" width="2.6" height="2.6" fill="#000" stroke="none"/>']
CHECK = '<path d="M8 12.3l2.8 2.8L16 9.2"/>'

def main():
    OUT.mkdir(exist_ok=True)
    flat = []
    for f in sorted(SRC.glob('*.svg')):
        text = f.read_text()
        if 'flattened' in text: flat.append(f.stem); continue
        if f.stem == 'image': text = text.replace('M20.5 14.5l-4-4L6 20.5', 'M19.7 13.7l-3.2-3.2L6.8 19.7')   # square caps would poke through the frame
        (OUT / f.name).write_text(angular(text))
    (OUT / 'codepoints.json').write_text((SRC / 'codepoints.json').read_text())
    for off in ('bolt', 'key', 'cloud', 'eye', 'link'):
        (OUT / f'{off}_off.svg').write_text(flatten(inner(off), [GAP], [SLASH]))
    (OUT / 'wifi_off.svg').write_text(flatten(WIFI, [GAP], [SLASH]))
    box = '<path d="M5.6 2.5H18.4L21.5 5.6V18.4L18.4 21.5H5.6L2.5 18.4V5.6z" fill="#000" stroke="none"/>'
    (OUT / 'checkbox_checked.svg').write_text(flatten([box], [CHECK], []))
    (OUT / 'check_circle_filled.svg').write_text(flatten(['<circle cx="12" cy="12" r="10" fill="#000" stroke="none"/>'], [CHECK], []))
    (OUT / 'mail_unread.svg').write_text(flatten(inner('mail'), ['<circle cx="19.5" cy="5" r="4.6" fill="#000" stroke="none"/>'],
                                                 ['<rect x="17.2" y="2.7" width="4.6" height="4.6" fill="#000" stroke="none"/>']))
    (OUT / 'plate_filled.svg').write_text((SRC / 'plate_filled.svg').read_text())   # dome: all curves, kept
    done = {'bolt_off', 'key_off', 'cloud_off', 'eye_off', 'link_off', 'wifi_off', 'checkbox_checked', 'check_circle_filled', 'mail_unread', 'plate_filled'}
    assert set(flat) == done, set(flat) ^ done
    print(len(list(OUT.glob('*.svg'))), 'angular glyphs')

if __name__ == '__main__':
    main()
