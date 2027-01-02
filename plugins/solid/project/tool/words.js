// What differs, in words. For lines.html (drawing and picture of the product) and changes.html (two drawings).
const hexOf = rgb => '#' + rgb.slice(0, 3).map(v => Math.round(v).toString(16).padStart(2, '0')).join('');
const nameOf = part => {
  const own = [...part.childNodes].filter(node => node.nodeType === 3).map(node => node.data).join(' ').trim() || part.getAttribute('aria-label') || part.value;
  const words = (own || part.innerText || '').trim().replace(/\s+/g, ' ').slice(0, 40);
  const kind = own ? '' : part.className && typeof part.className === 'string' ? `${part.className} ` : `${part.tagName.toLowerCase()} `;
  return words ? `${kind}"${words}"` : kind.trim();
};

// The parts of one drawn screen that can be seen for themselves: text, a ground, a line, a picture.
function partsOf(frame) {
  const edge = frame.getBoundingClientRect(), view = frame.ownerDocument.defaultView, parts = [], place = new Map();
  for (const part of [frame, ...frame.querySelectorAll('*')]) {
    const style = view.getComputedStyle(part), box = part.getBoundingClientRect();
    if (!box.width || !box.height || style.visibility !== 'visible' || part.parentElement.closest('svg'))
      continue;
    const text = [...part.childNodes].some(node => node.nodeType === 3 && node.data.trim()), line = Math.max(...['Top', 'Right', 'Bottom', 'Left'].map(side => parseFloat(style[`border${side}Width`])));
    if (part !== frame && !text && !line && /rgba\(.*, 0\)/.test(style.backgroundColor) && style.backgroundImage === 'none' && !part.matches('img, svg, canvas'))
      continue;
    let up = part.parentElement;
    while (up && !place.has(up)) up = up.parentElement;
    place.set(part, parts.length);
    parts.push({ name: nameOf(part), text, line, ground: part !== frame && !/rgba\(.*, 0\)/.test(style.backgroundColor), inside: part === frame ? -1 : place.get(up) ?? 0, x: Math.round(box.x - edge.x), y: Math.round(box.y - edge.y), w: Math.round(box.width), h: Math.round(box.height) });
  }
  return parts;
}

const apart = (one, i, two, j) => Math.abs(one[i] - two[j]) + Math.abs(one[i + 1] - two[j + 1]) + Math.abs(one[i + 2] - two[j + 2]);
// How far each small square (24 × 24) is off; a pixel counts only if no neighbour has its colour, so soft letter edges don't.
// A whole square in a slightly different colour is full, and so is a straight edge of 40 pixels that the other picture lacks (a border).
const SQUARE = 24;
function lost(one, two, x, y, width, height) {
  for (let v = Math.max(0, y - 1); v <= Math.min(height - 1, y + 1); v++) for (let u = Math.max(0, x - 1); u <= Math.min(width - 1, x + 1); u++) if (apart(one, (y * width + x) * 4, two, (v * width + u) * 4) < 90) return false;
  return true;
}
const off = (one, two, x, y, width, height) => apart(one, (y * width + x) * 4, two, (y * width + x) * 4) >= 90 && (lost(one, two, x, y, width, height) || lost(two, one, x, y, width, height));
function squaresOf(one, two, width, height) {
  const columns = Math.ceil(width / SQUARE), squares = new Uint16Array(columns * Math.ceil(height / SQUARE)), shades = new Uint16Array(squares.length), edges = new Set(), down = new Uint16Array(width);
  for (let y = 0; y < height; y++) for (let x = 0, along = 0; x < width; x++) {
    const i = (y * width + x) * 4, square = Math.floor(y / SQUARE) * columns + Math.floor(x / SQUARE);
    if (apart(one, i, two, i) > 5) shades[square]++;
    if (off(one, two, x, y, width, height)) {
      squares[square]++; along++; down[x]++;
      if (along === 40 || down[x] === 40) edges.add(square);
    }
    else along = down[x] = 0;
  }
  shades.forEach((count, square) => { if (count > SQUARE * SQUARE * 0.9) squares[square] = SQUARE * SQUARE; });
  for (const square of edges) squares[square] = SQUARE * SQUARE;
  return { squares, columns };
}

