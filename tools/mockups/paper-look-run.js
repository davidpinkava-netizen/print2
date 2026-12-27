// NO SCROLLING: every Delivered screen fits, its button in sight (2026-12-27). Args: width height. Needs the local server on 4173.
// prints many kinds of job and checks every Delivered screen fits: nothing cut off, the button on screen
const {chromium}=require('playwright');const S=process.env.SHOTS||require('os').tmpdir()+'/';let shot=0;
const W=+process.argv[2]||1440,H=+process.argv[3]||900,tag=process.argv[4]||'';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H},deviceScaleFactor:+(process.env.DSF||1)});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 const drain=async()=>{let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{const bs=[...document.querySelectorAll('#news-btns button')];(bs.find(b=>/Anyway/.test(b.textContent))||bs.pop()).click()});await p.waitForTimeout(60)}};
 await drain();
 const ids=await p.evaluate(()=>{const T=window.__typeHigh;const seen=new Set();return T.COMMISSIONS.filter(t=>{const k=(t.book?'book':t.scene?'scene':t.ask&&t.ask.length?'fig':'plain')+(t.days>1?'L':'');if(seen.has(k)&&Math.random()>.25)return false;seen.add(k);return !T.COMMISSIONS[0].x}).slice(0,24).map(t=>t.id)});
 let bad=0,n=0,worst=null;
 for(const id of ids){
  await p.evaluate(id=>{const T=window.__typeHigh,G=T.G;G.purse=6000;G.stock.paper=60;G.stock.ink=40;G.orders=[T.offer(T.COMMISSIONS.find(t=>t.id===id))];G.offers=[];T.renderCounter();document.querySelector('#orders .offer').click()},id);
  await p.waitForTimeout(700);await drain();
  await p.evaluate(()=>{for(let k=0;k<6;k++){const b=document.querySelector('#work [data-buy-block]:not(:disabled), #work [data-buy-now]:not(:disabled)');if(b)b.click()}const t=[...document.querySelectorAll('#work .text-opt')];if(t.length)t[t.length-1].click();const s=document.getElementById('btn-self');if(!s.disabled)s.click();else document.getElementById('btn-appr').click()});
  await p.waitForTimeout(400);await drain();
  for(let d=0;d<8;d++){const on=await p.evaluate(()=>document.querySelector('#scene-result.is-active'));if(on)break;await p.evaluate(()=>{const b=document.getElementById('btn-close');if(b&&b.offsetParent)b.click();else window.__typeHigh.closeUp&&window.__typeHigh.closeUp()});await p.waitForTimeout(300);await drain();}
  while(await p.evaluate(()=>!!document.querySelector('#scene-result.is-active'))){
   n++;const m=await p.evaluate(()=>{const sc=document.querySelector('#scene-result'),bt=document.getElementById('btn-back').getBoundingClientRect(),r=sc.getBoundingClientRect();
     const th=document.getElementById('result-thesis').getBoundingClientRect(),dl=document.getElementById('result-dl').getBoundingClientRect();
     return {id:'',title:document.getElementById('result-title').textContent,len:document.querySelector('#scene-result .report').innerText.length,over:sc.scrollHeight-sc.clientHeight,btnBottom:Math.round(bt.bottom),vh:innerHeight,sceneBottom:Math.round(r.bottom),textBottom:Math.round(Math.max(th.bottom,dl.bottom)),fs:getComputedStyle(document.getElementById('result-thesis')).fontSize}});
   const off=m.over>2||m.btnBottom>m.vh||m.btnBottom>m.sceneBottom+1||m.textBottom>m.sceneBottom;
   if(off){bad++;console.log('CUT',id,JSON.stringify(m));if(!worst||m.len>worst.len){worst=m;await p.screenshot({path:S+'result-cut'+tag+'.png'})}}
   if(!worst&&m.len>900)await p.screenshot({path:S+'result-long'+tag+'.png'});
   if(await p.evaluate(()=>document.getElementById('result-svg').style.display!=='none'&&document.querySelectorAll('#sheet-top *').length>3)&&++shot===2){
     await p.addScriptTag({path:'/tmp/claude-0/s/159579083126/scratchpad/mock/inject.js'});
     const V=JSON.parse(process.env.VARIANTS);
     for(const [name,o] of Object.entries(V)){ const er=await p.evaluate(o=>{try{window.mockLook(o);window.mockLook(o);return ''}catch(e){return e.message+' '+e.stack.split('\n')[1]}},o); if(er) console.log(name,er); await p.waitForTimeout(400);
       const r=await p.evaluate(()=>{const e=document.querySelector('.mock-lift').getBoundingClientRect();return {x:e.x-14,y:e.y-14,width:e.width+28,height:e.height+28}});
       await p.screenshot({path:S+'mock-'+name+'.png',clip:r});
       if(process.env.FULL){ const q=await p.evaluate(()=>{const e=document.querySelector('.mock-paper').getBoundingClientRect();const c=document.getElementById('result-svg').getBoundingClientRect();return {x:e.x,y:e.y,width:e.width,height:e.height,cut:[c.x-e.x,c.y-e.y,c.width,c.height]}}); require('fs').writeFileSync(S+'full-'+name+'.json',JSON.stringify(q)); await p.screenshot({path:S+'full-'+name+'.png'}); await p.screenshot({path:S+'paper-'+name+'.png',clip:q}); } }
     await b.close();process.exit(0); }
   await p.evaluate(()=>document.getElementById('btn-back').click());await p.waitForTimeout(200);await drain();}
 }
 console.log('results',n,'cut',bad,'errors',errs);await b.close()})();
