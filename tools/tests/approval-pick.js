// You start owning three decorations (ECONOMY.startDecor); in Hans Brandt's stock several pieces can be chosen and taken on
// approval at once: they show in your box, grey, not yet yours. Needs the game on :4173.
const {chromium}=require('playwright');const S=process.env.SHOTS||'';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 const out=[];const ok=(name,c)=>out.push([name,c?'PASS':'FAIL']);
 const start=await p.evaluate(()=>{const T=window.__typeHigh;return T.ECONOMY.startDecor.map(id=>T.G.parts.includes(id))});
 ok('three decorations owned at the start',start.length===3&&start.every(Boolean));
 await p.click('[data-stock="base"]');await p.waitForTimeout(400);
 await p.click('#box-tabs [data-tab="feet"]');await p.waitForTimeout(300);
 const ids=await p.evaluate(()=>[...document.querySelectorAll('#box-grid [data-pick]')].slice(0,3).map(b=>b.dataset.pick));
 for(const id of ids){await p.click('#box-grid [data-pick="'+id+'"]');await p.waitForTimeout(120);}
 ok('foot counts the chosen',await p.evaluate(()=>/3 pieces chosen/.test(document.getElementById('box-foot').textContent)));
 if(S) await p.screenshot({path:S+'approval-chosen.png'});
 await p.click('[data-pick-take]');await p.waitForTimeout(300);
 const r=await p.evaluate(ids=>{const G=window.__typeHigh.G;return {unl:ids.every(id=>G.unlocked.includes(id)),own:ids.some(id=>G.parts.includes(id))}},ids);
 ok('taken on approval, not owned',r.unl&&!r.own);
 await p.click('#box-mode [data-box-mode="mine"]');await p.waitForTimeout(300);await p.click('#box-tabs [data-tab="feet"]');await p.waitForTimeout(300);
 ok('grey in your box',await p.evaluate(ids=>ids.every(id=>{const c=document.querySelector('#box-grid .box-card[data-id="'+id+'"]');return c&&c.classList.contains('not-mine')}),ids));
 if(S) await p.screenshot({path:S+'approval-box.png'});
 out.forEach(x=>console.log(x.join(' ')));console.log('errors',errs);await b.close();process.exit(errs.length||out.some(x=>x[1]==='FAIL')?1:0)})();
