// Shared drawing helpers for the launcher icons (108dp adaptive canvas = 432 units).
export const INK = '#3A2238', CREAM = '#FFFDFB', PINK = '#F7A8D8', ROSE = '#E384C7';
export const LEAF = '#4FAF78', LEAF_LIGHT = '#6CC08B', GOLD = '#FFC857', BERRY = '#B4307E';

export const path = (d, stroke, w, extra = '') =>
  `<path d="${d}" fill="none" stroke="${stroke}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${extra}/>`;
export const shape = (d, fill, stroke, w = 0, extra = '') =>
  `<path d="${d}" fill="${fill}"${stroke ? ` stroke="${stroke}" stroke-width="${w}" stroke-linejoin="round"` : ''} ${extra}/>`;
export const circle = (x, y, r, fill, stroke, w = 0, extra = '') =>
  `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}"${stroke ? ` stroke="${stroke}" stroke-width="${w}"` : ''} ${extra}/>`;
export const rect = (x, y, w, h, fill, extra = '') =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${fill}" ${extra}/>`;
export const group = (transform, content) => `<g transform="${transform}">${content}</g>`;

/** A leaf with its stem end at (x, y), pointing up before rotation. */
export const leaf = (x, y, size, rot, fill, stroke, w = 0) =>
  shape('M0 0 C-10 -9 -10 -21 0 -27 C10 -21 10 -9 0 0 Z', fill, stroke, w / size,
    `transform="translate(${x} ${y}) rotate(${rot}) scale(${size})"`);
export const star = (x, y, r, fill) => {
  const q = r * 0.22;
  return shape(`M${x} ${y - r} Q${x + q} ${y - q} ${x + r} ${y} Q${x + q} ${y + q} ${x} ${y + r} Q${x - q} ${y + q} ${x - r} ${y} Q${x - q} ${y - q} ${x} ${y - r} Z`, fill);
};
export const heart = (x, y, s, fill, stroke, w = 0, rot = 0) =>
  shape('M0 9 C-14 0 -11 -10 -5 -10 C-2 -10 0 -7 0 -5 C0 -7 2 -10 5 -10 C11 -10 14 0 0 9 Z', fill, stroke, w / s,
    `transform="translate(${x} ${y}) rotate(${rot}) scale(${s})"`);

/** Tilli's plate in the mascot's own 240-unit space, centre (120, 128), radius 78. */
export const plate = ({ rim = PINK, line = ROSE, face = CREAM, ink = INK } = {}) =>
  circle(120, 128, 78, rim, ink, 7) + circle(120, 128, 57, face, line, 4) +
  path('M59 101 A67 67 0 0 1 92 68', '#FFFFFF', 7, 'opacity="0.75"');
export const sprout = (s = 1.25, x = 120, y = 50) =>
  path(`M${x} ${y + 2} V${y - 9}`, LEAF, 7) +
  leaf(x, y - 7, s, -40, LEAF_LIGHT, INK, 4.5) + leaf(x, y - 7, s, 38, LEAF, INK, 4.5);
/** Puts mascot space onto the 432 canvas: plate centre at (cx, cy). */
export const place = (content, scale = 1.36, cx = 216, cy = 228, rot = 0) =>
  group(`translate(${cx} ${cy}) rotate(${rot}) scale(${scale}) translate(-120 -128)`, content);

export const svg = (content, box = '0 0 432 432') =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${box}">${content}</svg>\n`;
