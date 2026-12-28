// What the web game itself makes of many designs, for tests/box.gd to check this game against. The web game's file is only read:
// the page is opened with a window into its own functions. NODE_PATH=$(npm root -g) node godot/tests/web_designs.js
const { chromium } = require('playwright'), fs = require('fs'), path = require('path'), root = path.join(__dirname, '..', '..');
(async () => {
  const b = await chromium.launch(), g = await b.newPage(); const errs = []; g.on('pageerror', e => errs.push(String(e)));
  const at = 'http://print.test/';
  await g.route('**/*', r => { const u = new URL(r.request().url()); if(u.host !== 'print.test') return r.abort();
    const f = path.join(root, decodeURIComponent(u.pathname)); if(!fs.existsSync(f)) return r.fulfill({ status:404, body:'' });
    if(!u.pathname.endsWith('prototype2.html')) return r.fulfill({ path:f });
    const s = fs.readFileSync(f, 'utf8'), i = s.indexOf("  if(/[?&]debug\\b/.test(location.search)) window.__typeHigh = ");
    if(i < 0) throw Error('no way in');
    r.fulfill({ contentType:'text/html', body:s.slice(0, i) + 'window.__port = { get G(){ return G; }, set choice(c){ choice = c; }, get choice(){ return choice; }, set selected(x){ selected = x; }, COMMISSIONS, PARTS, partsIn, pieceFor, headFits, defaultPic, tidyItems, geometry, current, settleJob, stockIn, isScene, owns, figX, picW, payOf, orderCost, offerCost, BODY_OF, wearHead };\n' + s.slice(i) }); });
  await g.goto(at + 'prototype2.html'); await g.waitForFunction(() => window.__port && window.__port.G);
  const out = await g.evaluate(() => {
    const W = window.__port, G = W.G; let seed = 7; const rnd = () => { seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648; }, any = a => a[Math.floor(rnd() * a.length)];
    const asks = W.COMMISSIONS.filter(t => t.ask), res = { designs:[], tries:{}, stock:{}, costs:{} };
    for(const id in W.PARTS) if(W.PARTS[id].art !== '' && !W.PARTS[id].retired) res.costs[id] = W.PARTS[id].cost;
    const reset = () => { G.day = 20; G.goodwill = Object.fromEntries(Object.keys(G.goodwill).map(k => [k, 5])); G.gone = []; G.purse = 500; G.heat = 10; G.rep = 25; G.lastHot = -99; G.over = null; G.ledger = []; G.lastBorder = ''; G.lastInner = ''; };
    const mine = G.parts.slice();
    for(const t of asks){ const p = W.defaultPic(t); if(!W.isScene(t)) p.scene = 'noscene'; W.tidyItems(p); W.wearHead(p); res.tries[t.id] = p; }
    G.parts = Object.keys(W.PARTS);   // everything in the box, so that nothing is refused
    for(let n = 0; n < 260; n++){
      reset(); const t = asks[n % asks.length], fits = sl => W.partsIn(sl).filter(id => W.pieceFor(t, id)), good = sl => { const a = fits(sl), h = a.filter(id => W.PARTS[id].tags.some(x => t.ask.includes(x))); return h.length && rnd() < .6 ? any(h) : any(a); };
      const pic = { base:good('base'), scene:W.isScene(t) ? good('scene') : 'noscene', decor:rnd() < .4 ? any(fits('decor')) : 'nodecor', layout:any(['centre', 'left', 'right']) };
      const nat = W.PARTS[pic.base].natural; pic.head = nat && rnd() < .6 ? nat : any(W.partsIn('head').filter(id => W.headFits(pic.base, id)));
      ['side1', 'side2', 'side3', 'side4', 'decor2'].forEach(k => { if(rnd() < .45) pic[k] = k === 'decor2' ? any(fits('decor')) : good(rnd() < .5 ? 'held' : 'feet'); if(pic[k] && W.PARTS[pic[k]].art === '') delete pic[k]; });
      for(const k of ['side2', 'side3', 'side4']) if(['side1', 'side2', 'side3'].some(j => j < k && pic[j] && pic[j] === pic[k])) delete pic[k];
      if(pic.decor2 === pic.decor) delete pic.decor2;
      W.tidyItems(pic); const border = any(W.partsIn('border')), inner = rnd() < .5 ? '' : any(W.partsIn('border')), tier = Math.floor(rnd() * t.texts.length);
      G.orders = [{ uid:999, t, due:30 }]; W.selected = 999; W.choice = { tier, opt:0, pic:Object.assign({}, pic), border, inner, box:'base' };
      const cur = W.current(), o = cur.opt, geo = W.geometry(o.pic);
      const row = { id:t.id, tier:t.texts[tier].tier, pic:Object.assign({}, pic, { border, inner }), fit:o.fit, heat:o.heat, sell:o.sell, v:o.judge.v, missing:o.missing, near:o.near.map(x => x.by), w:W.picW(o.pic), items:geo.items, panel:geo.panel };
      const job = { t, text:cur.text, pic:o.pic, fresh:[], fit:o.fit, missing:o.missing, near:o.near, worn:[], heat:o.heat, sell:o.sell, judge:o.judge, seen:o.seen, by:'you', quality:'good', due:30, done:20 };
      const was = G.purse, gw = G.goodwill[t.from]; W.settleJob(job); row.paid = G.purse - was; row.goodwill = G.goodwill[t.from] - gw; res.designs.push(row);
    }
    reset(); G.parts = mine; G.brandtShown = [];
    for(const [day, ids] of [[2, ['devil-ballad']], [14, ['wf-sheet', 'n-seaman']], [26, asks.filter(W.isScene).slice(0, 2).map(t => t.id)]]){
      G.day = day; G.orders = ids.map((id, i) => ({ uid:i + 1, t:W.COMMISSIONS.find(t => t.id === id), due:36 }));
      res.stock[day] = { ids, has:Object.fromEntries(['base', 'head', 'held', 'feet', 'decor', 'scene', 'border'].map(s => [s, W.stockIn(s).sort()])) }; }
    return res; });
  if(errs.length) console.log(errs.slice(0, 3));
  const r = x => Array.isArray(x) ? x.map(r) : typeof x === 'number' ? Math.round(x * 1e4) / 1e4 : x && typeof x === 'object' ? Object.fromEntries(Object.entries(x).map(([k, v]) => [k, r(v)])) : x;
  fs.writeFileSync(path.join(__dirname, 'web_designs.json'), JSON.stringify(r(out)).replace(/'/g, '’').replace(/\},\{"id"/g, '},\n{"id"')); await b.close(); console.log(out.designs.length, 'designs');
})();