// Each part of the design is tried in another colour, moved, or left out; what brings the design nearer to the product is said. What no try explains is a spot to look at.
function explain(design, product, width, height, parts) {
  const guess = new Uint8ClampedArray(design), found = new Map(), at = (x, y) => (y * width + x) * 4, shifts = [];
  const clip = box => ({ x: Math.max(0, box.x), y: Math.max(0, box.y), r: Math.min(width, box.x + box.w), b: Math.min(height, box.y + box.h) });
  const each = (box, visit) => { for (let y = box.y; y < box.b; y++) for (let x = box.x; x < box.r; x++) visit(x, y, at(x, y)); };
  const wide = (box, by) => ({ x: Math.max(0, box.x - by), y: Math.max(0, box.y - by), r: Math.min(width, box.r + by), b: Math.min(height, box.b + by) });
  const badness = (picture, box) => { let sum = 0; each(box, (x, y, i) => { if (apart(picture, i, product, i) > 5) sum += off(picture, product, x, y, width, height) ? 10 : 1; }); return sum; };
  const most = (picture, box, only) => { // the colour that is there most
    const count = new Map();
    each(box, (x, y, i) => { if (only && !only(x, y)) return; const key = picture[i] << 16 | picture[i + 1] << 8 | picture[i + 2]; count.set(key, (count.get(key) ?? 0) + 1); });
    let best = 0, colour = 0, all = 0;
    for (const [key, n] of count) { all += n; if (n > best) { best = n; colour = key; } }
    return { colour: [colour >> 16, colour >> 8 & 255, colour & 255], share: best / all };
  };
  const ink = (picture, box, ground) => { let best = 0, colour = ground; each(box, (x, y, i) => { const far = apart(picture, i, ground, 0); if (far > best) { best = far; colour = [picture[i], picture[i + 1], picture[i + 2]]; } }); return colour; };
  const edgy = (picture, box) => { const found = []; each(box, (x, y, i) => { if ((x + 1 < width && apart(picture, i, picture, i + 4) > 30) || (y + 1 < height && apart(picture, i, picture, i + width * 4) > 30)) found.push([x, y]); }); return found; };
  const attempt = (area, change) => { // keeps the change only if it explains a good part of what is off
    const old = new Map(), before = badness(guess, area);
    change((i, colour) => { if (!old.has(i)) old.set(i, [guess[i], guess[i + 1], guess[i + 2]]); [guess[i], guess[i + 1], guess[i + 2]] = colour; });
    if (badness(guess, area) < before * 0.7) return true;
    for (const [i, colour] of old) [guess[i], guess[i + 1], guess[i + 2]] = colour;
    return false;
  };
  const along = (picture, x, y, dx, dy, ground) => { let n = 0; for (const turn of [1, -1]) for (let k = turn > 0 ? 0 : 1; ; k++) { const u = x + dx * k * turn, v = y + dy * k * turn; if (u < 0 || v < 0 || u >= width || v >= height || apart(picture, at(u, v), ground, 0) > 12) break; n++; } return n; };
  // Twice: what lay under a moved part comes to light only after the first time.
  for (const second of [false, true]) parts.forEach((part, index) => {
    const above = shifts[part.inside] ?? [0, 0];
    shifts[index] = second ? shifts[index] : above;
    const box = clip({ ...part, x: part.x + shifts[index][0], y: part.y + shifts[index][1] });
    if (box.r <= box.x || box.b <= box.y || badness(guess, box) < 30) return;
    const said = [];
    const ring = (x, y) => x < box.x + part.line || y < box.y + part.line || x >= box.r - part.line || y >= box.b - part.line;
    const recolour = (old, fresh, where) => paint => each(box, (x, y, i) => { if ((!where || where(x, y)) && apart(guess, i, old, 0) < 12) paint(i, fresh); });
    const around = wide(box, 1), outside = () => most(guess, around, (x, y) => x < box.x || y < box.y || x >= box.r || y >= box.b).colour;
    const move = () => {
      if (!index || second || shifts[index] !== above || badness(guess, box) < 30) return;
      const all = edgy(guess, around), step = Math.max(1, Math.floor(all.length / 240)), samples = all.filter((_, i) => i % step === 0);
      const fits = (dx, dy) => { let n = 0, seen = 0; for (const [x, y] of samples) { const u = x + dx, v = y + dy; if (u < 0 || v < 0 || u >= width || v >= height) continue; seen++; if (apart(guess, at(x, y), product, at(u, v)) < 60) n++; } return seen > samples.length * 0.7 ? n / samples.length : 0; };
      let best = [fits(0, 0), 0, 0];
      const still = best[0];
      for (let dy = -40; dy <= 40; dy++) for (let dx = -40; dx <= 40; dx++) {
        const share = fits(dx, dy);
        if (share > best[0] + 0.001 || (share === best[0] && Math.abs(dx) + Math.abs(dy) < Math.abs(best[1]) + Math.abs(best[2]))) best = [share, dx, dy];
      }
      const [share, dx, dy] = best, empty = outside();
      if (samples.length > 8 && (dx || dy) && share > 0.7 && share > still + 0.15 && attempt(wide(box, 40), paint => {
        const copy = []; each(box, (x, y, i) => copy.push([x, y, [guess[i], guess[i + 1], guess[i + 2]]]));
        each(box, (x, y, i) => paint(i, empty));
        for (const [x, y, colour] of copy) if (x + dx >= 0 && x + dx < width && y + dy >= 0 && y + dy < height) paint(at(x + dx, y + dy), colour);
      })) {
        shifts[index] = [above[0] + dx, above[1] + dy];
        said.push([dy && `${Math.abs(dy)} ${dy > 0 ? 'lower' : 'higher'}`, dx && `${Math.abs(dx)} further ${dx > 0 ? 'right' : 'left'}`].filter(Boolean).join(', '));
      }
    };
    const say = () => { if (said.length) found.set(part, [...(found.get(part) ?? []), ...said]); };
    move();
    if (!second && shifts[index] !== above) return say(); // the rest from its new place, the second time
    const ground = most(guess, box), now = most(product, box);
    if (apart(ground.colour, 0, now.colour, 0) > 5 && ground.share > 0.25 && now.share > 0.25 && attempt(box, recolour(ground.colour, now.colour)))
      said.push(`ground ${hexOf(ground.colour)} → ${hexOf(now.colour)}`);
    if (index && part.line >= 1) {
      const line = most(guess, box, ring), other = most(product, box, ring);
      if (apart(line.colour, 0, other.colour, 0) > 5 && line.share > 0.25 && other.share > 0.25 && attempt(box, recolour(line.colour, other.colour, ring)))
        said.push(apart(other.colour, 0, now.colour, 0) < 12 ? 'its line is missing' : `line ${hexOf(line.colour)} → ${hexOf(other.colour)}`);
    }
    move();
    if (!second && shifts[index] !== above) return say();
    if (index && badness(guess, box) >= 30) {
      // Gone: its edges are not there any more, and no others came instead.
      const all = edgy(guess, around), gone = all.filter(([x, y]) => apart(product, at(x, y), guess, at(x, y)) > 60), empty = outside();
      if (gone.length > 8 && gone.length > all.length * 0.3 && edgy(product, around).filter(([x, y]) => apart(product, at(x, y), guess, at(x, y)) > 60).length < gone.length * 0.1 && attempt(box, paint => each(box, (x, y, i) => { if (apart(product, i, empty, 0) < 12) paint(i, empty); })))
        said.push('is missing');
      else if (part.text) {
        const back = most(guess, box).colour, pen = ink(guess, box, back), other = ink(product, box, back), span = [0, 1, 2].map(c => pen[c] - back[c]), long = span.reduce((sum, v) => sum + v * v, 0);
        if (long && apart(pen, 0, other, 0) > 30 && attempt(box, paint => each(box, (x, y, i) => {
          const part = Math.min(1, Math.max(0, span.reduce((sum, v, c) => sum + v * (guess[i + c] - back[c]), 0) / long));
          if (part > 0) paint(i, [0, 1, 2].map(c => back[c] + (other[c] - back[c]) * part));
        })))
          said.push(`text ${hexOf(pen)} → ${hexOf(other)}`);
      }
    }
    if (second && index && part.ground && !found.get(part)?.includes('is missing') && badness(guess, box) >= 30) { // another size: said, but still shown, since what is in it can't be judged
      const ground = most(guess, box).colour, x = box.x + Math.round((box.r - box.x) / 8), y = box.y + Math.round((box.b - box.y) / 2), high = along(product, x, y, 0, 1, ground), broad = along(product, x, box.y + Math.round((box.b - box.y) / 5), 1, 0, ground), was = along(guess, x, box.y + Math.round((box.b - box.y) / 5), 1, 0, ground);
      if (high && Math.abs(high - along(guess, x, y, 0, 1, ground)) > 1) said.push(`${along(guess, x, y, 0, 1, ground)} → ${high} high`);
      if (broad && was && Math.abs(broad - was) > 1 && !said.length) said.push(`${was} → ${broad} wide`);
    }
    say();
  });
  const words = parts.filter(part => found.has(part)).map(part => `${part === parts[0] ? 'the whole page' : part.name}: ${found.get(part).join(', ')}`);
  // What is left: squares next to each other are one spot.
  const { squares, columns } = squaresOf(guess, product, width, height), open = new Set([...squares.keys()].filter(i => squares[i] >= SQUARE * SQUARE * 0.2)), spots = [], much = open.size > squares.length * 0.35;
  while (open.size) {
    const row = [open.values().next().value], group = [];
    open.delete(row[0]);
    while (row.length) {
      const square = row.pop(); group.push(square);
      for (const next of [...open]) if (Math.abs(next % columns - square % columns) <= 2 && Math.abs(Math.floor(next / columns) - Math.floor(square / columns)) <= 2) { open.delete(next); row.push(next); }
    }
    const xs = group.map(i => i % columns * SQUARE), ys = group.map(i => Math.floor(i / columns) * SQUARE);
    const box = clip({ x: Math.min(...xs) - 8, y: Math.min(...ys) - 8, w: Math.max(...xs) - Math.min(...xs) + SQUARE + 16, h: Math.max(...ys) - Math.min(...ys) + SQUARE + 16 });
    const middle = [(box.x + box.r) / 2, (box.y + box.b) / 2], near = parts.filter(({ x, y, w, h }) => middle[0] >= x && middle[0] <= x + w && middle[1] >= y && middle[1] <= y + h).sort((a, b) => a.w * a.h - b.w * b.h)[0];
    spots.push({ x: box.x, y: box.y, w: box.r - box.x, h: box.b - box.y, name: near && near !== parts[0] ? near.name : `the place ${box.x},${box.y}` });
  }
  return { words, spots, much };
}
