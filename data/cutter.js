/* Cutting woodcut pieces out of their source scans, and placing them in a figure.
 * Used by the game, by cut-editor.html, and (through the editor) by
 * tools/woodcuts/build.js, so there is one way of doing it.
 *
 * A piece's recipe, `cut`, is in the source scan's own pixels:
 *   src      the scan
 *   poly     the outline; extra: more outlines; erase: outlines taken away
 *   thr      ink is anything darker than this (0–255, default 128)
 *   zones    [{ poly, thr, minblob }]: areas with a threshold (and speck size) of their own,
 *            such as a pale face whose eyes would otherwise be dropped as specks
 *   blur     softening before the threshold, in px (default none)
 *   open     px: thin lines (hatching behind the figure) are detached and dropped
 *   minblob  specks smaller than this many px are dropped (default 12)
 *   close    px: gaps this wide are bridged when finding the paper inside (default 6)
 *   nopaper  true: no paper inside, only the ink (for open things: the pans and chains of the scales)
 *   frame    sides ('tblr') to draw a cut rule along, where the scan lost the border
 *   paint    { x, y, src }: a hand-painted layer over the scan. Black = ink,
 *            white = paper (inside, no ink), blue (#3060ff) = paper behind the
 *            scan's lines (the lines stay), any other colour = cut away.
 * The result: black ink, the paper inside the figure white, outside transparent. */
