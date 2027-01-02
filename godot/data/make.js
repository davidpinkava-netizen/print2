// Takes the workshop's orders, stories and events out of the web game's content: node godot/data/make.js, then python3 godot/data/pictures.py
const fs = require('fs'), path = require('path'), root = path.join(__dirname, '..', '..'), w = {};
for(const f of ['woodcuts', 'cutter', 'type-high-content']) new Function('window', 'localStorage', fs.readFileSync(path.join(root, 'data/' + f + '.js'), 'utf8'))(w, { getItem:() => null });
const D = w.TYPE_HIGH, E = D.ECONOMY;
const all = D.COMMISSIONS;
/* The little man has his own cut here (assets/cuts/littleman.png, from Reusner's Pandora, Basel 1582, p. 48), so nobody has to
 * make do with the Devil's poppets. The web game keeps its words. */
Object.assign(D.COMMISSIONS.find(c => c.id === 'alc-homunculus'), { wants:'littleman', line:'My little man, grown in the glass. A span high, and he moves. Show him as he is: one small man, and the glass shut round him.' });
D.BLOCKS.littleman = Object.assign({}, D.BLOCKS.alcfurnace, { name:'The Little Man in the Glass', short:'little man in the glass' });
{ const s = D.STORIES.find(x => x.id === 'alc-little-man');
  s.text = s.text.replace(/Nobody in London has cut a little man.*?Put that on a sheet with his name, and/, 'Such a man in a glass was cut at Basel sixty years since, and he has the page for you to copy. Put it on a sheet with his name, and');
  s.choices[0].note = s.choices[0].note.replace("It wants the witchfinder's imps block", 'It wants a new block');
  if(!/Basel/.test(s.text) || !/new block/.test(s.choices[0].note)) throw Error('the little man'); }
const order = c => ({ id:c.id, from:c.from, kind:c.kind, line:c.line, block:c.wants || '', ask:c.ask || [], subject:c.subject || '', accepts:c.accepts || {}, first:!!c.first, pay:c.pay, paper:c.paper, ink:c.ink, due:c.due || 3, days:c.days || 1, week:c.minWeek || 0, last:c.maxWeek || 99,
  needs:c.needs || '', done:c.flagDone || '', once:!!c.once, wait:c.wait || 0, name:c.rep || 0, weight:c.weight || 1,
  texts:c.texts.map(t => ({ tier:t.tier, heat:t.heat || 0, mult:t.mult || 1, tone:t.tone || '', headline:t.headline, gist:t.gist, verse:t.verse || [] })) });
const orders = all.map(order), books = D.BOOKS.map(b => Object.assign(order(b), { book:true, story:!!b.story }));
/* Two jobs in three want a whole block, one in three a figure put together (the designer, 2027-01-02). These are the figure jobs that
 * stay; the others are put by, not deleted: weight 0 is never offered, and a kept game that has one in hand can finish it. The jobs of the
 * stories are left exactly as they are. */
const STAY = ['devil-ballad', 'n-seaman', 'n-hunt', 'n-milkmaid', 'n-cupid', 'wanton-wife', 'big-poisoner', 'n-pig', 'n-seamonster', 'n-pigface', 'murder', 'chelmsford', 'essex-witches', 'n-phoenix', 'popish-plot',
  'coals', 'n-cutlers', 'n-watch', 'n-rupert', 'n-eagle', 'grandees', 'sermon', 'n-time', 'n-lamb', 'n-wolf', 'n-alehouse', 'n-prayer', 'n-lady-charity', 'almshouses', 'catechism', 'n-almanac', 'n-smithfield', 'cordial',
  'trained-bands', 'n-putney-camp'];
for(const k of STAY) if(!orders.some(o => o.id === k && o.ask.length)) throw Error(k);
for(const o of orders) if(o.ask.length && !D.CHARACTERS[o.from].story && !STAY.includes(o.id)) o.weight = 0;
const NEW = require('./block_jobs.js'), plain = s => s.replace(/’/g, "'");
for(const [block, name, from, kind, pay, line, texts, more] of NEW)
  orders.push(Object.assign({}, orders[0], { id:'b-' + block.replace(/^(popb?|bk)/, ''), from, kind, line:plain(line), block, ask:[], subject:'', accepts:{}, first:false, pay, paper:2, ink:1, due:4, days:1, week:0, last:99, needs:'', done:'', once:false, wait:5, name:0, weight:1,
    texts:texts.map(([tier, heat, tone, headline, gist, verse]) => ({ tier, heat, mult:{ plain:1, sensational:1.5, inflammatory:2.6 }[tier], tone, headline:plain(headline), gist:plain(gist), verse:(verse || []).map(plain) })) }, more));
if(new Set(orders.map(o => o.id)).size !== orders.length) throw Error('two jobs of one name');
/* The storyline jobs' cuts of 1720 give way to cuts of the period (the designer, 2027-01-02): the pictures only, not a word of the jobs. */
const OLDER = { wfsabbath:['bksabbath', "The Witches' Ring Dance"], wfimps:['bkgifts', 'The Devil and his New-made Witches'], wffeast:['bkfeast', "The Devils' Feast"],
  wfbroom:['bkgoatflight', 'A Witch Riding to the Meeting'], wfserpent:['bkserpent', 'Witches Conjuring with a Serpent'] };
