// Checks the fixes from the 2026-12-26 review (honest lines, no modern glyphs, 13px floor, Brandt, mornings, endings).
// Needs the game served at localhost:4173 (python3 -m http.server 4173) and Playwright. Run: node tools/tests/review-fixes.js
const {chromium}=require('playwright');
const ok=(c,m)=>{console.log((c?'PASS ':'FAIL ')+m);if(!c)process.exitCode=1};
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{let x=21;Math.random=()=>(x=(x*9301+49297)%233280)/233280;localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 const intro=await p.evaluate(()=>[...document.querySelectorAll('#news-btns button')].map(b=>b.textContent));
 ok(intro.includes('Turn the Page'),'intro button says Turn the Page: '+intro);
 const drain=async()=>{let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<30){await p.evaluate(()=>{const bs=[...document.querySelectorAll('#news-btns button')];const b=bs.find(x=>/Close Up Anyway/.test(x.textContent))||bs.pop();b&&b.click()});await p.waitForTimeout(80)}};
 await drain();
 const pf=await p.evaluate(()=>document.getElementById('pf-txt').textContent);
 ok(/so far/.test(pf)&&!/loss/.test(pf),'Monday week line: '+pf);
 const glyph=async where=>{const t=await p.evaluate(()=>[...document.querySelectorAll('button, .open-job, .forme-plab, .asks, .tally, summary, legend')].filter(e=>e.offsetParent).map(e=>e.textContent).join(' '));const bad=(t.match(/[→←✓]/g)||[]);ok(!bad.length,where+': no → ← ✓ ('+bad.join('')+')');};
 await glyph('counter');
 const small=async where=>{const s=await p.evaluate(()=>{const o=[];document.querySelectorAll('body *').forEach(e=>{if(!e.offsetParent||e.closest('.colophon,svg'))return;if(![...e.childNodes].some(n=>n.nodeType===3&&n.textContent.trim()))return;const fs=parseFloat(getComputedStyle(e).fontSize);if(fs<12.5)o.push(e.className+' '+fs)});return o});ok(!s.length,where+': no text under 13px '+s.slice(0,4).join(', '));};
 await small('counter');
 const sumBg=await p.evaluate(()=>getComputedStyle(document.querySelector('#pell summary')).listStyleType);ok(sumBg==='none','supplier cards: no disclosure triangle ('+sumBg+')');
 // a figure job, week 1: no "same body served" claim
 const th=await p.evaluate(()=>{const T=window.__typeHigh;const t=T.COMMISSIONS.find(t=>t.ask&&!t.wants&&!t.book);T.G.orders=[T.offer(t)];T.renderCounter();document.querySelector('#orders .offer').click();return t.id});
 await p.waitForTimeout(1800);await glyph('job');await small('job');
 const pct=await p.evaluate(()=>document.body.innerText.includes('%'));ok(!pct,'job screen: no % sign');
 const th2=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G;document.getElementById('btn-work-back')?.click();
   const figs=T.COMMISSIONS.filter(t=>t.ask&&!t.wants&&!t.book);const t1=figs[0], t2=figs.find(t=>t.from!==t1.from);
   const body=Object.keys(T.PARTS).find(id=>T.PARTS[id].slot==='base'&&G.parts.includes(id));
   const job=t=>({t,text:t.texts[0],pic:{kind:'figure',base:body},fit:1,missing:[],heat:0,sell:0,by:'you',quality:'good'});
   G.ledger=[];const r1=T.settleJob(job(t1));const r2=T.settleJob(job(t2));return [r1.thesis,r2.thesis]});
 ok(!/same body/.test(th2[0]),'first use of a body: no "same body" claim ('+th2[0].slice(0,40)+')');
 ok(/same body served (this very morning|earlier this week)/.test(th2[1])||!/same body/.test(th2[1]),'reuse for another customer: '+th2[1].slice(0,60));
 await drain();
 // event effect line capitalised, minus sign
 const ev=await p.evaluate(()=>{const T=window.__typeHigh;T.G.event={kind:'misfortune',title:'Test',text:'x',effect:{heat:-8,rest:['appr']}};T.showEvent();const t=document.getElementById('news').innerText;return t});
 ok(/Sensation −8/.test(ev)&&!/ -8/.test(ev),'event line capitalised with minus: '+ev.split('\n').filter(l=>/ensation/.test(l))[0]);
 await drain();
 // Brandt: three of his own, honest words, night purchase in the closed week's books
 const br=await p.evaluate(async()=>{const T=window.__typeHigh,G=T.G;G.purse=2000;
   G.report=T.weekReport();T.showReport();await new Promise(r=>setTimeout(r,300));
   const d=document.getElementById('news');const title=document.getElementById('news-title').textContent, text=d.innerText;
   const own=[...d.querySelectorAll('.offer-piece')].map(x=>T.PARTS[x.dataset.piece].exclusive);
   d.querySelector('.offer-look').click();await new Promise(r=>setTimeout(r,200));
   const before=G.purse, wkStart=G.wk.startPurse;d.querySelector('[data-confirm]').click();const spent=before-G.purse;
   const wkAfter=G.wk.startPurse;
   [...document.querySelectorAll('#news-btns button')].pop().click();await new Promise(r=>setTimeout(r,300));
   const books=document.getElementById('news').innerText;
   return {title,text,own,spent,wkMoved:wkStart-wkAfter,books}});
 ok(/Designs of His Own/.test(br.title),'Brandt title: '+br.title);
 ok(br.own.every(Boolean)&&br.own.length===3,'three of his own designs');
 ok(!/Next week, gone|sell a lot/.test(br.text),'no untrue promises');
 ok(br.spent>0&&br.wkMoved===br.spent,'night purchase kept out of the new week');
 ok(/Hans Brandt/.test(br.books),'bought tonight shows in the closed week\'s books');
 await drain();
 const seenAll=await p.evaluate(async()=>{const T=window.__typeHigh,G=T.G;const ex=Object.keys(T.PARTS).filter(id=>T.PARTS[id].exclusive);const seen=new Set();
   for(let i=0;i<5;i++){T.brandtOffer();await new Promise(r=>setTimeout(r,150));document.querySelectorAll('#news .offer-piece').forEach(x=>seen.add(x.dataset.piece));[...document.querySelectorAll('#news-btns button')].pop().click();await new Promise(r=>setTimeout(r,100));}
   return [ex.length-1,G.brandtShown.length]});   // the devil's head comes with its body, so 14 can be offered
 ok(seenAll[1]>=seenAll[0],'six Saturdays show every design of his own that can be offered: '+seenAll);
 await drain();
 // morning art
 const arts=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G;const out=[];G.lastMorningArt=null;for(let d=0;d<12;d++){G.day=8+d;G.news=[{who:'tobias',text:'Tobias Ward gave up waiting for an answer about the ballad and took it elsewhere.'}];T.showNews();out.push(document.getElementById('news').querySelector('img')?.alt||document.querySelector('#news .art img')?.alt||'');[...document.querySelectorAll('#news-btns button')].forEach(()=>{});document.getElementById('news').close();}return out});
 const twice=arts.some((a,i)=>i&&a&&a===arts[i-1]&&/shut door/i.test(a));
 ok(!twice,'shut door never two mornings running');
 ok(!arts.some(a=>/fields|Oxford/i.test(a)),'no Oxford picture on London mornings');
 // season end picture
 const end=await p.evaluate(()=>{const T=window.__typeHigh;T.G.over=false;T.showEnd();return !document.getElementById('end-art').hidden});
 ok(end,'season ending has a picture');
 ok(!errs.length,'no page errors '+errs.join(' | '));
 await b.close()})();

