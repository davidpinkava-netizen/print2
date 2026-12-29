import numpy as np,sys
from PIL import Image
from scipy.ndimage import gaussian_filter as G
r=np.random.default_rng(1)
for i,o in (('fb','film-press'),('fa','film-room')):
    a=np.asarray(Image.open(i+'.png').convert('RGB')).astype(float)/255
    a=np.stack([G(a[...,c],.7) for c in range(3)],-1)                         # an old lens is never quite sharp
    hot=np.clip(a-.72,0,1); a=a+np.stack([G(hot[...,c],q)*k for c,(q,k) in enumerate(((26,1.3),(18,.7),(12,.4)))],-1)   # light bleeding red into the film
    l=a@[.3,.6,.1]; a=l[...,None]+(a-l[...,None])*1.18
    a=np.clip(a,0,1); a[...,0]=a[...,0]**.96; a[...,2]=a[...,2]*.94+.012
    n=np.stack([G(r.normal(size=l.shape),.75) for _ in range(3)],-1); n=n*.45+n.mean(-1,keepdims=True)*.9; a+=n/n.std()*.021*(1.15-l[...,None])
    h,w=l.shape; y,x=np.mgrid[-1:1:h*1j,-1:1:w*1j]; a*=(1-.22*(x*x*.8+y*y*.5))[...,None]
    Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).save(o+'.png')
