// The Box's detail panel never cuts off its buttons: for every piece in your box and in Brandt's stock, every tab,
// the panel's buttons sit whole inside it (the picture gives up height first, then the text tightens, never under 13px).
// node tools/tests/box-fit.js [W H]
const {chromium}=require('playwright');const W=+(process.argv[2]||1440),H=+(process.argv[3]||900);
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>localStorage.clear());await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1200);
 await p.evaluate(()=>document.querySelectorAll('dialog[open]').forEach(d=>d.close()));
 const r=await p.evaluate(async()=>{const T=window.__typeHigh,G=T.G;G.day=9;G.purse=10;const bad=[];let n=0;
  // with Brandt free today, and with today's order already taken (the Order button's note runs to three lines)
  for(const busy of [false,true])for(const mode of ['brandt','mine']){G.brandt=busy?{day:G.day,n:99}:null;T.openBox(null,mode);await new Promise(r=>setTimeout(r,200));
   const tabs=[...document.querySelectorAll('#box [data-tab], #box [data-box-tab]')].filter(t=>t.offsetParent);
   for(const tab of tabs.length?tabs:[null]){if(tab){tab.click();await new Promise(r=>setTimeout(r,150))}
    const ids=[...document.querySelectorAll('#box-grid [data-id]')].map(c=>c.dataset.id);
    for(const id of ids){const c=document.querySelector('#box-grid [data-id="'+id+'"]');if(!c)continue;c.click();await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)));await new Promise(r=>setTimeout(r,30));n++;
     const L=document.getElementById('box-look'),q=L.getBoundingClientRect();
     const cut=[...L.querySelectorAll('button')].filter(x=>x.offsetParent).filter(x=>{const z=x.getBoundingClientRect();return z.bottom>q.bottom+1||z.top<q.top-1});
     const small=[...L.querySelectorAll('*')].filter(e=>e.offsetParent&&[...e.childNodes].some(t=>t.nodeType===3&&t.textContent.trim())&&parseFloat(getComputedStyle(e).fontSize)<12.9);
     if(cut.length||small.length)bad.push((G.brandt?'busy/':'')+mode+'/'+(tab?tab.textContent.trim():'')+'/'+id+': '+cut.map(x=>x.textContent.trim().slice(0,20)).join(', ')+(small.length?' small:'+small.length:''))}}}
  return {n,bad}});
 const ok=c=>c?'PASS':'FAIL';
 console.log(ok(r.n>20&&!r.bad.length),'Box detail: every button whole, nothing under 13px, over',r.n,'pieces',r.bad.length,r.bad.slice(0,6));
 console.log(ok(!errs.length),'no page errors',errs);await b.close()})();
