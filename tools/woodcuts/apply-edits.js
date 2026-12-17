// Make edits from cut-editor.html part of the game.
//   node tools/woodcuts/apply-edits.js type-high-cut-edits.json
// (the file from "Download them", or the text from "Copy all my edits" saved to a file).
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
for(const [id, p] of Object.entries(data.pieces || {})){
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
