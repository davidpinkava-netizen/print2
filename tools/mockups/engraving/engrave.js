// MOCK-UP: an engraver's finish on the game's own panels. window.engraveLook({stipple, hatch, edge, cards})
(function(){
  const L = window.TYPE_HIGH.PAPERLOOK, img = new Image(); img.src = L.fine;
  const rnd = (s => () => (s = (s * 9301 + 49297) % 233280) / 233280)(7);
  function noise(W, H, size){ const gw = Math.ceil(W / size) + 2, gh = Math.ceil(H / size) + 2, g = new Float32Array(gw * gh).map(() => rnd() * 2 - 1), o = new Float32Array(W * H);
    for(let y = 0; y < H; y++){ const fy = y / size, y0 = fy | 0, ty = fy - y0, sy = ty * ty * (3 - 2 * ty);
      for(let x = 0; x < W; x++){ const fx = x / size, x0 = fx | 0, tx = fx - x0, sx = tx * tx * (3 - 2 * tx), i = y0 * gw + x0;
        const a = g[i] + (g[i + 1] - g[i]) * sx, b = g[i + gw] + (g[i + gw + 1] - g[i + gw]) * sx; o[y * W + x] = a + (b - a) * sy; } } return o; }
  function dither(t, W, H){ const on = new Uint8Array(W * H); for(let y = 0; y < H; y++) for(let x = 0; x < W; x++){ const i = y * W + x, v = t[i], o = v > .5 ? 1 : 0, e = v - o; on[i] = o;
      if(x + 1 < W) t[i + 1] += e * 7 / 16; if(y + 1 < H){ if(x) t[i + W - 1] += e * 3 / 16; t[i + W] += e * 5 / 16; if(x + 1 < W) t[i + W + 1] += e / 16; } } return on; }
  function stains(W, H){ const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); x.fillStyle = '#fff'; x.fillRect(0, 0, W, H);
    // the leaf laid as tiles, turned now and then, so a wide panel isn't one stretched leaf
    const tw = Math.max(W, H) * .6; for(let yy = 0; yy < H; yy += tw * .75) for(let xx = 0; xx < W; xx += tw * .66) x.drawImage(img, xx, yy, tw * .66, tw * .75);
    const d = x.getImageData(0, 0, W, H).data, o = new Float32Array(W * H); for(let i = 0; i < o.length; i++) o[i] = 1 - d[i * 4] / 255; return o; }
  function engrave(el, o){
    el.querySelectorAll(':scope > canvas.eng').forEach(c => c.remove());
    // boxes inside painted plain paper colour let the paper's texture through (buttons and cards keep their own)
    const pap = getComputedStyle(el).backgroundColor;
    el.querySelectorAll('*').forEach(e => { if(e.closest('button, .press-btn, .offer, .supplier, .broadside')) return; if(getComputedStyle(e).backgroundColor === pap) e.style.backgroundColor = 'transparent'; });
    const r = el.getBoundingClientRect(), cw = el.offsetWidth, ch = el.offsetHeight, k = r.width / cw * Math.min(2, devicePixelRatio || 1);
    const W = Math.round(r.width * Math.min(2, devicePixelRatio || 1)), H = Math.round(r.height * Math.min(2, devicePixelRatio || 1));
    const st = stains(W, H), nz = noise(W, H, 30 * k), tone = new Float32Array(W * H), on = new Uint8Array(W * H);
    const inset = (o.inset || 0) * k, reach = (o.edge || 90) * k, P = (o.period || 4.5) * k;
    // an engraver cuts round the lettering: every word, button, picture and rule inside stays clear, with a little margin
    const clear = new Uint8Array(W * H), sc = W / r.width, pad = 4 * k;
    el.querySelectorAll('*').forEach(e => { if(e.tagName === 'CANVAS' || !e.offsetParent && e.tagName !== 'svg') return;
      const own = [...e.childNodes].some(n => n.nodeType === 3 && n.textContent.trim()) || /^(BUTTON|IMG|svg|INPUT|SELECT|HR)$/i.test(e.tagName) || e.matches('.offer, .supplier, .broadside, .pick, .meter, [class*="rule"]');
      if(!own) return; let q = e.getBoundingClientRect(); if(!q.width || !q.height) return;
      // a picture clears only where it shows (its box can be wider than the picture, with object-fit: contain)
      if(e.tagName === 'IMG' && e.naturalWidth){ const ar = e.naturalWidth / e.naturalHeight, bw = Math.min(q.width, q.height * ar), bh = bw / ar;
        q = { left:q.left + (q.width - bw) / 2, right:q.left + (q.width + bw) / 2, top:q.top + (q.height - bh) / 2, bottom:q.top + (q.height + bh) / 2 }; }
      const x0 = Math.max(0, Math.floor((q.left - r.left) * sc - pad)), x1 = Math.min(W, Math.ceil((q.right - r.left) * sc + pad)), y0 = Math.max(0, Math.floor((q.top - r.top) * sc - pad)), y1 = Math.min(H, Math.ceil((q.bottom - r.top) * sc + pad));
      for(let y = y0; y < y1; y++) clear.fill(1, y * W + x0, y * W + x1); });
    for(let y = 0; y < H; y++) for(let x = 0; x < W; x++){ const i = y * W + x;
      const dist = Math.max(0, Math.min(x, y, W - 1 - x, H - 1 - y) - inset), e = dist < 0 ? 0 : Math.max(0, 1 - dist / reach);
      if(o.hatch){ const d = o.hatch * (Math.pow(e, 1.7) * .55 + .1 * st[i] * e + .05 * Math.max(0, nz[i]) * e);
        const a = ((x + y) / P) % 1, b = ((x - y + 1e5) / P) % 1;
        if(!clear[i] && Math.min(x, y, W - 1 - x, H - 1 - y) >= inset && (a < d || b < d - .28)) on[i] = 1; }
      if(o.stipple) tone[i] = o.stipple * (Math.pow(st[i], .8) * .3 + .015) ; }
    if(o.stipple){ const dt = dither(tone, W, H); for(let i = 0; i < on.length; i++) if(dt[i]) on[i] = 1; }
    const c = document.createElement('canvas'); c.width = W; c.height = H; c.className = 'eng';
    Object.assign(c.style, { position:'absolute', left:-(parseFloat(getComputedStyle(el).borderLeftWidth) || 0) + 'px', top:-(parseFloat(getComputedStyle(el).borderTopWidth) || 0) + 'px', width:r.width / (r.width / cw) + 'px', height:r.height / (r.height / ch) + 'px', zIndex:-1, pointerEvents:'none', imageRendering:'pixelated' });
    const ink = getComputedStyle(document.documentElement).getPropertyValue('--ink').trim(), n = parseInt(ink.slice(1), 16), x = c.getContext('2d'), im = x.createImageData(W, H);
    for(let i = 0; i < on.length; i++) if(on[i]){ im.data[i * 4] = n >> 16; im.data[i * 4 + 1] = n >> 8 & 255; im.data[i * 4 + 2] = n & 255; im.data[i * 4 + 3] = 255; }
    x.putImageData(im, 0, 0); el.style.isolation = 'isolate'; if(getComputedStyle(el).position === 'static') el.style.position = 'relative'; el.prepend(c);
  }
  window.engraveLook = o => { const go = () => { document.querySelectorAll('canvas.eng').forEach(c => c.remove()); if(!o) return;
      engrave(document.getElementById('sheet'), Object.assign({ inset:18 }, o));
      document.querySelectorAll('dialog.news[open]').forEach(d => engrave(d, Object.assign({ inset:14 }, o)));
      if(o.cards) document.querySelectorAll('#scene-counter .offer, .supplier').forEach(c => c.offsetParent && engrave(c, { hatch:o.hatch * .8, edge:16, period:o.period, inset:2 })); };
    if(img.complete) go(); else img.onload = go; };
})();
