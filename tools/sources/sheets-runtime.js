(function(){
  // Load a sheet once and keep at most two decoded (they are big); cut a picture
  // out as a blob URL of its own, kept for the session.
  const sheets = new Map(), pics = new Map();
  function sheet(name){
    if(!sheets.has(name)){
      if(sheets.size >= 2) sheets.delete(sheets.keys().next().value);
      sheets.set(name, new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = () => rej(new Error('Could not load ' + name)); i.src = name; }));
    }
    return sheets.get(name);
  }
  window.typeHighSource = function(file){
    const at = window.TYPE_HIGH_SHEETS[file];
    if(!at) return Promise.resolve(file);
    if(!pics.has(file)) pics.set(file, sheet(at[0]).then(img => new Promise((res, rej) => {
      const c = document.createElement('canvas'); c.width = at[3]; c.height = at[4];
      c.getContext('2d').drawImage(img, at[1], at[2], at[3], at[4], 0, 0, at[3], at[4]);
      c.toBlob(b => b ? res(URL.createObjectURL(b)) : rej(new Error('Could not cut ' + file)), 'image/png');
    })));
    return pics.get(file);
  };
})();
