import sys,numpy as np
from PIL import Image
def blur(a,s):
    r=int(s*3)+1;k=np.exp(-np.arange(-r,r+1)**2/2/s/s);k/=k.sum()
    a=np.apply_along_axis(lambda x:np.convolve(x,k,'same'),0,a);return np.apply_along_axis(lambda x:np.convolve(x,k,'same'),1,a)
for v in sys.argv[1:]:   # in the light the eye sums, not in screen numbers
    raw=[np.asarray(Image.open(f'o_{v}/{i:03d}.png').convert('L')).astype(float)/255 for i in range(10)]
    lin=[blur(np.where(a<.04045,a/12.92,((a+.055)/1.055)**2.4),3.0) for a in raw]
    dd=np.stack([np.abs(lin[i+1]-2*lin[i]+lin[i-1]) for i in range(1,9)])[:,12:-12,12:-12]
    print(v.ljust(10),'twinkle in light: mean %.5f 99th %.4f 99.9th %.4f | contrast %.3f'%(dd.mean(),np.percentile(dd,99),np.percentile(dd,99.9),raw[0].std()),flush=True)
    np.save('d_'+v,dd.max(0))
