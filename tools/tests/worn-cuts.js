// Cuts wear out (ECONOMY.wear): a piece printed `worn` times prints broken and costs the sheet; recut at the bench or
// ordered fresh from Brandt, it's new again. Needs the game on :4173.
const {chromium}=require('playwright');const S=process.env.SHOTS||'';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 const out=[];const ok=(name,c)=>out.push([name,c?'PASS':'FAIL']);
 // eight sheets already printed with the gentleman figure and a book
 await p.evaluate(()=>{const T=window.__typeHigh,G=T.G,t=T.COMMISSIONS.find(t=>t.id==='n-legacy');
   for(let i=0;i<8;i++) G.ledger.push({day:G.day,t,text:t.texts[0],pic:{kind:'figure',base:'man',head:'hat',side1:'book',scene:'noscene'},by:'you',quality:'good',gross:10,heatDelta:0,tones:{},book:false});});
 const r=await p.evaluate(()=>{const T=window.__typeHigh;return {man:T.runsOf('man'),book:T.runsOf('book'),worn:T.wornOf({kind:'figure',base:'man',head:'hat',side1:'book'})}});
 ok('eight runs counted',r.man===8&&r.book===8);ok('worn at eight',r.worn.includes('man')&&r.worn.includes('book'));
 // a job using them: the tally shows the worn row, and the sheet sells less
 await p.evaluate(()=>{const T=window.__typeHigh,G=T.G;const t=T.COMMISSIONS.find(t=>t.id==='n-runaway');G.orders=[T.offer(t)];G.offers=[];T.renderCounter();[...document.querySelectorAll('button')].find(b=>/Open the job/i.test(b.textContent)).click()});
 await p.waitForTimeout(1500);
 await p.evaluate(()=>{const T=window.__typeHigh;T.choice.pic.base='man';T.choice.pic.head='hat';T.renderWork()});await p.waitForTimeout(800);
 const tw=await p.evaluate(()=>{const r=document.getElementById('tl-worn');return r&&r.style.display!=='none'?r.textContent:''});
 ok('tally shows worn cuts',/worn/.test(tw));console.log('  tally:',tw);
 ok('worn pieces drawn broken',await p.evaluate(()=>!!document.querySelector('[filter="url(#th-worn)"]')));
 if(S) await p.screenshot({path:S+'worn-job.png'});
 // recut the gentleman at the bench from the Box
 await p.evaluate(()=>{document.querySelector('[data-box="base"]').click()});await p.waitForTimeout(400);
 await p.evaluate(()=>{document.querySelector('#box-grid .box-card[data-id="man"]').click()});await p.waitForTimeout(300);
 ok('box says worn',await p.evaluate(()=>/worn: printed 8 times/.test(document.getElementById('box-look').textContent)));
 if(S) await p.screenshot({path:S+'worn-box.png'});
 ok('no bench recut for a piece',await p.evaluate(()=>!document.querySelector('#box-look [data-recut="man"][data-how="bench"]')));
 const purse0=await p.evaluate(()=>{window.__typeHigh.G.purse=400;return 400});
 await p.evaluate(()=>{document.querySelector('#box-look [data-recut="man"][data-how="order"]').click()});await p.waitForTimeout(300);
 ok('ordered fresh, paid',await p.evaluate(p0=>window.__typeHigh.runsOf('man')===0&&window.__typeHigh.G.purse<p0,purse0));
 // he cuts one a day: the book has to wait
 await p.evaluate(()=>{document.querySelector('#box-tabs [data-tab="held"]').click()});await p.waitForTimeout(300);
 await p.evaluate(()=>{document.querySelector('#box-grid .box-card[data-id="book"]').click()});await p.waitForTimeout(300);
 ok('second order waits for tomorrow',await p.evaluate(()=>document.querySelector('#box-look [data-recut="book"][data-how="order"]').disabled));
 out.forEach(x=>console.log(x.join(' ')));console.log('errors',errs);await b.close();process.exit(errs.length||out.some(x=>x[1]==='FAIL')?1:0)})();
