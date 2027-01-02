// window.mockLook(opts): dresses the delivered sheet as printed paper. opts: {grain, laid, deckle, tilt, fox, crease, ink:'good'|'pale'|'blotted'|'botched'|'', seed}
window.mockLook = function(o){
  const NS='http://www.w3.org/2000/svg';
  if(!document.getElementById('mock-defs')){
    const d=document.createElement('div');d.id='mock-defs';d.style.cssText='position:absolute;width:0;height:0;overflow:hidden';
    const speck=(f,cut)=>`<feTurbulence type="fractalNoise" baseFrequency="${f}" numOctaves="2" seed="4" result="sn"/><feColorMatrix in="sn" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  -9 0 0 0 ${cut}" result="sm"/>`;
    const wob=s=>`<feTurbulence type="turbulence" baseFrequency="0.9" numOctaves="1" seed="2" result="w"/><feDisplacementMap in="SourceGraphic" in2="w" scale="${s}" xChannelSelector="R" yChannelSelector="G" result="d"/>`;
    d.innerHTML=`<svg width="0" height="0"><defs>
     <filter id="ink-good" x="-2%" y="-2%" width="104%" height="104%">${wob(0.7)}${speck(0.8,7.3)}<feComposite in="d" in2="sm" operator="in"/></filter>
     <filter id="ink-pale" x="-2%" y="-2%" width="104%" height="104%">${wob(0.8)}${speck(0.7,6.1)}<feComposite in="d" in2="sm" operator="in" result="c"/><feComponentTransfer in="c"><feFuncA type="linear" slope="0.72"/></feComponentTransfer></filter>
     <filter id="ink-blotted" x="-2%" y="-2%" width="104%" height="104%">${wob(0.9)}<feMorphology in="d" operator="dilate" radius="0.55" result="fat"/><feTurbulence type="fractalNoise" baseFrequency="0.035" numOctaves="2" seed="9" result="bn"/><feColorMatrix in="bn" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  14 0 0 0 -8.2" result="bm"/><feGaussianBlur in="fat" stdDeviation="1.6" result="bl"/><feComposite in="bl" in2="bm" operator="in" result="blot"/><feMerge><feMergeNode in="fat"/><feMergeNode in="blot"/></feMerge></filter>
     <filter id="ink-botched" x="-2%" y="-2%" width="104%" height="104%">${wob(1.0)}<feOffset in="d" dx="1.4" dy="0.6" result="o"/><feComponentTransfer in="o" result="o2"><feFuncA type="linear" slope="0.35"/></feComponentTransfer><feMerge result="sl"><feMergeNode in="o2"/><feMergeNode in="d"/></feMerge><feTurbulence type="fractalNoise" baseFrequency="0.012" numOctaves="2" seed="5" result="pn"/><feColorMatrix in="pn" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  -7 0 0 0 4.9" result="pm"/>${speck(0.75,6.4).replace('result="sn"','result="sn2"').replace('in="sn"','in="sn2"').replace('result="sm"','result="sm2"')}<feComposite in="sl" in2="pm" operator="in" result="p1"/><feComposite in="p1" in2="sm2" operator="in"/></filter>
     <filter id="ink2-good" x="-2%" y="-2%" width="104%" height="104%">${wob(0.7)}${speck(0.8,7.3)}<feComposite in="d" in2="sm" operator="in"/><feComponentTransfer><feFuncA type="discrete" tableValues="0 1"/></feComponentTransfer></filter>
     <filter id="ink2-pale" x="-2%" y="-2%" width="104%" height="104%">${wob(0.8)}<feMorphology in="d" operator="erode" radius="0.35" result="e"/>${speck(0.6,5.4)}<feComposite in="e" in2="sm" operator="in"/><feComponentTransfer><feFuncA type="discrete" tableValues="0 1"/></feComponentTransfer></filter>
     <filter id="ink2-blotted" x="-2%" y="-2%" width="104%" height="104%">${wob(0.9)}<feGaussianBlur in="d" stdDeviation="0.9"/><feComponentTransfer><feFuncA type="discrete" tableValues="0 0 1 1 1"/></feComponentTransfer></filter>
     <filter id="ink2-botched" x="-2%" y="-2%" width="104%" height="104%">${wob(1.0)}<feOffset in="d" dx="1.4" dy="0.6" result="o"/><feTurbulence type="fractalNoise" baseFrequency="0.9" seed="12" result="on"/><feColorMatrix in="on" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  -9 0 0 0 4.6" result="om"/><feComposite in="o" in2="om" operator="in" result="o2"/><feMerge result="sl"><feMergeNode in="o2"/><feMergeNode in="d"/></feMerge><feTurbulence type="fractalNoise" baseFrequency="0.012" numOctaves="2" seed="5" result="pn"/><feColorMatrix in="pn" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  -7 0 0 0 4.9" result="pm"/><feComposite in="sl" in2="pm" operator="in"/><feComponentTransfer><feFuncA type="discrete" tableValues="0 1"/></feComponentTransfer></filter>
    </defs></svg>`;
    document.body.appendChild(d);
  }
  const fig=document.getElementById('sheet-top').closest('.broadside');
  let lift=fig.closest('.mock-lift');
  if(!lift){ lift=document.createElement('div');lift.className='mock-lift';const paper=document.createElement('div');paper.className='mock-paper';fig.parentNode.insertBefore(lift,fig);lift.appendChild(paper);paper.appendChild(fig);
    const g=document.createElementNS(NS,'svg');g.setAttribute('class','mock-grain');paper.insertBefore(g,fig); }
  const paper=lift.querySelector('.mock-paper'), g=paper.querySelector('.mock-grain');
  let hs=lift.querySelector('.mock-hshadow'); if(hs) hs.remove();
  let x=o.seed||7;const rnd=()=>(x=(x*9301+49297)%233280)/233280;
  lift.style.cssText='display:inline-block;line-height:0;'+(o.tilt?`transform:rotate(${o.tilt}deg);`:'')+(o.deckle?'filter:drop-shadow(2px 4px 3px color-mix(in srgb, var(--ink) 35%, transparent));':'');
  paper.style.cssText='position:relative;display:inline-block;background:var(--paper);line-height:normal;padding:'+(o.margin||0)+'px;';fig.style.margin='0';
  fig.style.background='transparent';fig.style.position='relative';fig.style.zIndex='1';
  fig.style.filter=o.ink?`url(#${o.duo?'ink2':'ink'}-${o.ink})`:'';
  // ragged hand-made edge
  if(o.deckle){ const pts=[],N=60,j=()=>(rnd()*1.6).toFixed(2);
    for(let i=0;i<=N;i++)pts.push(`${(i/N*100).toFixed(2)}% ${j()}px`);
    for(let i=0;i<=N;i++)pts.push(`calc(100% - ${j()}px) ${(i/N*100).toFixed(2)}%`);
    for(let i=N;i>=0;i--)pts.push(`${(i/N*100).toFixed(2)}% calc(100% - ${j()}px)`);
    for(let i=N;i>=0;i--)pts.push(`${j()}px ${(i/N*100).toFixed(2)}%`);
    paper.style.clipPath='polygon('+pts.join(',')+')'; } else paper.style.clipPath='';
  const W=paper.offsetWidth,H=paper.offsetHeight;
  g.setAttribute('viewBox',`0 0 ${W} ${H}`);g.setAttribute('preserveAspectRatio','none');g.style.cssText=`position:absolute;inset:0;width:100%;height:100%;z-index:0;color:var(--ink);pointer-events:none`;
  let s='<defs><filter id="mg" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency="0.012 0.02" numOctaves="3" seed="3" result="a"/><feTurbulence type="fractalNoise" baseFrequency="0.6" numOctaves="1" seed="8" result="b"/><feBlend in="a" in2="b" mode="multiply" result="c"/><feColorMatrix in="c" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  -2.2 0 0 0 1.25"/></filter>'+
    '<radialGradient id="mage" cx=".5" cy=".5" r=".75"><stop offset=".55" stop-color="currentColor" stop-opacity="0"/><stop offset="1" stop-color="currentColor" stop-opacity=".22"/></radialGradient><linearGradient id="mcr" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="currentColor" stop-opacity="0"/><stop offset=".48" stop-color="currentColor" stop-opacity=".07"/><stop offset=".5" stop-color="currentColor" stop-opacity=".16"/><stop offset=".52" stop-color="currentColor" stop-opacity=".02"/><stop offset="1" stop-color="currentColor" stop-opacity="0"/></linearGradient></defs>';
  if(o.grain) s+=`<rect width="${W}" height="${H}" fill="currentColor" filter="url(#mg)" opacity="${o.grain}"/>`;
  if(o.laid){ for(let y=0;y<H;y+=2.6) s+=`<line x1="0" x2="${W}" y1="${y}" y2="${y}" stroke="currentColor" stroke-width=".5" opacity="${o.laid*0.5}"/>`;
    for(let cx=W/2%62;cx<W;cx+=62) s+=`<path d="M${cx} 0 Q${cx+1.5} ${H/3} ${cx-0.5} ${H*2/3} T${cx+1} ${H}" fill="none" stroke="currentColor" stroke-width="1.2" opacity="${o.laid}"/>`; }
  if(o.fox) for(let i=0;i<o.fox;i++){ const r=1+rnd()*4; s+=`<circle cx="${(rnd()*W).toFixed(1)}" cy="${(rnd()*H).toFixed(1)}" r="${r.toFixed(1)}" fill="currentColor" opacity="${(0.04+rnd()*0.08).toFixed(2)}"/>`; }
  if(o.crease && !o.hatchCrease) s+=`<rect y="${H*0.4}" width="${W}" height="${H*0.2}" fill="url(#mcr)"/>`;
  // engraver's shading: dots that thicken towards the edges (age), hatching for the crease
  if(o.stipple){ let d=''; const n=Math.round(W*H/o.stipple);
    for(let i=0;i<n;i++){ const px=rnd()*W, py=rnd()*H, ex=Math.min(px,W-px,py,H-py)/Math.min(W,H); const keep=ex<0.12?1:ex<0.25?0.45:0.12;
      if(rnd()<keep){ const r=(ex<0.08?0.75:0.5)*(0.6+rnd()*0.6); d+=`M${px.toFixed(1)} ${py.toFixed(1)}m-${r.toFixed(2)} 0a${r.toFixed(2)} ${r.toFixed(2)} 0 1 0 ${(2*r).toFixed(2)} 0a${r.toFixed(2)} ${r.toFixed(2)} 0 1 0 -${(2*r).toFixed(2)} 0`; } }
    s+=`<path d="${d}" fill="currentColor" opacity="${o.stippleOp||0.35}"/>`; }
  if(o.hatchCrease){ const y0=H*0.5; for(let k=0;k<4;k++){ const yy=y0+k*1.6; s+=`<line x1="0" x2="${W}" y1="${yy}" y2="${yy}" stroke="currentColor" stroke-width=".5" stroke-dasharray="${(2+k).toFixed(0)} ${(1+k*1.5).toFixed(1)}" opacity="${0.35-k*0.07}"/>`; } }
  if(o.age) s+=`<rect width="${W}" height="${H}" fill="url(#mage)" opacity="${o.age}"/>`;
  // ---- extras ----
  if(o.fibres){ let d=''; for(let i=0;i<o.fibres;i++){ const px=rnd()*W,py=rnd()*H,l=3+rnd()*7,a=rnd()*6.28; d+=`M${px.toFixed(1)} ${py.toFixed(1)}q${(Math.cos(a)*l/2+rnd()*2).toFixed(1)} ${(Math.sin(a)*l/2+rnd()*2).toFixed(1)} ${(Math.cos(a)*l).toFixed(1)} ${(Math.sin(a)*l).toFixed(1)}`; }
    s+=`<path d="${d}" fill="none" stroke="currentColor" stroke-width=".45" opacity=".28"/>`;
    for(let i=0;i<o.fibres/2;i++) s+=`<circle cx="${(rnd()*W).toFixed(1)}" cy="${(rnd()*H).toFixed(1)}" r="${(0.4+rnd()*0.6).toFixed(2)}" fill="currentColor" opacity=".35"/>`; }
  if(o.watermark){ const cx=W*0.27,cy=H*0.46,k=1.2; s+=`<g transform="translate(${cx} ${cy}) scale(${k})" fill="none" stroke="currentColor" stroke-width="1" opacity=".09">
    <path d="M-14 -22 Q-20 -6 -16 8 Q-12 22 0 24 Q12 22 16 8 Q20 -6 14 -22 Z"/><path d="M14 -16 Q26 -12 22 2 Q19 10 13 10"/><path d="M-12 -22 L12 -22 M-8 -30 L8 -30 M-10 -22 L-8 -30 M10 -22 L8 -30"/><circle cx="0" cy="-36" r="5"/><path d="M-6 -42 L0 -50 L6 -42"/><text x="0" y="6" font-size="10" text-anchor="middle" fill="currentColor" stroke="none" font-family="IM Fell English">P·D</text></g>`; }
  if(o.points){ [[W*0.5,13],[W*0.5,H-13]].forEach(([x,y])=>{ s+=`<circle cx="${x}" cy="${y}" r="1.6" fill="currentColor" opacity=".55"/><circle cx="${x}" cy="${y}" r="2.6" fill="none" stroke="currentColor" stroke-width=".4" opacity=".35"/>`; }); }
  if(o.quarter){ for(let k=0;k<4;k++){ const xx=W*0.5+k*1.6; s+=`<line y1="0" y2="${H}" x1="${xx}" x2="${xx}" stroke="currentColor" stroke-width=".5" stroke-dasharray="${2+k} ${1+k*1.5}" opacity="${0.35-k*0.07}"/>`; } }
  if(o.paste){ [[0,0],[W,0],[0,H],[W,H]].forEach(([x,y])=>{ let d=''; for(let i=0;i<260;i++){ const a=rnd()*1.57,r=Math.sqrt(rnd())*34, px=x+(x?-1:1)*Math.cos(a)*r, py=y+(y?-1:1)*Math.sin(a)*r; d+=`M${px.toFixed(1)} ${py.toFixed(1)}h.9`; } s+=`<path d="${d}" stroke="currentColor" stroke-width=".9" opacity=".45"/>`;
      const nx=x+(x?-12:12), ny=y+(y?-12:12); s+=`<circle cx="${nx}" cy="${ny}" r="2" fill="currentColor" opacity=".7"/><path d="M${nx-3} ${ny+3} l-5 5" stroke="currentColor" stroke-width=".6" opacity=".3"/>`; }); }
  if(o.price) s+=`<text x="${W-46}" y="${H-24}" transform="rotate(-12 ${W-46} ${H-24})" font-family="IM Fell English" font-style="italic" font-size="20" fill="currentColor" opacity=".7">${o.price}</text>`;
  if(o.scorch){ let d=''; for(let i=0;i<1400;i++){ const r=Math.pow(rnd(),1.8)*70, a=rnd()*1.57, px=W-Math.cos(a)*r, py=H-Math.sin(a)*r; d+=`M${px.toFixed(1)} ${py.toFixed(1)}h.8`; } s+=`<path d="${d}" stroke="currentColor" stroke-width="1" opacity=".55"/>`; }
  g.innerHTML=s;
  paper.querySelectorAll('.mock-real').forEach(e=>e.remove());
  const layer=(url,css)=>{ const d=document.createElement('div'); d.className='mock-real'; d.style.cssText='position:absolute;pointer-events:none;z-index:0;background:var(--ink);-webkit-mask:url('+url+') center/100% 100% no-repeat;mask:url('+url+') center/100% 100% no-repeat;'+css; paper.insertBefore(d,paper.firstChild.nextSibling); };
  if(o.real) layer(o.real,'inset:0;opacity:'+(o.realOp||1)+';'+(o.realFlip?'transform:scaleX(-1);':''));
  if(o.wm) layer(o.wm,'width:'+(o.wmW||96)+'px;height:'+Math.round((o.wmW||96)*468/198)+'px;left:'+(o.wmX||30)+'%;top:'+(o.wmY||30)+'%;opacity:'+(o.wmOp||0.12)+';');
  // torn or scorched corner: cut it out of the paper
  if(o.torn||o.scorch){ const c=o.scorch?[[W-58,H],[W-40,H-8],[W-30,H-20],[W-14,H-26],[W-8,H-44],[W,H-56]]:[[W-30,0],[W-22,6],[W-20,13],[W-10,16],[W-6,24],[W,28]];
    const tl=[[0,0]].concat(o.scorch?[[W,0]]:c.slice(0,1)).concat(o.scorch?[]:c.slice(1)).concat(o.scorch?c.slice().reverse():[[W,H]]).concat([[0,H]]);
    paper.style.clipPath='polygon('+tl.map(([x,y])=>x.toFixed(1)+'px '+y.toFixed(1)+'px').join(',')+')'; }
  // uneven inking: one side lighter
  fig.style.webkitMaskImage=fig.style.maskImage=o.uneven?`linear-gradient(${o.unevenDir||100}deg, #000 30%, rgba(0,0,0,${1-o.uneven}) 100%)`:'';
  // hand-set type: each letter a little off its line, a touch tilted, unevenly spaced; now and then one from the wrong fount
  // each variant starts from the sheet as the game set it
  const roots=[...fig.querySelectorAll('#sheet-top, #sheet-foot')];
  if(!fig.__orig) fig.__orig=roots.map(r=>r.innerHTML);
  const key=JSON.stringify([o.jitter,o.broken,o.pulled,o.seed]);
  if(fig.dataset.jkey!==key){ roots.forEach((r,i)=>r.innerHTML=fig.__orig[i]); delete fig.dataset.jit; delete fig.dataset.pul; fig.dataset.jkey=key; }
  if(o.jitter && !fig.dataset.jit){ fig.dataset.jit='1';
    fig.querySelectorAll('#sheet-top, #sheet-foot').forEach(root=>{ const tw=document.createTreeWalker(root,NodeFilter.SHOW_TEXT); const ts=[]; while(tw.nextNode()) if(tw.currentNode.data.trim()) ts.push(tw.currentNode);
      ts.forEach(t=>{ const f=document.createDocumentFragment(); let w=null; for(const ch of t.data){ if(ch===' '){ w=null; const sp=document.createElement('span'); sp.textContent=' '; sp.style.cssText='margin-right:'+((rnd()-0.4)*o.jitter*2.2).toFixed(2)+'px'; f.appendChild(sp); continue; } if(!w){ w=document.createElement('span'); w.style.whiteSpace='nowrap'; f.appendChild(w); }
          const sp=document.createElement('span'); sp.textContent=ch; const big=rnd()<0.015;
          sp.style.cssText='display:inline-block;transform:translateY('+((rnd()-0.5)*o.jitter*(big?3:1)).toFixed(2)+'px) rotate('+((rnd()-0.5)*o.jitter*1.6).toFixed(2)+'deg);margin-right:'+((rnd()-0.5)*o.jitter*0.5).toFixed(2)+'px'+(rnd()<0.006?';font-style:italic':'');
          // the shop's own damaged sorts: the same few broken letters turn up in every job
          if(o.broken){ const BR={e:'polygon(0 0,100% 0,100% 38%,62% 50%,100% 60%,100% 100%,0 100%)',R:'polygon(0 0,100% 0,100% 70%,78% 80%,86% 100%,0 100%)',a:'polygon(0 0,100% 0,100% 100%,40% 100%,34% 86%,24% 100%,0 100%)',t:'polygon(0 0,58% 0,52% 14%,100% 10%,100% 100%,0 100%)'};
            if(BR[ch] && rnd()<(o.broken===1?0.22:o.broken)) sp.style.clipPath=BR[ch]; }
          w.appendChild(sp); } t.parentNode.replaceChild(f,t); }); }); }
  // a loose letter pulled out of the forme by the ink balls leaves a gap
  if(o.pulled && !fig.dataset.pul){ fig.dataset.pul='1'; const ls=[...fig.querySelectorAll('#sheet-top span[style*="inline-block"]')].filter(s=>/[a-z]/.test(s.textContent)); for(let k=0;k<o.pulled;k++){ const s=ls[Math.floor(rnd()*ls.length)]; if(s) s.style.visibility='hidden'; } }
  // a space that rose: black squares between words
  document.querySelectorAll('.mock-quad').forEach(e=>e.remove());
  if(o.quads){ const ps=[...fig.querySelectorAll('#sheet-top p, #sheet-top div, #sheet-foot p')].filter(e=>/\s\w+\s/.test(e.textContent));
    for(let q=0;q<o.quads&&ps.length;q++){ const el=ps[Math.floor(rnd()*ps.length)], tw=document.createTreeWalker(el,NodeFilter.SHOW_TEXT); const ts=[];while(tw.nextNode()) if(/ \w/.test(tw.currentNode.data)) ts.push(tw.currentNode);
      if(!ts.length) continue; const t=ts[Math.floor(rnd()*ts.length)], i=t.data.indexOf(' ',Math.floor(t.data.length*rnd()*0.8)); if(i<0) continue; const r=t.splitText(i); const sp=document.createElement('span'); sp.className='mock-quad'; sp.style.cssText='display:inline-block;width:.42em;height:.62em;background:currentColor;vertical-align:-.05em;margin:0 .06em'; t.parentNode.insertBefore(sp,r); } }
  // set-off: a faint mirror image of the next sheet
  paper.querySelectorAll('.mock-setoff').forEach(e=>e.remove());
  if(o.setoff){ const c=fig.cloneNode(true); c.removeAttribute('id'); c.querySelectorAll('[id]').forEach(e=>e.removeAttribute('id')); c.classList.add('mock-setoff'); c.style.cssText+=`;position:absolute;left:${o.margin||0}px;top:${(o.margin||0)+5}px;transform:scaleX(-1);opacity:${o.setoff};filter:blur(.6px);z-index:0;pointer-events:none;-webkit-mask-image:none;mask-image:none`; paper.insertBefore(c,fig); }
  if(o.hatchShadow){ lift.style.filter=''; lift.style.position='relative'; hs=document.createElementNS(NS,'svg'); hs.setAttribute('class','mock-hshadow');
    hs.style.cssText=`position:absolute;left:6px;top:7px;width:${W}px;height:${H}px;color:var(--ink);z-index:-1;pointer-events:none`;
    let h=''; for(let k=-H;k<W+H;k+=3) h+=`<line x1="${k}" y1="0" x2="${k+H}" y2="${H}" stroke="currentColor" stroke-width=".7"/>`;
    hs.innerHTML=`<defs><clipPath id="hsc"><rect width="${W}" height="${H}"/></clipPath></defs><g clip-path="url(#hsc)" opacity=".55">${h}</g>`; lift.insertBefore(hs,lift.firstChild); paper.style.zIndex='1'; }
};
