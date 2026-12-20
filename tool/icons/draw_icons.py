#!/usr/bin/env python3
"""Writes the PlatePal Tracker icon sources into icons/svg.

    python3 icons/tools/draw_icons.py [path/to/plate_pal/tool/icons/svg]

1. Glyphs shared with PlatePal are copied byte for byte from the sister repo
   (same drawing in both apps). Without the argument that step is skipped and
   the copies already in icons/svg are kept.
2. Glyphs only the tracker needs are written from the table below
   (24 px grid, 2 px round strokes, same rules as PlatePal's brand guide §5).
3. `_off` glyphs are flattened with a knocked-out slash (needs picosvg).
"""
import shutil, sys
from pathlib import Path
OUT = Path(__file__).resolve().parents[1] / 'svg-round'   # round masters; angularize.py turns them into ../svg
OUT.mkdir(parents=True, exist_ok=True)

SHARED = """add add_circle arrow_back arrow_down arrow_forward arrow_up basket bell block bolt bowl bug
calendar calendar_check camera chat chat_dots chat_filled check check_circle check_circle_filled checkbox
checkbox_checked chevron_down chevron_left chevron_right chevron_up circle clear_all clock close cloud_off
contrast copy cup cutlery document drop dumbbell edit error_circle eye eye_off feedback flag flame gavel globe
heart heart_filled heart_pulse help history hourglass image image_add images info leaf lightbulb link link_off
list lock lock_open logout mail mail_unread menu moon more_horiz more_vert open_external palette people person
person_add person_circle plate plate_filled pot refresh remove robot save search search_off send settings share
shield shield_info sparkles sprout star star_filled sun sunset trash trash_forever trophy tune verified warning
wheat wifi_off""".split()

