// The picture judged as a whole: plain, just right, lurid, overblown, confusing. Needs the game served on :4173.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.goto('http://localhost:4173/prototype2.html?debug');await p.waitForTimeout(1500);
 const cases=[ // job, base, head, extras, tier, verdict expected
  ['wf-sheet','woman','coif',{},'sensational','plain'],
  ['wf-sheet','woman','coif',{side1:'cat'},'sensational','plain'],                       // the familiar asked for
  ['wf-sheet','woman','coif',{side1:'elephant'},'sensational','confusing'],              // a wonder beast on a witch sheet
  ['wf-sheet','woman','coif',{side1:'cat',side2:'impbird'},'sensational','just right'],  // the Devil's kin suit it
  ['wf-sheet','woman','coif',{side1:'cat',side2:'toad',side3:'snake'},'sensational','lurid'],
  ['wf-sheet','woman','coif',{side1:'cat',side2:'crow',side3:'raven',decor:'tree',decor2:'bush'},'sensational','overblown'],
  ['n-seaman','man','hat',{decor:'tree'},'plain','just right'],
  ['n-seaman','man','hat',{side1:'cat'},'plain','confusing'],
  ['n-seaman','witch','coif',{},'plain','confusing'],                                    // a witch body on a sea ballad
  ['n-kingsong','man','crownhead',{side1:'crown'},'plain','a loyal sheet'],
  ['wf-sheet','woman','coif',{side1:'cat',side2:'toad',side3:'impbird',side4:'crow'},'sensational','witchery'],   // a coven: a combo, not overblown
  ['n-seaman','man','hat',{side1:'cat',side2:'toad',side3:'impbird',side4:'crow'},'plain','confusing']];          // but not on a sea ballad
 const got=await p.evaluate(cases=>{const T=window.__typeHigh;return cases.map(([id,base,head,x,tier])=>{const t=T.COMMISSIONS.find(t=>t.id===id);
   const pic=Object.assign({kind:'figure',base,head},x);const j=T.judgePic(t,t.texts.find(y=>y.tier===tier),pic);return j.v})},cases);
 let bad=0;cases.forEach((c,i)=>{const ok=got[i]===c[5];if(!ok)bad++;console.log((ok?'PASS ':'FAIL ')+c[0]+' '+JSON.stringify(c[3])+' → '+got[i]+(ok?'':' (wanted '+c[5]+')'))});
 console.log('errors',errs);await b.close();process.exit(bad||errs.length?1:0)})();
