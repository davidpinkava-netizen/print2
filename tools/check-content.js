#!/usr/bin/env node
/* Checks the game's content for broken references, with no browser:
 *   node tools/check-content.js
 * - every job comes from a known person, asks for tags that exist, and can
 *   actually be built from the figure pieces (one per slot);
 * - emblem jobs want blocks that exist;
 * - every figure piece's picture file exists, and its natural head too;
 * - every pop-up caption points at a picture that exists.
 * Prints the problems and exits 1 if there are any. */
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..');
global.window = {};
for(const f of ['data/woodcuts.js', 'data/type-high-content.js'])
  new Function('window', fs.readFileSync(path.join(root, f), 'utf8'))(window);
const { BLOCKS, FIGURE, CHARACTERS, COMMISSIONS, BOOKS, STORIES, PICTURES } = window.TYPE_HIGH;
const CUTS = window.TYPE_HIGH_CUTS, PARTS = FIGURE.parts;
const bad = [];
const exists = src => fs.existsSync(path.join(root, src));
const TIERS = ['plain', 'sensational', 'inflammatory'];
const TONES = ['plain', 'pious', 'zealous', 'wonder', 'witchcraft', 'political', 'scandal'];
const storyText = JSON.stringify(STORIES);

// can one piece per slot cover every tag asked for?
function buildable(ask){
  const slots = FIGURE.slots.map(s => s.id);
  const bySlot = Object.fromEntries(slots.map(s => [s, Object.entries(PARTS).filter(([, p]) => p.slot === s)]));
  const go = (i, tags, whole) => {
    if(ask.every(t => tags.has(t))) return true;
    if(i === slots.length) return false;
    const s = slots[i];
    if(whole && (s === 'head' || s === 'held')) return go(i + 1, tags, whole);
    return bySlot[s].some(([, p]) => go(i + 1, new Set([...tags, ...p.tags]), whole || !!p.whole)) || go(i + 1, tags, whole);
  };
  return go(0, new Set(), false);
}

const ids = new Set();
for(const t of [...COMMISSIONS, ...BOOKS]){
  const at = 'job ' + t.id;
  if(ids.has(t.id)) bad.push(at + ': id used twice');
  ids.add(t.id);
  if(!CHARACTERS[t.from]) bad.push(at + ': unknown customer ' + t.from);
  if(t.needs && !storyText.includes(t.needs)) bad.push(at + ': no story sets the flag ' + t.needs);
  if(t.ask){
    for(const tag of t.ask) if(!FIGURE.tagNames[tag]) bad.push(at + ': tag ' + tag + ' has no name in tagNames');
    if(!buildable(t.ask)) bad.push(at + ': no figure can show ' + t.ask.join(' + '));
    // backgrounds are offered only for a Scene, so only a Scene may ask for a setting
    const setting = t.ask.filter(g => Object.values(PARTS).some(p => p.slot === 'scene' && (p.tags || []).includes(g)));
    if(setting.length && t.kind !== 'Scene') bad.push(at + ': asks for ' + setting.join(', ') + ' but is not a Scene, so no background can be chosen');
  }
  if(t.wants && !BLOCKS[t.wants]) bad.push(at + ': unknown block ' + t.wants);
  for(const k of Object.keys(t.accepts || {})) if(k !== '*' && !BLOCKS[k]) bad.push(at + ': accepts unknown block ' + k);
  for(const x of t.texts || []){
    if(!TIERS.includes(x.tier)) bad.push(at + ': bad tier ' + x.tier);
    if(x.tone && !TONES.includes(x.tone)) bad.push(at + ': bad tone ' + x.tone);
  }
}
for(const [id, p] of Object.entries(PARTS)){
  const cut = CUTS[id];
  const src = p.src || (cut && cut.src);
  if(src && !exists(src)) bad.push('piece ' + id + ': missing file ' + src);
  if(p.natural && !PARTS[p.natural]) bad.push('piece ' + id + ': natural head ' + p.natural + ' does not exist');
  for(const tag of p.tags || []) if(!FIGURE.tagNames[tag]) bad.push('piece ' + id + ': tag ' + tag + ' has no name');
}
for(const [id, c] of Object.entries(CHARACTERS))
  if(c.portrait && !exists(c.portrait)) bad.push('person ' + id + ': missing portrait ' + c.portrait);
for(const [caption, id] of Object.entries(PICTURES)){
  if(id.includes('/')){ if(!exists(id)) bad.push('picture for "' + caption + '": missing file ' + id); }
  else if(!CUTS[id]) bad.push('picture for "' + caption + '": no piece ' + id);
  else if(!exists(CUTS[id].src)) bad.push('picture for "' + caption + '": missing file ' + CUTS[id].src);
}
for(const [id, c] of Object.entries(CUTS))
  if(c.cut && c.cut.src && !exists(c.cut.src)) bad.push('cut ' + id + ': missing scan ' + c.cut.src);

// the layouts: every box inside the frame, clear of the figure's panel and of each other
const KEYS = ['held', 'held2', 'feet', 'feet2', 'decor', 'decor2'];
for(const L of FIGURE.layouts || []){
  const at = 'layout ' + L.id, boxes = [['the figure', [L.fig, 0, 200, 300]]];
  KEYS.forEach(k => { if(!L.slots[k]) bad.push(at + ': no box for ' + k); });
  for(const [k, b] of Object.entries(L.slots)){
    if(!KEYS.includes(k)) bad.push(at + ': unknown box ' + k);
    if(b[0] < 0 || b[1] < 0 || b[0] + b[2] > L.w || b[1] + b[3] > 300) bad.push(at + ': box ' + k + ' goes outside the frame');
    boxes.push([k, b]);
  }
  if(L.fig < 0 || L.fig + 200 > L.w) bad.push(at + ': the figure goes outside the frame');
  boxes.forEach(([a, p], i) => boxes.slice(i + 1).forEach(([b, q]) => {
    if(p[0] < q[0] + q[2] && q[0] < p[0] + p[2] && p[1] < q[1] + q[3] && q[1] < p[1] + p[3]) bad.push(at + ': ' + a + ' and ' + b + ' overlap');
  }));
}
if(!(FIGURE.layouts || []).length) bad.push('no layouts');

console.log(COMMISSIONS.length + ' jobs, ' + BOOKS.length + ' books, ' + Object.keys(PARTS).length + ' figure pieces, ' + Object.keys(PICTURES).length + ' pop-up captions');
if(bad.length){ console.log(bad.join('\n')); process.exit(1); }
console.log('All good.');
