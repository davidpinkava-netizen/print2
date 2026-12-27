// HANS BRANDT'S STOCK: every figure job's asks can be found in his stock or your box, in week 1 and week 4 (2026-12-27).
// every figure job: each thing it asks for can be found in Hans Brandt's stock, or is already in your box
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 const r=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G,bad=[];let k=0;
  for(const wk of [1,4])for(const t of T.COMMISSIONS.filter(t=>t.ask&&t.ask.length&&!t.book&&!t.wants)){G.day=(wk-1)*7+1;G.orders=[T.offer(t)];k++;
    const r=T.stockCheck(t);if(r.length)bad.push('wk'+wk+' '+t.id+': '+r.join(','))}
  return {k,bad}});
 console.log('checked',r.k,'missing',r.bad.length);r.bad.slice(0,10).forEach(x=>console.log(' ',x));console.log('errors',errs);await b.close()})();
