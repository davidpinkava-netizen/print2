"""Moire, shimmer and popping. A move folder holds f_NNN.png (drawn), lit_NNN.png (plain light), z_NNN.png (depth), cam_*.jsonl."""
import numpy as np, cv2, json, glob, sys, os
INK=np.array([0x33,0x30,0x2c],float); PAPER=np.array([0xf0,0xeb,0xe1],float)
# Thresholds are judgement, set from what the eye notices, not from any version of the game:
# moire_rms/area: 2% of ink share as a slow blotch is about where it shows inside hatching; under 2% of area may pass 4%.
# swirl: under 3% of lined area may bend tighter than a 38 px radius on a flat face (false rosettes).
# shim_line: 4% ink wobble round the smooth drift, averaged over hatched area. shim_tone: 0.6% wobble of blurred tone, thin margin over the clean test (0.0048).
# pops is extra and was not asked for in the end; read it as a hint.
T=dict(moire_rms=0.020, moire_area=0.02, swirl=0.03, shim_line=0.040, shim_tone=0.006, pops=1.0)
G=lambda a,s: cv2.GaussianBlur(a,(0,0),s,borderType=cv2.BORDER_REFLECT)
def ink(p):
    a=cv2.cvtColor(cv2.imread(p),cv2.COLOR_BGR2RGB).astype(float)
    return np.clip(((PAPER-a)@(PAPER-INK))/((PAPER-INK)@(PAPER-INK)),0,1).astype(np.float32)
def depth(p): return (cv2.imread(p)[...,::-1].astype(float)@[65536,256,1]/16777215*16).astype(np.float32)
def cams(d):
    c={}
    for f in glob.glob(d+'/cam_*.jsonl'):
        for l in open(f): j=json.loads(l); c[j['i']]=j
    return c
def rays(c,w,h):
    f=h/2/np.tan(np.radians(c['fov'])/2); x,y=np.meshgrid(np.arange(w)+.5,np.arange(h)+.5)
    return f,(x-w/2)/f,(h/2-y)/f
def warp(ca,za,cb):
    """where each pixel of a is found in b, and how deep it should be there"""
    h,w=za.shape; f,X,Y=rays(ca,w,h)
    B=np.array([ca['x'],ca['y'],ca['z']]); P=np.stack([X*za,Y*za,-za],-1)@B+np.array(ca['o'])
    q=(P-np.array(cb['o']))@np.array([cb['x'],cb['y'],cb['z']]).T; fb=h/2/np.tan(np.radians(cb['fov'])/2)
    zb=np.maximum(-q[...,2],1e-3)
    return (q[...,0]/zb*fb+w/2-.5).astype(np.float32),(h/2-q[...,1]/zb*fb-.5).astype(np.float32),zb.astype(np.float32)
def surface_edges(z,lit=None):
    """creases, outlines and shadow edges; what is left is smooth surface in smooth light"""
    h,w=z.shape; f=h/2/np.tan(np.radians(50)/2); i=1/np.maximum(z,1e-3)      # on a flat face 1/depth is a plane on the screen
    r=np.abs(cv2.Laplacian(i,cv2.CV_32F,ksize=1)/i); e=r>0.004
    gx=(np.roll(i,-2,1)-np.roll(i,2,1))/4*f; gy=(np.roll(i,-2,0)-np.roll(i,2,0))/4*f
    x,y=np.meshgrid(np.arange(w)-w/2,np.arange(h)-h/2); n=np.stack([gx,gy,i-(gx*x+gy*y)/f],-1); n/=np.maximum(np.linalg.norm(n,axis=-1,keepdims=True),1e-9)
    for ax in (0,1): e|=(np.roll(n,3,ax)*np.roll(n,-3,ax)).sum(-1)<0.985     # a turn of 10 degrees within 6 px is a crease
    if lit is not None:
        l=G(lit,1.0); e|=np.hypot(cv2.Sobel(l,cv2.CV_32F,1,0)/8,cv2.Sobel(l,cv2.CV_32F,0,1)/8)>0.02
    return cv2.dilate(e.astype(np.uint8),np.ones((3,3)))>0
