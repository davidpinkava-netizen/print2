// EARLY-WEEK BALANCE (2026-12-27). Needs the game on :4173. In week 1, jobs your box can show come more often than later;
// Hans Brandt's first order is at half price, says so, and the second is at his full price.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1200);
 let fail=0;const ok=(c,m)=>{console.log((c?'PASS ':'FAIL ')+m);if(!c)fail++};
 const share=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G,P=T.PARTS;const cov=t=>!t.ask||t.ask.every(tag=>G.parts.some(id=>P[id]&&P[id].tags.includes(tag)));
   const run=day=>{G.day=day;let c=0,n=0;for(let i=0;i<300;i++){G.offers=[];G.orders=[];T.makeOffers();G.offers.forEach(o=>{if(o.t.book)return;n++;if(cov(o.t))c++})}return c/n};
   const a=run(2),b=run(9);G.day=1;G.offers=[];T.makeOffers();return {wk1:a,wk2:b}});
 ok(share.wk1>share.wk2+0.15,'week 1 offers lean to what the box shows '+JSON.stringify(share));
 const r=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G,P=T.PARTS;G.purse=5000;
   const id=Object.keys(P).find(k=>P[k].cost>=48&&!P[k].exclusive&&!G.parts.includes(k)&&P[k].slot!=='border'&&!P[k].retired);
   T.openBox();const d=document.getElementById('box');d.open||d.showModal&&d.showModal();
   const full=P[id].cost;const before=G.purse;
   // order it the way the stock does
   const btn=document.createElement('button');btn.dataset.buyNow=id;document.body.appendChild(btn);btn.click();
   const yes=[...document.querySelectorAll('#news-btns button')].find(b=>/Order|Buy|Pay|Yes/i.test(b.textContent));yes&&yes.click();
   const paid1=before-G.purse;G.day++;
   const id2=Object.keys(P).find(k=>k!==id&&P[k].cost>=48&&!P[k].exclusive&&!G.parts.includes(k)&&P[k].slot!=='border'&&!P[k].retired);
   const b2=G.purse;btn.dataset.buyNow=id2;btn.click();const y2=[...document.querySelectorAll('#news-btns button')].find(b=>/Order|Buy|Pay|Yes/i.test(b.textContent));y2&&y2.click();
   return {full,paid1,full2:P[id2].cost,paid2:b2-G.purse,first:G.brandtFirst}});
 ok(r.paid1===Math.round(r.full/2),'first order half price '+JSON.stringify(r));
 ok(r.paid2===r.full2,'second order full price');
 ok(!errs.length,'no page errors '+errs.join(' | '));
 await b.close();process.exit(fail?1:0)})();
