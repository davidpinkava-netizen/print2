// Re-cut woodcut pieces from their sources.  node tools/woodcuts/build.js [id ...]
// With no ids, every piece that has an outline. Needs Playwright with Chromium.
require('./lib').build(process.argv.slice(2)).then(ids => console.log('cut', ids.length, 'pieces:', ids.join(' ')))
  .catch(e => { console.error(e.message); process.exit(1); });
