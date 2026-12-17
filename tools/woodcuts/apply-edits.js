// Make edits from cut-editor.html part of the game.
//   node tools/woodcuts/apply-edits.js type-high-cut-edits.json
// (the file from "Download them", or the text from "Copy all my edits" saved to a file).
// Painted layers are saved as assets/cuts/paint/<id>.png; the pieces are re-cut.
const fs = require('fs'), path = require('path');
const { R, readCuts, writeCuts, build } = require('./lib');
const data = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const cuts = readCuts(), ids = [];
fs.mkdirSync(path.join(R, 'assets/cuts/paint'), { recursive:true });
for(const [id, p] of Object.entries(data.pieces || {})){
  if(p.cut && p.cut.paint && p.cut.paint.src.startsWith('data:')){
    const file = 'assets/cuts/paint/' + id + '.png';
    fs.writeFileSync(path.join(R, file), Buffer.from(p.cut.paint.src.split(',')[1], 'base64'));
    p.cut.paint.src = file;
  }
  cuts[id] = Object.assign(cuts[id] || { src:'assets/cuts/' + id + '.png' }, p);
  ids.push(id);
}
writeCuts(cuts);
build(ids.filter(id => cuts[id].cut)).then(done => console.log('applied', ids.join(' '), '· re-cut', done.length));
