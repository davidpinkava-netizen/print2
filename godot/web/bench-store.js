/* Whatever is saved at the bench, put where the workshop reads it: the finished picture of each edited cut, where it now sits in a
 * figure, and which picture heads each story. Written again whenever an edit changes; the workshop reads it when it opens. */
{
  const CU = window.TYPE_HIGH_CUTTER, T = window.TYPE_HIGH, CUTS = window.TYPE_HIGH_CUTS, PARTS = T.FIGURE.parts, KEY = 'type-high-bench';
  const load = f => window.typeHighSource(f).then(u => new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = u; }));
  const finished = async id => {   // the full picture of a cut nobody has edited, for a story that now wants it
    const p = CUTS[id]; if(!p || !p.cut) return ''; const img = await load(p.cut.src), paint = p.cut.paint ? await load(p.cut.paint.src) : null; return CU.cutPiece(img, p.cut, paint).canvas.toDataURL('image/png'); };
  let was = null;
  async function keep(){
    const a = localStorage.getItem(CU.EDITS_KEY) || '{}', b = localStorage.getItem(CU.POPUP_KEY) || '{}'; if(a + b === was) return; const first = was === null; was = a + b;
    if(first && localStorage.getItem(KEY) && localStorage.getItem(KEY + '-of') === String(was.length)) return;
    const ed = JSON.parse(a), picks = JSON.parse(b).pics || {}, o = { cuts:{}, at:{}, heads:{} };
    const placed = Object.keys(ed).length ? CU.placeCuts(CU.withEdits(CUTS), PARTS) : {};
    for(const id in ed){ o.cuts[id] = ed[id].png; const q = placed[id], k = PARTS[id];
      if(k && q && k.slot !== 'border' && k.slot !== 'scene'){ o.at[id] = {}; for(const n of ['x', 'y', 'w', 'h', 'ax', 'ay', 'chin', 'face', 'size']) if(q[n] !== undefined) o.at[id][n] = q[n]; }
      else if(k && k.slot === 'scene') o.at[id] = { w:Math.round(Math.max(150, Math.min(480, 300 * ed[id].piece.w / ed[id].piece.h))), h:300 }; }
    for(const [kind, list] of [['story', T.STORIES], ['fortune', T.ECONOMY.events.list], ['world', Object.entries(T.ECONOMY.consequences.art).map(([id, art]) => ({ id, art }))]])
      for(const s of list) if(s.art in picks){ const v = picks[s.art], face = (v.match(/portraits\/([^/.]+)\.jpg/) || [])[1]; o.heads[kind + ':' + s.id] = face ? 'face:' + face : v; if(v && !face && !o.cuts[v]) o.cuts[v] = await finished(v); }
    try { localStorage.setItem(KEY, JSON.stringify(o)); localStorage.setItem(KEY + '-of', String(was.length)); } catch(e){ document.getElementById('msg').textContent = 'This browser has no room to keep more edits for the workshop. Copy your edits, and send them to be made part of the game.'; }
  }
  keep(); setInterval(keep, 700);
  document.getElementById('back').addEventListener('click', async e => { e.preventDefault(); await keep(); location.href = 'index.html'; });
  document.getElementById('copy-edits').addEventListener('click', async () => {
    const ed = JSON.parse(localStorage.getItem(CU.EDITS_KEY) || '{}'), t = JSON.stringify({ cuts:Object.fromEntries(Object.entries(ed).map(([k, v]) => [k, v.piece])), pics:(JSON.parse(localStorage.getItem(CU.POPUP_KEY) || '{}').pics) || {} });
    const n = Object.keys(ed).length, msg = document.getElementById('msg'); let ok = false;
    try { await navigator.clipboard.writeText(t); ok = true; } catch(e){ const a = document.createElement('textarea'); a.value = t; document.body.append(a); a.select(); try { ok = document.execCommand('copy'); } catch(e2){} a.remove(); }
    msg.textContent = ok ? 'Copied: ' + n + (n === 1 ? ' edited picture' : ' edited pictures') + '. Paste it in the chat.' : 'This browser would not copy it.';
  });
}
