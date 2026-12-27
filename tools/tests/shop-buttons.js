const {chromium}=require('playwright');// The counter's three shop cards are buttons: Pell's and the joiner's open windows, Brandt's opens his stock. Needs the game on :4173.
const S=require('os').tmpdir()+'/';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 await p.screenshot({path:S+'shop-cards.png',clip:{x:920,y:120,width:500,height:600}});
 await p.click('[data-shop-dlg="pell-dlg"]');await p.waitForTimeout(300);
 const purse0=await p.evaluate(()=>window.__typeHigh.G.purse);
 await p.screenshot({path:S+'pell-dlg.png'});
 await p.click('#supplies .price-row');await p.waitForTimeout(300);
 const purse1=await p.evaluate(()=>window.__typeHigh.G.purse);
 console.log('pell open',await p.evaluate(()=>document.getElementById('pell-dlg').open),'purse',purse0,'->',purse1);
 await p.click('#pell-dlg [data-shop-close]');await p.waitForTimeout(200);
 await p.click('[data-shop-dlg="gear-dlg"]');await p.waitForTimeout(300);
 await p.click('#gear-list [data-gear-look]');await p.waitForTimeout(300);
 await p.screenshot({path:S+'gear-dlg.png'});
 console.log('gear side',await p.evaluate(()=>!!document.querySelector('#gear-side .piece-side')));
 await p.click('#gear-dlg [data-shop-close]');await p.waitForTimeout(200);
 console.log('closed',await p.evaluate(()=>!document.getElementById('gear-dlg').open&&!document.querySelector('.piece-side')));
 const ok=await p.evaluate(()=>true);console.log('errors',errs);await b.close();process.exit(errs.length?1:0)})();
