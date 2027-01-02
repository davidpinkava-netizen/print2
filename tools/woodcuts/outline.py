# outline.py spec.json -> prints polys json, writes previews ol/<id>.png
# spec: [{id, src, rect:[x0,y0,x1,y1], thr, close, chin:[x,y] (optional, split head/body), cuty (drop below), erase:[[x0,y0,x1,y1]], invert}]
import os
import sys,json,cv2,numpy as np
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../')+'/';import os; O=os.environ.get('OUT','/tmp/outline/'); os.makedirs(O,exist_ok=True)
def poly_of(mask,eps):
    cs,_=cv2.findContours(mask,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
    c=max(cs,key=cv2.contourArea)
    a=cv2.approxPolyDP(c,eps,True)[:,0,:]
    return a
out={}
for s in json.load(open(sys.argv[1])):
    g=cv2.imread(R+s['src'],0); H,W=g.shape
    x0,y0,x1,y1=s['rect']; x1=min(x1,W); y1=min(y1,H)
    b=(g<s.get('thr',140)).astype(np.uint8)
    if s.get('invert'): b=1-b
    m=np.zeros_like(b); m[y0:y1,x0:x1]=b[y0:y1,x0:x1]
    for e in s.get('erase',[]): m[e[1]:e[3],e[0]:e[2]]=0
    if 'cuty' in s: m[s['cuty']:,:]=0
    n,lab,st,_=cv2.connectedComponentsWithStats(m,8)
    keep=np.zeros_like(m)
    for i in range(1,n):
        if st[i,4]>=s.get('minblob',25): keep[lab==i]=1
    r=s.get('close',7); k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*r+1,2*r+1))
    cl=cv2.morphologyEx(keep,cv2.MORPH_CLOSE,k)
    cl=cv2.dilate(cl,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(5,5)))
    n,lab,st,_=cv2.connectedComponentsWithStats(cl,8)
    if 'seed' in s:
        sx,sy=s["seed"]; win=lab[sy-15:sy+15,sx-15:sx+15]; ids=[i for i in np.unique(win) if i]
        if not ids: sys.exit("no ink near the seed of "+s["id"])
        big=max(ids,key=lambda i:st[i,4])
    else: big=1+np.argmax(st[1:,4])
    cl=(lab==big).astype(np.uint8)
    for a in s.get('add',[]): cl[a[1]:a[3],a[0]:a[2]]=1
    # fill holes
    ff=cl.copy(); fm=np.zeros((H+2,W+2),np.uint8); cv2.floodFill(ff,fm,(0,0),1); cl=cl|(1-ff)
    eps=s.get('eps',1.6)
    res={}
    if 'chin' in s:
        cy=s['chin'][1]; hx0,hx1=s.get('headbox',[0,W]); reg=np.zeros_like(cl); reg[:cy+3,hx0:hx1]=1
        hm=cl&reg; breg=np.zeros_like(cl); breg[:cy-6,hx0:hx1]=1; bm=cl&(1-breg)
        res['head']=poly_of(hm,eps).tolist(); res['body']=poly_of(bm,eps).tolist()
    else: res['poly']=poly_of(cl,eps).tolist()
    out[s['id']]=res
    v=cv2.cvtColor(g,cv2.COLOR_GRAY2BGR)
    cols=[(0,0,255),(255,0,0)]
    for i,(k2,p) in enumerate(res.items()): cv2.polylines(v,[np.array(p)],True,cols[i%2],2)
    if 'chin' in s: cv2.circle(v,tuple(s['chin']),6,(0,160,0),-1)
    if 'grip' in s: cv2.circle(v,tuple(s['grip']),6,(200,0,200),-1)
    if 'foot' in s: cv2.line(v,(0,s['foot']),(W,s['foot']),(0,160,0),1)
    pad=20; v=v[max(0,y0-pad):y1+pad,max(0,x0-pad):x1+pad]
    sc=min(1,600/v.shape[0]); v=cv2.resize(v,None,fx=sc,fy=sc)
    cv2.imwrite(O+s['id']+'.png',v)
import os
old=json.load(open(O+'polys.json')) if os.path.exists(O+'polys.json') else {}
old.update(out); json.dump(old,open(O+'polys.json','w'))
print({k:{kk:len(vv) for kk,vv in v.items()} for k,v in out.items()})
