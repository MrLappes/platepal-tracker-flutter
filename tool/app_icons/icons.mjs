import { INK, CREAM, PINK, ROSE, LEAF, LEAF_LIGHT, GOLD, BERRY, path, shape, circle, rect, group, leaf, star, heart, plate, sprout, place } from './lib.mjs';

const W = '#FFFFFF', NIGHT = '#0B0A0C', NEON = '#FF9FE5', RED = '#E5484D';
const line = (d, c, w) => `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linejoin="miter"/>`;
const blush = (c = '#FF6B8E') => line('M74 146 l7 -12 M83 146 l7 -12 M150 146 l7 -12 M159 146 l7 -12', c, 5);
const glare = (c = INK, shine = W) => [98, 142].map((x) => shape(`M${x - 9} 119 H${x + 9} A10 10 0 1 1 ${x - 9} 119 Z`, c) + (shine ? circle(x + 3, 123, 2.6, shine) : '')).join('');
const brows = (c = INK) => line('M82 101 L111 117 M129 117 L158 101', c, 8.5);
const grit = (c = INK, fill = W) => shape('M100 138 H140 L136 159 H104 Z', fill, c, 6) + line('M102 148.5 H138 M113.500 138 V159 M126.500 138 V159', c, 4);
const monoPlate = circle(120, 128, 70, 'none', W, 15);
const monoSprout = path('M120 52 V41', W, 7) + leaf(120, 43, 1.25, -40, W) + leaf(120, 43, 1.25, 38, W);

const polar = (cx, cy, r, t) => `${(cx + r * Math.cos(t)).toFixed(1)} ${(cy + r * Math.sin(t)).toFixed(1)}`;
/** Manga speed lines: thin wedges that point at the centre. */
const speed = (base, ray, inner = 128) => {
  let s = rect(0, 0, 432, 432, base);
  for (let i = 0; i < 28; i++) {
    const t = (i / 28) * 2 * Math.PI + (i % 3) * 0.05, w = 0.07 + (i % 4) * 0.02, r = inner + (i % 5) * 9;
    s += shape(`M${polar(216, 222, r, t)} L${polar(216, 222, 440, t - w)} L${polar(216, 222, 440, t + w)} Z`, ray);
  }
  return s;
};

const synthGrid = () => {
  let s = `<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#160B2E"/><stop offset="0.65" stop-color="#5B1A7A"/><stop offset="1" stop-color="#C23C8B"/></linearGradient></defs>`;
  s += rect(0, 0, 432, 280, 'url(#sky)') + rect(0, 280, 432, 152, '#1A0B33');
  for (const y of [282, 294, 310, 332, 362, 402]) s += rect(0, y, 432, 3.5, '#FF5FC8');
  for (let i = -8; i <= 8; i++) s += `<path d="M${216 + i * 24} 282 L${216 + i * 96} 432" stroke="#FF5FC8" stroke-width="3.5"/>`;
  return s + star(112, 122, 10, W) + star(326, 110, 7, W) + circle(98, 186, 3.5, W) + circle(336, 170, 3.5, W) + circle(150, 92, 3, W);
};
const shades = (c, shine) =>
  shape('M62 103 H178 L175 113 C174 134 166 142 151 142 C136 142 128 133 126 118 H114 C112 133 104 142 89 142 C74 142 66 134 65 113 Z', c, c, 5) +
  (shine ? line('M76 112 L92 134 M87 112 L101 131', shine, 5) + line('M136 112 L152 134 M147 112 L161 131', shine, 5) : '');

const headband = (c, edge) => (edge ? path('M50 98 Q120 60 190 98', edge, 27) : '') + path('M50 98 Q120 60 190 98', c, 15);
const ties = (c, edge, w = 13) => (edge ? path('M190 97 L215 78 M190 99 L218 106', edge, w + 11) : '') + path('M190 97 L215 78 M190 99 L218 106', c, w);

// 8-bit Tilli, one character per pixel.
const sprite = [
  '......gg..hh......',
  '.....gggghhhh.....',
  '......gggghh......',
  '........gg........',
  '......kkkkkk......',
  '....kkppppppkk....',
  '...kwppppppppk....',
  '..kwpppwwwwpppk...',
  '..kppwwwwwwwwppk..',
  '.kppwwwwwwwwwwppk.',
  '.kpwwwkkwwkkwwwpk.',
  '.kpwwwkkwwkkwwwpk.',
  '.kpwrrwwwwwwrrwpk.',
  '.kpwwwkwwwwkwwwpk.',
  '.kppwwwkkkkwwwppk.',
  '..kppwwwwwwwwppk..',
  '..krppwwwwwwpprk..',
  '...krrpppppprrk...',
  '....kkrrrrrrkk....',
  '......kkkkkk......',
];
const pixels = (pal, px = 12) => {
  let s = '';
  sprite.forEach((row, y) => {
    for (let x = 0; x < row.length;) {
      const c = row[x]; let n = 1; while (row[x + n] === c) n++;
      if (pal[c]) s += rect(216 - 9 * px + x * px, 216 - 10.4 * px + y * px, n * px, px, pal[c], 'shape-rendering="crispEdges"');
      x += n;
    }
  });
  return s;
};

