// Write the text changes made in the playtest kit (data/playtest.js) into the game's own files.
//   node tools/apply-texts.js text-edits.json [--dry]
// The file holds the textEdits collection as { <key>: { from, to, where } } or a list of such.
// Each `from` is looked for in the game's files as written there (quotes escaped as the
// file has them); every place it is found is changed. A text not found as it stands
// (one put together from pieces: a name, a sum and a phrase) is listed, to be done by hand.
const fs = require('fs'), path = require('path');
const R = path.join(__dirname, '..');
const FILES = ['prototype2.html', 'data/type-high-content.js'];
const dry = process.argv.includes('--dry');
const raw = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const edits = (Array.isArray(raw) ? raw : Object.entries(raw).map(([k, v]) => Object.assign({ key:k }, v))).filter(e => e.from && e.to !== undefined && e.from !== e.to);
const text = Object.fromEntries(FILES.map(f => [f, fs.readFileSync(path.join(R, f), 'utf8')]));
// the ways a piece of text can be written down in a source file
const forms = s => {
  const out = new Set([s]);
  out.add(s.replace(/'/g, "\\'"));                 // inside '…'
  out.add(s.replace(/"/g, '\\"'));                 // inside "…"
  out.add(s.replace(/&/g, '&amp;').replace(/'/g, '&#39;'));   // in HTML
  out.add(s.replace(/’/g, "\\'"));
  return [...out];
};
const same = (a, b) => { // the matching form of the new text, escaped the same way
  if(a.includes("\\'") ) return b.replace(/'/g, "\\'");
  if(a.includes('\\"')) return b.replace(/"/g, '\\"');
  if(a.includes('&#39;') || a.includes('&amp;')) return b.replace(/&/g, '&amp;').replace(/'/g, '&#39;');
  return b;
};
const done = [], todo = [];
for(const e of edits){
  let n = 0;
  for(const f of FILES){
    for(const form of forms(e.from)){
      const parts = text[f].split(form);
      if(parts.length > 1){ text[f] = parts.join(same(form, e.to)); n += parts.length - 1; break; }
    }
  }
  (n ? done : todo).push(Object.assign({ n }, e));
}
if(!dry) FILES.forEach(f => fs.writeFileSync(path.join(R, f), text[f]));
done.forEach(e => console.log('changed ×' + e.n + ': ' + JSON.stringify(e.from).slice(0, 80) + ' → ' + JSON.stringify(e.to).slice(0, 80)));
todo.forEach(e => console.log('BY HAND (' + (e.where || '') + '): ' + JSON.stringify(e.from) + ' → ' + JSON.stringify(e.to)));
console.log(done.length + ' written' + (dry ? ' (dry run)' : '') + ', ' + todo.length + ' to do by hand');
