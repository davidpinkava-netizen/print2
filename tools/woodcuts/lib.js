// Shared by build.js and apply-edits.js: read and write data/woodcuts.js, and cut
// pieces by running cut-editor.html in a headless browser (one cutter for everything).
const fs = require('fs'), path = require('path');
const R = path.resolve(__dirname, '../..');
const FILE = path.join(R, 'data/woodcuts.js');
function readCuts(){
  const window = {};
  new Function('window', fs.readFileSync(FILE, 'utf8'))(window);
  return window.TYPE_HIGH_CUTS;
}
function writeCuts(cuts){
  const head = fs.readFileSync(FILE, 'utf8').split('window.TYPE_HIGH_CUTS')[0];
  const ks = Object.keys(cuts);
  fs.writeFileSync(FILE, head + 'window.TYPE_HIGH_CUTS = {\n' +
    ks.map((k, i) => ' ' + JSON.stringify(k) + ': ' + JSON.stringify(cuts[k]) + (i < ks.length - 1 ? ',' : '')).join('\n') + '\n};\n');
}
// Serve the repository, open the editor in build mode, collect the cut pieces.
async function cut(ids){
  const http = require('http');
  const types = { '.html':'text/html', '.js':'text/javascript', '.png':'image/png', '.jpg':'image/jpeg', '.css':'text/css' };
  const server = http.createServer((req, res) => {
    const f = path.join(R, decodeURIComponent(req.url.split('?')[0]));
    if(!f.startsWith(R) || !fs.existsSync(f) || fs.statSync(f).isDirectory()){ res.writeHead(404); res.end(); return; }
    res.writeHead(200, { 'Content-Type':types[path.extname(f)] || 'application/octet-stream' });
    fs.createReadStream(f).pipe(res);
  }).listen(0);
  const port = server.address().port;
  const { chromium } = require('playwright');
  const b = await chromium.launch();
  try {
    const p = await b.newPage();
    await p.goto('http://localhost:' + port + '/cut-editor.html?build=' + (ids || []).join(','));
    await p.waitForFunction(() => window.__built, null, { timeout:120000 });
    const out = await p.evaluate(() => window.__built);
    if(out.error) throw new Error(out.error);
    return out;
  } finally { await b.close(); server.close(); }
}
// Cut the pieces and store the results: assets/cuts/<id>.png and the sizes in woodcuts.js.
async function build(ids){
  const cuts = readCuts(), got = await cut(ids);
  for(const [id, r] of Object.entries(got)){
    fs.writeFileSync(path.join(R, 'assets/cuts', id + '.png'), Buffer.from(r.png.split(',')[1], 'base64'));
    Object.assign(cuts[id], { w:r.w, h:r.h, ox:r.ox, oy:r.oy });
  }
  writeCuts(cuts);
  return Object.keys(got);
}
module.exports = { R, readCuts, writeCuts, cut, build };