def moire(I,z,lit,full=False):
    """Local ink share (blurred until the lines are gone), minus what the light explains, in the 25 to 130 px band.
    Each smooth surface is taken alone, so outlines never leak in."""
    ok=(~cv2.dilate(surface_edges(z,lit).astype(np.uint8),np.ones((5,5))).astype(bool)).astype(np.uint8)
    n,lab,st,_=cv2.connectedComponentsWithStats(ok,connectivity=4)
    R=np.full(I.shape,np.nan,np.float32)
    for k in range(1,n):
        x,y,w,h,a=st[k]
        if a<6000 or min(w,h)<50: continue
        p=50; y0,y1,x0,x1=max(0,y-p),y+h+p,max(0,x-p),x+w+p
        m=(lab[y0:y1,x0:x1]==k).astype(np.float32); i=I[y0:y1,x0:x1]; l=lit[y0:y1,x0:x1]
        g=G(m,10); C=G(i*m,10)/np.maximum(g,1e-3); L=G(l*m,10)/np.maximum(g,1e-3); core=(m>0)&(g>0.75)
        if core.sum()<3000: continue
        q=np.unique(np.quantile(L[core],np.linspace(0,1,9)))     # ink share as a function of light, eight steps
        if len(q)>2 and q[-1]-q[0]>0.01:
            mid=[];val=[]
            for u,v in zip(q[:-1],q[1:]):
                s=core&(L>=u)&(L<=v)
                if s.sum()>50: mid.append(L[s].mean()); val.append(C[s].mean())
            E=np.interp(L,mid,val)
        else: E=np.full_like(C,C[core].mean())
        d=(C-E).astype(np.float32); c=core.astype(np.float32); slow=G(d*c,40)/np.maximum(G(c,40),1e-3)
        r=d-slow; R[y0:y1,x0:x1][core]=r[core]
    v=R[np.isfinite(R)]
    if not len(v): return dict(rms=float('nan'),area=float('nan'),seen=0.0),R
    amp=np.sqrt(np.maximum(G(np.nan_to_num(R)**2,15)/np.maximum(G(np.isfinite(R).astype(np.float32),15),1e-3),0))
    loc=amp[np.isfinite(R)]
    return dict(rms=float(np.sqrt((v**2).mean())),area=float((loc>0.04).mean()),seen=float(len(v)/I.size)),R
def swirl(I,z,lit):
    """False line patterns (rosettes) that keep the tone right but bend where the surface is smooth.
    Share of clearly-lined area whose direction turns faster than 1.5 degrees a pixel (tighter than a 38 px radius)."""
    ok=~surface_edges(z,lit); bad=cv2.dilate((~ok).astype(np.uint8),np.ones((21,21)))>0
    i=G(I,0.8); x=cv2.Sobel(i,cv2.CV_32F,1,0); y=cv2.Sobel(i,cv2.CV_32F,0,1)
    a=G(x*x-y*y,6); b=G(2*x*y,6); e=G(x*x+y*y,6); m=np.hypot(a,b); coh=m/np.maximum(e,1e-6); u=(a+1j*b)/np.maximum(m,1e-9)
    gy,gx=np.gradient(u); turn=np.degrees(np.hypot(np.abs(gx),np.abs(gy)))/2
    use=~bad&(e>0.02)&(coh>0.3); hit=use&(turn>1.5)
    return (float(hit.sum()/max(use.sum(),1)) if use.sum()>3000 else float('nan')),hit
def track(d,t,N,cs,cache,s):
    """frames t-N..t+N brought on to frame t"""
    z=depth(f'{d}/z_{t:03d}.png'); lit=cv2.imread(f'{d}/lit_{t:03d}.png',0).astype(np.float32)/255
    ok=~cv2.dilate(surface_edges(z,lit).astype(np.uint8),np.ones((7,7))).astype(bool); out=[]
    for k in range(t-N,t+N+1):
        if k not in cache: cache[k]=(ink(f'{d}/f_{k:03d}.png'),depth(f'{d}/z_{k:03d}.png'))
        i,zk=cache[k]; x,y,zz=warp(cs[t],z,cs[k])
        ok&=(x>8)&(y>8)&(x<i.shape[1]-9)&(y<i.shape[0]-9)
        ok&=np.abs(cv2.remap(zk,x,y,cv2.INTER_LINEAR)-zz)<0.012*zz
        out.append([cv2.remap(G(i,u),x,y,cv2.INTER_CUBIC) for u in s])
    for k in [k for k in cache if k<t-N]: del cache[k]
    return ok,[np.stack([o[j] for o in out]) for j in range(len(s))]
