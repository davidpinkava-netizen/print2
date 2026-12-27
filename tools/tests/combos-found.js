// Combos to discover (ECONOMY.judge.secret): matched from tags, shown in the tally, written in the commonplace book when printed.
const {chromium}=require('playwright');const S=process.env.SHOTS||'';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 const out=[];const ok=(name,c)=>out.push([name,c?'PASS':'FAIL']);
 // every combo can be made from pieces that aren't Brandt-only
 const bad=await p.evaluate(()=>{const C=window.TYPE_HIGH,P=C.FIGURE.parts;return C.ECONOMY.judge.secret.filter(c=>c.needs.some(g=>!Object.values(P).some(x=>!x.retired&&!x.exclusive&&(x.tags||[]).includes(g)))).map(c=>c.name)});
 ok('every combo makeable',bad.length===0);if(bad.length)console.log(bad);
 await p.evaluate(()=>{const T=window.__typeHigh,G=T.G;const t=T.COMMISSIONS.find(t=>t.id==='n-runaway');G.parts.push('sword','eagle','crown');G.orders=[T.offer(t)];G.offers=[];T.renderCounter();[...document.querySelectorAll('button')].find(b=>/Open the job/i.test(b.textContent)).click()});
 await p.waitForTimeout(1500);
 await p.evaluate(()=>{const T=window.__typeHigh;Object.assign(T.choice.pic,{base:'man',head:'hat',side1:'crown',side2:'eagle'});T.renderWork()});await p.waitForTimeout(800);
 const tj=await p.evaluate(()=>document.getElementById('tl-judge').textContent);console.log('  tally:',tj);
 ok('tally names the combo as new',/a loyal sheet/.test(tj)&&/New/.test(tj));
 if(S) await p.screenshot({path:S+'combo-job.png'});
 await p.evaluate(()=>document.getElementById('btn-self').click());await p.waitForTimeout(600);
 ok('found recorded',await p.evaluate(()=>window.__typeHigh.G.found.includes('a loyal sheet')));
 await p.evaluate(()=>{const d=document.getElementById('news');if(d.open)[...document.querySelectorAll('#news-btns button')].pop().click()});
 await p.evaluate(()=>{const T=window.__typeHigh;T.openBox&&0;document.querySelector('[data-box]').click()});await p.waitForTimeout(300);
 await p.evaluate(()=>document.querySelector('[data-box-mode="book"]').click());await p.waitForTimeout(300);
 const pages=await p.evaluate(()=>({found:document.querySelectorAll('.book-page:not(.blank)').length,blank:document.querySelectorAll('.book-page.blank').length}));
 ok('book shows 1 found, 9 blank',pages.found===1&&pages.blank===9);
 if(S) await p.screenshot({path:S+'combo-book.png'});
 out.forEach(x=>console.log(x.join(' ')));console.log('errors',errs);await b.close();process.exit(errs.length||out.some(x=>x[1]==='FAIL')?1:0)})();
