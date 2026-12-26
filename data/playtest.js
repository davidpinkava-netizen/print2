/* Type High: the playtest kit.
 *
 * Always on: your own wording for the game's texts (changed while playtesting)
 * is laid over the page, as your edited woodcuts are.
 *
 * With ?playtest or #playtest in the address, or after clicking the masthead five
 * times quickly, or typing the word "playtest" (the same again puts the kit away), a panel opens on the
 * right with:
 *   Texts      click any text in the game and retype it; the list of changes
 *   State      jump days, set money, paper, ink, sensation, name; own every piece
 *   Events     fire any story, fortune, consequence or commission
 *   Notes      note a problem, with the game's state kept beside it
 *   Check      run the self-check
 *   Tools      the source pictures, the woodcut editor, the design lab
 *
 * Text changes and notes are kept in this browser and with the artifact
 * (collections textEdits and bugNotes). tools/apply-texts.js writes the text
 * changes into the game's own files. */
(function(){
  "use strict";
  const TEXT_KEY = 'typeHigh.textEdits.v1', NOTE_KEY = 'typeHigh.bugNotes.v1', ON_KEY = 'typeHigh.playtest';
  const errors = [];
  const BASE_PICS = Object.assign({}, (window.TYPE_HIGH || {}).PICTURES);   // the game's own pop-up pictures, before your choices
  window.addEventListener('error', e => errors.push({ when:new Date().toISOString(), msg:String(e.message), where:(e.filename || '').split('/').pop() + ':' + e.lineno }));
  window.addEventListener('unhandledrejection', e => errors.push({ when:new Date().toISOString(), msg:'Promise: ' + String(e.reason && e.reason.message || e.reason), where:'' }));

  const readJSON = k => { try { return JSON.parse(localStorage.getItem(k) || '{}'); } catch(e){ return {}; } };
  const writeJSON = (k, v) => { try { localStorage.setItem(k, JSON.stringify(v)); } catch(e){} };
  const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&':'&amp;', '<':'&lt;', '>':'&gt;', '"':'&quot;', "'":'&#39;' })[c]);
  const keyOf = s => { let h = 5381; for(let i = 0; i < s.length; i++) h = (h * 33 + s.charCodeAt(i)) >>> 0; return 't' + h.toString(36) + s.length.toString(36); };

  let dbP = null;
  function shared(){
    if(!dbP) dbP = (async () => {
      if(!(window.claude && typeof window.claude.use === 'function')) return null;
      try { return await Promise.race([window.claude.use('db'), new Promise(r => setTimeout(() => r(null), 15000))]); } catch(e){ return null; }
    })();
    return dbP;
  }

  /* ================= your wording, laid over the page ================= */
  let texts = readJSON(TEXT_KEY);          // key → { from, to, where, saved }
  let rules = [];                          // [from, to], longest first
  const original = new WeakMap();          // text node → its text as the game wrote it
  function compile(){ rules = Object.values(texts).filter(t => t.from && t.from !== t.to).map(t => [t.from, t.to]).sort((a, b) => b[0].length - a[0].length); }
  function fix(node){
    const v = node.nodeValue; if(!v || !v.trim() || !rules.length) return;
    let out = v;
    for(const [f, t] of rules){
      if(out === f){ out = t; break; }
      if(f.length >= 12 && out.includes(f)) out = out.split(f).join(t);
    }
    if(out !== v){ if(!original.has(node)) original.set(node, v); node.nodeValue = out; }
  }
  function inPanel(n){ const e = n.nodeType === 1 ? n : n.parentElement; return !!(e && e.closest && e.closest('#pt-panel, #pt-edit, script, style, textarea')); }
  function sweep(root){
    if(!root || inPanel(root)) return;
    if(root.nodeType === 3){ fix(root); return; }
    const w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, { acceptNode:n => inPanel(n) ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT });
    for(let n = w.nextNode(); n; n = w.nextNode()) fix(n);
  }
  let busy = false;
  const mo = new MutationObserver(list => {
    if(busy || !rules.length) return;
    busy = true;
    try {
      for(const m of list){
        if(m.type === 'characterData') fix(m.target);
        else m.addedNodes.forEach(sweep);
      }
    } finally { busy = false; }
  });
  function startOverlay(){
    compile();
    mo.observe(document.body, { childList:true, subtree:true, characterData:true });
    busy = true; sweep(document.body); busy = false;
  }
  function reapply(){ compile(); busy = true; sweep(document.body); busy = false; }
  if(document.body) startOverlay(); else document.addEventListener('DOMContentLoaded', startOverlay);

  // changes kept with the artifact, from other browsers: newer ones win
  (async () => {
    const db = await shared(); if(!db) return;
    try {
      const snap = await db.collection('textEdits').get();
      let n = 0;
      snap.docs.forEach(d => {
        const v = d.data(); if(!v || !v.from) return;
        if(texts[d.id] && texts[d.id].saved >= v.saved) return;
        texts[d.id] = { from:v.from, to:v.to, where:v.where || '', saved:v.saved }; n++;
      });
      // a change no longer kept with the artifact has been written into the game by Claude: drop this browser's copy too
      const there = new Set(snap.docs.map(d => d.id));
      Object.keys(texts).forEach(k => { if(!there.has(k) && Date.now() - (texts[k].saved || 0) > 120000){ delete texts[k]; n++; } });
      if(n){ writeJSON(TEXT_KEY, texts); reapply(); if(panel) renderTexts(); }
    } catch(e){}
  })();

  async function saveText(from, to, where){
    const k = keyOf(from), saved = Date.now();
    if(from === to){ delete texts[k]; }
    else texts[k] = { from, to, where, saved };
    writeJSON(TEXT_KEY, texts); reapply();
    const db = await shared(); if(!db) return false;
    try {
      if(from === to) await db.doc('textEdits/' + k).delete();
      else await db.doc('textEdits/' + k).set({ from, to, where, saved });
      return true;
    } catch(e){ return false; }
  }
  // put a change back: the original wording returns wherever it was laid over
  async function undoText(k){
    const t = texts[k]; if(!t) return;
    delete texts[k]; writeJSON(TEXT_KEY, texts);
    const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    busy = true;
    for(let n = w.nextNode(); n; n = w.nextNode()) if(original.has(n) && n.nodeValue.includes(t.to)){ n.nodeValue = original.get(n); original.delete(n); }
    busy = false;
    reapply();
    const db = await shared(); if(db){ try { await db.doc('textEdits/' + k).delete(); } catch(e){} }
  }

  /* ================= is the kit out? ================= */
  const asked = /[?&#]playtest\b/.test(location.search + location.hash);
  let on = asked || localStorage.getItem(ON_KEY) === '1';
  if(asked) try { localStorage.setItem(ON_KEY, '1'); } catch(e){}
  if(on) document.documentElement.classList.add('playtest');
  const toggle = () => { on = !on; try { localStorage.setItem(ON_KEY, on ? '1' : '0'); } catch(e){} location.reload(); };
  // or click the masthead five times running (within three seconds)
  let taps = [];
  document.addEventListener('click', e => {
    if(!e.target.closest || !e.target.closest('.masthead')) return;
    const now = Date.now(); taps = taps.filter(x => now - x < 3000).concat(now);
    if(taps.length >= 5){ taps = []; toggle(); }
  }, true);
  let typed = '';
  document.addEventListener('keydown', e => {
    if(e.target && /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName)) return;
    if(e.key.length !== 1) return;
    typed = (typed + e.key.toLowerCase()).slice(-8);
    if(typed === 'playtest'){ typed = ''; toggle(); }
  });

  let H = null, panel = null, tab = 'texts', editing = false;
  /* An unlocked pop-up is placed by hand in the space left of the panel (none of it under the
   * panel), in the page's own units when the game has scaled the page to the window. */
  function placeDialogs(){
    const body = document.body; if(!body) return;
    const pw = panel ? panel.getBoundingClientRect().width : 0, A = innerWidth - pw;
    const scaled = getComputedStyle(body).transform !== 'none';
    const r = body.getBoundingClientRect(), s = scaled ? r.width / body.offsetWidth : 1;
    const ox = scaled ? r.left : 0, oy = scaled ? r.top : 0, W = scaled ? body.offsetWidth : innerWidth, Hh = scaled ? body.offsetHeight : innerHeight;
    document.querySelectorAll('dialog.pt-modal[open]').forEach(d => {
      d.style.left = (-ox / s) + 'px'; d.style.right = (W - (A - ox) / s) + 'px';
      d.style.top = (-oy / s) + 'px'; d.style.bottom = (Hh - (innerHeight - oy) / s) + 'px';
      d.style.width = Math.max(240, A / s - 32) + 'px';
      d.style.maxHeight = (innerHeight / s - 40) + 'px';
    });
  }

  /* A pop-up opened the usual way shuts off the rest of the page, the panel with it. While the
   * kit is out, pop-ups open without that lock, over a backdrop drawn the same way. */
  if(on){
    const showModal = HTMLDialogElement.prototype.showModal;
    HTMLDialogElement.prototype.showModal = function(){
      if(this.closest('#pt-panel, #pt-edit')) return showModal.call(this);
      this.classList.add('pt-modal'); this.show(); placeDialogs();
    };
    addEventListener('resize', () => placeDialogs());
    const st = document.createElement('style');
    st.textContent = 'dialog.pt-modal[open]{position:fixed;inset:0;margin:auto;z-index:2147482001}' +
      '#pt-backdrop{display:none;position:fixed;inset:-50vmax;background:var(--ink,#000);z-index:2147482000}' +
      'body:has(dialog.pt-modal[open]) #pt-backdrop{display:block}';
    document.head.appendChild(st);
    const bd = () => { if(!document.getElementById('pt-backdrop')){ const d = document.createElement('div'); d.id = 'pt-backdrop'; document.body.appendChild(d); } };
    if(document.body) bd(); else document.addEventListener('DOMContentLoaded', bd);
  }

  /* ================= the panel ================= */
  const CSS = `
  html.playtest{--pt-w:min(340px,48vw)}
  html.pt-shut{--pt-w:30px}
  /* inside the page, which the game already scales to the window: no second scale of their own */
  html.stage dialog.pt-modal[open]{transform:none}
  #pt-banner{position:fixed;top:0;left:0;right:var(--pt-w);z-index:2147483003;background:var(--ink,#000);color:var(--paper,#fff);font:15px "IM Fell English",Georgia,serif;
    padding:6px 12px;display:flex;align-items:center;gap:12px;justify-content:center}
  #pt-banner button{border:1px solid var(--paper,#fff);background:var(--paper,#fff);color:var(--ink,#000);font:14px "IM Fell English",Georgia,serif;padding:2px 10px;cursor:pointer}
  #pt-panel{position:fixed;inset:0 0 0 auto;margin:0;padding:0;width:var(--pt-w);line-height:1.35;text-transform:none;letter-spacing:normal;z-index:2147483000;background:var(--paper,#fff);color:var(--ink,#000);
    border-left:3px solid var(--ink,#000);font:14px/1.35 "IM Fell English",Georgia,serif;display:flex;flex-direction:column;
    transform:translateX(calc(100% - 30px));transition:transform .2s}
  #pt-panel.open{transform:none}
  #pt-panel .pt-handle{position:absolute;left:0;top:0;bottom:0;width:30px;border:0;border-right:1px solid var(--ink,#000);background:var(--paper,#fff);color:var(--ink,#000);
    cursor:pointer;font:13px "IM Fell English SC",Georgia,serif;writing-mode:vertical-rl;letter-spacing:.12em;padding:0}
  #pt-panel .pt-body{margin-left:30px;display:flex;flex-direction:column;height:100%;min-height:0}
  #pt-panel nav{display:flex;flex-wrap:wrap;border-bottom:2px solid var(--ink,#000)}
  #pt-panel nav button{flex:1 0 auto;border:0;border-right:1px solid var(--ink,#000);background:none;color:inherit;padding:6px 2px;cursor:pointer;font:12px "IM Fell English SC",Georgia,serif}
  #pt-panel nav button.on{background:var(--ink,#000);color:var(--paper,#fff)}
  #pt-panel .pt-page{overflow:auto;padding:10px;flex:1;min-height:0}
  #pt-panel h3{font:15px "IM Fell English SC",Georgia,serif;margin:12px 0 4px;border-bottom:1px solid var(--ink,#000)}
  #pt-panel h3:first-child{margin-top:0}
  #pt-panel button.pt,#pt-edit button{border:1px solid var(--ink,#000);background:var(--paper,#fff);color:var(--ink,#000);padding:3px 8px;cursor:pointer;font:13px "IM Fell English",Georgia,serif;margin:2px 2px 2px 0}
  #pt-panel button.pt.on{background:var(--ink,#000);color:var(--paper,#fff)}
  #pt-panel button.pt:disabled{opacity:.4;cursor:default}
  #pt-panel input,#pt-panel select,#pt-panel textarea,#pt-edit textarea{font:13px "IM Fell English",Georgia,serif;border:1px solid var(--ink,#000);background:var(--paper,#fff);color:var(--ink,#000);padding:2px 4px;box-sizing:border-box}
  #pt-panel .row{display:flex;align-items:center;gap:6px;margin:3px 0}
  #pt-panel .row label{flex:0 0 92px}
  #pt-panel .row input{width:80px}
  #pt-panel .small{font-size:12px}
  #pt-panel .item{border-bottom:1px dotted var(--ink,#000);padding:5px 0}
  #pt-panel .item p,#pt-panel p{margin:2px 0 6px;line-height:1.35}
  #pt-panel .from{text-decoration:line-through}
  #pt-panel .list button.ev{display:block;width:100%;text-align:left;border:0;border-bottom:1px dotted var(--ink,#000);background:none;color:inherit;padding:4px 2px;cursor:pointer;font:13px "IM Fell English",Georgia,serif}
  #pt-panel .list button.ev:hover{background:var(--ink,#000);color:var(--paper,#fff)}
  #pt-panel .list button.ev small{display:block;font-size:11px}
  #pt-panel .ok{font-style:italic}
  #pt-panel a{color:inherit}
  html.pt-editing body *:not(#pt-panel):not(#pt-panel *):not(#pt-edit):not(#pt-edit *){cursor:text !important}
  html.pt-editing .pt-hover{outline:2px dashed var(--ink,#000);outline-offset:1px}
  #pt-edit{position:fixed;margin:0;z-index:2147483001;width:min(420px,92vw);background:var(--paper,#fff);color:var(--ink,#000);border:3px solid var(--ink,#000);padding:10px;
    font:14px/1.35 "IM Fell English",Georgia,serif;box-shadow:6px 6px 0 var(--ink,#000)}
  #pt-edit textarea{width:100%;min-height:90px}
  #news-art{position:relative}
  #pt-pic-btn{position:absolute;right:4px;top:4px;z-index:5;border:1px solid var(--ink,#000);background:var(--paper,#fff);color:var(--ink,#000);font:13px "IM Fell English",Georgia,serif;padding:3px 8px;cursor:pointer}
  #pt-pics{position:fixed;inset:4vh calc(var(--pt-w) + 16px) 4vh 2vw;z-index:2147483002;background:var(--paper,#fff);color:var(--ink,#000);border:3px solid var(--ink,#000);box-shadow:6px 6px 0 var(--ink,#000);
    display:flex;flex-direction:column;font:14px/1.35 "IM Fell English",Georgia,serif}
  #pt-pics header{padding:10px 12px;border-bottom:2px solid var(--ink,#000)}
  #pt-pics header p{margin:2px 0}
  #pt-pics header input{width:100%;margin-top:6px;font:14px "IM Fell English",Georgia,serif;border:1px solid var(--ink,#000);padding:3px 6px;box-sizing:border-box}
  #pt-pics .grid{overflow:auto;padding:10px;display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:10px;flex:1;min-height:0;align-content:start}
  #pt-pics .grid button{border:1px solid var(--ink,#000);background:#fff;padding:4px;cursor:pointer;display:flex;flex-direction:column;align-items:center;gap:4px;font:12px "IM Fell English",Georgia,serif;color:var(--ink,#000)}
  #pt-pics .grid button.cur{outline:4px solid var(--ink,#000)}
  #pt-pics .grid img{width:100%;height:110px;object-fit:contain}
  #pt-pics footer{padding:8px 12px;border-top:2px solid var(--ink,#000)}
  #pt-pics footer button{border:1px solid var(--ink,#000);background:var(--paper,#fff);color:var(--ink,#000);padding:3px 8px;cursor:pointer;font:13px "IM Fell English",Georgia,serif;margin-right:4px}
  #pt-panel .pic-row{display:flex;gap:8px;align-items:center;border-bottom:1px dotted var(--ink,#000);padding:5px 0}
  #pt-panel .pic-row img{width:64px;height:48px;object-fit:contain;background:#fff;border:1px solid var(--ink,#000)}
  #pt-panel .pic-row .cap{flex:1;font-size:13px}
  #pt-panel .pic-row .cap small{display:block;font-size:11px}
  #pt-edit .where{font-size:12px;margin:0 0 6px}
  #pt-commit{padding:6px 8px;border-bottom:1px solid var(--ink,#000)}
  #pt-commit p{margin:4px 0 0}
  `;
  function ui(){
    const st = document.createElement('style'); st.textContent = CSS; document.head.appendChild(st);
    panel = document.createElement('aside'); panel.id = 'pt-panel';
    panel.innerHTML = '<button type="button" class="pt-handle" title="Open or close the playtest panel">Playtest</button><div class="pt-body"><nav>' +
      [['texts','Texts'],['pictures','Pictures'],['state','State'],['events','Events'],['notes','Notes'],['check','Check'],['tools','Tools']].map(([k, l]) => '<button type="button" data-tab="' + k + '">' + l + '</button>').join('') +
      '</nav><div id="pt-commit"><button type="button" class="pt" id="pt-commit-btn">Write my changes into the game</button><p class="small" id="pt-commit-say"></p></div><div class="pt-page"></div></div>';
    document.documentElement.appendChild(panel);   // outside the body, which the game scales to fit the screen
    const shut = v => { panel.classList.toggle('open', !v); document.documentElement.classList.toggle('pt-shut', v); setTimeout(placeDialogs, 250); };
    panel.querySelector('.pt-handle').addEventListener('click', () => { const v = panel.classList.contains('open'); shut(v); try { localStorage.setItem('typeHigh.playtestOpen', v ? '0' : '1'); } catch(e){} });
    shut(localStorage.getItem('typeHigh.playtestOpen') === '0');
    panel.querySelector('nav').addEventListener('click', e => { const b = e.target.closest('[data-tab]'); if(b){ tab = b.dataset.tab; render(); } });
    panel.querySelector('#pt-commit-btn').addEventListener('click', sendChanges);
    render();
    const art = document.getElementById('news-art');
    if(art){ new MutationObserver(() => { if(!document.getElementById('pt-pic-btn') || document.getElementById('pt-pic-btn').parentElement !== art) addPicButton(); }).observe(art, { childList:true, attributes:true, attributeFilter:['data-caption'] }); addPicButton(); }
  }
  const page = () => panel.querySelector('.pt-page');
  /* ---------- Write my changes into the game ----------
   * Sends Claude a comment on the artifact asking for the text changes and picture choices
   * kept here to be written into the game's own files (and committed). Claude must have a
   * chat open on this artifact to receive it. */
  const THREAD_KEY = 'typeHigh.commitThread';
  async function sendChanges(){
    const btn = panel.querySelector('#pt-commit-btn'), say = t => { panel.querySelector('#pt-commit-say').textContent = t; };
    const nText = Object.keys(texts).length, pics = myPics();
    const nPic = Object.keys(pics).filter(k => pics[k] !== BASE_PICS[k]).length;
    if(!nText && !nPic){ say('There are no changes to send.'); return; }
    btn.disabled = true; say('Sending…');
    try {
      const c = window.claude && typeof window.claude.use === 'function' ? await window.claude.use('comments') : null;
      if(!c || !c.sendToClaude){ say('This view can\'t reach Claude. Ask in the chat instead.'); return; }
      const can = await c.canSendToClaude();
      if(can !== 'available'){ say(can === 'no_session' ? 'No Claude chat is open on this game right now. Ask in the chat instead.' : 'Only the game\'s owner can send changes to Claude.'); return; }
      const text = 'Please write my playtest changes into the game and commit them: ' + nText + ' text change' + (nText === 1 ? '' : 's') + ' (textEdits) and ' +
        nPic + ' pop-up picture choice' + (nPic === 1 ? '' : 's') + ' (popupPics/all).';
      let r = null, thread = localStorage.getItem(THREAD_KEY);
      if(thread){ try { r = await c.sendToClaude({ threadId:thread, text }); } catch(e){ if(!/not_found|reply_limit/.test(e && e.code || '')) throw e; } }
      if(!r){ r = await c.sendToClaude({ anchor:await c.anchorFor(btn), text }); try { localStorage.setItem(THREAD_KEY, r.threadId); } catch(e){} }
      say('Sent to Claude. The changes will be in the game once Claude replies in the comment.');
    } catch(e){
      say(e && e.code === 'consent_required' ? 'Not sent: allow the page to comment for you, then press it again.' : 'Not sent (' + ((e && e.code) || 'error') + '). Ask in the chat instead.');
    } finally { btn.disabled = false; }
  }
  function render(){
    page().onclick = null;
    panel.querySelectorAll('nav [data-tab]').forEach(b => b.classList.toggle('on', b.dataset.tab === tab));
    ({ texts:renderTexts, pictures:renderPictures, state:renderState, events:renderEvents, notes:renderNotes, check:renderCheck, tools:renderTools })[tab]();
  }

  /* ---------- Texts ---------- */
  function renderTexts(){
    if(tab !== 'texts') return;
    const list = Object.entries(texts).sort((a, b) => b[1].saved - a[1].saved);
    page().innerHTML = '<h3>Change a text</h3><p class="small">Turn on <b>Edit texts</b>, then click any text in the game. Retype it and save: the game uses your wording from then on. While it is on, clicks change texts instead of pressing buttons.</p>' +
      '<button type="button" class="pt' + (editing ? ' on' : '') + '" id="pt-edit-toggle">' + (editing ? 'Editing texts: click one (Esc to stop)' : 'Edit texts') + '</button>' +
      '<h3>Your changes (' + list.length + ')</h3>' +
      (list.length ? '<p class="small">Kept in this browser and with the artifact. Press <b>Write my changes into the game</b> above to have Claude put them in the game\'s files.</p>' : '<p class="small">None yet.</p>') +
      list.map(([k, t]) => '<div class="item"><p class="small">' + esc(t.where || '') + '</p><p class="from">' + esc(t.from) + '</p><p>' + esc(t.to) + '</p><button type="button" class="pt" data-undo="' + k + '">Put the old text back</button></div>').join('');
    page().querySelector('#pt-edit-toggle').addEventListener('click', () => setEditing(!editing));
    page().querySelectorAll('[data-undo]').forEach(b => b.addEventListener('click', async () => { await undoText(b.dataset.undo); renderTexts(); }));
  }
  function setEditing(v){
    editing = v; document.documentElement.classList.toggle('pt-editing', v);
    let bn = document.getElementById('pt-banner');
    if(v && !bn){ bn = document.createElement('div'); bn.id = 'pt-banner'; bn.innerHTML = '<span>Editing texts: click a text to change it. Buttons in the game do nothing until you stop.</span><button type="button">Stop editing</button>'; document.documentElement.appendChild(bn); bn.querySelector('button').addEventListener('click', () => setEditing(false)); }
    if(!v && bn) bn.remove();
    if(!v){ document.querySelectorAll('.pt-hover').forEach(e => e.classList.remove('pt-hover')); closeEditor(); }
    renderTexts();
  }
  function textNodeAt(x, y){
    let node = null;
    if(document.caretPositionFromPoint){ const p = document.caretPositionFromPoint(x, y); node = p && p.offsetNode; }
    else if(document.caretRangeFromPoint){ const r = document.caretRangeFromPoint(x, y); node = r && r.startContainer; }
    if(node && node.nodeType === 3 && node.nodeValue.trim()) return node;
    const el = document.elementFromPoint(x, y); if(!el) return null;
    const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT, { acceptNode:n => n.nodeValue.trim() ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_SKIP });
    return w.nextNode();
  }
  function whereOf(node){
    const el = node.parentElement, bits = [];
    const dlg = el.closest('dialog[open]');
    if(dlg){ const t = dlg.querySelector('h1,h2,h3,.title,[id$="-title"]'); bits.push('Pop-up' + (t ? ': ' + t.textContent.trim() : '')); }
    else { const sc = el.closest('.scene,[id^="scene-"]'); if(sc) bits.push('Screen: ' + sc.id.replace(/^scene-/, '')); }
    const tagged = el.closest('[id]'); if(tagged && !/^scene-/.test(tagged.id)) bits.push('#' + tagged.id);
    if(H) bits.push('day ' + H.G.day);
    return bits.join(' · ');
  }
  function onClickEdit(e){
    if(!editing || e.target.closest('#pt-panel, #pt-edit, #pt-banner')) return;
    e.preventDefault(); e.stopPropagation(); e.stopImmediatePropagation();
    const n = textNodeAt(e.clientX, e.clientY); if(!n || inPanel(n)) return;
    openEditor(n, e.clientX, e.clientY);
  }
  ['click', 'mousedown', 'mouseup', 'pointerdown', 'pointerup'].forEach(t => document.addEventListener(t, e => { if(editing && !e.target.closest('#pt-panel, #pt-edit, #pt-banner')){ e.preventDefault(); e.stopPropagation(); e.stopImmediatePropagation(); if(t === 'click') onClickEdit(e); } }, true));
  document.addEventListener('mouseover', e => {
    if(!editing || e.target.closest('#pt-panel, #pt-edit, #pt-banner')) return;
    document.querySelectorAll('.pt-hover').forEach(x => x.classList.remove('pt-hover'));
    e.target.classList.add('pt-hover');
  });
  document.addEventListener('keydown', e => { if(e.key === 'Escape' && editing){ e.preventDefault(); setEditing(false); } }, true);
  let editor = null;
  function closeEditor(){ if(editor){ editor.remove(); editor = null; } }
  function openEditor(node, x, y){
    closeEditor();
    const shown = node.nodeValue, from = original.get(node) || shown;
    const k = keyOf(from), where = (texts[k] && texts[k].where) || whereOf(node);
    editor = document.createElement('div'); editor.id = 'pt-edit';
    editor.innerHTML = '<p class="where">' + esc(where) + '</p><textarea></textarea>' +
      (from !== shown ? '<p class="small">Was: <span style="text-decoration:line-through">' + esc(from) + '</span></p>' : '') +
      '<button type="button" data-a="save">Save</button><button type="button" data-a="back"' + (from !== shown ? '' : ' hidden') + '>Put the old text back</button><button type="button" data-a="cancel">Cancel</button>' +
      '<p class="small">Only this piece of text: words in <i>italic</i> or <b>bold</b> beside it are separate pieces. Bits that change (names, sums, days) can be edited too; Claude sorts them out when writing the changes in.</p>';
    document.documentElement.appendChild(editor);
    const r = editor.getBoundingClientRect();
    editor.style.left = Math.max(8, Math.min(x, innerWidth - r.width - 8 - panel.getBoundingClientRect().width)) + 'px';
    editor.style.top = Math.max(8, Math.min(y + 12, innerHeight - r.height - 8)) + 'px';
    const ta = editor.querySelector('textarea'); ta.value = shown; ta.focus(); ta.select();
    editor.addEventListener('click', async e => {
      const a = e.target.dataset && e.target.dataset.a; if(!a) return;
      if(a === 'cancel'){ closeEditor(); return; }
      if(a === 'back'){ await undoText(k); closeEditor(); renderTexts(); return; }
      const to = ta.value;
      if(to === shown){ closeEditor(); return; }
      busy = true; node.nodeValue = to; if(!original.has(node)) original.set(node, from); busy = false;
      const ok = await saveText(from, to, where);
      closeEditor(); renderTexts();
      if(!ok && window.claude) flash('Saved in this browser only just now: it will go to the artifact with your next change.');
    });
    ta.addEventListener('keydown', e => { if(e.key === 'Enter' && (e.metaKey || e.ctrlKey)) editor.querySelector('[data-a="save"]').click(); });
  }
  function flash(msg){ const p = document.createElement('p'); p.className = 'small ok'; p.textContent = msg; page().prepend(p); setTimeout(() => p.remove(), 5000); }

  /* ---------- State ---------- */
  function renderState(){
    const G = H.G, E = H.ECONOMY;
    const rows = [['purse', 'Purse (pence)', G.purse], ['paper', 'Paper (reams)', G.stock.paper], ['ink', 'Ink (pots)', G.stock.ink], ['heat', 'Sensation (0–100)', G.heat], ['rep', 'Name (0 godly–100 notorious)', G.rep]];
    page().innerHTML = '<h3>The day</h3><p>Day ' + G.day + ' of ' + H.LAST_DAY + ', week ' + Math.ceil(G.day / E.daysPerWeek) + '. Purse ' + esc(H.fmt(G.purse)) + '.</p>' +
      '<div class="row"><button type="button" class="pt" id="pt-next">Close up: next day</button></div>' +
      '<div class="row"><label for="pt-skip">Skip to day</label><input type="number" id="pt-skip" min="' + (G.day + 1) + '" max="' + H.LAST_DAY + '" value="' + Math.min(H.LAST_DAY, G.day + E.daysPerWeek) + '"><button type="button" class="pt" id="pt-skip-go">Go</button></div>' +
      '<p class="small">Skipping runs every night in between (rent, wages, offers, events, stories) without showing the pop-ups; the news of the last morning is shown.</p>' +
      '<h3>Set</h3>' + rows.map(([k, l, v]) => '<div class="row"><label for="pt-' + k + '">' + l + '</label><input type="number" id="pt-' + k + '" value="' + v + '"></div>').join('') +
      '<p class="small">A purse below nothing is money owed to Old Mother Gilby.</p><button type="button" class="pt" id="pt-set">Set these</button>' +
      '<h3>Give</h3><button type="button" class="pt" id="pt-all">Every design piece and block</button> <button type="button" class="pt" id="pt-gear">All the shop\'s gear</button> <button type="button" class="pt" id="pt-jm">' + (G.jm ? 'Send the journeyman off' : 'Hire the journeyman') + '</button>' +
      '<h3>Story flags</h3><div class="small" id="pt-flags"></div>' +
      '<h3>Start again</h3><button type="button" class="pt" id="pt-new">A new game</button>';
    const $ = id => page().querySelector('#' + id);
    $('pt-next').addEventListener('click', () => { H.doClose(); renderState(); });
    $('pt-skip-go').addEventListener('click', () => {
      const to = Math.min(H.LAST_DAY, +$('pt-skip').value || 0);
      while(H.G.day < to && !H.G.over){ H.G.news = []; H.G.event = null; H.G.story = null; H.G.consequence = null; H.G.report = null; H.G.results = []; H.closeUp(); }
      H.G.coloursHold = 0; H.applyColours(); if(H.saveGame) H.saveGame(); H.afterNight(); renderState();
    });
    $('pt-set').addEventListener('click', () => {
      const n = k => +$('pt-' + k).value;
      H.G.purse = Math.round(n('purse')); H.G.stock.paper = Math.max(0, n('paper')); H.G.stock.ink = Math.max(0, n('ink'));
      H.G.heat = Math.max(0, Math.min(100, n('heat'))); H.G.rep = Math.max(0, Math.min(100, n('rep')));
      H.refresh(); renderState();
    });
    $('pt-all').addEventListener('click', () => {
      Object.keys(H.PARTS).forEach(id => { if(!H.G.parts.includes(id)) H.G.parts.push(id); H.G.got[id] = H.G.got[id] || { how:'gift', day:H.G.day }; if(!H.G.unlocked.includes(id)) H.G.unlocked.push(id); });
      Object.keys(H.BLOCKS).forEach(id => { if(!H.G.shelf.includes(id)) H.G.shelf.push(id); H.G.got['block:' + id] = H.G.got['block:' + id] || { how:'gift', day:H.G.day }; });
      H.refresh(); flash('Everything is in the box of designs.');
    });
    $('pt-gear').addEventListener('click', () => { Object.keys(H.ECONOMY.gear || {}).forEach(id => { if(!H.G.gear.includes(id)) H.G.gear.push(id); }); H.refresh(); flash('The shop has all its gear.'); });
    $('pt-jm').addEventListener('click', () => { H.G.jm = !H.G.jm; H.G.jmLeaving = false; H.refresh(); renderState(); });
    $('pt-new').addEventListener('click', () => { if(H.dropSave) H.dropSave(); H.newGame(); renderState(); });
    const all = allFlags(), box = $('pt-flags');
    box.innerHTML = all.map(f => '<label style="display:inline-block;margin:0 8px 2px 0"><input type="checkbox" data-flag="' + esc(f) + '"' + (H.G.flags[f] !== undefined ? ' checked' : '') + '> ' + esc(f) + '</label>').join('') || 'None.';
    box.addEventListener('change', e => { const f = e.target.dataset.flag; if(!f) return; if(e.target.checked) H.G.flags[f] = H.G.day; else delete H.G.flags[f]; });
  }
  function allFlags(){
    const set = new Set();
    const add = v => [].concat(v || []).forEach(f => typeof f === 'string' && set.add(f));
    H.STORIES.forEach(s => { const w = s.when || {}; add(w.flags); add(w.notFlags); if(w.after) add(w.after.flag);
      s.choices.forEach(c => { const e = c.effect || {}; add(e.flag); add(e.unflag); add((c.if || {}).flags); }); });
    H.COMMISSIONS.forEach(t => add(t.flagDone));
    (H.codeFlags || []).forEach(f => set.add(f));
    return [...set].sort();
  }

  /* ---------- Events ---------- */
  function eventList(){
    const L = [];
    H.STORIES.forEach(s => L.push({ group:'Stories', name:s.title, sub:(s.thread || '') + ' · ' + s.id, fire:() => { H.G.story = s; H.showStory(); } }));
    H.ECONOMY.events.list.forEach(ev => L.push({ group:'Fortunes & misfortunes', name:ev.title, sub:ev.kind + ' · ' + ev.id, fire:() => { H.G.event = ev; if(ev.effect) H.applyEffect(ev.effect); H.showEvent(); H.refresh(); } }));
    const CQ = H.ECONOMY.consequences;
    Object.keys(CQ.stages).forEach(tone => CQ.stages[tone].forEach((st, i) => L.push({ group:'What your sheets do', name:st.title, sub:tone + ', stage ' + (i + 1), fire:() => {
      const sheet = H.G.lastSheet[tone] || { headline:'A Sample Sheet', from:Object.keys(H.CHARACTERS)[0] };
      H.G.consequence = { tone, stage:st, sheet, heat:0, rep:0 }; H.showConsequence(); } })));
    H.COMMISSIONS.forEach(t => L.push({ group:'Commissions (to the counter)', name:H.jobName ? H.jobName(t) : t.id, sub:(H.CHARACTERS[t.from] || {}).name + ' · ' + t.id, fire:() => { H.G.offers.push(H.offer(t)); H.refresh(); H.goTo('scene-counter'); } }));
    H.BOOKS.forEach(t => L.push({ group:'Books (to the counter)', name:t.title || t.id, sub:t.id, fire:() => { H.G.offers.push(H.offer(t)); H.refresh(); H.goTo('scene-counter'); } }));
    L.push({ group:'Other screens', name:'The week\'s report', sub:'Saturday night', fire:() => { H.G.report = H.weekReport(); H.showReport(); } });
    L.push({ group:'Other screens', name:'The morning news', sub:'whatever is waiting', fire:() => H.showNews() });
    ['arrested', 'bailiffs', 'season'].forEach(k => L.push({ group:'Other screens', name:'The end: ' + k, sub:'ends this game (A new game is under State)', fire:() => { H.G.over = k; H.showEnd(); } }));
    return L;
  }
  let evQuery = '';
  function renderEvents(){
    page().innerHTML = '<input type="search" id="pt-q" placeholder="Search by title, person or id" style="width:100%" value="' + esc(evQuery) + '"><p class="small">Fires it now, whether or not its time has come, in place of any pop-up on screen. Stories and events take effect as in the game.</p><div class="list" id="pt-list"></div>';
    const L = eventList(), box = page().querySelector('#pt-list'), q = page().querySelector('#pt-q');
    const draw = () => {
      const s = evQuery.toLowerCase(); let html = '', last = '';
      L.forEach((e, i) => {
        if(s && !(e.name + ' ' + e.sub + ' ' + e.group).toLowerCase().includes(s)) return;
        if(e.group !== last){ html += '<h3>' + esc(e.group) + '</h3>'; last = e.group; }
        html += '<button type="button" class="ev" data-i="' + i + '">' + esc(e.name) + '<small>' + esc(e.sub) + '</small></button>';
      });
      box.innerHTML = html || '<p class="small">Nothing matches.</p>';
    };
    q.addEventListener('input', () => { evQuery = q.value; draw(); });
    box.addEventListener('click', e => { const b = e.target.closest('[data-i]'); if(b){ H.clearModals(); L[+b.dataset.i].fire(); } });
    draw(); q.focus();
  }

  /* ---------- Notes ---------- */
  let notes = readJSON(NOTE_KEY);
  (async () => {
    const db = await shared(); if(!db) return;
    try { const snap = await db.collection('bugNotes').get(); let n = 0; snap.docs.forEach(d => { if(!notes[d.id]){ const v = d.data(); notes[d.id] = { note:v.note, where:v.where, day:v.day, saved:v.saved, state:v.state, done:v.done }; n++; } }); if(n){ writeJSON(NOTE_KEY, notes); if(panel && tab === 'notes') renderNotes(); } } catch(e){}
  })();
  function snapshot(){
    let s = JSON.stringify(H.G);
    if(s.length > 400000){ const g = Object.assign({}, H.G, { ledger:[], news:[] }); s = JSON.stringify(g); }
    return s;
  }
  function renderNotes(){
    const list = Object.entries(notes).sort((a, b) => b[1].saved - a[1].saved);
    page().innerHTML = '<h3>Note a problem</h3><textarea id="pt-note" rows="4" style="width:100%" placeholder="What went wrong, or what you would change"></textarea>' +
      '<button type="button" class="pt" id="pt-note-save">Keep this note</button><p class="small">The game\'s state is kept with it (day, purse, what is on the counter, the open screen), so Claude can put the game back exactly where you were.</p>' +
      '<h3>Your notes (' + list.length + ')</h3>' + (list.length ? '' : '<p class="small">None yet.</p>') +
      list.map(([k, n]) => '<div class="item"><p class="small">' + esc(new Date(n.saved).toLocaleString()) + ' · ' + esc(n.where || '') + (n.done ? ' · dealt with' : '') + '</p><p>' + esc(n.note) + '</p>' +
        '<button type="button" class="pt" data-back="' + k + '"' + (n.state ? '' : ' disabled') + '>Go back to this moment</button><button type="button" class="pt" data-del="' + k + '">Delete</button></div>').join('');
    const $ = id => page().querySelector('#' + id);
    $('pt-note-save').addEventListener('click', async () => {
      const text = $('pt-note').value.trim(); if(!text) return;
      const k = 'n' + Date.now().toString(36), n = { note:text, where:whereNow(), day:H.G.day, saved:Date.now(), state:snapshot() };
      notes[k] = n; writeJSON(NOTE_KEY, notes); renderNotes();
      const db = await shared(); if(db){ try { await db.doc('bugNotes/' + k).set(n); } catch(e){ flash('Kept in this browser; it could not reach the artifact just now.'); } }
    });
    page().querySelectorAll('[data-del]').forEach(b => b.addEventListener('click', async () => {
      const k = b.dataset.del; delete notes[k]; writeJSON(NOTE_KEY, notes); renderNotes();
      const db = await shared(); if(db){ try { await db.doc('bugNotes/' + k).delete(); } catch(e){} }
    }));
    page().querySelectorAll('[data-back]').forEach(b => b.addEventListener('click', () => { const n = notes[b.dataset.back]; if(n && n.state){ H.restore(JSON.parse(n.state)); flash('The game is back at day ' + H.G.day + '.'); } }));
  }
  function whereNow(){
    const d = document.querySelector('dialog[open]');
    if(d){ const t = d.querySelector('[id$="-title"]'); return 'Pop-up' + (t ? ': ' + t.textContent.trim() : ''); }
    const sc = document.querySelector('.scene.is-active'); return 'Screen: ' + (sc ? sc.id.replace(/^scene-/, '') : '?');
  }

  /* ---------- Check ---------- */
  let lastCheck = null;
  function renderCheck(){
    page().innerHTML = '<h3>Self-check</h3><p class="small">Every picture loads; every pop-up caption has a picture; every story, commission and flag points at something that exists; texts on this screen fit their boxes; and any script errors since the page loaded.</p>' +
      '<button type="button" class="pt" id="pt-run">Run the check</button> <button type="button" class="pt" id="pt-sweep">Also open every story</button><div id="pt-res"></div>';
    page().querySelector('#pt-run').addEventListener('click', () => runCheck(false));
    page().querySelector('#pt-sweep').addEventListener('click', () => runCheck(true));
    if(lastCheck) showCheck(lastCheck);
  }
  const loads = src => new Promise(r => { const i = new Image(); i.onload = () => r(true); i.onerror = () => r(false); i.src = src; });
  async function runCheck(sweepStories){
    const res = page().querySelector('#pt-res'); res.innerHTML = '<p class="small">Checking…</p>';
    const out = [];   // { head, items:[...] }
    // pictures
    const srcs = new Map();
    Object.entries(H.PICTURES).forEach(([cap, v]) => { const s = H.picSrc(v); if(s) srcs.set(s, 'pop-up “' + cap + '”'); });
    Object.entries(H.EDITED).forEach(([id, c]) => { if(c && c.src && !/^data:/.test(c.src)) srcs.set(c.src, srcs.get(c.src) || 'piece ' + id); });
    Object.entries(H.CHARACTERS).forEach(([id, c]) => { if(c.portrait) srcs.set(c.portrait, 'portrait of ' + c.name); });
    const bad = [];
    await Promise.all([...srcs].map(async ([s, what]) => { if(!(await loads(s))) bad.push(what + ' (' + s + ')'); }));
    out.push({ head:'Pictures that do not load (' + srcs.size + ' checked)', items:bad });
    // captions without a picture
    const caps = new Map();
    H.STORIES.forEach(s => { if(s.art && !s.img) caps.set(s.art, 'story ' + s.id); });
    H.ECONOMY.events.list.forEach(e => { if(e.art) caps.set(e.art, 'event ' + e.id); });
    Object.entries(H.ECONOMY.consequences.art || {}).forEach(([t, a]) => caps.set(a, 'consequences: ' + t));
    Object.keys(H.GAME_POPUPS || {}).forEach(a => caps.set(a, 'game pop-up'));
    out.push({ head:'Pop-ups with no picture (' + caps.size + ' checked)', items:[...caps].filter(([a]) => !H.PICTURES[a]).map(([a, w]) => '“' + a + '” (' + w + ')') });
    // references
    const refs = [], ch = H.CHARACTERS, comm = new Set(H.COMMISSIONS.map(t => t.id)), books = new Set(H.BOOKS.map(t => t.id));
    H.STORIES.forEach(s => {
      if(s.who && !ch[s.who]) refs.push('story ' + s.id + ': nobody called “' + s.who + '”');
      s.choices.forEach(c => { const e = c.effect || {};
        if(e.offer && !comm.has(e.offer)) refs.push('story ' + s.id + ': no commission “' + e.offer + '”');
        if(e.book && !books.has(e.book)) refs.push('story ' + s.id + ': no book “' + e.book + '”');
        if(e.meet && !ch[e.meet]) refs.push('story ' + s.id + ': nobody called “' + e.meet + '” to meet');
        if(e.gone && !ch[e.gone]) refs.push('story ' + s.id + ': nobody called “' + e.gone + '” to leave'); });
    });
    H.COMMISSIONS.forEach(t => { if(!ch[t.from]) refs.push('commission ' + t.id + ': from nobody (“' + t.from + '”)');
      (t.ask || []).forEach(a => { if(!Object.values(H.PARTS).some(p => (p.tags || []).includes(a))) refs.push('commission ' + t.id + ': asks for “' + a + '”, and no piece is tagged so: it can never be made'); });
      if(t.wants && !H.BLOCKS[t.wants]) refs.push('commission ' + t.id + ': wants the block “' + t.wants + '”, which does not exist'); });
    // flags a story waits for that nothing ever sets
    const setters = new Set(H.codeFlags || []);
    H.STORIES.forEach(s => s.choices.forEach(c => [].concat((c.effect || {}).flag || []).forEach(f => setters.add(f))));
    H.COMMISSIONS.forEach(t => t.flagDone && setters.add(t.flagDone));
    H.STORIES.forEach(s => { const w = s.when || {}; [].concat(w.flags || [], w.after ? [w.after.flag] : []).forEach(f => { if(!setters.has(f)) refs.push('story ' + s.id + ' waits for the flag “' + f + '”, which nothing sets: it can never happen'); }); });
    out.push({ head:'Broken references', items:refs });
    // texts that do not fit, on this screen and any open pop-up
    const tight = [];
    const scope = [document.querySelector('.scene.is-active'), document.querySelector('dialog[open]')].filter(Boolean);
    scope.forEach(root => root.querySelectorAll('*').forEach(el => {
      if(el.closest('#pt-panel')) return;
      const cs = getComputedStyle(el); if(cs.display === 'none' || cs.visibility === 'hidden' || !el.textContent.trim()) return;
      const clipY = /hidden|clip/.test(cs.overflowY) || cs.webkitLineClamp !== 'none' && cs.webkitLineClamp, clipX = /hidden|clip/.test(cs.overflowX);
      if((clipY && el.scrollHeight > el.clientHeight + 2) || (clipX && cs.textOverflow !== 'ellipsis' && el.scrollWidth > el.clientWidth + 2) || (cs.textOverflow === 'ellipsis' && el.scrollWidth > el.clientWidth + 2))
        tight.push('“' + el.textContent.trim().slice(0, 60) + '” (' + el.tagName.toLowerCase() + (el.className && typeof el.className === 'string' ? '.' + el.className.split(' ')[0] : '') + ')');
    }));
    // every story, opened in turn: buttons and title fit
    if(sweepStories){
      const saveG = JSON.stringify(H.G);
      for(const s of H.STORIES){
        H.G.story = s; H.showStory(); await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)));
        const d = document.getElementById('news');
        d.querySelectorAll('#news-btns button, #news-title').forEach(b => { if(b.scrollWidth > b.clientWidth + 2 || b.scrollHeight > b.clientHeight + 2) tight.push('story ' + s.id + ': “' + b.textContent.trim().slice(0, 50) + '”'); });
        H.clearModals();
      }
      H.restore(JSON.parse(saveG));
    }
    out.push({ head:'Texts that do not fit their box' + (sweepStories ? ' (this screen, and every story)' : ' (this screen)'), items:tight });
    out.push({ head:'Script errors since the page loaded', items:errors.map(e => e.msg + (e.where ? ' (' + e.where + ')' : '')) });
    lastCheck = out; showCheck(out);
  }
  function showCheck(out){
    const res = page().querySelector('#pt-res'); if(!res) return;
    res.innerHTML = out.map(g => '<h3>' + esc(g.head) + '</h3>' + (g.items.length ? '<ul class="small">' + g.items.map(i => '<li>' + esc(i) + '</li>').join('') + '</ul>' : '<p class="small ok">All well.</p>')).join('');
  }

  /* ---------- Pictures ---------- */
  // your choices are kept as the woodcut editor keeps them: { pics:{ caption:picture }, saved }
  const POP_KEY = 'typeHigh.popupPics.v1';
  const myPics = () => { const v = readJSON(POP_KEY); return v.pics || {}; };
  const thumbOf = v => v ? H.picSrc(v) : '';
  const nameOf = v => !v ? 'none' : v.includes('/') ? 'Portrait: ' + v.split('/').pop().replace(/\.\w+$/, '') : ((H.EDITED[v] || {}).name || v);
  async function choosePic(caption, v){
    const pics = myPics();
    if(v === null) delete pics[caption]; else pics[caption] = v;
    const saved = new Date().toISOString();
    writeJSON(POP_KEY, { pics, saved });
    H.PICTURES[caption] = v === null ? BASE_PICS[caption] : v;
    if(H.PICTURES[caption] === undefined) delete H.PICTURES[caption];
    // the pop-up on screen, if it is this one
    const art = document.getElementById('news-art');
    if(art && art.dataset.caption === caption){
      const src = thumbOf(H.PICTURES[caption]);
      const img = art.querySelector('img');
      if(src && img) img.src = src; else if(src) art.innerHTML = '<img src="' + esc(src) + '" alt="">';
      art.classList.toggle('has-pic', !!src);
      art.classList.toggle('oval', /assets\/portraits\//.test(src || ''));
      addPicButton();
    }
    if(panel && tab === 'pictures') renderPictures();
    const db = await shared(); if(!db) return;
    // only this caption changes in the list kept with the artifact (writing this browser's whole list
    // over it used to undo choices made elsewhere)
    try {
      const pp = await db.doc('popupPics/all').get(); const there = pp.exists && pp.data() && pp.data().pics ? JSON.parse(pp.data().pics) : {};
      if(v === null) delete there[caption]; else there[caption] = v;
      writeJSON(POP_KEY, { pics:there, saved });
      await db.doc('popupPics/all').set({ pics:JSON.stringify(there), saved });
    } catch(e){ flash('Kept in this browser; it could not reach the artifact just now.'); }
  }
  function candidates(){
    const L = [];
    Object.entries(H.EDITED).forEach(([id, c]) => { if(c && c.kind === 'popup') L.push({ v:id, name:c.name || id, src:c.src }); });
    const seen = new Set();
    Object.values(H.CHARACTERS).forEach(c => { if(c.portrait && !seen.has(c.portrait)){ seen.add(c.portrait); L.push({ v:c.portrait, name:'Portrait: ' + c.name, src:c.portrait }); } });
    Object.values(BASE_PICS).concat(Object.values(myPics())).forEach(v => { if(v && v.includes('/') && !seen.has(v)){ seen.add(v); L.push({ v, name:nameOf(v), src:v }); } });
    return L;
  }
  let picker = null;
  function closePicker(){ if(picker){ picker.remove(); picker = null; } }
  function openPicker(caption){
    closePicker(); setEditing(false);
    const cur = H.PICTURES[caption], base = BASE_PICS[caption], mine = caption in myPics();
    picker = document.createElement('div'); picker.id = 'pt-pics';
    picker.innerHTML = '<header><p><b>Change the picture</b> for “' + esc(caption) + '”</p><p class="small">Now: ' + esc(nameOf(cur)) + (mine ? ' (your choice; the game\'s own is ' + esc(nameOf(base)) + ')' : ' (the game\'s own)') + '. Click a picture to use it: the game uses it from then on, here and on the artifact.</p>' +
      '<input type="search" placeholder="Search the pictures by name"></header><div class="grid"></div>' +
      '<footer>' + (mine ? '<button type="button" data-a="base">Back to the game\'s own picture</button>' : '') +
      (cur && !cur.includes('/') ? '<a href="cut-editor.html#' + esc(cur) + '" target="_blank" style="color:inherit;margin-right:10px">Edit this woodcut itself in the woodcut editor</a>' : '') +
      '<button type="button" data-a="close">Close</button></footer>';
    document.documentElement.appendChild(picker);
    const L = candidates(), grid = picker.querySelector('.grid'), q = picker.querySelector('input');
    const draw = () => {
      const s = q.value.toLowerCase();
      grid.innerHTML = L.filter(c => !s || (c.name + ' ' + c.v).toLowerCase().includes(s)).map(c =>
        '<button type="button" data-v="' + esc(c.v) + '"' + (c.v === cur ? ' class="cur"' : '') + ' title="' + esc(c.v) + '"><img loading="lazy" src="' + esc(c.src) + '" alt=""><span>' + esc(c.name) + '</span></button>').join('');
    };
    draw(); q.addEventListener('input', draw); q.focus();
    picker.addEventListener('click', e => {
      const b = e.target.closest('button'); if(!b) return;
      if(b.dataset.a === 'close'){ closePicker(); return; }
      if(b.dataset.a === 'base'){ choosePic(caption, null); closePicker(); return; }
      if(b.dataset.v){ choosePic(caption, b.dataset.v); closePicker(); }
    });
  }
  function addPicButton(){
    const art = document.getElementById('news-art'); if(!art) return;
    let b = document.getElementById('pt-pic-btn');
    if(!art.dataset.caption){ if(b) b.remove(); return; }
    if(!b){ b = document.createElement('button'); b.type = 'button'; b.id = 'pt-pic-btn'; b.textContent = 'Change picture'; }
    if(b.parentElement !== art) art.appendChild(b);
    b.onclick = e => { e.stopPropagation(); openPicker(art.dataset.caption); };
  }
  function allCaptions(){
    const caps = new Map();
    Object.keys(BASE_PICS).forEach(c => caps.set(c, ''));
    H.STORIES.forEach(s => { if(s.art && !s.img) caps.set(s.art, 'story: ' + s.title); });
    H.ECONOMY.events.list.forEach(e => { if(e.art) caps.set(e.art, (e.kind || 'event') + ': ' + e.title); });
    Object.entries(H.ECONOMY.consequences.art || {}).forEach(([tone, a]) => caps.set(a, 'what your ' + tone + ' sheets do'));
    Object.entries(H.GAME_POPUPS || {}).forEach(([a, w]) => caps.set(a, w));
    return caps;
  }
  let picQuery = '';
  function renderPictures(){
    if(tab !== 'pictures') return;
    const caps = allCaptions(), mine = myPics();
    const yours = [...caps.keys()].filter(c => c in mine && mine[c] !== BASE_PICS[c]);
    const row = (c, why) => '<div class="pic-row"><img src="' + esc(thumbOf(H.PICTURES[c]) || '') + '" alt=""><span class="cap">' + esc(c) + '<small>' + esc(why || '') + '</small></span><button type="button" class="pt" data-pic="' + esc(c) + '">Change</button></div>';
    const yrow = c => '<div class="pic-row"><span class="cap">' + esc(c) + '</span></div><div class="pic-row" style="border:0"><span class="cap small">Yours:<br><img src="' + esc(thumbOf(mine[c]) || '') + '" alt="" style="width:120px;height:80px"></span><span class="cap small">The game\'s own:<br><img src="' + esc(thumbOf(BASE_PICS[c]) || '') + '" alt="" style="width:120px;height:80px"></span></div>' +
      '<div class="pic-row"><button type="button" class="pt" data-base="' + esc(c) + '">Use the game\'s own</button><button type="button" class="pt" data-pic="' + esc(c) + '">Another…</button></div>';
    page().innerHTML = '<h3>Change a picture</h3><p class="small">Every pop-up while the kit is out has a <b>Change picture</b> button on its picture. Or choose here.</p>' +
      (yours.length ? '<h3>Your choices that differ from the game\'s own (' + yours.length + ')</h3><p class="small">The game uses yours.</p>' + yours.map(yrow).join('') : '') +
      '<h3>Every pop-up (' + caps.size + ')</h3><input type="search" id="pt-pq" placeholder="Search" style="width:100%" value="' + esc(picQuery) + '"><div id="pt-plist"></div>';
    const list = page().querySelector('#pt-plist'), q = page().querySelector('#pt-pq');
    const draw = () => { const s = picQuery.toLowerCase(); list.innerHTML = [...caps].filter(([c, w]) => !s || (c + ' ' + w).toLowerCase().includes(s)).map(([c, w]) => row(c, (c in mine && mine[c] !== BASE_PICS[c] ? 'your choice · ' : '') + w)).join(''); };
    draw(); q.addEventListener('input', () => { picQuery = q.value; draw(); });
    page().onclick = e => {
      const b = e.target.closest('button'); if(!b) return;
      if(b.dataset.pic) openPicker(b.dataset.pic);
      else if(b.dataset.base) choosePic(b.dataset.base, null);
    };
  }

  /* ---------- Tools ---------- */
  function renderTools(){
    page().innerHTML = '<h3>Editing tools</h3><p><a href="gallery.html">Browse the source pictures</a></p><p><a href="cut-editor.html">Edit the woodcut pictures</a></p><p><a href="design-lab.html" id="pt-lab">Try every combination in the design lab</a></p>' +
      '<h3>The kit</h3><p class="small">Click the masthead (Type High, at the top) five times quickly, or type <b>playtest</b>, to put the kit away; the same again brings it back.</p>';
    page().querySelector('#pt-lab').addEventListener('click', e => { if(H.openLab){ e.preventDefault(); H.openLab(); } });
  }

  window.TYPE_HIGH_PLAYTEST = {
    get on(){ return on; },
    texts:() => texts,
    attach(hooks){ H = hooks; if(on) ui(); }
  };
})();
