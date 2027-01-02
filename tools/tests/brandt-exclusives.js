// Brandt's Saturday designs join his stock once shown, at his Saturday price, not to be copied; the Asked-for marks are drawn (2026-12-27).
const {chromium}=require('playwright');const S=require('os').tmpdir()+'/';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 const before=await p.evaluate(()=>{const T=window.__typeHigh;return ['base','head','held','feet','decor','border'].flatMap(T.stockIn).filter(id=>T.PARTS[id].exclusive).length});
 await p.evaluate(()=>{const T=window.__typeHigh;T.G.day=6;T.G.purse=30;T.brandtOffer()});await p.waitForTimeout(300);
 const shown=await p.evaluate(()=>window.__typeHigh.G.brandtShown.slice());
 n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 const after=await p.evaluate(()=>{const T=window.__typeHigh;return ['base','head','held','feet','decor','border'].flatMap(T.stockIn).filter(id=>T.PARTS[id].exclusive)});
 console.log('exclusives in stock before',before,'shown',shown.join(','),'after',after.join(','));
 const x=after[0];const slot=await p.evaluate(x=>window.__typeHigh.PARTS[x].slot,x);
 await p.evaluate(slot=>{document.querySelector('[data-stock]')?document.querySelector('[data-stock]').click():0},slot);
 await p.evaluate(([x,slot])=>{const b=document.createElement('button');b.dataset.stock=slot;document.body.appendChild(b);b.click();b.remove()},[x,slot]);await p.waitForTimeout(400);
 await p.evaluate(x=>document.querySelector('#box-grid [data-id="'+x+'"]').click(),x);await p.waitForTimeout(300);
 console.log(await p.evaluate(x=>({card:document.querySelector('#box-grid [data-id="'+x+'"] small').textContent,btns:[...document.querySelectorAll('#box-look .stock-row button')].map(b=>b.textContent+(b.disabled?' [off]':''))}),x));
 await p.screenshot({path:S+'excl-stock.png'});
 // tick and cross on a job
 await p.evaluate(()=>{document.getElementById('box-close').click();const T=window.__typeHigh,G=T.G;G.orders=[T.offer(T.COMMISSIONS.find(t=>t.id==='chelmsford'))];G.offers=[];T.renderCounter();document.querySelector('#orders .offer').click()});await p.waitForTimeout(1200);
 await p.screenshot({path:S+'asks-marks.png',clip:{x:1050,y:120,width:340,height:120}});
 console.log('errors',errs);await b.close()})();
