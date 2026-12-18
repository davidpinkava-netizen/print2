// Make edits from cut-editor.html part of the game.
//   node tools/woodcuts/apply-edits.js type-high-cut-edits.json
// The file holds {pieces:{<id>: piece}}, as saved by the editor (kept with the artifact).
// A picture loaded into the editor (a data: URL scan) is written to assets/cuts/scans/
// or assets/portraits/scans/ first.
// Painted layers are saved as assets/cuts/paint/<id>.png; the pieces are re-cut.
// Portraits (face-<character>) go into data/portraits.js and are re-cropped
// with tools/portraits/crop.py.
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const { R, readCuts, writeCuts, build } = require('./lib');
const data = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const cuts = readCuts(), ids = [];
fs.mkdirSync(path.join(R, 'assets/cuts/paint'), { recursive:true });
const PF = path.join(R, 'data/portraits.js');
const ptext = fs.readFileSync(PF, 'utf8');
const faces = JSON.parse(ptext.slice(ptext.indexOf('{', ptext.indexOf('=')), ptext.lastIndexOf('}') + 1));
let faceIds = [];
function keepScan(dir, id, url){
  const ext = /^data:image\/jpe?g/.test(url) ? '.jpg' : '.png', file = dir + '/' + id + ext;
  fs.mkdirSync(path.join(R, dir), { recursive:true });
  fs.writeFileSync(path.join(R, file), Buffer.from(url.split(',')[1], 'base64'));
  return file;
}
for(const [id, p] of Object.entries(data.pieces || {})){
  if(p.cut && typeof p.cut.src === 'string' && p.cut.src.startsWith('data:')) p.cut.src = keepScan(id.startsWith('face-') ? 'assets/portraits/scans' : 'assets/cuts/scans', id, p.cut.src);
  if(id.startsWith('face-')){
    const c = id.slice(5), f = Object.assign({}, faces[c] || {});
    ['src','x','y','width'].forEach(k => { f[k] = p.cut[k]; });
    ['denoise','levels'].forEach(k => { if(p.cut[k]) f[k] = p.cut[k]; else delete f[k]; });
    faces[c] = f; faceIds.push(id); continue;
  }
  if(p.cut && p.cut.paint && p.cut.paint.src.startsWith('data:')){
    const file = 'assets/cuts/paint/' + id + '.png';
    fs.writeFileSync(path.join(R, file), Buffer.from(p.cut.paint.src.split(',')[1], 'base64'));
    p.cut.paint.src = file;
  }
  cuts[id] = Object.assign(cuts[id] || { src:'assets/cuts/' + id + '.png' }, p);
  ids.push(id);
}
writeCuts(cuts);
if(faceIds.length){
  const head = ptext.slice(0, ptext.indexOf('{', ptext.indexOf('=')));
  fs.writeFileSync(PF, head + '{\n' + Object.entries(faces).map(([k, v]) => '  ' + JSON.stringify(k) + ': ' + JSON.stringify(v).replace(/,"/g, ', "').replace(/":/g, '": ').replace(/\[(\d+),(\d+)\]/g, '[$1, $2]')).join(',\n') + '\n};\n');
  execFileSync('python3', [path.join(R, 'tools/portraits/crop.py')], { stdio:'inherit' });
  console.log('portraits', faceIds.join(' '));
}
const recut = ids.filter(id => cuts[id].cut);
if(recut.length) build(recut).then(done => console.log('applied', ids.join(' '), '· re-cut', done.length));
else if(ids.length) console.log('applied', ids.join(' '));