def wobble(S):
    """rms of what is left after a smooth drift (a parabola in time) is taken away"""
    n=len(S); t=np.linspace(-1,1,n); A=np.stack([np.ones(n),t,t*t],1); H=np.eye(n)-A@np.linalg.pinv(A)
    r=np.tensordot(H.astype(np.float32),S,1); return np.sqrt((r**2).sum(0)/(n-3))
def pops(S,ok):
    """a piece of line at least 12 px long whose ink changes by over 0.2 (half of a one-pixel line), most of it in a single step"""
    n=len(S)//2; a=np.median(S[n-3:n+1],0); b=np.median(S[n+1:n+5],0); step=S[n+1]-S[n]; ch=b-a
    p=(ok&(np.abs(ch)>0.2)&(step*ch>0)&(np.abs(step)>0.7*np.abs(ch))).astype(np.uint8)
    k,lab,st,_=cv2.connectedComponentsWithStats(p,connectivity=8); keep=np.zeros(p.shape,bool); c=0
    for j in range(1,k):
        if np.hypot(st[j,2],st[j,3])>=12 and st[j,4]>=10: c+=1; keep|=lab==j
    return c,keep
def run(d,every=6,save=None):
    fs=sorted(int(os.path.basename(f)[2:5]) for f in glob.glob(d+'/f_*.png')); cs=cams(d)
    if not os.path.exists(f'{d}/z_{fs[-1]:03d}.png'):    # still camera: one depth picture serves all
        for i in fs[1:]:
            p=f'{d}/z_{i:03d}.png'
            if not os.path.exists(p): os.symlink(f'z_{fs[0]:03d}.png',p)
    res=dict(moire_rms=[],moire_area=[],swirl=[],shim_line=[],shim_tone=[],pops=[]); cache={}; worst={}
    def note(k,v,t,m):
        res[k].append(v)
        if v>=max(res[k]): worst[k]=(t,m)
    for t in range(fs[0],fs[-1]+1,every*2):
        A=(ink(f'{d}/f_{t:03d}.png'),depth(f'{d}/z_{t:03d}.png'),cv2.imread(f'{d}/lit_{t:03d}.png',0).astype(np.float32)/255)
        m,R=moire(*A); w,hit=swirl(*A); note('swirl',w,t,hit.astype(np.float32))
        note('moire_rms',m['rms'],t,np.abs(np.nan_to_num(R))/0.1); res['moire_area'].append(m['area'])
    N=5
    for t in range(fs[0]+N,fs[-1]-N+1,every):
        ok,(a,b)=track(d,t,N,cs,cache,(1.0,8.0)); loc=b[N]; hat=ok&(loc>0.05)&(loc<0.95)
        w=wobble(a); note('shim_line',float(w[hat].mean()),t,w*hat/0.3); w=wobble(b)
        inner=cv2.erode(ok.astype(np.uint8),np.ones((17,17)))>0
        if inner.sum()>5000: note('shim_tone',float(np.sqrt((w[inner]**2).mean())),t,w*inner/0.04)
        c,keep=pops(a,ok); note('pops',c/ (hat.sum()/1e5),t,cv2.dilate(keep.astype(np.float32),np.ones((5,5))))
    out={k:dict(mean=float(np.nanmean(v)),worst=float(np.nanmax(v)),limit=T[k],verdict='PASS' if np.nanmax(v)<=T[k] else 'FAIL') for k,v in res.items() if v}
    if save:
        os.makedirs(save,exist_ok=True); json.dump(out,open(save+'/numbers.json','w'),indent=1)
        for k,(t,m) in worst.items():
            f=cv2.imread(f'{d}/f_{t:03d}.png'); g=cv2.addWeighted(f,.45,np.full_like(f,255),.55,0).astype(np.float32); m=np.clip(m,0,1)[...,None]
            cv2.imwrite(f'{save}/{k}_f{t:03d}.png',(g*(1-m)+m*np.array([30,30,220])).astype(np.uint8))
    return out
if __name__=='__main__':
    r=run(sys.argv[1],int(sys.argv[3]) if len(sys.argv)>3 else 6,sys.argv[2] if len(sys.argv)>2 else None)
    for k,v in r.items(): print(f"{k:11s} mean {v['mean']:.4f} worst {v['worst']:.4f} limit {v['limit']} {v['verdict']}")