(function(){
  function greyOf(img, box){
    const c = document.createElement('canvas'); c.width = box.w; c.height = box.h;
    const g = c.getContext('2d', { willReadFrequently:true });
    g.fillStyle = '#fff'; g.fillRect(0, 0, box.w, box.h);
    g.drawImage(img, -box.x, -box.y);
    const d = g.getImageData(0, 0, box.w, box.h).data, out = new Float32Array(box.w * box.h);
    for(let i = 0; i < out.length; i++) out[i] = 0.299 * d[i*4] + 0.587 * d[i*4+1] + 0.114 * d[i*4+2];
    return out;
  }
  function blur(a, w, h, s){
    const r = Math.ceil(s * 3), k = [];
    let sum = 0;
    for(let i = -r; i <= r; i++){ const v = Math.exp(-i * i / (2 * s * s)); k.push(v); sum += v; }
    k.forEach((v, i) => { k[i] = v / sum; });
    const t = new Float32Array(a.length), o = new Float32Array(a.length);
    for(let y = 0; y < h; y++) for(let x = 0; x < w; x++){
      let v = 0; for(let i = -r; i <= r; i++){ const xx = Math.min(w - 1, Math.max(0, x + i)); v += a[y * w + xx] * k[i + r]; } t[y * w + x] = v;
    }
    for(let y = 0; y < h; y++) for(let x = 0; x < w; x++){
      let v = 0; for(let i = -r; i <= r; i++){ const yy = Math.min(h - 1, Math.max(0, y + i)); v += t[yy * w + x] * k[i + r]; } o[y * w + x] = v;
    }
    return o;
  }
  function maskOf(w, h, ox, oy, polys, erase){
    const c = document.createElement('canvas'); c.width = w; c.height = h;
    const g = c.getContext('2d', { willReadFrequently:true });
    const path = q => { g.beginPath(); q.forEach(([x, y], i) => i ? g.lineTo(x - ox + .5, y - oy + .5) : g.moveTo(x - ox + .5, y - oy + .5)); g.closePath(); };
    g.fillStyle = '#fff'; polys.forEach(q => { path(q); g.fill(); });
    g.fillStyle = '#000'; (erase || []).forEach(q => { path(q); g.fill(); });
    const d = g.getImageData(0, 0, w, h).data, m = new Uint8Array(w * h);
    for(let i = 0; i < m.length; i++) m[i] = d[i * 4] > 127 ? 1 : 0;
    return m;
  }
  // square max/min filter of radius r, separable
  function morph(m, w, h, r, dilate){
    const t = new Uint8Array(m.length), o = new Uint8Array(m.length), hit = dilate ? 1 : 0, out = dilate ? 0 : 1;
    for(let y = 0; y < h; y++){
      let run = -1e9;   // last x where the hit value was seen
      const row = y * w;
      // forward and backward passes for a window [x-r, x+r]
      const last = new Int32Array(w);
      for(let x = 0; x < w; x++){ if(m[row + x] === hit) run = x; last[x] = run; }
      let next = 1e9;
      for(let x = w - 1; x >= 0; x--){
        if(m[row + x] === hit) next = x;
        const near = (x - last[x] <= r) || (next - x <= r);
        t[row + x] = near ? hit : out;
      }
    }
    for(let x = 0; x < w; x++){
      let run = -1e9; const last = new Int32Array(h);
      for(let y = 0; y < h; y++){ if(t[y * w + x] === hit) run = y; last[y] = run; }
      let next = 1e9;
      for(let y = h - 1; y >= 0; y--){
        if(t[y * w + x] === hit) next = y;
        o[y * w + x] = ((y - last[y] <= r) || (next - y <= r)) ? hit : out;
      }
    }
    // outside the image counts as empty when shrinking
    if(!dilate) for(let x = 0; x < w; x++) for(let y = 0; y < h; y++)
      if(x < r || y < r || x >= w - r || y >= h - r) o[y * w + x] = 0;
    return o;
  }
  // connected pieces (4-neighbours): label array and sizes
  function label(m, w, h){
    const lab = new Int32Array(m.length), sizes = [0], stack = [];
    let n = 0;
    for(let i = 0; i < m.length; i++){
      if(!m[i] || lab[i]) continue;
      n++; let s = 0; lab[i] = n; stack.push(i);
      while(stack.length){
        const j = stack.pop(); s++;
        const x = j % w, y = (j - x) / w;
        if(x > 0 && m[j - 1] && !lab[j - 1]){ lab[j - 1] = n; stack.push(j - 1); }
        if(x < w - 1 && m[j + 1] && !lab[j + 1]){ lab[j + 1] = n; stack.push(j + 1); }
        if(y > 0 && m[j - w] && !lab[j - w]){ lab[j - w] = n; stack.push(j - w); }
        if(y < h - 1 && m[j + w] && !lab[j + w]){ lab[j + w] = n; stack.push(j + w); }
      }
      sizes.push(s);
    }
    return { lab, sizes, n };
  }
  function fillHoles(m, w, h){
    const bg = new Uint8Array(m.length), stack = [];
    const seed = i => { if(!m[i] && !bg[i]){ bg[i] = 1; stack.push(i); } };
    for(let x = 0; x < w; x++){ seed(x); seed((h - 1) * w + x); }
    for(let y = 0; y < h; y++){ seed(y * w); seed(y * w + w - 1); }
    while(stack.length){
      const j = stack.pop(), x = j % w, y = (j - x) / w;
      if(x > 0) seed(j - 1); if(x < w - 1) seed(j + 1); if(y > 0) seed(j - w); if(y < h - 1) seed(j + w);
    }
    const o = new Uint8Array(m.length);
    for(let i = 0; i < m.length; i++) o[i] = bg[i] ? 0 : 1;
    return o;
  }
  const polysOf = c => [c.poly].concat(c.extra || []).filter(q => q && q.length > 2);

  /* Cut a piece. img: the loaded scan; paintImg: the loaded paint layer, if any.
   * Returns { canvas, ox, oy, w, h } — ox, oy: where the result's corner sits in the scan. */
  function cutPiece(img, c, paintImg){
    const polys = polysOf(c), pad = 4;
    const xs = polys.flat().map(p => p[0]), ys = polys.flat().map(p => p[1]);
    const x0 = Math.max(0, Math.floor(Math.min(...xs)) - pad), y0 = Math.max(0, Math.floor(Math.min(...ys)) - pad);
    const x1 = Math.min(img.naturalWidth || img.width, Math.ceil(Math.max(...xs)) + pad), y1 = Math.min(img.naturalHeight || img.height, Math.ceil(Math.max(...ys)) + pad);
    const box = { x:x0, y:y0, w:x1 - x0, h:y1 - y0 }, W = box.w, H = box.h;
    let g = greyOf(img, box);
    if(c.blur) g = blur(g, W, H, c.blur);
    const inside = maskOf(W, H, x0, y0, polys, c.erase), thr = c.thr === undefined ? 128 : c.thr;
    let ink = new Uint8Array(W * H);
    for(let i = 0; i < ink.length; i++) ink[i] = inside[i] && g[i] < thr ? 1 : 0;
    const zoneMin = new Float32Array(c.zones ? ink.length : 0).fill(-1);
    (c.zones || []).forEach(z => {
      const zm = maskOf(W, H, x0, y0, [z.poly]);
      for(let i = 0; i < ink.length; i++) if(zm[i]){
        if(z.thr !== undefined) ink[i] = inside[i] && g[i] < z.thr ? 1 : 0;
        if(z.minblob !== undefined) zoneMin[i] = z.minblob;
      }
    });
    if(c.open){
      const r = c.open, core = morph(morph(ink, W, H, r, false), W, H, r, true);
      const L = label(core, W, H), big = Math.max(0, ...L.sizes);
      const keep = new Uint8Array(ink.length);
      for(let i = 0; i < ink.length; i++) keep[i] = L.lab[i] && L.sizes[L.lab[i]] >= (c.keepfrac || 0.05) * big ? 1 : 0;
      const near = morph(keep, W, H, 2 * r, true);
      for(let i = 0; i < ink.length; i++) ink[i] &= near[i];
    }
    const L = label(ink, W, H), minb = c.minblob === undefined ? 12 : c.minblob;
    for(let i = 0; i < ink.length; i++) if(ink[i] && L.sizes[L.lab[i]] < (c.zones && zoneMin[i] >= 0 ? zoneMin[i] : minb)) ink[i] = 0;
    // the paper inside: close the ink, fill the holes, stay inside the outline
    const r = c.close === undefined ? 6 : c.close, P = r + 2, PW = W + 2 * P, PH = H + 2 * P;
    const padded = new Uint8Array(PW * PH);
    for(let y = 0; y < H; y++) for(let x = 0; x < W; x++) padded[(y + P) * PW + x + P] = ink[y * W + x];
    const filled = fillHoles(r ? morph(morph(padded, PW, PH, r, true), PW, PH, r, false) : padded, PW, PH);
    const sil = new Uint8Array(W * H);
    for(let y = 0; y < H; y++) for(let x = 0; x < W; x++){ const i = y * W + x; sil[i] = (filled[(y + P) * PW + x + P] && inside[i]) || ink[i] ? 1 : 0; }
    if(c.nopaper) for(let i = 0; i < sil.length; i++) sil[i] = ink[i];
    // the painted layer has the last word
    if(paintImg && c.paint){
      const pc = document.createElement('canvas'); pc.width = W; pc.height = H;
      const pg = pc.getContext('2d', { willReadFrequently:true });
      pg.drawImage(paintImg, c.paint.x - x0, c.paint.y - y0);
      const d = pg.getImageData(0, 0, W, H).data;
      for(let i = 0; i < sil.length; i++){
        if(d[i * 4 + 3] < 128) continue;
        const R = d[i * 4], G = d[i * 4 + 1], B = d[i * 4 + 2];
        if(R < 60 && G < 60 && B < 60){ ink[i] = 1; sil[i] = 1; }
        else if(R > 200 && G > 200 && B > 200){ ink[i] = 0; sil[i] = 1; }
        else if(B > 180 && R < 110 && G < 160){ sil[i] = 1; }
        else { ink[i] = 0; sil[i] = 0; }
      }
    }
    let mx = W, my = H, Mx = -1, My = -1;
    for(let y = 0; y < H; y++) for(let x = 0; x < W; x++) if(sil[y * W + x]){ if(x < mx) mx = x; if(x > Mx) Mx = x; if(y < my) my = y; if(y > My) My = y; }
    if(Mx < 0){ mx = my = 0; Mx = My = 0; }
    if(c.frame) return framed(ink, W, H, mx, my, Mx, My, c.frame, x0, y0);
    const out = document.createElement('canvas'); out.width = Mx - mx + 1; out.height = My - my + 1;
    const og = out.getContext('2d'), od = og.createImageData(out.width, out.height);
    for(let y = my; y <= My; y++) for(let x = mx; x <= Mx; x++){
      const i = y * W + x, o = ((y - my) * out.width + (x - mx)) * 4;
      if(ink[i]){ od.data[o + 3] = 255; }
      else if(sil[i]){ od.data[o] = od.data[o + 1] = od.data[o + 2] = od.data[o + 3] = 255; }
    }
    og.putImageData(od, 0, 0);
    return { canvas:out, ox:x0 + mx, oy:y0 + my, w:out.width, h:out.height };
  }

  /* frame: the sides ('t', 'b', 'l', 'r') that get a cut rule, for a picture
   * whose own border was lost off the edge of the scan. The rule is roughened
   * like a worn block, sits a little off the picture, and everything inside it
   * is paper. The same rule comes out every time (a seeded wobble). */
  function framed(ink, W, H, mx, my, Mx, My, sides, x0, y0){
    const w = Mx - mx + 1, h = My - my + 1;
    // as thick as the picture's own border where a side of it survives; else in scale with the picture
    const at = (x, y) => ink[(my + y) * W + mx + x], runs = [];
    for(let k = 1; k < 10; k++){
      const p = k / 10, run = (dx, dy, x, y) => { let n = 0; while(n < 40 && x >= 0 && y >= 0 && x < w && y < h && at(x, y)){ n++; x += dx; y += dy; } return n; };
      if(!sides.includes('l')) runs.push(run(1, 0, 0, Math.floor(p * h)));
      if(!sides.includes('r')) runs.push(run(-1, 0, w - 1, Math.floor(p * h)));
      if(!sides.includes('t')) runs.push(run(0, 1, Math.floor(p * w), 0));
      if(!sides.includes('b')) runs.push(run(0, -1, Math.floor(p * w), h - 1));
    }
    const own = runs.filter(n => n >= 2 && n < 40).sort((a, b) => a - b), mid = own.length >= 3 ? own[Math.floor(own.length / 2)] : 0;
    const t = mid || Math.max(4, Math.round(Math.max(w, h) / 70)), g = Math.max(2, Math.round(t * 0.6)), s = t + g;
    const L = sides.includes('l') ? s : 0, R = sides.includes('r') ? s : 0, T = sides.includes('t') ? s : 0, B = sides.includes('b') ? s : 0;
    const OW = w + L + R, OH = h + T + B;
    const out = document.createElement('canvas'); out.width = OW; out.height = OH;
    const og = out.getContext('2d'), od = og.createImageData(OW, OH);
    for(let i = 0; i < OW * OH; i++){ od.data[i * 4] = od.data[i * 4 + 1] = od.data[i * 4 + 2] = od.data[i * 4 + 3] = 255; }
    for(let y = my; y <= My; y++) for(let x = mx; x <= Mx; x++) if(ink[y * W + x]){
      const o = ((y - my + T) * OW + (x - mx + L)) * 4; od.data[o] = od.data[o + 1] = od.data[o + 2] = 0;
    }
    let seed = (OW * 7919 + OH * 104729) >>> 0;
    const rnd = () => { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; };
    const ink1 = (x, y) => { if(x >= 0 && y >= 0 && x < OW && y < OH){ const o = (y * OW + x) * 4; od.data[o] = od.data[o + 1] = od.data[o + 2] = 0; } };
    // one rule along a side: its thickness wanders a pixel either way, with now and then a nick out of it
    const rule = (len, put) => {
      let a = 0, b = 0, nick = 0;
      for(let i = 0; i < len; i++){
        if(rnd() < 0.08) a = Math.max(-1, Math.min(1, a + (rnd() < 0.5 ? -1 : 1)));
        if(rnd() < 0.08) b = Math.max(-1, Math.min(0, b + (rnd() < 0.5 ? -1 : 1)));
        if(nick > 0) nick--; else if(rnd() < 0.006) nick = 1 + Math.floor(rnd() * 3);
        for(let k = -b; k < t + a; k++) if(!(nick && k > t / 2)) put(i, k);
      }
    };
    if(T) rule(OW, (i, k) => ink1(i, k));
    if(B) rule(OW, (i, k) => ink1(i, OH - 1 - k));
    if(L) rule(OH, (i, k) => ink1(k, i));
    if(R) rule(OH, (i, k) => ink1(OW - 1 - k, i));
    og.putImageData(od, 0, 0);
    return { canvas:out, ox:x0 + mx - L, oy:y0 + my - T, w:OW, h:OH };
  }

  /* Where each piece goes in the 200 × 300 picture. Bases are scaled to stand
   * on the ground with their own head on; heads are sized to the base's face,
   * chin to chin; creatures and symbols stand beside. A body's `scale` (per
   * cent, 100 if not given) makes it smaller or larger than it would fit. */
  const GROUND = 284, WMAX = 196;
  /* How big a head is drawn. A body's own head keeps the size it was cut at;
   * any other head is drawn at one size, a face HEAD_FACE units high (about
   * the middle of the bodies' own), whichever body it goes on: the bodies all
   * stand about the same height, so a head shouldn't grow or shrink with them. */
  const HEAD_FACE = 30;
  // A small body (the witch of Newbury, bent on her plank) can ask for less: `headFace` on its part.
  const headScale = (b, c, natural, face) => (natural ? b.face : face || HEAD_FACE) / c.face;
  function placeCuts(CUTS, PARTS){
    const out = {};
    Object.keys(CUTS).forEach(id => {
      const c = CUTS[id], P = (x, y) => [x - (c.ox || 0), y - (c.oy || 0)];
      if(c.kind === 'head') out[id] = { src:c.src, w:c.w, h:c.h, ax:c.anchor[0] - c.ox, ay:c.anchor[1] - c.oy, face:c.face };
      else if(c.kind === 'held') out[id] = { src:c.src, w:c.w, h:c.h, ax:c.anchor[0] - c.ox, ay:c.anchor[1] - c.oy, size:c.size, rot:c.rot || 0 };
      else if(c.kind === 'feet' || c.kind === 'decor' || c.kind === 'scene' || c.kind === 'border') out[id] = { src:c.src, size:c.size, w:c.w, h:c.h };
    });
    Object.keys(CUTS).forEach(id => {
      const c = CUTS[id]; if(c.kind !== 'base') return;
      const lift = c.lift || 0, foot = c.foot - c.oy;
      let s, x, y, o;
      if(c.whole){
        s = Math.min((GROUND - lift - 8) / foot, WMAX / c.w) * (c.scale || 100) / 100;
        x = 100 - c.w * s / 2; y = GROUND - lift - foot * s;
        o = { whole:true };
      } else {
        const cx = c.chin[0] - c.ox, cy = c.chin[1] - c.oy;
        const nat = CUTS[(PARTS[id] || {}).natural];
        const above = nat ? (nat.anchor[1] - nat.oy) * c.face / nat.face : c.face;
        s = Math.min((GROUND - lift - 6) / (above + foot - cy), WMAX / c.w, 200 / (foot - cy + 30)) * (c.scale || 100) / 100;
        y = GROUND - lift - foot * s; x = 100 - cx * s;
        x = Math.min(Math.max(x, 2), 198 - c.w * s);
        o = { chin:[cx * s + x, cy * s + y], face:c.face * s, grip:[(c.grip[0] - c.ox) * s + x, (c.grip[1] - c.oy) * s + y] };
      }
      const l = x, r = 200 - (x + c.w * s);
      out[id] = Object.assign({ src:c.src, x, y, w:c.w * s, h:c.h * s, pet:[l > r ? Math.round(l / 2) : Math.round(200 - r / 2), GROUND] }, o);
    });
    return out;
  }

  /* Your own edits, kept in this browser by cut-editor.html: laid over the pieces. */
  const EDITS_KEY = 'typeHigh.cutEdits.v1';
  function loadEdits(){ try { return JSON.parse(localStorage.getItem(EDITS_KEY) || '{}'); } catch(e){ return {}; } }
  function withEdits(CUTS){
    const ed = loadEdits(), out = {};
    Object.keys(CUTS).forEach(id => { out[id] = CUTS[id]; });
    Object.keys(ed).forEach(id => { out[id] = Object.assign({}, CUTS[id] || {}, ed[id].piece, { src:ed[id].png, edited:true }); });
    return out;
  }
  /* A customer's portrait: a 4:5 crop of an engraving, kept grey, 320×400.
   * cut: { src, x, y, width } (the crop's centre and width as fractions of the
   * scan) or { poly } (its four corners in scan pixels), and optionally
   * denoise (3 or 5: smooth the paper's grain) and levels [black, white]
   * (darker is solid ink, lighter clean paper); without levels the tones are
   * stretched. The same recipe as tools/portraits/crop.py. */
  const PORTRAIT = { w:320, h:400 };
  function portraitRect(img, cut){
    if(cut.poly){ const xs = cut.poly.map(p => p[0]), ys = cut.poly.map(p => p[1]); return [Math.min(...xs), Math.min(...ys), Math.max(...xs) - Math.min(...xs), Math.max(...ys) - Math.min(...ys)]; }
    const W = img.naturalWidth || img.width, H = img.naturalHeight || img.height, pw = cut.width * W, ph = pw * PORTRAIT.h / PORTRAIT.w;
    return [cut.x * W - pw / 2, cut.y * H - ph / 2, pw, ph];
  }
  function cropPortrait(img, cut){
    const [x, y, w, h] = portraitRect(img, cut).map(Math.round);
    const big = document.createElement('canvas'); big.width = Math.max(1, w); big.height = Math.max(1, h);
    const bg = big.getContext('2d'); bg.fillStyle = '#fff'; bg.fillRect(0, 0, w, h); bg.drawImage(img, -x, -y);
    let d = bg.getImageData(0, 0, big.width, big.height), px = d.data;
    const g = new Uint8ClampedArray(big.width * big.height);
    for(let i = 0; i < g.length; i++) g[i] = (px[i * 4] * 299 + px[i * 4 + 1] * 587 + px[i * 4 + 2] * 114) / 1000;
    let gray = g;
    if(cut.denoise){
      const r = (cut.denoise - 1) >> 1, W = big.width, H = big.height, out = new Uint8ClampedArray(g.length), win = [];
      for(let yy = 0; yy < H; yy++) for(let xx = 0; xx < W; xx++){
        win.length = 0;
        for(let dy = -r; dy <= r; dy++) for(let dx = -r; dx <= r; dx++){ const X = Math.min(W - 1, Math.max(0, xx + dx)), Y = Math.min(H - 1, Math.max(0, yy + dy)); win.push(g[Y * W + X]); }
        win.sort((a, b) => a - b); out[yy * W + xx] = win[win.length >> 1];
      }
      gray = out;
    }
    for(let i = 0; i < gray.length; i++){ px[i * 4] = px[i * 4 + 1] = px[i * 4 + 2] = gray[i]; px[i * 4 + 3] = 255; }
    bg.putImageData(d, 0, 0);
    const c = document.createElement('canvas'); c.width = PORTRAIT.w; c.height = PORTRAIT.h;
    const cg = c.getContext('2d'); cg.imageSmoothingQuality = 'high'; cg.drawImage(big, 0, 0, PORTRAIT.w, PORTRAIT.h);
    d = cg.getImageData(0, 0, PORTRAIT.w, PORTRAIT.h); px = d.data;
    let lo, hi;
    if(cut.levels){ [lo, hi] = cut.levels; }
    else {   // stretch, clipping 0.5% of the darkest and 1% of the lightest
      const hist = new Array(256).fill(0), n = px.length / 4;
      for(let i = 0; i < px.length; i += 4) hist[px[i]]++;
      let acc = 0; lo = 0; while(lo < 255 && (acc += hist[lo]) <= n * 0.005) lo++;
      acc = 0; hi = 255; while(hi > 0 && (acc += hist[hi]) <= n * 0.01) hi--;
    }
    const span = Math.max(1, hi - lo);
    for(let i = 0; i < px.length; i += 4){ const v = px[i] < lo ? 0 : px[i] > hi ? 255 : (px[i] - lo) / span * 255; px[i] = px[i + 1] = px[i + 2] = v; }
    cg.putImageData(d, 0, 0);
    return { canvas:c, w:PORTRAIT.w, h:PORTRAIT.h, ox:x, oy:y };
  }
  /* Which picture heads each pop-up, as chosen in cut-editor.html: { pics:{ caption: id or path, '' for none }, saved }. */
  const POPUP_KEY = 'typeHigh.popupPics.v1';
  function loadPopupPics(){ try { return JSON.parse(localStorage.getItem(POPUP_KEY) || '{}'); } catch(e){ return {}; } }
  window.TYPE_HIGH_CUTTER = { headScale, HEAD_FACE, cutPiece, cropPortrait, PORTRAIT, placeCuts, withEdits, loadEdits, EDITS_KEY, GROUND, loadPopupPics, POPUP_KEY };
})();
