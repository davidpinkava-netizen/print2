// The jobs for pieces that had none (turkey, ale, watch, May hare, reapers) and for the familiars as animals (cat, toad, raven, owl, serpent) open with the piece asked for on offer and no page errors. Needs the game on :4173.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 for(const id of ['n-turkey','n-alehouse','n-watch','n-maygames','n-reapers','n-cat','n-toadstone','n-raven','n-owl','n-serpent','n-windmill']){
  const r=await p.evaluate(id=>{const T=window.__typeHigh,G=T.G,t=T.COMMISSIONS.find(t=>t.id===id);const o=T.offer(t);G.orders=[o];G.offers=[];T.renderCounter();
    [...document.querySelectorAll('button')].find(b=>/Open the job/i.test(b.textContent)).click();
    return {asks:t.ask.join('+'),line:(document.querySelector('.asks')||{}).textContent}},id);
  console.log(id,JSON.stringify(r));
  await p.evaluate(()=>{const b=[...document.querySelectorAll('button')].find(b=>/Leave it for now/i.test(b.textContent));b&&b.click()});await p.waitForTimeout(200);
 }
 console.log('errors',errs);await b.close();process.exit(errs.length?1:0)})();
