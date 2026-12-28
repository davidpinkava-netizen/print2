// Takes the workshop's orders, stories and events out of the web game's content: node godot/data/make.js, then python3 godot/data/pictures.py
const fs = require('fs'), path = require('path'), root = path.join(__dirname, '..', '..'), w = {};
new Function('window', fs.readFileSync(path.join(root, 'data/type-high-content.js'), 'utf8'))(w);
const D = w.TYPE_HIGH, E = D.ECONOMY;
// two orders the stories need that asked for a figure of your own design: here each has a whole cut
const WHOLE = { 'wf-sheet':'popwitchbeast', 'sceptic-sermon':'poppreacher' };
const NAMES = { popwitchbeast:'Two Witches and Their Beast', poppreacher:'A Minister with His Book' };
const all = D.COMMISSIONS.filter(c => c.wants || WHOLE[c.id]);
/* The little man has his own cut here (assets/cuts/littleman.png, from Reusner's Pandora, Basel 1582, p. 48), so nobody has to
 * make do with the Devil's poppets. The web game keeps its words. */
Object.assign(D.COMMISSIONS.find(c => c.id === 'alc-homunculus'), { wants:'littleman', line:'My little man, grown in the glass. A span high, and he moves. Show him as he is: one small man, and the glass shut round him.' });
D.BLOCKS.littleman = Object.assign({}, D.BLOCKS.alcfurnace, { name:'The Little Man in the Glass', short:'little man in the glass' });
{ const s = D.STORIES.find(x => x.id === 'alc-little-man');
  s.text = s.text.replace(/Nobody in London has cut a little man.*?Put that on a sheet with his name, and/, 'Such a man in a glass was cut at Basel sixty years since, and he has the page for you to copy. Put it on a sheet with his name, and');
  s.choices[0].note = s.choices[0].note.replace("It wants the witchfinder's imps block", 'It wants a new block');
  if(!/Basel/.test(s.text) || !/new block/.test(s.choices[0].note)) throw Error('the little man'); }
const order = c => ({ id:c.id, from:c.from, kind:c.kind, line:c.line, block:c.wants || WHOLE[c.id] || '', pay:c.pay, paper:c.paper, ink:c.ink, due:c.due || 3, days:c.days || 1, week:c.minWeek || 0, last:c.maxWeek || 99,
  needs:c.needs || '', done:c.flagDone || '', once:!!c.once, wait:c.wait || 0, name:c.rep || 0, weight:c.weight || 1,
  texts:c.texts.map(t => ({ tier:t.tier, heat:t.heat || 0, mult:t.mult || 1, tone:t.tone || '', headline:t.headline, gist:t.gist, verse:t.verse || [] })) });
const orders = all.map(order), books = D.BOOKS.map(b => Object.assign(order(b), { book:true, story:!!b.story }));
const people = {}, blocks = {};
for(const k of new Set(orders.map(o => o.from).concat('hale', 'pell', 'tench', 'sparrow', 'harrow', 'ashby', 'sly', 'kit', 'gilby', 'brandt').concat(books.map(b => b.from)))){ const p = D.CHARACTERS[k];
  people[k] = { name:p.name, she:!!p.she, standing:p.standing || '', haggle:p.payMult || 1, patience:p.patience || 2, shift:p.dueShift || 0, story:!!p.story, picky:!!p.picky, trade:p.trade, sketch:p.sketch, likes:p.likes || [], dislikes:p.dislikes || [], face:!!p.portrait }; }
for(const o of orders) blocks[o.block] = { name:(D.BLOCKS[o.block] || {}).name || NAMES[o.block] };
fs.writeFileSync(path.join(__dirname, 'orders.json'), JSON.stringify({ orders, books, people, blocks }, null, 1));

/* The stories, the fortunes and what sheets do in the world. */
const art = c => { const p = D.PICTURES[c]; return !p ? '' : p.startsWith('assets/portraits/') ? 'face:' + path.basename(p, '.jpg') : p.startsWith('assets/') ? '' : p; };
const list = x => [].concat(x || []);
const eff = e => { const o = Object.assign({}, e); for(const k of ['flag', 'unflag', 'gone', 'meet']) if(o[k]) o[k] = list(o[k]); if(o.unless) o.unless = { chance:o.unless.chance, effect:eff(o.unless.effect) }; return o; };
const choice = c => ({ label:c.label, note:c.note || '', if:c.if || {}, effect:eff(c.effect || {}) });
const stories = D.STORIES.map(s => { const n = Object.assign({}, s.when);
  n.dayFrom = n.dayFrom ? n.dayFrom - 1 : 0;   // here days count from 0
  return { id:s.id, thread:s.thread, who:s.who || '', when:n, title:s.title, art:art(s.art), text:s.text, choices:s.choices.map(choice) }; });
stories.find(s => s.id === 'alc-little-man').art = 'littleman';
const fortunes = E.events.list.map(e => ({ id:e.id, needs:e.needs || {}, bad:e.kind === 'misfortune', weight:e.weight, title:e.title, art:art(e.art), text:e.text, effect:eff(e.effect || {}), choices:(e.choices || []).map(choice) }));
const C = D.ECONOMY.consequences, world = {};
for(const k in C.stages) world[k] = { art:art(C.art[k]), stages:C.stages[k] };
fs.writeFileSync(path.join(__dirname, 'stories.json'), JSON.stringify({ stories, fortunes, world, colours:E.colours, gear:E.gear }, null, 1));
console.log(orders.length, 'orders', Object.keys(people).length, 'people', Object.keys(blocks).length, 'blocks', stories.length, 'stories', fortunes.length, 'fortunes');
const no = stories.concat(fortunes).filter(s => !s.art).map(s => s.id); if(no.length) console.log('without a picture:', no.join(', '));
