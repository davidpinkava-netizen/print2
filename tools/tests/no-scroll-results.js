// NO SCROLLING: every Delivered screen fits, its button in sight (2026-12-27). Args: width height. Needs the local server on 4173.
// prints many kinds of job and checks every Delivered screen fits: nothing cut off, the button on screen
const {chromium}=require('playwright');const S=require('os').tmpdir()+'/';
const W=+process.argv[2]||1440,H=+process.argv[3]||900,tag=process.argv[4]||'';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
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
   n++;await p.waitForTimeout(700);const m=await p.evaluate(()=>{const sc=document.querySelector('#scene-result'),bt=document.getElementById('btn-back').getBoundingClientRect(),r=sc.getBoundingClientRect();
     const th=document.getElementById('result-thesis').getBoundingClientRect(),dl=document.getElementById('result-dl').getBoundingClientRect(),sh=document.querySelector('#scene-result .result-wrap > .broadside').getBoundingClientRect(),cv=document.querySelector('#scene-result canvas.pr-paper'),cr=cv?cv.getBoundingClientRect():sh,fr=(sc.closest('.sheet')||sc).getBoundingClientRect();
     return {id:'',title:document.getElementById('result-title').textContent,len:document.querySelector('#scene-result .report').innerText.length,over:sc.scrollHeight-sc.clientHeight,btnBottom:Math.round(bt.bottom),vh:innerHeight,sceneBottom:Math.round(r.bottom),textBottom:Math.round(Math.max(th.bottom,dl.bottom)),sheetBottom:Math.round(Math.max(sh.bottom,cr.bottom)),sheetTop:Math.round(Math.min(sh.top,cr.top)),sheetL:Math.round(Math.min(sh.left,cr.left)),sheetR:Math.round(Math.max(sh.right,cr.right)),frameTop:Math.round(Math.max(fr.top,0)),frameL:Math.round(Math.max(fr.left,0)),frameR:Math.round(Math.min(fr.right,innerWidth)),frameBottom:Math.round(Math.min(fr.bottom,innerHeight)),fs:getComputedStyle(document.getElementById('result-thesis')).fontSize}});
   const off=m.sheetBottom>m.frameBottom+1||m.sheetTop<m.frameTop-1||m.sheetL<m.frameL-1||m.sheetR>m.frameR+1||m.over>2||m.btnBottom>m.vh||m.btnBottom>m.sceneBottom+1||m.textBottom>m.sceneBottom;
   if(off){bad++;console.log('CUT',id,JSON.stringify(m));if(!worst||m.len>worst.len){worst=m;await p.screenshot({path:S+'result-cut'+tag+'.png'})}}
   if(!worst&&m.len>900)await p.screenshot({path:S+'result-long'+tag+'.png'});
   if(process.env.ALLSHOTS)await p.screenshot({path:S+'res'+tag+'-'+n+'.png'});
   await p.evaluate(()=>document.getElementById('btn-back').click());await p.waitForTimeout(200);await drain();}
 }
 console.log('results',n,'cut',bad,'errors',errs);await b.close()})();
