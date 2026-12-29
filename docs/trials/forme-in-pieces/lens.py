import numpy as np, re, sys
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import map_coordinates
D=sys.argv[1]+'/dayshots/m-'
for m in re.finditer(r'LENS (\w+) ([\d.]+) ([\d.]+) ([\d.]+)', open(sys.argv[1]+'/p-mock.log').read()):
    n=m[1]; cx,cy,r=[float(v)*1.5 for v in m.groups()[1:]]
    base=np.asarray(Image.open(D+'glass-'+n+'.png').convert('RGB')).astype(float); z=np.asarray(Image.open(D+'lens-'+n+'.png').convert('RGB')).astype(float)
    H,W=base.shape[:2]; y,x=np.mgrid[0:H,0:W]; dx=(x-cx)/r; dy=(y-cy)/r; d=np.hypot(dx,dy)
    k=0.86+0.14*d**2.5          # a real lens bends a little more at its edge
    sx=W/2+dx*k*H/2; sy=H/2+dy*k*H/2
    im=Image.fromarray(z.astype('uint8')).filter(ImageFilter.GaussianBlur(H/2/r*0.35)); z=np.asarray(im).astype(float)
    out=np.stack([map_coordinates(z[...,c],[sy,sx],order=1,mode='nearest') for c in range(3)],-1)
    a=np.clip((r+1-(np.hypot(x-cx,y-cy))),0,1)[...,None]
    img=Image.fromarray((base*(1-a)+out*a).clip(0,255).astype('uint8'))
    img.save(D+'done-'+n+'.png')
