# Lays a filmed fire out as one picture: 48 grey frames, 8 by 6, cut where the end best meets the beginning.
# usage: flames.py <folder of frames 256x204> <out.png>
import sys, glob, numpy as np
from PIL import Image
f=[np.asarray(Image.open(p).convert('RGB')).astype(float) for p in sorted(glob.glob(sys.argv[1]+'/*.png'))]
g=[a[...,0]*0.6+a[...,1]*0.4 for a in f]; N,STEP=48,2
best=min(range(len(g)-N*STEP),key=lambda i:np.mean((((g[i]>70)*1.-(g[i+N*STEP]>70)*1.)**2)))
print('from frame',best,'of',len(g)); H,W=g[0].shape; A=np.zeros((6*H,8*W),np.uint8)
edge=np.clip(np.minimum(np.arange(W),np.arange(W)[::-1])/14,0,1)[None,:]*np.clip(np.arange(H)/10,0,1)[:,None]
for k in range(N): A[k//8*H:(k//8+1)*H,k%8*W:(k%8+1)*W]=np.clip(g[best+k*STEP]*edge,0,255)
Image.fromarray(A).save(sys.argv[2],optimize=True)
