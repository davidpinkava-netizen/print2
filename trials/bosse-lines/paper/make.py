# Weaves a seamless 1024 px sheet of paper from the blank margins of two Bosse prints (Met Museum scans, archive.org).
from PIL import Image, ImageFilter
import numpy as np
rng=np.random.default_rng(1647); src=[]
for f in ['ball','shoemaker']:
    im=Image.open(f'scholar/scans/{f}.jpg').convert('RGB'); a=np.asarray(im).astype(np.float32); g=a.mean(2)
    # the left margin, as far as it stays blank
    x0,x1={'ball':(78,244),'shoemaker':(78,206)}[f]   # between the edge of the sheet and the mark of the plate
    for y in range(420,a.shape[0]-560,14):
        for x in range(x0,x1-111,9):
            q=g[y:y+112,x:x+112]
            if q.min()>q.mean()-60: src.append((f,x,y))
print(len(src),'blank pieces')
flat={}
for f in ['ball','shoemaker']:
    im=Image.open(f'scholar/scans/{f}.jpg').convert('RGB').crop((0,0,420,2800)); a=np.asarray(im).astype(np.float32)
    x0,x1={'ball':(74,250),'shoemaker':(75,208)}[f]; a=a[:, x0:x1]
    im=Image.fromarray(np.pad(a,((0,0),(90,90),(0,0)),mode='reflect').astype(np.uint8)); low=np.asarray(im.filter(ImageFilter.GaussianBlur(30))).astype(np.float32)[:,90:-90]
    z=np.ones((a.shape[0],420,3),np.float32); z[:,x0:x1]=a/low; flat[f]=z
    
N=1024;B=112;O=32;S=B-O   # not a divisor: use 1024/ (32 cells) step 
n=13; S=N/n
out=np.zeros((N,N,3),np.float32); done=np.zeros((N,N),bool)
def cut(e):   # least-cost seam down a strip e (h,w)
    c=e.copy()
    for i in range(1,len(c)):
        l=np.pad(c[i-1],1,constant_values=1e9); c[i]+=np.minimum(np.minimum(l[:-2],l[1:-1]),l[2:])
    j=int(c[-1].argmin()); m=np.zeros_like(e)
    for i in range(len(c)-1,-1,-1):
        m[i,j:]=1
        if i: 
            lo=max(0,j-1); j=lo+int(c[i-1][lo:j+2].argmin())
    return m
for r in range(n):
    for c in range(n):
        y0=int(r*S);x0=int(c*S); ys=np.arange(y0,y0+B)%N; xs=np.arange(x0,x0+B)%N; ix=np.ix_(ys,xs)
        old=out[ix];have=done[ix]; best=None
        for k in rng.choice(len(src),min(110,len(src)),replace=False):
            f,x,y=src[k]; p=flat[f][y:y+B,x:x+B]
            e=((p-old)**2).sum(2)
            s=(e*have).sum()/max(have.sum(),1)
            if best is None or s<best[0]: best=(s,p,e)
        _,p,e=best; w=B-int(S); m=np.ones((B,B),np.float32)
        if have[:,:4].any(): m[:,:w+1]*=cut(e[:,:w+1])
        if have[:4,:].any(): m[:w+1,:]*=cut(e[:w+1,:].T).T
        if have[:,-4:].any(): m[:,-w-1:]*=cut(e[:,-w-1:][:,::-1])[:,::-1]
        if have[-4:,:].any(): m[-w-1:,:]*=cut(e[-w-1:,:].T[:,::-1])[:,::-1].T
        m=np.where(have,m,1.0)
        m=np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32)/255
        m=np.where(have,m,1.0)[...,None]
        out[ix]=old*(1-m)+p*m; done[ix]=True
out/=out.mean((0,1)); print('spread',out.std((0,1)))
Image.fromarray(np.clip(128+(out-1)*128*4,0,255).astype(np.uint8)).save('paper/paper.png')
Image.fromarray(np.clip(np.tile(out,(1,1,1))*np.array([238,227,211]),0,255).astype(np.uint8)).save('paper/look.png')
for f in ['ball','shoemaker','printers2','touch','sculptor']:
    a=np.asarray(Image.open(f'scholar/scans/{f}.jpg').convert('RGB').resize((1800,1400))).reshape(-1,3); l=a.sum(1)
    print(f,'ink',np.median(a[l<np.percentile(l,2)],axis=0),'paper',np.median(a[l>np.percentile(l,90)],axis=0))
