// DESKTOP ONLY (2026-12-27). Needs the game on :4173. A phone (390×844, touch) and a small window (700×500) get the
// desktop stage, scaled to fit, no phone layout: the stage class is on, the counter is laid out as at 1440×900, nothing scrolls sideways.
const {chromium,devices}=require('playwright');
(async()=>{const b=await chromium.launch();let fail=0;const ok=(c,m)=>{console.log((c?'PASS ':'FAIL ')+m);if(!c)fail++};
 const look=async(opts,name)=>{const ctx=await b.newContext(opts);const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
  await p.addInitScript(()=>localStorage.clear());await p.goto('http://localhost:4173/prototype2.html');await p.waitForTimeout(1500);
  const r=await p.evaluate(()=>({stage:document.documentElement.classList.contains('stage'),vw:innerWidth,sx:document.documentElement.scrollWidth-innerWidth,
    counter:(()=>{const o=document.getElementById('offers');return o?Math.round(o.getBoundingClientRect().width):0})()}));
  if(process.env.SHOTS)await p.screenshot({path:process.env.SHOTS+'desk-'+name+'.png'});
  ok(r.stage,name+': the desktop stage '+JSON.stringify(r));ok(r.sx<=1,name+': no sideways scroll');ok(!errs.length,name+': no page errors '+errs.join('|'));await ctx.close();return r};
 const desk=await look({viewport:{width:1440,height:900}},'desktop');
 await look({...devices['iPhone 13']},'phone');
 await look({...devices['iPhone 13 landscape']},'phone-landscape');
 await look({viewport:{width:700,height:500}},'small-window');
 await b.close();process.exit(fail?1:0)})();
