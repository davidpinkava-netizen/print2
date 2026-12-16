# Draw a spec polygon on its source: ov.py name [scale]
import sys,json
from PIL import Image,ImageDraw
S='/tmp/claude-0/s/159579083126/scratchpad/'
p=json.load(open(S+'spec.json'))[sys.argv[1]]; sc=float(sys.argv[2]) if len(sys.argv)>2 else 2
im=Image.open(S+p['src']).convert('RGB')
xs=[x for x,_ in p['poly']]; ys=[y for _,y in p['poly']]
b=(max(0,min(xs)-30),max(0,min(ys)-30),min(im.width,max(xs)+30),min(im.height,max(ys)+30))
im=im.crop(b).resize((int((b[2]-b[0])*sc),int((b[3]-b[1])*sc)))
d=ImageDraw.Draw(im)
d.polygon([((x-b[0])*sc,(y-b[1])*sc) for x,y in p['poly']],outline=(255,0,0),width=2)
im.save(S+'cut/ov.png')
