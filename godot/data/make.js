// Takes the whole-block orders out of the web game's content: node godot/data/make.js, then python3 godot/data/pictures.py
const fs = require('fs'), path = require('path'), root = path.join(__dirname, '..', '..'), w = {};
new Function('window', fs.readFileSync(path.join(root, 'data/type-high-content.js'), 'utf8'))(w);
const D = w.TYPE_HIGH, all = D.COMMISSIONS.filter(c => c.wants);
const orders = all.map(c => ({ id:c.id, from:c.from, kind:c.kind, line:c.line, block:c.wants, pay:c.pay,
  texts:c.texts.map(t => ({ tier:t.tier, heat:t.heat || 0, mult:t.mult || 1, tone:t.tone || '', headline:t.headline, gist:t.gist, verse:t.verse || [] })) }));
const people = {}, blocks = {};
for(const o of orders.concat({ from:'hale' }, { from:'pell' })){ const p = D.CHARACTERS[o.from]; people[o.from] = { name:p.name, she:!!p.she, standing:p.standing || '', haggle:p.payMult || 1, patience:p.patience || 2, picky:!!p.picky, trade:p.trade, sketch:p.sketch, likes:p.likes || [], dislikes:p.dislikes || [], face:!!p.portrait }; if(o.block) blocks[o.block] = { name:D.BLOCKS[o.block].name }; }
fs.writeFileSync(path.join(__dirname, 'orders.json'), JSON.stringify({ orders, people, blocks }, null, 1));
console.log(orders.length, 'orders', Object.keys(people).length, 'people', Object.keys(blocks).length, 'blocks');
