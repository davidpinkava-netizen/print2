#!/usr/bin/env node
/* Checks the game's content for broken references, with no browser:
 *   node tools/check-content.js
 * - every job comes from a known person, asks for tags that exist, and can
 *   actually be built from the figure pieces (one per slot);
 * - emblem jobs want blocks that exist;
 * - every figure piece's picture file exists, and its natural head too;
 * - every pop-up caption points at a picture that exists;
 * - every described Picture Library entry still has the picture it was described from.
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

// can one picture show every tag asked for? One piece per slot (background, body, head, decoration),
// plus symbols and creatures in the side boxes (two with a background, four without). Pieces with the
// same tags are one choice, so the search stays small.
function buildable(ask, scene){
  const want = new Set(ask);
  const opts = slot => {
    const seen = new Map();
    for(const [, p] of Object.entries(PARTS)) if(p.slot === slot){
      const tags = (p.tags || []).filter(g => want.has(g)).sort();
      const key = tags.join('+') + (p.whole ? '|w' : '');
      if(!seen.has(key)) seen.set(key, { tags, whole:!!p.whole });
    }
    return [...seen.values()];
  };
  const slots = ['scene', 'base', 'head', 'decor'];
  const side = opts('held').concat(opts('feet')).filter(o => o.tags.length);
  const nSide = scene ? (FIGURE.sceneBoxes || []).filter(k => /^side/.test(k)).length : 4;
  const go = (i, tags, whole) => {
    if(i === slots.length){
      const left = ask.filter(g => !tags.has(g));
      const pick = (n, have) => left.every(g => have.has(g)) || (n > 0 && side.some(o => o.tags.some(g => !have.has(g)) && pick(n - 1, new Set([...have, ...o.tags]))));
      return pick(nSide, new Set(tags));
    }
    const s = slots[i];
    if(whole && s === 'head') return go(i + 1, tags, whole);
    return opts(s).some(o => go(i + 1, new Set([...tags, ...o.tags]), whole || o.whole));
  };
  return go(0, new Set(), false);
}

if(buildable(['book','sword','ship','dagger','death'], true) || !buildable(['book','sword','ship','dagger'], false)) bad.push('self-check: buildable() miscounts the side boxes');
const ids = new Set();
for(const t of [...COMMISSIONS, ...BOOKS]){
  const at = 'job ' + t.id;
  if(ids.has(t.id)) bad.push(at + ': id used twice');
  ids.add(t.id);
  if(!CHARACTERS[t.from]) bad.push(at + ': unknown customer ' + t.from);
  if(t.needs && !storyText.includes(t.needs)) bad.push(at + ': no story sets the flag ' + t.needs);
  if(t.ask){
    for(const tag of t.ask) if(!FIGURE.tagNames[tag]) bad.push(at + ': tag ' + tag + ' has no name in tagNames');
    if(!buildable(t.ask, t.kind === 'Scene')) bad.push(at + ': no figure can show ' + t.ask.join(' + '));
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
  if(c.cut && c.cut.src && !/^data:/.test(c.cut.src) && !exists(c.cut.src)) bad.push('cut ' + id + ': missing scan ' + c.cut.src);
// news events: the game finds one by its id, so a second with the same id is never seen
// what a job asks for, the game must be able to offer: a piece for each thing asked, not one only Brandt sells
for(const t of window.TYPE_HIGH.COMMISSIONS){
  for(const g of t.ask || []){
    if(!Object.entries(PARTS).some(([, p]) => (p.tags || []).includes(g) && !p.exclusive && (!p.onlyFor || t.ask.includes(p.onlyFor))))
      bad.push('job ' + t.id + ': nothing the game can offer shows ' + g);
  }
}
const evIds = new Set();
for(const ev of (window.TYPE_HIGH.ECONOMY.events || {}).list || []){
  if(evIds.has(ev.id)) bad.push('event ' + ev.id + ': id used twice');
  evIds.add(ev.id);
}

// the layouts: columns left to right, one of them the figure; every box once
const KEYS = ['side1', 'side2', 'side3', 'side4', 'decor', 'decor2'];
for(const L of FIGURE.layouts || []){
  const at = 'layout ' + L.id, cols = L.columns || [], used = cols.filter(Array.isArray).flat();
  if(cols.filter(c => c === 'figure').length !== 1) bad.push(at + ': needs the figure exactly once');
  cols.forEach(c => { if(c !== 'figure' && !Array.isArray(c)) bad.push(at + ': a column must be \'figure\' or a list of boxes'); });
  cols.filter(Array.isArray).forEach(c => {
    if(c.some(k => k.startsWith('decor')) && c.length !== 1) bad.push(at + ': a decoration box stands in a column of its own');
    if(c.length < 1 || c.length > 2) bad.push(at + ': a column holds one or two boxes');
  });
  KEYS.forEach(k => { const n = used.filter(x => x === k).length; if(n !== 1) bad.push(at + ': box ' + k + ' appears ' + n + ' times'); });
  used.forEach(k => { if(!KEYS.includes(k)) bad.push(at + ': unknown box ' + k); });
}
for(const k of ['side', 'decor']) if(!(FIGURE.boxes && FIGURE.boxes[k] && FIGURE.boxes[k][0] > 0 && FIGURE.boxes[k][1] > 0)) bad.push('FIGURE.boxes.' + k + ' needs a width and a height');
(FIGURE.sceneBoxes || []).forEach(k => { if(!KEYS.includes(k)) bad.push('sceneBoxes: unknown box ' + k); });
if(!(FIGURE.layouts || []).length) bad.push('no layouts');

// Picture Library: a description is tied to the picture it was written from (fp: the
// first 12 hex digits of the file's SHA-1). A picture recut or a title shifted onto the
// wrong file shows up here.
{
  const crypto = require('crypto');
  const lib = fs.readFileSync(path.join(root, 'data/library.js'), 'utf8');
  const items = JSON.parse(lib.slice(lib.indexOf('['), lib.lastIndexOf(']') + 1));
  items.filter(x => x.fp).forEach(x => {
    if(!exists(x.file)) return bad.push('library: ' + x.file + ' is missing');
    const h = crypto.createHash('sha1').update(fs.readFileSync(path.join(root, x.file))).digest('hex').slice(0, 12);
    if(h !== x.fp) bad.push('library: ' + x.file + ' has changed since it was described (' + x.title + ')');
  });
}

console.log(COMMISSIONS.length + ' jobs, ' + BOOKS.length + ' books, ' + Object.keys(PARTS).length + ' figure pieces, ' + Object.keys(PICTURES).length + ' pop-up captions');
if(bad.length){ console.log(bad.join('\n')); process.exit(1); }
console.log('All good.');
