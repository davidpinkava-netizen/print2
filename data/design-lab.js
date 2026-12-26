/* The design lab: open the game with ?lab (or design-lab.html).
 *
 * Try any figure, head, symbol, creature, decoration, background, layout and
 * border, on any job's sheet, drawn by the game's own code, so what you see is
 * what prints. Problems are listed under the picture (pieces that overlap the
 * figure or each other, a head on the wrong sort of body, a background on a job
 * that isn't a scene). The sweeps below draw whole families of combinations at
 * once, with the ones that have a problem outlined; click one to open it.
 * Everything counts as owned here, and nothing touches the game you're playing.
 */
(function(){
  let L = window.__lab, P = L.PARTS; const F = L.FIGURE;
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&':'&amp;', '<':'&lt;', '>':'&gt;', '"':'&quot;' })[c]);
  const ids = slot => L.partsIn(slot).filter(id => P[id].art !== '');
  const none = slot => L.partsIn(slot).find(id => P[id].art === '');
  const name = id => id && P[id] ? P[id].name : '—';
  const SIDE = ['side1', 'side2', 'side3', 'side4'], DEC = ['decor', 'decor2'];
  const figJobs = L.COMMISSIONS.filter(t => !t.book && L.isFigure(t));
  const allJobs = L.COMMISSIONS.filter(t => !t.book);

  // the state: a picture, and the job (for the sheet's words) and its text
  let job = figJobs[0], tier = 0, composing = false;
  let pic = { base:'woman', head:'coif', layout:F.layouts[0].id, scene:'noscene', border:'noborder', inner:'' };

  /* ---------- the page ---------- */
  const css = document.createElement('style');
  css.textContent = `
    body.lab-on > *:not(#lab):not(svg):not(script):not(style){ display:none !important; }
    body.lab-on{ padding:0; display:block; background:#c4c4c4; }
    #lab a{ color:var(--ink); }
    #lab{ max-width:1400px; margin:0 auto; padding:14px 16px 40px; color:var(--ink); font-family:"IM Fell English",serif; }
    #lab h1{ font-family:"IM Fell English SC",serif; font-weight:normal; font-size:1.5rem; margin:0 0 2px; }
    #lab .lab-head{ display:flex; justify-content:space-between; align-items:baseline; gap:12px; }
    #lab .lab-back{ cursor:pointer; font-size:1rem; font-family:"IM Fell English SC",serif; text-decoration:none; border:1px solid var(--ink); background:var(--ink); color:var(--paper); padding:5px 12px; }
    #lab .lab-back:hover{ background:var(--paper); color:var(--ink); }
    #lab .intro{ font-style:italic; margin:0 0 12px; max-width:70ch; }
    #lab .lab-top{ display:grid; grid-template-columns:300px 1fr 420px; gap:16px; align-items:start; }
    #lab fieldset{ border:1px solid #9a9a9a; margin:0 0 10px; padding:6px 8px 8px; background:var(--paper); }
    #lab legend{ font-family:"IM Fell English SC",serif; padding:0 4px; }
    #lab label{ display:grid; grid-template-columns:86px 1fr; gap:6px; align-items:center; font-size:.9rem; margin:3px 0; }
    #lab select{ font:inherit; font-size:.85rem; min-width:0; width:100%; }
    #lab button{ font:inherit; font-size:.85rem; background:var(--paper); border:1px solid var(--ink); padding:3px 8px; cursor:pointer; margin:2px 2px 2px 0; }
    #lab button.on{ background:var(--ink); color:var(--paper); }
    #lab .stage{ background:#fff; border:1px solid #9a9a9a; padding:8px; }
    #lab .stage svg{ width:100%; height:auto; max-height:460px; display:block; }
    #lab .stage .box{ fill:none; stroke:#7a7a7a; stroke-dasharray:4 3; stroke-width:1; vector-effect:non-scaling-stroke; }
    #lab .stage .box.bad{ stroke:#000; stroke-width:3; stroke-dasharray:none; }
    #lab .stage .ink{ fill:none; stroke:#7a7a7a; stroke-width:1; vector-effect:non-scaling-stroke; }
    #lab .problems{ margin:8px 0 0; padding:6px 8px; border:1px solid #9a9a9a; background:var(--paper); font-size:.9rem; }
    #lab .problems.ok{ font-style:italic; }
    #lab .problems.bad{ border:2px solid #000; }
    #lab .facts{ font-size:.85rem; margin:6px 0 0; }
    #lab .sheet-box{ position:relative; overflow:hidden; }
    #lab .sheet-box .broadside{ transform-origin:0 0; margin:0; }
    #lab textarea{ width:100%; font:12px monospace; height:70px; }
    #lab .sweeps{ margin-top:18px; }
    #lab .grid{ display:grid; grid-template-columns:repeat(auto-fill, minmax(170px, 1fr)); gap:8px; margin-top:8px; }
    #lab .cell{ box-shadow:none; transform:none; background:#fff; border:1px solid #9a9a9a; padding:4px; cursor:pointer; font-size:.75rem; line-height:1.2; text-align:left; display:flex; flex-direction:column; gap:3px; }
    #lab .cell > svg{ width:100%; height:120px; }
    #lab .cell.bad{ border:3px solid #000; }
    #lab .cell.bad b{ text-decoration:underline; }
    #lab .cell .why{ font-style:italic; }
    #lab .cell.lsheet .proof-holder{ position:relative; overflow:hidden; height:220px; }
    #lab .cell.lsheet .broadside{ transform-origin:0 0; margin:0; position:absolute; left:0; top:0; width:400px; max-width:none; }
    #lab .sum{ font-style:italic; margin:6px 0 0; }
    @media (max-width:1100px){ #lab .lab-top{ grid-template-columns:1fr; } }
  `;
  document.head.appendChild(css);
  let root = null;
  // open over the game (again, if it was opened before), and back to it
  function open(){
    document.body.classList.add('lab-on');
    root = document.getElementById('lab') || document.body.appendChild(Object.assign(document.createElement('div'), { id:'lab' }));
    render(); window.scrollTo(0, 0);
  }
  function close(){
    if(root) root.remove(); root = null;
    document.body.classList.remove('lab-on');
    if(L.close) L.close();
    if(/[?&]lab\b/.test(location.search)) history.replaceState(null, '', location.pathname);
  }
  window.__labOpen = () => { L = window.__lab; P = L.PARTS; open(); };

  const opt = (v, label, sel) => '<option value="' + esc(v) + '"' + (v === sel ? ' selected' : '') + '>' + esc(label) + '</option>';
  const select = (key, label, choices) => '<label>' + esc(label) + '<select data-k="' + key + '">' + choices + '</select></label>';
  const pieceOpts = (list, cur, noneLabel) => opt('', noneLabel || '— empty —', cur || '') + list.map(id => opt(id, name(id) + '  [' + id + ']', cur)).join('');

  function controls(){
    const sideList = ids('held').concat(ids('feet'));
    const heads = L.partsIn('head');
    return '<fieldset><legend>The job</legend>' +
        select('job', 'Job', allJobs.map(t => opt(t.id, (L.isFigure(t) ? '' : '[block] ') + (t.kind || '') + ': ' + (t.texts[0].headline || t.id), job.id)).join('')) +
        select('tier', 'Text', job.texts.map((x, i) => opt(String(i), L.TIER_NAMES[x.tier] + ': ' + x.headline, String(tier))).join('')) +
        '<p class="facts">' + (L.isFigure(job) ? 'Asks for: ' + esc(job.ask.join(', ')) + (L.isScene(job) ? ' · a scene: it takes a background' : '') : 'An emblem-block job: the picture below is only for trying pieces; its sheet shows the block.') + '</p></fieldset>' +
      '<fieldset><legend>The figure</legend>' +
        select('base', 'Figure', L.partsIn('base').map(id => opt(id, name(id) + '  [' + id + ']', pic.base)).join('')) +
        select('head', 'Head', heads.map(id => opt(id, (L.headFits(pic.base, id) ? '' : '✗ ') + name(id) + (P[pic.base].natural === id ? ' (its own)' : ''), pic.head)).join('')) +
        select('layout', 'Layout', L.LAYOUTS.map(l => opt(l.id, l.name, pic.layout)).join('')) +
        select('scene', 'Background', L.partsIn('scene').map(id => opt(id, P[id].art === '' ? '— none —' : name(id), pic.scene)).join('')) +
      '</fieldset>' +
      '<fieldset><legend>The boxes</legend>' +
        SIDE.map(k => select(k, k, pieceOpts(sideList, pic[k]))).join('') +
        DEC.map(k => select(k, k, pieceOpts(ids('decor'), pic[k]))).join('') +
        '<p class="facts">side1–side4 take a symbol or a creature (two high, two on the ground); decor and decor2 a decoration. With a background only ' + esc((F.sceneBoxes || []).join(', ')) + ' are used.</p>' +
      '</fieldset>' +
      '<fieldset><legend>Borders</legend>' +
        select('border', 'Sheet', L.partsIn('border').map(id => opt(id, name(id), pic.border)).join('')) +
        select('inner', 'Picture', opt('', '— none —', pic.inner || '') + L.partsIn('border').map(id => opt(id, name(id), pic.inner)).join('')) +
      '</fieldset>' +
      '<p><button data-act="random">Random</button><button data-act="fill">Fill every box</button><button data-act="empty">Empty the boxes</button>' +
        '<button data-act="composing" class="' + (composing ? 'on' : '') + '" title="Show the empty boxes as the composer does">Composing view</button></p>' +
      '<p><button data-act="copy">Copy this picture</button> <small>(paste it to Claude to report a problem)</small></p>' +
      '<textarea data-k="json" spellcheck="false" aria-label="This picture as text: paste one here and press Load">' + esc(JSON.stringify(clean(pic))) + '</textarea>' +
      '<p><button data-act="load">Load the picture above</button> <button type="button" data-act="back">Back to the game</button> · <a href="cut-editor.html">The block-cutter\'s bench</a></p>';
  }
  const clean = p => { const o = {}; Object.keys(p).forEach(k => { if(p[k] !== undefined && p[k] !== '' && k !== 'pos' && k !== 'auto') o[k] = p[k]; }); return o; };

  /* ---------- what's wrong with a picture ---------- */
  function problems(p, j){
    const out = [], notes = [], q = JSON.parse(JSON.stringify(p));
    L.tidyItems(q);
    const g = L.geometry(q), its = Object.entries(g.items);
    if(!L.isWhole(q) && q.head && !L.headFits(q.base, q.head)) out.push('the head doesn\'t go on this body (' + name(q.head) + ' on ' + name(q.base) + ')');
    const fx0 = g.panel + g.ink[0], fx1 = g.panel + g.ink[1];
    its.forEach(([k, a], i) => {
      if(a.x < fx1 - 0.5 && a.x + a.w > fx0 + 0.5) out.push(k + ' (' + name(q[k]) + ') overlaps the figure');
      if(a.x < -0.5 || a.x + a.w > g.w + 0.5 || a.y < -0.5 || a.y + a.h > 300.5) out.push(k + ' (' + name(q[k]) + ') runs off the picture');
      its.slice(i + 1).forEach(([k2, b]) => { if(a.x < b.x + b.w - 0.5 && b.x < a.x + a.w - 0.5 && a.y < b.y + b.h - 0.5 && b.y < a.y + a.h - 0.5) out.push(k + ' overlaps ' + k2 + ' (' + name(q[k]) + ', ' + name(q[k2]) + ')'); });
    });
    const sc = L.sceneOf(q);
    if(sc && j && L.isFigure(j) && !L.isScene(j)) out.push('a background on a job that isn\'t a scene: the game won\'t allow it');
    const moved = SIDE.concat(DEC).filter(k => p[k] && P[p[k]] && P[p[k]].art !== '' && !L.boxOn(k, p) && sc);
    if(moved.length) notes.push('With a background, ' + moved.join(', ') + ' are shut, as in the game: their pieces move to a free box or drop out.');
    return { list:out, notes, g, q };
  }

  /* ---------- drawing ---------- */
  function stageSvg(p){
    const { list, notes, g, q } = problems(p, job);
    let svg = L.picSvg(q, composing);
    if(composing){ const gc = L.geometry(q, true), fx = L.figX(q);
      const boxes = Object.entries(gc.boxes).map(([k, b]) => '<rect class="box" x="' + (fx + b[0]) + '" y="' + b[1] + '" width="' + b[2] + '" height="' + b[3] + '"><title>' + k + '</title></rect>').join('');
      svg = svg.replace(/<\/svg>$/, boxes + '<rect class="ink" x="' + (fx + gc.panel + gc.ink[0]) + '" y="0" width="' + (gc.ink[1] - gc.ink[0]) + '" height="300"><title>the figure\'s outline</title></rect></svg>');
    } else {
      const fx = L.figX(q), bad = new Set(list.map(s => s.split(' ')[0]));
      const boxes = Object.entries(g.items).map(([k, a]) => '<rect class="box' + (bad.has(k) ? ' bad' : '') + '" x="' + (fx + a.x) + '" y="' + a.y + '" width="' + a.w + '" height="' + a.h + '"><title>' + k + ': ' + esc(name(q[k])) + '</title></rect>').join('');
      svg = svg.replace(/<\/svg>$/, boxes + '</svg>');
    }
    return { svg, list, notes, q };
  }
  function sheetHtml(p, j, ti){
    const t = j, text = t.texts[Math.min(ti, t.texts.length - 1)];
    const { top, foot } = L.sheetParts(t, text);
    const sp = L.isFigure(t) ? p : { kind:'block', blockId:t.wants, border:p.border };
    const [vx, w] = L.picView(sp);
    return { html:'<figure class="broadside">' + top + '<svg viewBox="' + vx + ' 0 ' + w + ' 300" style="width:' + Math.round(Math.min(348, 230 * w / 300)) + 'px">' + L.picSvg(sp).replace(/^<svg[^>]*>|<\/svg>$/g, '') + '</svg>' + foot + '</figure>', sp };
  }
  function fitSheet(holder, maxW){
    const fig = holder.firstChild; if(!fig) return;
    const k = Math.min(1, (maxW || holder.clientWidth) / fig.offsetWidth);
    fig.style.transform = 'scale(' + k + ')'; holder.style.height = Math.ceil(fig.offsetHeight * k) + 'px';
  }
  function placeSheet(holder, p, j, ti){
    const { html, sp } = sheetHtml(p, j, ti);
    holder.innerHTML = html;
    const fig = holder.firstChild;
    L.setBorder(fig, p.border); if(L.isFigure(j)) L.setInner(fig.querySelector('svg'), p.inner);
    fitSheet(holder); setTimeout(() => fitSheet(holder), 150);
    return sp;
  }

  function render(){
    const st = stageSvg(pic);
    root.innerHTML = '<div class="lab-head"><h1>The Design Lab</h1><button type="button" class="lab-back" data-act="back">← Back to the game</button></div><p class="intro">Every figure, head, symbol, creature, decoration, background, layout and border, on any job\'s sheet, drawn by the game itself. Everything counts as yours here, and nothing here touches your game. Problems are listed under the picture; the sweeps below try whole families of combinations at once.</p>' +
      '<div class="lab-top"><div class="ctl">' + controls() + '</div>' +
      '<div><div class="stage">' + st.svg + '</div>' +
        '<div class="problems ' + (st.list.length ? 'bad' : 'ok') + '">' + (st.list.length ? '<b>Problems:</b><ul>' + st.list.map(s => '<li>' + esc(s) + '</li>').join('') + '</ul>' : 'No problems: nothing overlaps the figure or anything else.') + (st.notes.length ? '<p class="facts"><i>' + esc(st.notes.join(' ')) + '</i></p>' : '') + '</div>' +
        '<p class="facts">Printed width ' + Math.round(L.picView(st.q)[1]) + ' (height 300). Boxes in use: ' + esc(L.itemKeys(st.q).map(k => k + ' ' + name(st.q[k])).join(' · ') || 'none') + '.</p></div>' +
      '<div><div class="sheet-box" id="lab-sheet"></div></div></div>' +
      '<div class="sweeps"><fieldset><legend>Sweeps: try many at once</legend>' +
        '<button data-sweep="heads">Every figure with every head that fits</button>' +
        '<button data-sweep="allheads">Every figure with every head</button>' +
        '<button data-sweep="side">Every symbol and creature in every box</button>' +
        '<button data-sweep="decor">Every decoration in both boxes</button>' +
        '<button data-sweep="scene">Every background</button>' +
        '<button data-sweep="layouts">Every layout, every figure</button>' +
        '<button data-sweep="borders">Every border, on the sheet and round the picture</button>' +
        '<button data-sweep="random">200 random pictures</button>' +
        '<label style="display:inline-flex;grid-template-columns:none;margin-left:10px"><input type="checkbox" id="lab-bad"> only those with problems</label>' +
        '<p class="sum" id="lab-sum">The sweeps use what\'s set above for everything they don\'t vary.</p>' +
        '<div class="grid" id="lab-grid"></div></fieldset></div>';
    placeSheet(document.getElementById('lab-sheet'), pic, job, tier);
    wire();
  }

  /* ---------- the controls ---------- */
  const rnd = a => a[Math.floor(Math.random() * a.length)];
  function randomPic(base){
    const b = base || rnd(L.partsIn('base')), heads = L.partsIn('head').filter(h => L.headFits(b, h));
    const sideList = ids('held').concat(ids('feet')), p = { base:b, head:P[b].natural && Math.random() < 0.5 ? P[b].natural : rnd(heads), layout:rnd(L.LAYOUTS).id,
      scene:L.isScene(job) && Math.random() < 0.6 ? rnd(ids('scene')) : 'noscene', border:pic.border, inner:pic.inner };
    SIDE.forEach(k => { if(Math.random() < 0.65) p[k] = rnd(sideList); });
    DEC.forEach(k => { if(Math.random() < 0.5) p[k] = rnd(ids('decor')); });
    return p;
  }
  function wire(){
    root.querySelectorAll('select[data-k]').forEach(s => s.addEventListener('change', () => {
      const k = s.dataset.k, v = s.value;
      if(k === 'job'){ job = allJobs.find(t => t.id === v); tier = 0; if(L.isFigure(job) && !L.isScene(job)) pic.scene = 'noscene'; }
      else if(k === 'tier') tier = +v;
      else if(k === 'base'){ pic.base = v; if(P[v].natural) pic.head = P[v].natural; else if(!L.headFits(v, pic.head)) pic.head = L.partsIn('head').find(h => L.headFits(v, h)); }
      else pic[k] = v || undefined;
      render();
    }));
    root.querySelectorAll('[data-act]').forEach(b => b.addEventListener('click', () => {
      const a = b.dataset.act;
      if(a === 'back'){ close(); return; }
      if(a === 'random') pic = randomPic();
      if(a === 'fill'){ const sl = ids('held').concat(ids('feet')); SIDE.forEach((k, i) => pic[k] = sl[(i * 7 + 3) % sl.length]); DEC.forEach((k, i) => pic[k] = ids('decor')[i % ids('decor').length]); }
      if(a === 'empty') SIDE.concat(DEC).forEach(k => delete pic[k]);
      if(a === 'composing') composing = !composing;
      if(a === 'copy'){ const t = JSON.stringify(clean(pic)); (navigator.clipboard ? navigator.clipboard.writeText(t) : Promise.reject()).then(() => { b.textContent = 'Copied'; }, () => { root.querySelector('textarea').select(); b.textContent = 'Select and copy the text below'; }); return; }
      if(a === 'load'){ try { const o = JSON.parse(root.querySelector('textarea').value); if(!o.base || !P[o.base]) throw 0; pic = Object.assign({ layout:F.layouts[0].id, scene:'noscene', border:'noborder' }, o); } catch(e){ alert('That isn\'t a picture this lab can read.'); return; } }
      render();
    }));
    root.querySelectorAll('[data-sweep]').forEach(b => b.addEventListener('click', () => sweep(b.dataset.sweep)));
  }

  /* ---------- sweeps ---------- */
  function sweep(kind){
    const base = JSON.parse(JSON.stringify(pic)), list = [];
    const add = (p, label, sheet) => list.push({ p, label, sheet });
    const sideList = ids('held').concat(ids('feet'));
    if(kind === 'heads' || kind === 'allheads') L.partsIn('base').forEach(b => {
      if(L.isWhole({ base:b })) return add(Object.assign({}, base, { base:b }), name(b) + ' (cut whole, no head)');
      L.partsIn('head').filter(h => kind === 'allheads' || L.headFits(b, h)).forEach(h => add(Object.assign({}, base, { base:b, head:h }), name(b) + ' + ' + name(h)));
    });
    if(kind === 'side') SIDE.forEach(k => sideList.forEach(id => { const p = Object.assign({}, base); SIDE.forEach(x => delete p[x]); p[k] = id; add(p, k + ': ' + name(id)); }));
    if(kind === 'decor') DEC.forEach(k => ids('decor').forEach(id => { const p = Object.assign({}, base); DEC.forEach(x => delete p[x]); p[k] = id; add(p, k + ': ' + name(id)); }));
    if(kind === 'scene') ids('scene').forEach(id => add(Object.assign({}, base, { scene:id }), name(id)));
    if(kind === 'layouts') L.partsIn('base').forEach(b => L.LAYOUTS.forEach(l => add(Object.assign({}, base, { base:b, head:P[b].natural || base.head, layout:l.id }), name(b) + ' · ' + l.name)));
    if(kind === 'borders'){ L.partsIn('border').forEach(id => add(Object.assign({}, base, { border:id, inner:'' }), 'Sheet: ' + name(id), true));
      L.partsIn('border').forEach(id => add(Object.assign({}, base, { border:'noborder', inner:id }), 'Round the picture: ' + name(id), true)); }
    if(kind === 'random') for(let i = 0; i < 200; i++){ const p = randomPic(); add(p, name(p.base) + ' + ' + name(p.head)); }
    const onlyBad = document.getElementById('lab-bad').checked;
    const rows = list.map(x => Object.assign(x, { pr:problems(x.p, job).list })).filter(x => !onlyBad || x.pr.length);
    const grid = document.getElementById('lab-grid'), nBad = list.filter(x => x.pr.length).length;
    document.getElementById('lab-sum').textContent = list.length + ' tried, ' + (nBad ? nBad + ' with problems (outlined in black)' : 'none with problems') + (onlyBad ? '; showing only those.' : '. Click one to open it above.');
    const MAX = 300;
    grid.innerHTML = rows.slice(0, MAX).map((x, i) => '<button type="button" class="cell' + (x.pr.length ? ' bad' : '') + (x.sheet ? ' lsheet' : '') + '" data-i="' + i + '" title="' + esc(x.pr.join('; ')) + '">' +
      (x.sheet ? '<div class="proof-holder"></div>' : L.picSvg(JSON.parse(JSON.stringify(x.p)))) +
      '<b>' + esc(x.label) + '</b>' + (x.pr.length ? '<span class="why">' + esc(x.pr[0]) + (x.pr.length > 1 ? ' (+' + (x.pr.length - 1) + ')' : '') + '</span>' : '') + '</button>').join('') +
      (rows.length > MAX ? '<p class="sum">… and ' + (rows.length - MAX) + ' more: tick "only those with problems" to see the ones that matter.</p>' : '');
    grid.querySelectorAll('.cell.lsheet .proof-holder').forEach(h => { const x = rows[+h.parentNode.dataset.i]; placeSheet(h, x.p, job, tier); setTimeout(() => fitSheet(h), 200); });
    grid.querySelectorAll('.cell').forEach(c => c.addEventListener('click', () => { pic = JSON.parse(JSON.stringify(rows[+c.dataset.i].p)); const g = grid.innerHTML, s = document.getElementById('lab-sum').textContent; render(); document.getElementById('lab-grid').innerHTML = g; document.getElementById('lab-sum').textContent = s; rewireGrid(rows); window.scrollTo({ top:0, behavior:'smooth' }); }));
  }
  function rewireGrid(rows){
    const grid = document.getElementById('lab-grid');
    grid.querySelectorAll('.cell.lsheet .proof-holder').forEach(h => { const x = rows[+h.parentNode.dataset.i]; placeSheet(h, x.p, job, tier); });
    grid.querySelectorAll('.cell').forEach(c => c.addEventListener('click', () => { pic = JSON.parse(JSON.stringify(rows[+c.dataset.i].p)); const g = grid.innerHTML, s = document.getElementById('lab-sum').textContent; render(); document.getElementById('lab-grid').innerHTML = g; document.getElementById('lab-sum').textContent = s; rewireGrid(rows); window.scrollTo({ top:0, behavior:'smooth' }); }));
  }

  open();
})();