// the rulings of 2026-12-27: he/she, no signature marks, the rent warning, the retired press room
(async()=>{const {chromium}=require('playwright');const ok=(c,m)=>{console.log((c?'PASS ':'FAIL ')+m);if(!c)process.exitCode=1};
 const b=await chromium.launch();const p=await b.newPage({viewport:{width:1440,height:900}});const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>{localStorage.clear();});
 await p.goto('http://localhost:4173/prototype2.html?debug&press');await p.waitForTimeout(1500);
 const k=await p.evaluate(()=>[document.getElementById('news-kind').textContent,document.querySelector('#news-btns .catch-word')]);
 ok(k[0]===''&&!k[1],'opening pop-up: no signature mark or catchword');
 let n=0;while(await p.evaluate(()=>document.getElementById('news').open)&&n++<20){await p.evaluate(()=>{[...document.querySelectorAll('#news-btns button')].pop().click()});await p.waitForTimeout(80)}
 const r=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G;
   G.news=[];G.goodwill.rowe=1;T.G.offers=[];
   // Mistress Rowe leaves: "her trade"
   const before=G.news.length;G.goodwill.rowe=0;G.goodwill.kit=0;
   return true});
 const lines=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G;G.news=[];G.goodwill.rowe=1;G.goodwill.kit=1;
   // a refusal drops goodwill by the game's own route
   const o1=T.offer(T.COMMISSIONS.find(t=>t.from==='rowe'));const o2=T.offer(T.COMMISSIONS.find(t=>t.from==='kit'));G.offers=[o1,o2];T.renderCounter();
   [...document.querySelectorAll('#offers .offer button')].filter(b=>/Refuse/.test(b.textContent)).forEach(b=>b.click());
   return G.news.map(x=>x.text).join(' | ')});
 ok(/Rowe takes her trade.*won't see her again/.test(lines)&&/Barlow takes his trade.*won't see him again/.test(lines),'he/she in the leaving lines: '+lines.slice(0,160));
 const warn=await p.evaluate(()=>{const T=window.__typeHigh,G=T.G;G.news=[];G.day=5;G.purse=30;T.afterNight&&0;
   // run Friday morning's news by closing Thursday
   G.day=4;G.orders=[];G.offers=[];T.closeUp?0:0;return true});
 const fri=await p.evaluate(async()=>{const T=window.__typeHigh,G=T.G;G.news=[];G.orders=[];G.day=4;G.purse=30;
   document.getElementById('btn-close').click();await new Promise(r=>setTimeout(r,400));
   for(let i=0;i<10&&document.getElementById('news').open;i++){const bs=[...document.querySelectorAll('#news-btns button')];const t=document.getElementById('news').innerText;if(/Tomorrow night the rent/.test(t))return t;(bs.find(b=>/Close Up/.test(b.textContent))||bs.pop()).click();await new Promise(r=>setTimeout(r,300));}
   return document.getElementById('news').innerText});
 ok(/Tomorrow night the rent comes to £1 4s, and the purse holds only 2s 6d/.test(fri),'Friday warning: '+(fri.match(/Tomorrow night[^.]*\./)||[''])[0]);
 const press=await p.evaluate(()=>!!document.querySelector('#scene-press.is-active'));
 ok(!press,'press room stays off even with ?press');
 ok(!errs.length,'no page errors '+errs.join(' | '));
 await b.close()})();
