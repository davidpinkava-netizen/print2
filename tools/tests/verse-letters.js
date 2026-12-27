// The hand-set letters of every ballad's verse stand side by side: none is pulled back onto the one before it (a hanging indent
// inherited by each letter's own box once printed every indented line as a black blot). Every ballad commission, every text.
// node tools/tests/verse-letters.js [W H]
const {chromium}=require('playwright');const W=+(process.argv[2]||1440),H=+(process.argv[3]||900);
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>localStorage.clear());await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1200);
 const r=await p.evaluate(async()=>{const T=window.__typeHigh;const bad=[];let n=0,lines=0;
  // the result screen shown, so the sheet is laid out as the player sees it
  document.querySelectorAll('.scene').forEach(s=>s.classList.toggle('is-active',s.id==='scene-result'));
  for(const t of T.COMMISSIONS.filter(t=>/ballad/i.test(t.kind||''))){
   for(const text of t.texts||[]){const job={by:'you',quality:'good',book:true,pic:{},t:t.id};   // no picture: only the words matter here
    T.setSheet(t,text,job);T.printSheet(job,t,false);await new Promise(r=>requestAnimationFrame(r));n++;
    for(const vl of document.querySelectorAll('#scene-result .sh-body.verse .vl')){lines++;
     const ls=[...vl.querySelectorAll('.pr-l')].map(e=>e.getBoundingClientRect());
     let back=0;for(let i=1;i<ls.length;i++)if(Math.abs(ls[i].top-ls[i-1].top)<3&&ls[i].left<ls[i-1].left+ls[i-1].width*.4)back++;
     if(back>2)bad.push(t.id+'/'+text.tier+': "'+vl.textContent.trim().slice(0,30)+'" '+back+' letters on the one before')}}}
  return {n,lines,bad}});
 const ok=c=>c?'PASS':'FAIL';
 console.log(ok(r.n>5&&r.lines>20&&!r.bad.length),'verse letters stand side by side:',r.n,'ballad sheets,',r.lines,'lines',r.bad.slice(0,6));
 console.log(ok(!errs.length),'no page errors',errs.slice(0,3));await b.close()})();
