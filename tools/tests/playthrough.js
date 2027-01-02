// Plays whole games through the screens like a player (seeded choices) and reports anything odd:
// page errors, "undefined"/"NaN" in text, page scrolling, greyed buttons that don't say why, stuck screens.
// node tools/tests/playthrough.js [seeds=3] [W H]
const {chromium}=require('playwright');
const SEEDS=+(process.argv[2]||3),W=+(process.argv[3]||1440),H=+(process.argv[4]||900);
(async()=>{const b=await chromium.launch();let fails=0;
for(let seed=+(process.env.SEED||1);seed<=(process.env.SEED?+process.env.SEED:SEEDS);seed++){
 const p=await b.newPage({viewport:{width:W,height:H}});const found=new Map();const shots=[];const note=(k,v)=>{if(!found.has(k)){found.set(k,v);const kind=k.replace(/["(].*$/,'').replace(/\d+/g,'#');if(process.env.SHOTS&&!shots.includes(kind)){shots.push(kind);const f=process.env.SHOTS+'/find-'+seed+'-'+shots.length+'.png';p.screenshot({path:f}).catch(()=>{});console.log('  SHOT '+f+' = '+k.slice(0,80))}}};
 p.on('pageerror',e=>note('pageerror: '+e.message,''));p.on('console',m=>{if(m.type()==='error'&&!/fonts|favicon|net::/.test(m.text()))note('console: '+m.text().slice(0,160),'')});
 await p.addInitScript(s=>{let x=s*7919;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();},seed);
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1200);
 let r=seed*104729;const rnd=n=>Math.floor((r=(r*1103515245+12345)%2147483648)/65536)%n;
 let prevAct='',last='',same=0,steps=0,jobs=0,ended=false;
 for(;steps<900;steps++){
  const probe=()=>p.evaluate(()=>{const T=window.__typeHigh,G=T.G,sc=(document.querySelector('.scene.is-active')||{}).id,dl=[...document.querySelectorAll('dialog[open]')].pop();
   const txt=document.body.innerText;const bad=(txt.match(/[^\n]{0,40}\b(undefined|NaN|\[object|null)\b[^\n]{0,40}/)||[])[0];
   const se=[...document.querySelectorAll('body *')].find(e=>(e.offsetParent||e.tagName==='DIALOG')&&/auto|scroll/.test(getComputedStyle(e).overflowY)&&e.scrollHeight>e.clientHeight+2);const scroll=document.scrollingElement.scrollHeight>innerHeight+2?'the page ('+document.scrollingElement.scrollHeight+' > '+innerHeight+')':se?(se.id||String(se.className).split(' ')[0]||se.tagName)+' ('+se.scrollHeight+' > '+se.clientHeight+')':'';
   // a button cut off by the edge of a box that hides its overflow
   const cut=[];document.querySelectorAll('button').forEach(b=>{if(!b.offsetParent||cut.length>3||b.closest('.forme-stage, .forme-proof'))return;const r=b.getBoundingClientRect();if(!r.height)return;let n=b.parentElement;while(n&&n!==document.body){const c=getComputedStyle(n);if(c.display!=='contents'&&/hidden|clip/.test(c.overflowY+c.overflowX)){const q=n.getBoundingClientRect();if(r.bottom>q.bottom+2||r.top<q.top-2||r.right>q.right+2||r.left<q.left-2){if(!n.closest('.forme-stage, .forme-proof'))cut.push('"'+(b.textContent.trim()||b.getAttribute('aria-label')||'').slice(0,30)+'" in '+(n.id||String(n.className).split(' ')[0]));break}}n=n.parentElement}});
   const mute=[...document.querySelectorAll('button:disabled')].filter(b=>b.offsetParent&&!b.title&&!b.getAttribute('aria-describedby')&&!b.querySelector('small')&&!/\(.+\)/.test(b.textContent)&&!(b.nextElementSibling&&b.nextElementSibling.tagName==='P')&&!/^[‹›<>]$/.test(b.textContent.trim())).map(b=>b.textContent.trim().slice(0,40));
   const small=[];const sh=document.getElementById('sheet'),Z=sh.getBoundingClientRect().width/(sh.offsetWidth||1)||1;document.querySelectorAll('body *').forEach(e=>{if(small.length>4||!e.offsetParent||e.closest('footer, .colophon, svg, .forme-stage, .forme-proof, .proof-box, .ps-proof, .broadside, .hero-sheet, .lab, #playtest, .sheet-proof, canvas'))return;const own=[...e.childNodes].some(n=>n.nodeType===3&&n.textContent.trim().length>1);if(!own)return;const cs=getComputedStyle(e);if(cs.visibility==='hidden'||+cs.opacity===0)return;const r=e.getBoundingClientRect();if(!r.width||r.bottom<0||r.top>innerHeight)return;const k=(()=>{let k=1,n=e;const stop=document.getElementById('sheet');while(n&&n.nodeType===1&&n!==stop){const c=getComputedStyle(n);if(c.transform&&c.transform!=='none'){const m=new DOMMatrix(c.transform);k*=Math.hypot(m.a,m.b)}if(c.zoom&&c.zoom!=='1')k*=parseFloat(c.zoom)||1;if(c.scale&&c.scale!=='none')k*=parseFloat(c.scale)||1;n=n.parentElement}return k})();const fs=parseFloat(cs.fontSize)*k;if(fs<12.9){let why=[],n=e;while(n&&n!==document.body){const c=getComputedStyle(n);if(c.transform!=='none')why.push((n.id||String(n.className).split(' ')[0])+':'+c.transform.slice(0,26));if(c.zoom&&c.zoom!=='1')why.push((n.id||String(n.className).split(' ')[0])+':zoom '+c.zoom);n=n.parentElement}small.push(Math.round(fs*10)/10+'px: '+(e.className||e.tagName)+' "'+e.textContent.trim().slice(0,40)+'" css '+cs.fontSize+' '+why.join(','))}});
   return {cut,small,sc,dl:dl?dl.id||dl.className:'',day:G.day,purse:G.purse,bad,scroll,mute,dlText:dl?dl.innerText.slice(0,80):''}});
  let st=await probe();
  if(st.scroll||st.cut.length||st.small.length){await p.waitForTimeout(900);const st2=await probe();st.scroll=st2.scroll;st.cut=st2.cut.filter(c=>st.cut.includes(c));st.small=st2.small.filter(c=>st.small.includes(c));st.sc=st2.sc;st.dl=st2.dl}
  const where=`w${Math.ceil(st.day/6)} d${st.day} ${st.sc}${st.dl?' ['+st.dl+']':''}`;
  if(st.bad)note('odd text: '+st.bad.trim(),where);
  if(st.scroll)note('scrolls: '+st.scroll+' on '+st.sc+(st.dl?' ['+st.dl+']':''),where);
  if(st.small.length&&process.env.DIAG&&!globalThis.diagDone){globalThis.diagDone=1;const d=await p.evaluate(async()=>{const T=window.__typeHigh,G=T.G,o=[...document.querySelectorAll('#offers > .offer')].map(e=>getComputedStyle(e).transform.slice(7,12)+' h'+e.offsetHeight);const box=document.getElementById('offers');const before={o,box:box.clientHeight,sh:box.scrollHeight,orders:G.orders.length,running:G.running.length,offers:G.offers.map(x=>x.t.id),dl:!!document.querySelector('dialog[open]'),anim:getComputedStyle(document.querySelector('.scene.is-active')).transform};T.renderCounter();await new Promise(r=>setTimeout(r,400));const after=[...document.querySelectorAll('#offers > .offer')].map(e=>getComputedStyle(e).transform.slice(7,12)+' h'+e.offsetHeight);return JSON.stringify({before,after,save:localStorage.getItem('typeHigh.save.v1')})});require('fs').writeFileSync('/tmp/claude-0/s/159579083126/scratchpad/small-save.json',JSON.parse(d).save);console.log('DIAG',where,d.slice(0,400))}
  st.small.forEach(m=>note('small text '+m,where));
  if(process.env.DIAG&&st.cut.some(c=>/box-look/.test(c))&&!globalThis.boxDone){globalThis.boxDone=1;const d=await p.evaluate(()=>{const L=document.getElementById('box-look'),q=L.getBoundingClientRect();return JSON.stringify({h:Math.round(q.height),sh:L.scrollHeight,kids:[...L.children].map(c=>(c.className||c.tagName)+':'+c.offsetHeight),fs:[...L.querySelectorAll('*')].map(e=>getComputedStyle(e).fontSize).filter((v,i,a)=>a.indexOf(v)===i),text:L.innerText.slice(0,500)})});console.log('BOXDIAG',d);await p.screenshot({path:'/tmp/claude-0/s/159579083126/scratchpad/boxcut.png'})}
  st.cut.forEach(m=>note('button cut off: '+m,where));
  st.mute.forEach(m=>note('greyed button with no reason: "'+m+'" on '+st.sc,where));
  if(typeof st.purse!=='number'||isNaN(st.purse))note('purse is '+st.purse,where);
  const key=where+st.purse+st.dlText;if(key===last){if(++same>12){const btns=await p.evaluate(()=>{const dl=[...document.querySelectorAll('dialog[open]')].pop();return [...(dl||document).querySelectorAll('button')].filter(b=>b.offsetParent||dl).map(b=>(b.disabled?'[x]':'')+(b.textContent.trim()||b.getAttribute('aria-label')).slice(0,30)+(b.className?'.'+b.className.split(' ')[0]:'')).join(' | ')});note('stuck: '+where+' '+st.dlText.slice(0,40).replace(/\n/g,' '),btns.slice(0,900));await p.screenshot({path:'/tmp/claude-0/s/159579083126/scratchpad/stuck-'+seed+'.png'});break}}else{same=0;last=key}
  if(st.sc==='scene-end'){ended=true;break}
  const act=await p.evaluate(([k,prev,same])=>{const R=n=>k%n;const dl=[...document.querySelectorAll('dialog[open]')].pop();
   const vis=root=>[...root.querySelectorAll('button:not(:disabled)')].filter(b=>b.offsetParent!==null&&b.getClientRects().length);
   if(dl){const bs=vis(dl).filter(b=>!/close|×/i.test(b.getAttribute('aria-label')||''));if(!bs.length){dl.close();return 'closed dialog'}const out=bs.find(b=>/^(shut|close|done|back to|carry on|not now)/i.test(b.textContent.trim()));const bb=(same>3||(dl.id==='box'&&!R(3)))&&out?out:bs[R(bs.length)];bb.click();return 'dialog: '+bb.textContent.trim().slice(0,30)}
   const sc=document.querySelector('.scene.is-active');
   const job=(document.getElementById('btn-self')||{}).offsetParent;
   if(sc.id==='scene-counter'&&!job){const acc=vis(sc).filter(b=>/^Accept/i.test(b.textContent.trim()));if(acc.length&&R(3)){acc[0].click();return 'accept'}
     const o=[...document.querySelectorAll('#orders .offer, #orders [data-open], #orders tr[tabindex]')].filter(e=>e.offsetParent);if(o.length&&prev!=='leave'){o[R(o.length)].click();return 'open order'}
     const c=document.getElementById('btn-close');if(c&&!c.disabled){c.click();return 'close up'}return 'nothing'}
   if(sc.id==='scene-result'){const bb=vis(sc).find(b=>/counter|continue/i.test(b.textContent))||vis(sc).pop();bb.click();return 'back'}
   if(sc.id==='scene-pressroom'){const bs=vis(sc);if(!bs.length)return 'wait';const bb=bs.find(b=>/pull|done|ink|print|deliver/i.test(b.textContent))||bs[R(bs.length)];bb.click();return 'press: '+bb.textContent.trim().slice(0,20)}
   // a job: get any missing piece, try a few choices, then print
   const get=vis(sc).filter(b=>b.matches('[data-buy-block],[data-buy-now],[data-cut-now]'));if(get.length&&R(2)){const bb=get[R(get.length)];bb.click();return 'get: '+bb.textContent.trim().slice(0,24)}
   const bs=vis(sc).filter(b=>!b.closest('.daybar, #daybar, header')&&b.id!=='btn-close'&&!/leave it|back|close up/i.test(b.textContent)&&!['btn-self','btn-appr'].includes(b.id));
   if(R(4)&&bs.length){const bb=bs[R(bs.length)];bb.click();return 'job: '+bb.textContent.trim().slice(0,24)}
   const pr=[document.getElementById('btn-self'),document.getElementById('btn-appr')].filter(b=>b&&!b.disabled&&b.offsetParent&&!b.classList.contains('needs'));if(pr.length){pr[R(pr.length)].click();return 'print'}
   const lv=vis(sc).find(b=>/leave it|back/i.test(b.textContent));if(lv){lv.click();return 'leave'}return 'nothing'},[rnd(1e6),prevAct,same]);
  prevAct=act; if(act==='print')jobs++; if(process.env.LOG)console.log(where,act);
  await p.waitForTimeout(act.startsWith('dialog')?60:120);
 }
 const G=await p.evaluate(()=>({day:window.__typeHigh.G.day,purse:window.__typeHigh.G.purse,end:(document.querySelector('#scene-end')||{}).innerText?.slice(0,120)}));
 console.log(`seed ${seed}: ${ended?'reached the end':'did NOT reach the end'} after ${steps} steps, ${jobs} jobs printed, day ${G.day}, purse ${G.purse}d`+(ended?' · '+G.end.replace(/\n+/g,' / '):''));
 for(const [k,v] of found){console.log('  FIND '+k+(v?'  ('+v+')':''));fails++}
 await p.screenshot({path:`/tmp/claude-0/s/159579083126/scratchpad/play-${seed}.png`});await p.close();}
console.log('finds',fails);await b.close()})();
