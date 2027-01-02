// The game artifact holds at most 512 files, so pieces cut after it filled up are not sent as files:
// this writes a copy of data/woodcuts.js with those pieces' pictures written into it as data: URIs.
// node tools/woodcuts/inline.js out.js   (the list is tools/woodcuts/inline.txt, one piece id a line)
const fs = require('fs'), path = require('path'), lib = require('./lib');
const ids = fs.readFileSync(path.join(__dirname, 'inline.txt'), 'utf8').split(/\s+/).filter(Boolean);
const cuts = lib.readCuts();
for(const id of ids){
  if(!cuts[id]) throw new Error('no piece ' + id);
  cuts[id].src = 'data:image/png;base64,' + fs.readFileSync(path.join(lib.R, 'assets/cuts', id + '.png')).toString('base64');
}
const head = fs.readFileSync(path.join(lib.R, 'data/woodcuts.js'), 'utf8').split('window.TYPE_HIGH_CUTS')[0];
fs.writeFileSync(process.argv[2], head + 'window.TYPE_HIGH_CUTS = ' + JSON.stringify(cuts) + ';\n');
console.log('inlined', ids.length);
