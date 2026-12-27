// Picture accuracy: the subject counts most, a near thing is half a miss, and loose / strict customers pay
// more / less for each miss (ECONOMY.accuracy). Also the tag audit: pieces that plainly are a thing count as it. Needs the game on :4173.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.addInitScript(()=>localStorage.clear());
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1200);
 const r=await p.evaluate(()=>{const T=window.__typeHigh,C=id=>T.COMMISSIONS.find(t=>t.id===id),f=(id,pic)=>T.figFit(C(id),Object.assign({kind:'figure'},pic));
  const out=[];const eq=(name,got,want)=>out.push([name,Math.abs(got-want)<1e-9?'PASS':'FAIL',got,want]);
  // n-alehouse (Crane, usual): asks ale only; subject missing = 0.45
  eq('subject missing, usual',f('n-alehouse',{base:'man'}).fit,0.45);
  // n-pig (Kit, loose): asks pig+man; subject pig missing = 0.6, man missing too = 0.6*0.9
  eq('loose subject missing',f('n-pig',{base:'woman',}).fit,0.6*0.9);
  eq('loose, other missing only',f('n-pig',{base:'woman',side1:'pig'}).fit,0.9);
  // n-dog (Rowe, picky = strict): a wolf for the dog is half a strict subject miss
  const d=f('n-dog',{base:'man',side1:'wolf'});eq('near, strict subject',d.fit,(1+0.35)/2);
  out.push(['near recorded',d.near.length===1&&d.near[0].by==='wolf'?'PASS':'FAIL']);
  eq('all there',f('n-dog',{base:'man',side1:'hound'}).fit,1);
  // tag audit: the black dog is a dog, the hog a pig, the bellman the watch, the hourglass Time
  eq('black dog is a dog',f('n-dog',{base:'man',side1:'blackdog'}).fit,1);
  eq('hog is a pig (other: man present)',f('n-pig',{base:'man',side1:'hog'}).fit,1);
  // familiars are their animals too, and still familiars
  out.push(['familiars keep both tags',['cat','morosecat','holt','toad','toad2','raven','crow','owl','snake','hog','blackdog'].every(id=>T.PARTS[id].tags.includes('familiar')&&T.PARTS[id].tags.length>1)?'PASS':'FAIL']);
  eq('bellman is the watch',f('n-watch',{base:'bellman'}).fit,1);
  eq('hourglass is time',f('n-time',{base:'man',side1:'hourglass'}).fit,1);
  // the subject skips settings: n-tavern asks indoors+man+dagger, so the man is the subject
  out.push(['subject skips settings',f('n-tavern',{base:'woman'}).subject==='man'?'PASS':'FAIL']);
  return out});
 r.forEach(x=>console.log(x.join(' ')));console.log('errors',errs);
 await b.close();process.exit(errs.length||r.some(x=>x[1]==='FAIL')?1:0)})();