DOT = 'fill="#000" stroke="none"'
SHIELD = '<path d="M12 3l7.5 2.8v5.7c0 4.6-3.1 8-7.5 9.5-4.4-1.5-7.5-4.9-7.5-9.5V5.8z"/>'
CLOUD = '<path d="M7 19a5 5 0 0 1-.6-9.96A6 6 0 0 1 18 10.5a4.25 4.25 0 0 1 .5 8.5z"/>'
NEW = {
 # ---- statistics
 'chart_bars': ['<rect x="3.5" y="12" width="4.5" height="8.5" rx="1.5"/>', '<rect x="9.75" y="3.5" width="4.5" height="17" rx="1.5"/>', '<rect x="16" y="8" width="4.5" height="12.5" rx="1.5"/>'],
 'chart_line': ['<path d="M4 4v13.5A2.5 2.5 0 0 0 6.5 20H20"/>', '<path d="M8 14.5l3.5-4 3 2.5L19 7"/>'],
 'chart_pie': ['<circle cx="12" cy="12" r="9"/>', '<path d="M12 3v9h9"/>'],
 'trend_up': ['<path d="M3.5 16.5L9 11l4 4 7.5-7.5"/>', '<path d="M15 7.5h5.5V13"/>'],
 'trend_down': ['<path d="M3.5 7.5L9 13l4-4 7.5 7.5"/>', '<path d="M15 16.5h5.5V11"/>'],
 'gauge': ['<path d="M4.2 17.5a9 9 0 1 1 15.6 0"/>', '<path d="M12 13l4-4.5"/>', f'<circle cx="12" cy="13" r="1.6" {DOT}/>'],
 'target': ['<circle cx="12" cy="12" r="9"/>', '<circle cx="12" cy="12" r="4.5"/>', f'<circle cx="12" cy="12" r="1.3" {DOT}/>'],
 'table': ['<rect x="3.5" y="4.5" width="17" height="15" rx="3"/>', '<path d="M3.5 9.5h17"/>', '<path d="M3.5 14.5h17"/>', '<path d="M9.5 9.5v10"/>'],
 'calculator': ['<rect x="4.5" y="3" width="15" height="18" rx="3"/>', '<path d="M8.5 7.5h7"/>']
   + [f'<circle cx="{x}" cy="{y}" r="1.15" {DOT}/>' for y in (12.5, 16.5) for x in (8.5, 12, 15.5)],
 # ---- body & profile
 'scale': ['<rect x="3.5" y="3.5" width="17" height="17" rx="4.5"/>', '<path d="M8 11c.9-2.2 2.3-3.3 4-3.3s3.1 1.1 4 3.3z"/>'],
 'balance': ['<path d="M12 4.5V20"/>', '<path d="M8 20.5h8"/>', '<path d="M5.5 7h13"/>',
             '<path d="M2.5 14l3-7 3 7a3 3 0 0 1-6 0z"/>', '<path d="M15.5 14l3-7 3 7a3 3 0 0 1-6 0z"/>'],
 'ruler': ['<rect x="2.5" y="7.5" width="19" height="9" rx="2.5"/>', '<path d="M7 7.5v3"/>', '<path d="M12 7.5v4.5"/>', '<path d="M17 7.5v3"/>'],
 'cake': ['<path d="M4.5 20.5v-6.5a2.5 2.5 0 0 1 2.5-2.5h10a2.5 2.5 0 0 1 2.5 2.5v6.5"/>', '<path d="M3 20.5h18"/>',
          '<path d="M4.5 16c1.25 1 2.5 1 3.75 0s2.5-1 3.75 0 2.5 1 3.75 0 2.5-1 3.75 0"/>', '<path d="M12 11.5V8"/>', f'<circle cx="12" cy="4.8" r="1.4" {DOT}/>'],
 'sneaker': ['<path d="M3 9.5c1.6 1.2 3.4.9 4.5-1l4.5 4.5 5.8 1.5c2 .5 3.2 1.6 3.2 3.5H3z"/>', '<path d="M9.5 11.5L8 13"/>', '<path d="M12 13.5L10.5 15"/>'],
 'glass': ['<path d="M6 3.5h12l-1.3 15.2a2 2 0 0 1-2 1.8H9.300a2 2 0 0 1-2-1.800z"/>', '<path d="M6.600 10.500c1.800-1 3.600-1 5.400 0s3.600 1 5.400 0"/>'],
 'apple': ['<path d="M12 8c-1.500-1.300-3.500-1.500-5-.600-2 1.200-2.700 4-1.800 7 .900 3 2.700 5.600 4.800 5.600.800 0 1.300-.400 2-.400s1.200.400 2 .400c2.100 0 3.900-2.600 4.800-5.600.900-3 .200-5.800-1.800-7-1.500-.900-3.500-.700-5 .600z"/>', '<path d="M12 8c0-2.200.9-3.700 2.800-4.500"/>'],
 'sunrise': ['<path d="M3 17h18"/>', '<path d="M6.5 17a5.500 5.500 0 0 1 11 0"/>', '<path d="M12 8.500V3.500"/>', '<path d="M9.500 6L12 3.500 14.500 6"/>',
             '<path d="M4.600 9.600l1.700 1.700"/>', '<path d="M19.400 9.600l-1.700 1.700"/>', '<path d="M8 20.500h8"/>'],
 # ---- scanner
 'barcode': ['<path d="M4 6v12"/>', '<path d="M7.500 6v12"/>', '<rect x="10.500" y="5" width="3.500" height="14" rx="1" fill="#000" stroke="none"/>', '<path d="M17 6v12"/>', '<path d="M20.500 6v12"/>'],
 'barcode_scan': ['<path d="M3.500 8V6A2.500 2.500 0 0 1 6 3.500h2"/>', '<path d="M16 3.500h2A2.500 2.500 0 0 1 20.500 6v2"/>', '<path d="M20.500 16v2a2.500 2.500 0 0 1-2.500 2.500h-2"/>',
                  '<path d="M8 20.500H6A2.500 2.500 0 0 1 3.500 18v-2"/>', '<path d="M8 8.500v7"/>', '<path d="M12 8.500v7"/>', '<path d="M16 8.500v7"/>'],
 'box': ['<path d="M3.500 8L12 3.500 20.500 8v8L12 20.500 3.500 16z"/>', '<path d="M3.500 8L12 12.500 20.500 8"/>', '<path d="M12 12.500v8"/>'],
 'shapes': ['<circle cx="7.500" cy="16.500" r="4"/>', '<rect x="13.500" y="12.500" width="7.500" height="7.500" rx="2"/>', '<path d="M12 3.500l4 6.500H8z"/>'],
 # ---- AI
 'thought': ['<path d="M8 16a4.500 4.500 0 0 1-.900-8.900A5.500 5.500 0 0 1 17.600 8 4 4 0 0 1 17 16z"/>', f'<circle cx="7" cy="19.300" r="1.500" {DOT}/>', f'<circle cx="4" cy="21.300" r="1" {DOT}/>'],
 'chip': ['<rect x="6.500" y="6.500" width="11" height="11" rx="2.500"/>', f'<rect x="10.200" y="10.200" width="3.600" height="3.600" rx="1" {DOT}/>']
   + [f'<path d="M{x} {y}v3"/>' for x in (9.5, 14.5) for y in (3.5, 17.5)] + [f'<path d="M{x} {y}h3"/>' for x in (3.5, 17.5) for y in (9.5, 14.5)],
 'flask': ['<path d="M9.500 3.500h5"/>', '<path d="M10.500 3.500V9L5 18.300a1.600 1.600 0 0 0 1.400 2.400h11.200a1.600 1.600 0 0 0 1.400-2.400L13.500 9V3.500"/>', '<path d="M7.500 15h9"/>'],
 'code': ['<path d="M8 7l-5 5 5 5"/>', '<path d="M16 7l5 5-5 5"/>', '<path d="M13.500 5l-3 14"/>'],
 # ---- account, keys, cloud, files
 'key': ['<circle cx="8" cy="16" r="4.500"/>', '<path d="M11.200 12.800L20.500 3.500"/>', '<path d="M17 7l2.500 2.500"/>', '<path d="M14 10l2 2"/>'],
 'password': ['<rect x="2.500" y="7" width="19" height="10" rx="3.500"/>'] + [f'<circle cx="{x}" cy="12" r="1.300" {DOT}/>' for x in (7.5, 12, 16.5)],
 'login': ['<path d="M14 3.500h3.500A2.500 2.500 0 0 1 20 6v12a2.500 2.500 0 0 1-2.500 2.500H14"/>', '<path d="M3 12h11"/>', '<path d="M9.500 7.500L14 12l-4.500 4.500"/>'],
 'shield_check': [SHIELD, '<path d="M8.800 11.800l2.300 2.300 4.200-4.600"/>'],
 'shield_heart': [SHIELD, '<path d="M12 15.800s-3.600-2.100-3.600-4.600a1.950 1.950 0 0 1 3.600-1 1.950 1.950 0 0 1 3.600 1c0 2.500-3.600 4.600-3.600 4.600z" fill="#000" stroke="none"/>'],
 'cloud': [CLOUD],
 'cloud_upload': [CLOUD, '<path d="M12 16.500V11.500"/>', '<path d="M9.800 13.500l2.200-2.200 2.200 2.200"/>'],
 'cloud_download': [CLOUD, '<path d="M12 11.500v5"/>', '<path d="M9.800 14.500l2.200 2.200 2.200-2.200"/>'],
 'sync': ['<path d="M19.500 11A7.500 7.500 0 0 0 5.900 7.500L4 9.500"/>', '<path d="M4 5v4.500h4.500"/>', '<path d="M4.500 13a7.500 7.500 0 0 0 13.600 3.500l1.900-2"/>', '<path d="M20 19v-4.500h-4.500"/>'],
 'download': ['<path d="M12 4v12"/>', '<path d="M7 11l5 5 5-5"/>', '<path d="M5 20.500h14"/>'],
 'upload': ['<path d="M12 16V4"/>', '<path d="M7 9l5-5 5 5"/>', '<path d="M5 20.500h14"/>'],
 'download_done': ['<path d="M5.500 11l4.500 4.500 8.500-9"/>', '<path d="M5 20.500h14"/>'],
 'folder': ['<path d="M3.500 7A2.500 2.500 0 0 1 6 4.500h3.200a2 2 0 0 1 1.500.700L12 6.500h6A2.500 2.500 0 0 1 20.500 9v8a2.500 2.500 0 0 1-2.500 2.500H6A2.500 2.500 0 0 1 3.500 17z"/>'],
 'archive': ['<rect x="3" y="4" width="18" height="5" rx="1.800"/>', '<path d="M5 9v8.500A2.500 2.500 0 0 0 7.500 20h9a2.500 2.500 0 0 0 2.500-2.500V9"/>', '<path d="M10 13h4"/>'],
 'database': ['<ellipse cx="12" cy="6.500" rx="7.500" ry="3"/>', '<path d="M4.500 6.500v11c0 1.700 3.400 3 7.500 3s7.500-1.300 7.500-3v-11"/>', '<path d="M4.500 12c0 1.700 3.400 3 7.500 3s7.500-1.300 7.500-3"/>'],
 'paste': ['<path d="M9 4.500H7.500A2.500 2.500 0 0 0 5 7v11.500A2.500 2.500 0 0 0 7.500 21h9a2.500 2.500 0 0 0 2.500-2.500V7a2.500 2.500 0 0 0-2.500-2.500H15"/>', '<rect x="9" y="3" width="6" height="3.500" rx="1.500"/>', '<path d="M9 12h6"/>', '<path d="M9 16h4"/>'],
 'phone': ['<rect x="6.500" y="2.500" width="11" height="19" rx="3"/>', '<path d="M10.500 18h3"/>'],
 # ---- actions
 'swap': ['<path d="M4 8.500h15"/>', '<path d="M15.500 5L19 8.500 15.500 12"/>', '<path d="M20 15.500H5"/>', '<path d="M8.500 12L5 15.500 8.500 19"/>'],
 'skip': ['<path d="M5.500 5.500v13l9.500-6.500z"/>', '<path d="M18.500 5.500v13"/>'],
 'undo': ['<path d="M4 9.500h10.500a5.500 5.500 0 0 1 0 11H8"/>', '<path d="M8 5.500l-4 4 4 4"/>'],
 'merge': ['<path d="M6 4v3.500c0 3 6 3.500 6 7.500v5"/>', '<path d="M18 4v3.500c0 3-6 3.500-6 7.500"/>', '<path d="M9 17.500l3 3 3-3"/>'],
 'select_all': ['<path d="M4 9V5.500A1.500 1.500 0 0 1 5.500 4H9"/>', '<path d="M15 4h3.500A1.500 1.500 0 0 1 20 5.500V9"/>', '<path d="M20 15v3.500a1.500 1.500 0 0 1-1.500 1.500H15"/>',
                '<path d="M9 20H5.500A1.500 1.500 0 0 1 4 18.500V15"/>', f'<rect x="8.500" y="8.500" width="7" height="7" rx="1.800" {DOT}/>'],
 'checklist': ['<path d="M3.500 7l2 2L9 5"/>', '<path d="M12.500 7h8"/>', '<path d="M3.500 16l2 2L9 14"/>', '<path d="M12.500 16h8"/>'],
 'thumb_up': ['<rect x="3" y="10.500" width="4.500" height="10" rx="1.500"/>',
              '<path d="M7.500 11.500l4-8c1.700 0 2.800 1.300 2.500 3L13.400 9.500h4.700a2.300 2.300 0 0 1 2.200 2.900l-1.600 6.300a2.400 2.400 0 0 1-2.300 1.800H7.500"/>'],
 'headset': ['<path d="M4.500 14v-2a7.500 7.500 0 0 1 15 0v2"/>', '<rect x="3" y="13" width="4.500" height="6.500" rx="2"/>', '<rect x="16.500" y="13" width="4.500" height="6.500" rx="2"/>', '<path d="M19 19.500c0 1.300-1.300 1.800-3.500 1.800H13"/>'],
 'medical': ['<rect x="4" y="5" width="16" height="16" rx="3"/>', '<path d="M9 5V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v1"/>', '<path d="M12 10v6"/>', '<path d="M9 13h6"/>'],
 'pill': ['<rect x="2.500" y="8" width="19" height="8" rx="4" transform="rotate(-45 12 12)"/>', '<path d="M9.200 9.200l5.600 5.600"/>'],
 'pushpin': ['<path d="M9 3.500h6"/>', '<path d="M10 3.500v6l-3 4.500h10l-3-4.500v-6"/>', '<path d="M12 14v7"/>'],
 'pushpin_filled': ['<path d="M9 3.500h6"/>', '<path d="M10 3.500v6l-3 4.500h10l-3-4.500v-6z" fill="#000"/>', '<path d="M12 14v7"/>'],
 # ---- cross-app
 'plate_heart': ['<path d="M4.500 17.500c0-4.100 3.200-7 7.500-7s7.500 2.900 7.500 7"/>', '<path d="M2.500 17.500h19"/>', '<path d="M6.500 21h11"/>',
                 '<path d="M12 7.600s-3.200-1.800-3.200-3.900a1.700 1.700 0 0 1 3.200-.800 1.700 1.700 0 0 1 3.200.800c0 2.100-3.200 3.900-3.200 3.900z" fill="#000" stroke="none"/>'],
}
# `_off`: base glyph, slash from top-left with a knocked-out gap, flattened.
OFF = {'bolt_off': 'bolt', 'key_off': 'key'}

