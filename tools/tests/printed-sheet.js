// THE DELIVERED SHEET, PRINTED FOR REAL (2026-12-27). Args: width height. Needs the local server on 4173.
// Prints jobs until a sheet with a cut is delivered, then checks: the sheet is printed (filter on, the paper's canvas
// under it), in exactly the week's two colours, each kind of run looks different, each copy differs, a worn cut shows its
// cracks, the paper changes with the week's stock, and the screen still fits (the button in sight). SHOTS= saves pictures.
const {chromium}=require('playwright');const S=process.env.SHOTS||'';
const W=+process.argv[2]||1440,H=+process.argv[3]||900;
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H},deviceScaleFactor:+(process.env.DSF||1)});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=5;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 const drain=async()=>{let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{const bs=[...document.querySelectorAll('#news-btns button')];(bs.find(b=>/Anyway/.test(b.textContent))||bs.pop()).click()});await p.waitForTimeout(60)}};
 await drain();
 const ids=await p.evaluate(()=>window.__typeHigh.COMMISSIONS.filter(t=>!t.book&&t.days<=1).slice(0,20).map(t=>t.id));
 let got=false;
 for(const id of ids){
  await p.evaluate(id=>{const T=window.__typeHigh,G=T.G;G.purse=6000;G.stock.paper=60;G.stock.ink=40;G.orders=[T.offer(T.COMMISSIONS.find(t=>t.id===id))];G.offers=[];T.renderCounter();document.querySelector('#orders .offer').click()},id);
  await p.waitForTimeout(600);await drain();
  await p.evaluate(()=>{for(let k=0;k<6;k++){const b=document.querySelector('#work [data-buy-block]:not(:disabled), #work [data-buy-now]:not(:disabled)');if(b)b.click()}const s=document.getElementById('btn-self');if(!s.disabled)s.click();else document.getElementById('btn-appr').click()});
  await p.waitForTimeout(400);await drain();
  for(let d=0;d<8;d++){if(await p.evaluate(()=>!!document.querySelector('#scene-result.is-active')))break;await p.evaluate(()=>{const b=document.getElementById('btn-close');if(b&&b.offsetParent)b.click();else window.__typeHigh.closeUp()});await p.waitForTimeout(300);await drain();}
  if(await p.evaluate(()=>!!document.querySelector('#scene-result.is-active')&&document.getElementById('result-svg').style.display!=='none')){got=true;break}
  while(await p.evaluate(()=>!!document.querySelector('#scene-result.is-active'))){await p.evaluate(()=>document.getElementById('btn-back').click());await p.waitForTimeout(150);await drain();}
 }
 const fail=m=>{console.log('FAIL',m);process.exitCode=1};
 if(!got){fail('no sheet with a cut delivered');await b.close();return}
 await p.waitForTimeout(900);
 const fig=await p.$('#scene-result .broadside');
 const st=await p.evaluate(()=>{const f=document.querySelector('#scene-result .broadside');return {printed:f.classList.contains('printed'),canvas:!!f.parentNode.querySelector('canvas.pr-paper'),letters:f.querySelectorAll('.pr-l').length}});
 if(!st.printed||!st.canvas)fail('not printed '+JSON.stringify(st));
 if(st.letters<20)fail('type not hand-set '+st.letters);
 // exactly two colours (the screenshot of the sheet's inside, away from the antialiased page edge)
 const colours=async name=>{const buf=await fig.screenshot({path:S?S+'printed-'+name+'.png':undefined});
   return p.evaluate(async b64=>{const im=new Image();im.src='data:image/png;base64,'+b64;await im.decode();const c=document.createElement('canvas');c.width=im.width;c.height=im.height;const x=c.getContext('2d');x.drawImage(im,0,0);
     const d=x.getImageData(4,4,im.width-8,im.height-8).data,m=new Map();for(let i=0;i<d.length;i+=4){const k=d[i]+','+d[i+1]+','+d[i+2];m.set(k,(m.get(k)||0)+1)}
     const tot=d.length/4;return {top:[...m.entries()].filter(e=>e[1]>tot*.0005).map(e=>e[0].split(',').map(Number)),n:[...m.entries()].filter(e=>e[1]>tot*.0005).length,all:m.size,sig:[...d.filter((v,i)=>i%4===0)].reduce((s,v,i)=>(s+v*(i%97+1))%1000003,0),dark:[...m.entries()].sort((a,b)=>b[1]-a[1]).map(e=>e[1]/tot)}},buf.toString('base64'))};

 // the sheet is ink on paper only: every colour on it is the week's ink, its paper, or the one laid thinly on the other
 // (since 2026-12-27 the leaf is a continuous tone, no stipple, so the in-between shades are mixes of the two colours)
 const want2=()=>p.evaluate(()=>{const r=getComputedStyle(document.documentElement);return [r.getPropertyValue('--ink').trim(),r.getPropertyValue('--paper').trim()].map(h=>[1,3,5].map(i=>parseInt(h.slice(i,i+2),16)))});
 const offMix=(top,[ink,pap])=>top.filter(c=>{const d=[0,1,2].map(i=>ink[i]-pap[i]),dd=d.reduce((s,v)=>s+v*v,0)||1,t=Math.max(0,Math.min(1,[0,1,2].reduce((s,i)=>s+(c[i]-pap[i])*d[i],0)/dd));
   return Math.max(...[0,1,2].map(i=>Math.abs(pap[i]+t*d[i]-c[i])))>10});
 const hasInk=(top,[ink])=>top.some(c=>Math.max(...[0,1,2].map(i=>Math.abs(c[i]-ink[i])))<=40);
 // re-print the same sheet as each kind of run, through the debug hook
 const sigs={};
 for(const q of ['good','pale','blotted','botched']){
  await p.evaluate(q=>{const T=window.__typeHigh;const job=Object.assign({},T.lastPrint.job,{quality:q,mishap:false});T.printSheet(job,T.lastPrint.t,true)},q);
  await p.waitForTimeout(300);const c=await colours(q);sigs[q]=c.sig;
  {const w=await want2(),off=offMix(c.top,w);if(off.length||!hasInk(c.top,w))fail(q+': '+off.length+' colours that are not ink, paper or a mix of them '+JSON.stringify(off.slice(0,4)))}
 }
 if(new Set(Object.values(sigs)).size<4)fail('runs look alike '+JSON.stringify(sigs));
 // a worn cut cracks
 await p.evaluate(()=>{const T=window.__typeHigh;T.printSheet(Object.assign({},T.lastPrint.job,{quality:'good',worn:['block:x']}),T.lastPrint.t,true)});await p.waitForTimeout(300);
 const worn=await colours('worn');if(worn.sig===sigs.good)fail('worn cut shows nothing');
 // another week: the coarse stock, in that week's colours
 await p.evaluate(()=>{const T=window.__typeHigh;T.G.day+=7;T.renderCounter();T.printSheet(Object.assign({},T.lastPrint.job,{quality:'good'}),T.lastPrint.t,true)});await p.waitForTimeout(300);
 const wk2=await colours('week2');{const w=await want2(),off=offMix(wk2.top,w);if(off.length||!hasInk(wk2.top,w))fail('week 2: '+off.length+' colours not ink, paper or a mix')}
 // the sheet's two colours are the screen's own, also on a Saturday night when this week's colours are held over
 const matches=async name=>{const w=await want2(),c=await colours(name.replace(/\W/g,'')),off=offMix(c.top,w);if(off.length||!hasInk(c.top,w))fail(name+': the sheet is not in the screen\'s ink and paper '+JSON.stringify(off.slice(0,3))+' screen '+JSON.stringify(w))};
 await matches('week 2');
 await p.evaluate(()=>{const T=window.__typeHigh;T.G.coloursHold=1;T.renderCounter();T.printSheet(Object.assign({},T.lastPrint.job,{quality:'good'}),T.lastPrint.t,true)});await p.waitForTimeout(300);
 await matches('Saturday night, colours held');
 await p.evaluate(()=>{const T=window.__typeHigh;T.G.coloursHold=0;T.G.day-=7;T.renderCounter();});
 // the screen still fits
 const fit=await p.evaluate(()=>{const sc=document.querySelector('#scene-result'),bt=document.getElementById('btn-back').getBoundingClientRect();return {over:sc.scrollHeight-sc.clientHeight,btn:bt.bottom<=innerHeight}});
 if(fit.over>2||!fit.btn)fail('does not fit '+JSON.stringify(fit));
 if(errs.length)fail('errors '+errs.join(' | '));
  if(S){await p.evaluate(()=>{const T=window.__typeHigh;T.printSheet(Object.assign({},T.lastPrint.job,{quality:'good'}),T.lastPrint.t,true)});await p.waitForTimeout(400);await p.screenshot({path:S+'screen-good.png'});
  await p.evaluate(()=>{const T=window.__typeHigh;T.printSheet(Object.assign({},T.lastPrint.job,{quality:'botched'}),T.lastPrint.t,true)});await p.waitForTimeout(400);await p.screenshot({path:S+'screen-botched.png'});}
 // the sheet re-fitted after printing (no window resize): its paper follows it, so the border's right and bottom stay printed
 {const r=await p.evaluate(async()=>{const f=document.querySelector('#scene-result .broadside');f.style.zoom=((parseFloat(f.style.zoom)||1)*.94).toFixed(3);await new Promise(r=>setTimeout(r,900));
   const a=f.getBoundingClientRect(),c=f.parentNode.querySelector('canvas.pr-paper').getBoundingClientRect();return [a.width-c.width,a.height-c.height,a.left-c.left,a.top-c.top].map(v=>Math.round(v))});
  if(r.some(v=>Math.abs(v)>1))fail('the paper did not follow the re-fitted sheet '+r)}
 // the paper lies exactly under the sheet: it fills the sheet's holder, so no browser's measuring of a zoomed sheet can make it
 // bigger than the sheet (as one did, the border then stopping short of the paper's right and bottom edges)
 {await p.evaluate(()=>{const T=window.__typeHigh;T.printSheet(Object.assign({},T.lastPrint.job,{quality:'good',mishap:false}),T.lastPrint.t,true)});await p.waitForTimeout(300);
  const r=await p.evaluate(()=>{const f=document.querySelector('#scene-result .broadside'),h=f.parentNode,c=h.querySelector('canvas.pr-paper'),a=f.getBoundingClientRect(),b=c.getBoundingClientRect();
    return {holder:h.classList.contains('pr-holder'),d:[a.left-b.left,a.top-b.top,a.width-b.width,a.height-b.height].map(v=>Math.round(v)),pos:getComputedStyle(c).width}});
  if(!r.holder||r.d.some(v=>Math.abs(v)>1)||r.pos!=='100%'&&!/px/.test(r.pos))fail('the paper is not exactly under the sheet '+JSON.stringify(r))}
 // the border is printed into the paper itself, at its very edges, on all four sides, and the sheet's own border-image is hidden
 // (inside the print filter one browser painted it a few in the hundred small, short of the right and bottom)
 {await p.waitForTimeout(600);const r=await p.evaluate(()=>{const f=document.querySelector('#scene-result .broadside'),c=f.parentNode.querySelector('canvas.pr-paper'),x=c.getContext('2d'),W=c.width,H=c.height,d=x.getImageData(0,0,W,H).data;
   const k=W/f.offsetWidth,bw=parseFloat(getComputedStyle(f).borderTopWidth)*k;const band=(x0,y0,x1,y1)=>{let n=0,t=0;for(let y=Math.round(y0);y<y1;y++)for(let X=Math.round(x0);X<x1;X++){t++;if(d[(y*W+X)*4+3]>0)n++}return n/(t||1)};
   const b=Math.max(2,bw*.9);return {pr:f.classList.contains('pr-bd'),src:getComputedStyle(f).borderImageSource,bw:Math.round(bw),l:band(0,H*.2,b,H*.8),r:band(W-b,H*.2,W,H*.8),t:band(W*.2,0,W*.8,b),bo:band(W*.2,H-b,W*.8,H),mid:band(W*.3,H*.45,W*.7,H*.47)}});
  if(!r.pr||r.src!=='none'||[r.l,r.r,r.t,r.bo].some(v=>v<r.mid+.15))fail('the border is not printed into the paper on all four sides '+JSON.stringify(r))}
 console.log(process.exitCode?'':'printed sheet: all good', JSON.stringify({letters:st.letters}));await b.close()})();
