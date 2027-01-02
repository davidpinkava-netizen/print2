// The block-cutter's bench for the workshop: node godot/web/bench.js [folder]
// Takes the web game's own woodcut editor (cut-editor.html, which stays as it is) and lays round it what the workshop needs: its own
// blocks, jobs and pictures, the scans it cuts from (made small), and a store the workshop reads (see scripts/bench.gd).
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const root = path.join(__dirname, '..', '..'), out = path.resolve(process.argv[2] || path.join(__dirname, '..', 'build', 'bench'));
const w = {}; for(const f of ['woodcuts', 'portraits', 'cutter', 'type-high-content']) new Function('window', 'localStorage', fs.readFileSync(path.join(root, 'data/' + f + '.js'), 'utf8'))(w, { getItem:() => null });
const json = f => JSON.parse(fs.readFileSync(path.join(root, 'godot/data/' + f), 'utf8')), book = json('orders.json'), box = json('designs.json');
const C = Object.assign({}, w.TYPE_HIGH_CUTS), T = w.TYPE_HIGH, ours = json('period_cuts.json');
for(const k in book.blocks) C[k] = Object.assign({}, C[k] || ours[k] || { name:k, w:600, h:600, ox:0, oy:0, src:'assets/cuts/' + k + '.png' }, { kind:'block', name:book.blocks[k].name });
for(const k in C){ const p = box.parts[k]; if(C[k].kind === 'ui' || (p && p.retired)) delete C[k]; }
// a picture that is a loose file with no outline yet is cut whole from itself
for(const k in C) if(!C[k].cut && C[k].kind === 'block') C[k].cut = { src:C[k].src, thr:128, poly:[[0, 0], [C[k].w, 0], [C[k].w, C[k].h], [0, C[k].h]], blur:0, minblob:1, close:0 };
fs.rmSync(out, { recursive:true, force:true }); fs.mkdirSync(path.join(out, 'bench/src'), { recursive:true });
// what was painted on a cut by hand
const painted = {}; for(const k in C){ const p = C[k].cut && C[k].cut.paint; if(p && p.src && !p.src.startsWith('data:')) painted[p.src] = 'data:image/png;base64,' + fs.readFileSync(path.join(root, p.src)).toString('base64'); }
const todo = [], src = {}, one = (f, to, big, grey) => todo.push([path.join(root, f), path.join(out, to), big, grey]);
const names = new Set([...Object.values(C).map(c => c.cut && c.cut.src), ...Object.values(w.TYPE_HIGH_PORTRAITS).map(p => p.src)].filter(s => s && !s.startsWith('data:')));
let n = 0; for(const f of names){ src[f] = 'bench/src/' + n++ + '.jpg'; one(f, src[f], 0, 1); }
const thumbs = path.join(out, 'thumbs'); fs.mkdirSync(thumbs); for(const k in C) if(C[k].src && !C[k].src.startsWith('data:')) one(C[k].src, 'thumbs/' + k + '.png', 180, 0);
for(const k in T.CHARACTERS) if(fs.existsSync(path.join(root, 'assets/portraits', k + '.jpg'))) one('assets/portraits/' + k + '.jpg', 'thumbs/face-' + k + '.png', 120, 1);
execFileSync('python3', ['-c', `
import json, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
def go(t):
    a, b, big, grey = t; im = Image.open(a)
    if grey: im = im.convert('L')
    if big: im = im.convert('RGBA') if not grey else im; im.thumbnail((big, big)); im = im.quantize(12) if not grey else im
    im.save(b, **(dict(quality=70, optimize=True) if b.endswith('.jpg') else dict(optimize=True)))
with ThreadPoolExecutor(4) as p: list(p.map(go, json.load(sys.stdin)))`], { input:JSON.stringify(todo), stdio:['pipe', 'inherit', 'inherit'] });
// the scans are laid on larger sheets, one under another, and a sheet is fetched when a cut from it is opened
const sheets = JSON.parse(execFileSync('python3', ['-c', `
import glob, json, os, sys
from PIL import Image
d = sys.argv[1]; fs = sorted(glob.glob(d + '/src/*.jpg'), key=lambda f: Image.open(f).size); out = {}; sheet = []; n = 0
def lay():
    global sheet, n
    if not sheet: return
    w = max(i.width for _, i in sheet); m = Image.new('L', (w, sum(i.height for _, i in sheet)), 255); y = 0
    for f, i in sheet: m.paste(i, (0, y)); out['bench/src/' + os.path.basename(f)] = [n, y, i.width, i.height]; y += i.height
    m.save(f'{d}/scans{n}.jpg', quality=74, optimize=True); n += 1; sheet = []
for f in fs:
    i = Image.open(f); i.load()
    if sheet and max(i.width, max(a.width for _, a in sheet)) * (i.height + sum(a.height for _, a in sheet)) > 9e6: lay()
    sheet.append((f, i))
lay(); print(json.dumps(out))`, path.join(out, 'bench')], { maxBuffer:1e8 })); let many = 0;
for(const f in src) if(sheets[src[f]]){ src[f] = sheets[src[f]]; many = Math.max(many, src[f][0] + 1); }
fs.rmSync(path.join(out, 'bench/src'), { recursive:true });
const small = k => { const f = path.join(thumbs, k + '.png'); return fs.existsSync(f) ? 'data:image/png;base64,' + fs.readFileSync(f).toString('base64') : ''; };
for(const k in C) C[k] = Object.assign({}, C[k], { src:small(k) || C[k].src });
const faces = {}; for(const k in T.CHARACTERS){ const s = small('face-' + k); if(s) faces[k] = s; }
fs.rmSync(thumbs, { recursive:true });
const jobs = o => ({ id:o.id, from:o.from, wants:o.block, ask:o.ask, accepts:o.accepts, texts:[{ headline:(o.texts[0] || {}).headline }] });
const used = new Set([...T.STORIES.map(s => s.art), ...T.ECONOMY.events.list.map(e => e.art), ...Object.values(T.ECONOMY.consequences.art)]), pics = {};
for(const a of used) if(a && a in T.PICTURES) pics[a] = T.PICTURES[a];
const js = x => JSON.stringify(x).replace(/</g, '\\u003c');
fs.writeFileSync(path.join(out, 'bench/things.js'), `window.TYPE_HIGH_CUTS = ${js(C)};\nwindow.TYPE_HIGH_PORTRAITS = ${js(w.TYPE_HIGH_PORTRAITS)};\n`);
fs.copyFileSync(path.join(root, 'data/cutter.js'), path.join(out, 'bench/cutter.js'));
fs.writeFileSync(path.join(out, 'bench/game.js'), `// what the editor asks of the game: its pieces, jobs, people and pop-ups\nwindow.TYPE_HIGH = ${js({ FIGURE:T.FIGURE, CHARACTERS:T.CHARACTERS, PICTURES:pics, GAME_POPUPS:{}, STORIES:T.STORIES.map(s => ({ id:s.id, art:s.art, thread:s.thread, title:s.title })), COMMISSIONS:book.orders.filter(o => o.weight).map(jobs), BOOKS:book.books.map(jobs),
  ECONOMY:{ events:{ list:T.ECONOMY.events.list.map(e => ({ id:e.id, art:e.art, title:e.title })) }, consequences:{ art:T.ECONOMY.consequences.art } } })};
{ const F = ${js(faces)}, S = ${js(Object.assign({}, src, painted))}; window.BENCH_FACES = F; const sheets = {};
  window.typeHighSource = async f => { const s = S[f]; if(!Array.isArray(s)) return s || f;
    const i = await (sheets[s[0]] = sheets[s[0]] || new Promise((ok, no) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => { delete sheets[s[0]]; no(Error('the scan could not be fetched')); }; i.src = 'bench/scans' + s[0] + '.jpg'; }));
    const c = document.createElement('canvas'); c.width = s[2]; c.height = s[3]; c.getContext('2d').drawImage(i, 0, -s[1]); return c.toDataURL('image/png'); }; }
`);
fs.copyFileSync(path.join(__dirname, 'bench-store.js'), path.join(out, 'bench/store.js'));
let t = fs.readFileSync(path.join(root, 'cut-editor.html'), 'utf8');
const swap = (a, b) => { if(!t.includes(a)) throw Error('the editor has changed: ' + a); t = t.replace(a, () => b); };
swap('<a href="prototype2.html" id="back">Back to the shop</a> <a href="design-lab.html" id="to-lab" style="margin-left:14px">The design lab</a>', '<button type="button" id="copy-edits" title="Everything you have changed, to paste to Claude so that it becomes part of the game">Copy my edits</button> <a href="index.html" id="back">Back to the workshop</a>');
swap('Edits are kept in this browser, and the game uses them at once.</p>', 'Edits are kept in this browser, and the workshop uses them when you go back.</p>');
t = t.replace(/<script src="data\/woodcuts\.js"><\/script>[\s\S]*?<script src="data\/type-high-content\.js"><\/script>/, () => '<script src="bench/things.js"></script>\n<script src="bench/cutter.js"></script>\n<script src="bench/game.js"></script>');
t = t.replace(/\/\/ The game is prototype2\.html[\s\S]*?\}\)\(\);\n/, '');
if(/prototype2|data\/woodcuts/.test(t.replace(/<!--[\s\S]*?-->/g, ''))) console.log('still speaks of the web game');
swap("const thumbOf = v => { if(!v) return '';", "const thumbOf = v => { if(!v) return ''; { const f = (v.match(/portraits\\/([^/.]+)\\.jpg/) || [])[1]; if(f && window.BENCH_FACES[f] && !edits['face-' + f]) return window.BENCH_FACES[f]; }");
swap("src:'assets/portraits/' + c + '.jpg', sitter", "src:window.BENCH_FACES[c] || '', sitter");
t = t.replace(/'Emblem blocks'/g, "'Whole blocks'").replace('<b>An emblem block</b>', '<b>A whole block</b>').replace(/The game now uses it\./, 'The workshop will use it.').replace('The game here uses it.', 'The workshop will use it.');
swap('the game repeats it round all four sides.</i>', 'the workshop repeats it round all four sides. A changed border is seen there only once it is made part of the game: use Copy my edits.</i>');
swap('</body>', '<script src="bench/store.js"></script>\n</body>');
fs.writeFileSync(path.join(out, 'bench.html'), t);
console.log(Object.keys(C).length, 'cuts', n, 'scans in', many, 'sheets');