const bar = (steel, big, small, edge) => {
  const e = (w) => (edge ? `stroke="${INK}" stroke-width="${w}" stroke-linejoin="round"` : '');
  let s = `<rect x="22" y="53" width="196" height="9" rx="4.500" fill="${steel}" ${e(5)}/>`;
  for (const m of [1, -1]) s += group(m === 1 ? '' : 'translate(240 0) scale(-1 1)',
    `<rect x="33" y="27" width="16" height="61" rx="6" fill="${big}" ${e(6)}/><rect x="52" y="37" width="11" height="41" rx="4.500" fill="${small}" ${e(6)}/>`);
  return s;
};

export const icons = [
  {
    id: 'neon',
    bg: synthGrid(),
    fg: place(sprout() + plate({ ink: '#1A0B33' }) + blush() + shades('#1A0B33', '#5CE1FF') + path('M108 157 Q124 164 136 152', '#1A0B33', 6.5), 1.28, 216, 230),
    mono: place(monoSprout + monoPlate + shades(W) + path('M108 157 Q124 164 136 152', W, 6.5), 1.28, 216, 230),
  },
  {
    id: 'beast',
    bg: speed('#1B0508', RED, 104),
    fg: place(ties(RED, INK) + plate() + blush(RED) + glare() + brows() + grit() + headband(RED, INK) + path('M92 78 L108 75', '#FFB3B5', 4), 1.3, 212, 220),
    mono: `<mask id="h"><rect width="432" height="432" fill="#fff"/>${place(path('M50 98 Q120 60 190 98', '#000', 29), 1.3, 212, 220)}</mask>` +
      `<g mask="url(#h)">${place(monoPlate + brows(W), 1.3, 212, 220)}</g>` + place(ties(W) + glare(W, null) + grit(W, 'none') + headband(W), 1.3, 212, 220),
  },
  {
    id: 'ninja',
    bg: rect(0, 0, 432, 432, '#C4213F') + circle(240, 190, 112, '#FF7A59'),
    fg: place(path('M190 120 Q212 104 226 114 M190 124 Q208 126 220 142', INK, 15) + circle(120, 128, 78, INK) +
      `<path d="M50.500 104 Q120 88 189.500 104 Q196 122 191 144 Q120 158 49 144 Q44 122 50.500 104 Z" fill="${PINK}"/>` +
      `<path d="M66 107 Q120 95 174 107 Q179 122 175 141 Q120 151 65 141 Q61 122 66 107 Z" fill="${CREAM}"/>` +
      glare() + line('M82 101 L111 115 M129 115 L158 101', INK, 9) +
      path('M66 78 Q88 60 112 57', '#6E4A6B', 6) + path('M70 172 Q120 188 170 172', '#6E4A6B', 5), 1.3, 210, 222),
    mono: place(path('M190 120 Q212 104 226 114 M190 124 Q208 126 220 142', W, 13) +
      `<path fill-rule="evenodd" d="M42 128 A78 78 0 1 0 198 128 A78 78 0 1 0 42 128 Z M58 106 Q120 92 182 106 Q187 122 183 143 Q120 155 57 143 Q53 122 58 106 Z" fill="${W}"/>` + glare(W, null), 1.3, 210, 222),
  },
  {
    id: 'lift',
    bg: rect(0, 0, 432, 432, '#12302E') + group('rotate(-28 216 216)', [0, 1, 2, 3, 4].map((i) => rect(-100, -20 + i * 104, 640, 52, '#184440')).join('')) + circle(216, 236, 112, '#2DD4BF', null, 0, 'opacity="0.28"'),
    fg: place(path('M58 96 L64 66 M182 96 L176 66', INK, 11) + plate() + blush() + glare() + brows() + grit() + bar('#D9D3DE', '#B4307E', GOLD, true) +
      circle(80, 57, 11, CREAM, INK, 6) + circle(160, 57, 11, CREAM, INK, 6), 1.26, 216, 248),
    mono: place(path('M58 96 L64 66 M182 96 L176 66', W, 11) + monoPlate + glare(W, null) + brows(W) + grit(W, 'none') + bar(W, W, W) + circle(80, 57, 11, W) + circle(160, 57, 11, W), 1.26, 216, 248),
  },
  {
    id: 'pixel',
    bg: rect(0, 0, 432, 432, '#151217') + [[104, 130], [325, 104], [338, 286], [91, 299], [143, 91], [299, 338], [351, 195]].map(([x, y], i) => rect(x, y, 13, 13, i % 2 ? '#7A6676' : NEON)).join(''),
    fg: pixels({ g: LEAF_LIGHT, h: LEAF, k: '#5C2E58', p: '#FF9FE5', w: W, r: '#E0529F' }),
    mono: pixels({ g: W, h: W, k: W, p: W, r: W }),
  },
];