HEAD = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">\n'
G = '  <g fill="none" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">\n'
def wrap(shapes):
    return HEAD + G + ''.join(f'    {s}\n' for s in shapes) + '  </g>\n</svg>\n'

def flatten_off(base: Path) -> str:
    from picosvg.svg import SVG
    from picosvg.svg_pathops import difference, union
    from picosvg.svg_types import SVGPath
    def cmds(svg_text):
        pico = SVG.fromstring(svg_text).topicosvg()
        sh = list(pico.shapes())
        return union([s.as_cmd_seq() for s in sh], [s.fill_rule for s in sh])
    line = '<path d="M3.500 3.500L20.500 20.500"/>'
    slash = cmds(wrap([line]))
    gap = cmds(wrap([line]).replace('stroke-width="2"', 'stroke-width="5.200"'))
    body = difference([cmds(base.read_text()), gap], ['nonzero', 'nonzero'])
    d = SVGPath.from_commands(union([body, slash], ['nonzero', 'nonzero'])).round_floats(3).d
    return HEAD + '  <!-- flattened: outline with a knocked-out gap -->\n' + f'  <path fill="#000" d="{d}"/>\n</svg>\n'

def main():
    import re
    if len(sys.argv) > 1:
        src = Path(sys.argv[1])
        for n in SHARED:
            shutil.copyfile(src / f'{n}.svg', OUT / f'{n}.svg')
    missing = [n for n in SHARED if not (OUT / f'{n}.svg').exists()]
    if missing: sys.exit(f'shared glyphs missing, pass the PlatePal svg folder: {missing}')
    for n, shapes in NEW.items():
        assert n not in SHARED, n
        text = wrap(shapes)
        text = re.sub(r'(\d\.\d*?)0+(?=[^\d.]|$)', lambda m: m.group(1).rstrip('.'), text)  # 3.500 -> 3.5
        (OUT / f'{n}.svg').write_text(text)
    for n, base in OFF.items():
        (OUT / f'{n}.svg').write_text(flatten_off(OUT / f'{base}.svg'))
    print(len(SHARED), 'shared +', len(NEW), 'new +', len(OFF), 'off =', len(list(OUT.glob('*.svg'))), 'glyphs')

if __name__ == '__main__':
    main()
