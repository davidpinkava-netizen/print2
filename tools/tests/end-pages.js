// The season's end never scrolls: a long list of sheets pages (‹ 1 / N ›), and every sheet can be reached.
// node tools/tests/end-pages.js [W H]
const {chromium}=require('playwright');const W=+(process.argv[2]||1440),H=+(process.argv[3]||900);
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>localStorage.clear());await p.addInitScript(v=>window.REPAGE=v,!!process.env.REPAGE);await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1200);
 const ok=c=>c?'PASS':'FAIL';
 for(const n of [3,12,40]){
  const m=await p.evaluate(async n=>{const T=window.__typeHigh,G=T.G;document.querySelectorAll('dialog[open]').forEach(d=>d.close());
   G.ledger=Array.from({length:n},(x,i)=>({day:1+(i%36),by:i%2?'you':'apprentice',paid:40+i,text:{tier:'plain',headline:'A Sheet Numbered '+(i+1)},t:T.COMMISSIONS[i%T.COMMISSIONS.length]}));G.over='season';
   T.showEnd();await new Promise(r=>setTimeout(r,700));if(window.REPAGE){window.dispatchEvent(new Event('resize'));await new Promise(r=>setTimeout(r,200))}
   const sc=document.getElementById('scene-end'),rows=[...document.getElementById('end-table').rows].slice(1);const seen=new Set();const pg=sc.querySelector('.end-pager');
   const over=[];const look=()=>{rows.forEach((r,i)=>{if(r.style.display!=='none')seen.add(i)});over.push(sc.scrollHeight-sc.clientHeight)};look();let pages=1;
   if(pg){const nx=pg.querySelector('[data-pg="1"]');while(!nx.disabled&&pages<50){nx.click();look();pages++}}
   const btn=document.getElementById('btn-newgame').getBoundingClientRect(),shR=document.getElementById('sheet').getBoundingClientRect();
   const scr=sc.getBoundingClientRect();const low=[...sc.querySelectorAll('*')].filter(e=>e.offsetParent&&e.getBoundingClientRect().bottom>scr.bottom+1).map(e=>(e.id||String(e.className).split(' ')[0]||e.tagName)+'+'+Math.round(e.getBoundingClientRect().bottom-scr.bottom)).slice(0,8);return {top:sc.scrollTop,low,over,pages,seen:seen.size,rows:rows.length,scroll:over.some(v=>v>1),overflowY:getComputedStyle(sc).overflowY,btnIn:btn.bottom<=Math.min(innerHeight,shR.bottom)+1&&btn.height>0}},n);
  console.log(ok(!m.scroll&&!/auto|scroll/.test(m.overflowY)),n,'sheets: the end screen does not scroll',JSON.stringify(m));
  console.log(ok(m.seen===m.rows),n,'sheets: every sheet reachable through the pages');
  console.log(ok(m.btnIn),n,'sheets: the button is on screen');
 }
 console.log(ok(!errs.length),'no page errors',errs);await b.close()})();
