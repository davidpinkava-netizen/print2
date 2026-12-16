# Cut parts out of woodcut scans.  usage: cut.py spec.json [name ...]
# Each part: src, poly [[x,y]...] in source px, optional erase [[poly]...],
# thr (ink below this grey, default 128), blur, open (px; detach thin background
# lines, keep the big pieces), minblob, out size via 'scale'.
# Output PNG RGBA: ink black, the inside of the silhouette paper-white, outside clear.
import sys, json
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
S='/tmp/claude-0/s/159579083126/scratchpad/'
spec=json.load(open(sys.argv[1]))
only=set(sys.argv[2:])
for name,p in spec.items():
    if only and name not in only: continue
    im=Image.open(S+p['src']).convert('L')
    if p.get('scale'): im=im.resize((int(im.width*p['scale']),int(im.height*p['scale'])),Image.LANCZOS)
    k=p.get('scale',1)
    polys=[[(x*k,y*k) for x,y in q] for q in [p['poly']]+p.get('extra',[])]
    xs=[x for q in polys for x,_ in q]; ys=[y for q in polys for _,y in q]
    pad=4; box=(int(min(xs))-pad,int(min(ys))-pad,int(max(xs))+pad,int(max(ys))+pad)
    g=im.crop(box)
    if p.get('blur'): g=g.filter(ImageFilter.GaussianBlur(p['blur']))
    a=np.array(g).astype(float)
    ink=a<p.get('thr',128)
    m=Image.new('L',g.size,0); d=ImageDraw.Draw(m)
    for q in polys: d.polygon([(x-box[0],y-box[1]) for x,y in q],fill=255)
    for e in p.get('erase',[]):
        d.polygon([(x*k-box[0],y*k-box[1]) for x,y in e],fill=0)
    inside=np.array(m)>0
    ink&=inside
    if p.get('open'):
        r=p['open']; st=np.ones((2*r+1,2*r+1),bool)
        core=nd.binary_opening(ink,st)
        lab,n=nd.label(core)
        if n:
            sz=nd.sum(core,lab,range(1,n+1))
            keep=np.isin(lab,[i+1 for i,s in enumerate(sz) if s>=p.get('keepfrac',0.05)*sz.max()])
            ink&=nd.binary_dilation(keep,st,iterations=2)
    lab,n=nd.label(ink)
    if n:
        sz=nd.sum(ink,lab,range(1,n+1))
        ink=np.isin(lab,[i+1 for i,s in enumerate(sz) if s>=p.get('minblob',12)])
    # silhouette: close the ink, fill the holes, stay inside the outline
    r=p.get('close',6); st=np.ones((2*r+1,2*r+1),bool)
    sil=nd.binary_fill_holes(nd.binary_closing(np.pad(ink,r+2),st))[r+2:-r-2,r+2:-r-2]&inside
    sil|=ink
    out=np.zeros(a.shape+(4,),np.uint8)
    out[sil]=[255,255,255,255]; out[ink]=[0,0,0,255]
    ys_,xs_=np.nonzero(sil)
    o=Image.fromarray(out).crop((xs_.min(),ys_.min(),xs_.max()+1,ys_.max()+1))
    o.save(S+'parts/'+name+'.png')
    off=(int(box[0]+xs_.min()),int(box[1]+ys_.min()))
    meta={'w':o.width,'h':o.height,'ox':off[0],'oy':off[1],'k':k}
    json.dump(meta,open(S+'parts/'+name+'.json','w'))
    print(name,meta)