for(const o of orders.concat(books)){ if(OLDER[o.block]) o.block = OLDER[o.block][0];
  o.accepts = Object.fromEntries(Object.entries(o.accepts).map(([k, v]) => [OLDER[k] ? OLDER[k][0] : k, v])); }
for(const k in OLDER) D.BLOCKS[OLDER[k][0]] = Object.assign({}, D.BLOCKS[k], { name:OLDER[k][1] });
const people = {}, blocks = {};
for(const k of new Set(orders.map(o => o.from).concat('hale', 'pell', 'tench', 'sparrow', 'harrow', 'ashby', 'sly', 'kit', 'gilby', 'brandt').concat(books.map(b => b.from)))){ const p = D.CHARACTERS[k];
  people[k] = { name:p.name, she:!!p.she, standing:p.standing || '', haggle:p.payMult || 1, patience:p.patience || 2, shift:p.dueShift || 0, story:!!p.story, picky:!!p.picky, exact:p.exact || (p.picky ? 'strict' : 'usual'), borders:p.borders || '', decor:!!p.likesDecor, trade:p.trade, sketch:p.sketch, likes:p.likes || [], dislikes:p.dislikes || [], face:!!p.portrait }; }
for(const o of orders) if(o.block) blocks[o.block] = { name:(NEW.find(b => b[0] === o.block) || [0, (D.BLOCKS[o.block] || {}).name])[1] };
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

/* The box of designs: every piece of a figure picture, where it sits (worked out by the web game's own cutter.js), and the rules
 * the pictures are judged by. A figure's price has its own head's in it, as the web game reckons it. */
const P = D.FIGURE.parts, CU = w.TYPE_HIGH_CUTS, AT = w.TYPE_HIGH_CUTTER.placeCuts(CU, P), parts = {}, body = {};
for(const id in P){ const n = P[id].slot === 'base' && P[id].natural; if(n && P[n]) body[n] = id; }
const r3 = x => Array.isArray(x) ? x.map(r3) : typeof x === 'number' ? Math.round(x * 1e4) / 1e4 : x;
for(const id in P){ const p = P[id], c = CU[id], a = AT[id], o = { slot:p.slot, name:p.name, tags:p.tags, cost:p.cost, heat:p.heat || 0, sell:p.sell || 0, tone:p.tone || '', none:p.art === '' };
  if(p.slot === 'base' && body[p.natural] === id) o.cost += Math.round(P[p.natural].cost * (1 - (E.figure.setDiscount || 0)));
  for(const k of ['natural', 'whole', 'headFace', 'exclusive', 'sex', 'onlyFor', 'mood', 'retired', 'replacedBy', 'fancy', 'onShow', 'popup']) if(p[k] !== undefined) o[k] = p[k];
  if(!o.none){ o.src = path.basename((c && c.src) || p.src || '', '.png');
    if(p.slot === 'border') o.at = { size:c.size, corner:c.corner, turn:c.turn || 0, each:c.each || 1, w:c.w, h:c.h };
    else if(p.slot === 'scene') o.at = { w:c && c.w && c.h ? Math.round(Math.max(150, Math.min(480, 300 * c.w / c.h))) : 200, h:300 };
    else if(a){ o.at = {}; for(const k of ['x', 'y', 'w', 'h', 'ax', 'ay', 'chin', 'face', 'size']) if(a[k] !== undefined) o.at[k] = r3(a[k]); }
    else { o.at = { w:40, h:100, size:60 }; o.drawn = p.art; } }   // the sword is drawn, not cut: a stand-in of the web game's own
  parts[id] = o; }
const F = D.FIGURE, J = E.judge;
const curl = x => JSON.parse(JSON.stringify(x), (k, v) => typeof v === 'string' ? v.replace(/'/g, '’') : v);   // this game's apostrophes are curled
for(const id in parts) parts[id].name = curl(parts[id].name);
fs.writeFileSync(path.join(__dirname, 'designs.json'), JSON.stringify({ start:E.startParts.concat(E.startDecor), brandtPerDay:E.brandtPerDay, brandtFirst:E.brandtFirstOrder, early:E.early, wear:E.wear, seen:E.seen, accuracy:E.accuracy, figure:E.figure,
  goodwill:E.goodwill, headFace:w.TYPE_HIGH_CUTTER.HEAD_FACE, layouts:F.layouts, boxes:F.boxes, sideMaxW:F.sideMaxW, heldMaxW:F.heldMaxW, sceneBoxes:F.sceneBoxes, gap:F.gap, slots:F.slots.map(x => x.id), tagNames:curl(F.tagNames), judge:curl(J), parts }, null, 1));
console.log(Object.keys(parts).length, 'pieces', orders.filter(o => o.ask.length).length, 'pictures to design');
