// NO SCROLLING: every job screen fits its frame, even after the last text is clicked (2026-12-27). Needs the local server on 4173.
const {chromium}=require('playwright');const S=require('os').tmpdir()+'/';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(60)}
 const ids=await p.evaluate(()=>window.__typeHigh.COMMISSIONS.map(t=>t.id));let bad=0,small=0;
 for(const id of ids){
  await p.evaluate(id=>{const T=window.__typeHigh,G=T.G;G.orders=[T.offer(T.COMMISSIONS.find(t=>t.id===id))];G.offers=[];T.renderCounter();document.querySelector('#orders .offer').click()},id);
  await p.waitForTimeout(450);
  await p.evaluate(()=>{const t=[...document.querySelectorAll('#work .text-opt input')];if(t.length){t[t.length-1].focus();t[t.length-1].click()}});await p.waitForTimeout(350);
  const m=await p.evaluate(()=>{const fr=document.getElementById('sheet').getBoundingClientRect();const o=[];
    for(const s of ['#work .work-main','#work #texts','#work .comp-side']){const box=document.querySelector(s);if(!box||!box.offsetParent)continue;const r=box.getBoundingClientRect();const L=Math.min(r.bottom,fr.bottom);
      const mx=Math.max(0,...[...box.querySelectorAll('*')].filter(e=>e.offsetParent&&!e.closest('svg')).map(e=>e.getBoundingClientRect().bottom-L));if(mx>2)o.push(s+' over '+Math.round(mx));if(box.scrollTop)o.push(s+' scrolled '+box.scrollTop)}
    for(const s of ['#work .comp-side','#work .work-main']){const box=document.querySelector(s);if(!box||!box.offsetParent)continue;const R=box.getBoundingClientRect().right+1;
      const wide=[...box.querySelectorAll('button, p, span, dd, dt')].filter(e=>e.offsetParent&&e.getBoundingClientRect().right>R);if(wide.length)o.push(s+' too wide: '+wide[0].textContent.trim().slice(0,30))}
    const q=document.getElementById('work-quote').getBoundingClientRect();if(q.top<fr.top)o.push('quote off the top');
    const tiny=[...document.querySelectorAll('#work *')].filter(e=>e.offsetParent&&[...e.childNodes].some(n=>n.nodeType===3&&n.textContent.trim())&&parseFloat(getComputedStyle(e).fontSize)<12.9).map(e=>e.className+':'+getComputedStyle(e).fontSize);
    return {o,tiny:[...new Set(tiny)].slice(0,3)}});
  if(m.o.length){bad++;console.log('CUT',id,m.o.join('; '));if(bad<3)await p.screenshot({path:S+'cut-'+id+'.png'})}
  if(m.tiny.length){small++;if(small<4)console.log('SMALL',id,m.tiny)}
  await p.evaluate(()=>document.getElementById('btn-work-back').click());await p.waitForTimeout(100);
 }
 console.log('jobs',ids.length,'cut',bad,'small',small,'errors',errs);await b.close()})();
