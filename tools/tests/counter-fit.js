// The counter never shrinks a card's text under 13px: tall offers get the room first, and the order book
// pages its jobs (‹ 1/2 ›) rather than squeezing them. Loads a saved game where it used to happen (week 2, Monday:
// two jobs in the book, three long offers, cards drawn at 86 in the hundred).  node tools/tests/counter-fit.js [W H] [SHOT=path]
const {chromium}=require('playwright');const fs=require('fs');
const W=+(process.argv[2]||1440),H=+(process.argv[3]||900);
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 const save=fs.readFileSync(__dirname+'/saves/tall-offers-w2d7.json','utf8');
 await p.addInitScript(s=>{if(!sessionStorage.getItem('loaded')){localStorage.clear();localStorage.setItem('typeHigh.save.v1',s);sessionStorage.setItem('loaded','1')}},save);
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1200);
 // Continue the saved game, then put any pop-up away
 await p.evaluate(()=>{const c=[...document.querySelectorAll('dialog[open] button')].find(b=>/continue/i.test(b.textContent));if(c)c.click()});await p.waitForTimeout(600);
 for(let n=0;n<10&&await p.evaluate(()=>!!document.querySelector('dialog[open]'));n++){await p.evaluate(()=>{const d=[...document.querySelectorAll('dialog[open]')].pop();const bs=[...d.querySelectorAll('button')].filter(b=>b.offsetParent&&!b.disabled);(bs.find(b=>/open the shop|carry on|turn the page/i.test(b.textContent))||bs.pop()).click()});await p.waitForTimeout(150)}
 await p.waitForTimeout(500);
 const m=await p.evaluate(()=>{const G=window.__typeHigh.G;const small=[];const sh=document.getElementById('sheet'),Z=sh.getBoundingClientRect().width/sh.offsetWidth;
  document.querySelectorAll('#offers *, #orders *').forEach(e=>{if(!e.offsetParent)return;if(![...e.childNodes].some(n=>n.nodeType===3&&n.textContent.trim().length>1))return;const r=e.getBoundingClientRect();if(!r.height)return;const k=(()=>{let k=1,n=e;const stop=document.getElementById('sheet');while(n&&n.nodeType===1&&n!==stop){const c=getComputedStyle(n);if(c.transform&&c.transform!=='none'){const m=new DOMMatrix(c.transform);k*=Math.hypot(m.a,m.b)}if(c.zoom&&c.zoom!=='1')k*=parseFloat(c.zoom)||1;if(c.scale&&c.scale!=='none')k*=parseFloat(c.scale)||1;n=n.parentElement}return k})();const fs=parseFloat(getComputedStyle(e).fontSize)*k;if(fs<12.9)small.push(Math.round(fs*10)/10+' "'+e.textContent.trim().slice(0,30)+'"')});
  const sc=[...document.querySelectorAll('#scene-counter *')].filter(e=>e.offsetParent&&e.scrollHeight>e.clientHeight+1&&/auto|scroll/.test(getComputedStyle(e).overflowY)).map(e=>e.id||e.className);
  const shown=[...document.querySelectorAll('#offers > .offer')].filter(e=>e.style.display!=='none').length,booked=[...document.querySelectorAll('#orders > .offer')].filter(e=>e.style.display!=='none').length;
  // nothing in the order book runs into its neighbour: each cell's text stays inside its own column
  const spill=[...document.querySelectorAll('#orders > .offer:not(.reprint) > *')].filter(c=>c.offsetParent&&c.scrollWidth>c.clientWidth+1).map(c=>c.textContent.trim().slice(0,20));
  return {spill,day:G.day,offers:G.offers.length,orders:G.orders.length,shown,booked,offerPager:!!document.querySelector('#counter-head .pager'),orderPager:!!document.querySelector('#orders > .pager'),small,scrollers:sc,pageScroll:document.scrollingElement.scrollHeight>innerHeight+2}});
 const ok=c=>c?'PASS':'FAIL';
 console.log(ok(m.day===7&&m.orders===2&&m.offers===3),'the saved game loaded',JSON.stringify({day:m.day,offers:m.offers,orders:m.orders}));
 console.log(ok(!m.small.length),'no text under 13px at the counter',m.small.slice(0,4).join(' · '));
 console.log(ok(!m.scrollers.length&&!m.pageScroll),'nothing scrolls',JSON.stringify(m.scrollers));
 console.log(ok(m.shown+(m.offerPager?0:0)>=1&&m.booked>=1),'offers and order book both show',JSON.stringify({shown:m.shown,booked:m.booked,offerPager:m.offerPager,orderPager:m.orderPager}));
 console.log(ok(!m.spill.length),'order book: no word runs into the next column',JSON.stringify(m.spill));
 console.log(ok(!errs.length),'no page errors',errs);
 if(process.env.SHOT)await p.screenshot({path:process.env.SHOT});
 await b.close()})();
