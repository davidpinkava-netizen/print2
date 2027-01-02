# usage: grid.py src out [x0 y0 x1 y1] [step] [scale]
import sys
from PIL import Image, ImageDraw, ImageFont
a=sys.argv
im=Image.open(a[1]).convert('L')
box=tuple(map(int,a[3:7])) if len(a)>=7 else (0,0)+im.size
step=int(a[7]) if len(a)>7 else 50
sc=float(a[8]) if len(a)>8 else 1
im=im.crop(box).convert('RGB')
im=im.resize((int(im.width*sc),int(im.height*sc)))
d=ImageDraw.Draw(im)
f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',11)
x=(box[0]//step+1)*step
while x<box[2]:
    X=(x-box[0])*sc; d.line([(X,0),(X,im.height)],fill=(255,0,0) if x%(step*2)==0 else (255,150,150),width=1); d.text((X+2,2),str(x),fill=(0,0,255),font=f); x+=step
y=(box[1]//step+1)*step
while y<box[3]:
    Y=(y-box[1])*sc; d.line([(0,Y),(im.width,Y)],fill=(255,0,0) if y%(step*2)==0 else (255,150,150),width=1); d.text((2,Y+2),str(y),fill=(0,0,255),font=f); y+=step
im.save(a[2])
