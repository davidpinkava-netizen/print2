# Turn the cut parts into game assets: assets/cuts/*.png and data/woodcuts.js.
import json
from PIL import Image
S='/tmp/claude-0/s/159579083126/scratchpad/'
R='/home/user/print2/'
# bases: chin (where the head's chin goes), face (px, for sizing heads), foot (bottom y), grip (hand), lift (units the feet sit above the ground)
BASES={
 'man':   dict(chin=(268,195),face=75, foot=642,grip=(488,362)),
 'woman': dict(chin=(150,280),face=55, foot=558,grip=(255,268)),
 'clergy':dict(chin=(390,290),face=103,foot=966,grip=(632,385)),
 'witch': dict(chin=(304,256),face=50, foot=445,grip=(252,318),lift=40),
 'devil': dict(chin=(293,437),face=57, foot=560,grip=(352,462)),
 'hanged':dict(chin=(1140,975),face=90,foot=1544,grip=(990,1200),lift=14),
 'crone': dict(chin=(131,190),face=48, foot=383,grip=(182,150)),
 'hangedwoman':dict(chin=(345,126),face=36,foot=327,grip=(330,215),lift=14),
}
HEADS={'hat':((268,195),75),'coif':((150,280),55),'witchhat':((304,256),50),'horned':((447,212),47),
 'devilhead':((293,437),57),'cap':((390,290),103),'lady':((757,175),67),'noose':((1140,975),90),'hood':((345,126),36),'hood2':((131,190),48)}
# held: grip point, size (units, longest side), rotation
HELD={'knife':((412,386),50,-60),'book':((640,385),50,0)}
# at the feet: height in units
FEET={'holt':34,'sacke':56,'vinegartom':52,'jarmara':46,'hog':40,'blackdog':44}
TOP,GROUND,WMAX=300,284,196
out={}
def save(n):
    im=Image.open(S+'parts/'+n+'.png')
    m=json.load(open(S+'parts/'+n+'.json'))
    im.save(R+'assets/cuts/'+n+'.png',optimize=True)
    return im,m
NAT={'man':'hat','woman':'coif','clergy':'cap','witch':'witchhat','devil':'devilhead','hanged':'noose','hangedwoman':'hood','crone':'hood2'}
for n,b in BASES.items():
    im,m=save(n)
    cx,cy=b['chin'][0]-m['ox'],b['chin'][1]-m['oy']
    foot=b['foot']-m['oy']; lift=b.get('lift',0)
    hm=json.load(open(S+'parts/'+NAT[n]+'.json')); ha=HEADS[NAT[n]]
    above=(ha[0][1]-hm['oy'])*b['face']/ha[1]   # natural head above the chin, in this base's px
    s=min((GROUND-lift-6)/(above+foot-cy), WMAX/m['w'], 200/(foot-cy+30))
    y=GROUND-lift-foot*s; x=100-cx*s
    x=min(max(x,2),198-m['w']*s)
    gx,gy=(b['grip'][0]-m['ox'])*s+x,(b['grip'][1]-m['oy'])*s+y
    l,r=x,200-(x+m['w']*s)
    pet=[ round(l/2) if l>r else round(200-r/2), GROUND]
    out[n]=dict(src='assets/cuts/%s.png'%n,x=round(x,1),y=round(y,1),w=round(m['w']*s,1),h=round(m['h']*s,1),
        chin=[round(cx*s+x,1),round(cy*s+y,1)],face=round(b['face']*s,1),grip=[round(gx,1),round(gy,1)],pet=pet)
for n,(a,f) in HEADS.items():
    im,m=save(n)
    out[n]=dict(src='assets/cuts/%s.png'%n,w=m['w'],h=m['h'],ax=a[0]-m['ox'],ay=a[1]-m['oy'],face=f)
for n,(a,size,rot) in HELD.items():
    im,m=save(n)
    out[n]=dict(src='assets/cuts/%s.png'%n,w=m['w'],h=m['h'],ax=a[0]-m['ox'],ay=a[1]-m['oy'],size=size,rot=rot)
for n,h in FEET.items():
    im,m=save(n)
    out[n]=dict(src='assets/cuts/%s.png'%n,w=m['w'],h=m['h'],size=h)
js='/* Generated from the woodcut cut-outs: where each piece sits. See DESIGN-rethink.md, "Real woodcuts". */\nwindow.TYPE_HIGH_CUTS = '+json.dumps(out,indent=1)+';\n'
open(R+'data/woodcuts.js','w').write(js)
for k,v in out.items(): print(k,{kk:vv for kk,vv in v.items() if kk!='src'})
