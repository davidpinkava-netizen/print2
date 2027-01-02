import bpy, json, numpy as np, sys, os, math, re
from mathutils import Vector
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
D=os.path.dirname(os.path.abspath(__file__)); A=sys.argv[1:]; arg=dict(a.split('=') for a in A)
W=int(arg.get('w',960)); SPP=int(arg.get('spp',48)); OUT=arg.get('out','film.png'); VIEW=arg.get('view','a'); HAZE=float(arg.get('haze',0.02))
d=json.load(open(D+'/scene.json')); raw=open(D+'/scene.bin','rb').read(); M={m['id']:m for m in d['mats']}
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def new(name):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'); return m,nt,b
def noise(nt,vec,scale,detail=6,rough=.6,dist=0):
    n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=scale; n.inputs['Detail'].default_value=detail; n.inputs['Roughness'].default_value=rough; n.inputs['Distortion'].default_value=dist
    if vec: nt.links.new(vec,n.inputs['Vector'])
    return n.outputs[0]
def ramp(nt,f,*st):
    r=nt.nodes.new('ShaderNodeValToRGB'); e=r.color_ramp.elements
    while len(e)<len(st): e.new(.5)
    for q,(p,c) in zip(e,st): q.position=p; q.color=(*c,1) if len(c)==3 else c
    nt.links.new(f,r.inputs[0]); return r.outputs[0]
def mathn(nt,op,a,b):
    n=nt.nodes.new('ShaderNodeMath'); n.operation=op
    for i,v in enumerate((a,b)):
        if isinstance(v,(int,float)): n.inputs[i].default_value=v
        else: nt.links.new(v,n.inputs[i])
    return n.outputs[0]
def attr(nt,name): n=nt.nodes.new('ShaderNodeAttribute'); n.attribute_name=name; return n
def pos(nt): return nt.nodes.new('ShaderNodeNewGeometry').outputs['Position']
def bump(nt,b,h,s,dist=.002): n=nt.nodes.new('ShaderNodeBump'); n.inputs['Strength'].default_value=s; n.inputs['Distance'].default_value=dist; nt.links.new(h,n.inputs['Height']); nt.links.new(n.outputs[0],b.inputs['Normal'])
def mul(nt,c,f):
    n=nt.nodes.new('ShaderNodeMix'); n.data_type='RGBA'; n.blend_type='MULTIPLY'; n.inputs[0].default_value=1; nt.links.new(c,n.inputs[6]); nt.links.new(f,n.inputs[7]); return n.outputs[2]
def wood(name,dark,light,rough=(.42,.75),grime=.6):
    m,nt,b=new(name); g=attr(nt,'gr').outputs['Vector']; rnd=attr(nt,'rnd').outputs['Fac']
    fine=noise(nt,g,1.0,8,.7,.4); broad=noise(nt,g,.16,4,.6,1.2)
    f=mathn(nt,'ADD',mathn(nt,'MULTIPLY',fine,.62),mathn(nt,'MULTIPLY',broad,.38)); f=mathn(nt,'ADD',f,mathn(nt,'MULTIPLY',mathn(nt,'SUBTRACT',rnd,.5),.16))
    c=ramp(nt,f,(.34,dark),(.52,tuple((x+y)/2.3 for x,y in zip(dark,light))),(.68,light)); dirt=noise(nt,pos(nt),5,5,.65); c=mul(nt,c,ramp(nt,dirt,(.32,(1-grime,)*3),(.62,(1,1,1))))
    # worn, paler edges and dirt in the corners
    ao=nt.nodes.new('ShaderNodeAmbientOcclusion'); ao.inputs['Distance'].default_value=.05; ao.samples=4; c=mul(nt,c,ramp(nt,ao.outputs['AO'],(.2,(.35,.32,.3)),(.8,(1,1,1))))
    nt.links.new(c,b.inputs['Base Color']); nt.links.new(ramp(nt,fine,(.3,(rough[1],)*3),(.7,(rough[0],)*3)),b.inputs['Roughness']); bump(nt,b,f,.55,.0025); return m
def plain(name,c1,c2,rough=.7,scale=8,metal=0,bmp=.2,dist=.001,**kw):
    m,nt,b=new(name); n=noise(nt,pos(nt),scale,8,.62); nt.links.new(ramp(nt,n,(.35,c1),(.65,c2)),b.inputs['Base Color']); b.inputs['Metallic'].default_value=metal
    nt.links.new(ramp(nt,n,(.3,(min(rough*1.25,1),)*3),(.7,(rough*.8,)*3)),b.inputs['Roughness']); bump(nt,b,noise(nt,pos(nt),scale*5,6),bmp,dist)
    for k,v in kw.items(): b.inputs[k.replace('_',' ')].default_value=v
    return m
def plaster():
    m,nt,b=new('plaster'); p=pos(nt); a=noise(nt,p,1.3,8,.65,.3); c=ramp(nt,a,(.3,(.13,.088,.05)),(.5,(.25,.18,.108)),(.7,(.34,.265,.17)))
    sx=nt.nodes.new('ShaderNodeSeparateXYZ'); nt.links.new(p,sx.inputs[0]); h=mathn(nt,'ADD',mathn(nt,'MULTIPLY',sx.outputs[2],.4),mathn(nt,'MULTIPLY',a,.35)); c=mul(nt,c,ramp(nt,h,(.10,(.42,.36,.3)),(.34,(1,1,1)),(.72,(1,1,1)),(1.0,(.34,.29,.25))))
    v=nt.nodes.new('ShaderNodeTexVoronoi'); v.feature='DISTANCE_TO_EDGE'; v.inputs['Scale'].default_value=1.5; wp=nt.nodes.new('ShaderNodeVectorMath'); wp.operation='ADD'; nz=nt.nodes.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value=3; nz.inputs['Detail'].default_value=8; nt.links.new(p,nz.inputs['Vector']); nt.links.new(p,wp.inputs[0]); nt.links.new(nz.outputs[1],wp.inputs[1]); nt.links.new(wp.outputs[0],v.inputs['Vector'])
    c=mul(nt,c,ramp(nt,v.outputs[0],(0,(.45,.4,.35)),(.012,(1,1,1)))); nt.links.new(c,b.inputs['Base Color']); b.inputs['Roughness'].default_value=.92; bump(nt,b,mathn(nt,'ADD',a,mathn(nt,'MULTIPLY',noise(nt,p,16,8),.35)),.7,.012); return m
def printed(i,art):
    m,nt,b=new('print%d'%i); uv=nt.nodes.new('ShaderNodeUVMap').outputs[0]; mp=nt.nodes.new('ShaderNodeMapping'); s=(34/29,45/39.6); mp.inputs['Scale'].default_value=(s[0],s[1],1); mp.inputs['Location'].default_value=(.5-.5*s[0],.5-.5*s[1],0); nt.links.new(uv,mp.inputs[0])
    t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(D+'/art%d.png'%art); t.extension='EXTEND'; t.image.colorspace_settings.name='sRGB'; nt.links.new(mp.outputs[0],t.inputs[0])
    # outside the page the paper is bare
    mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.inputs[0].default_value=1; mx.inputs[6].default_value=(1,1,1,1); nt.links.new(ramp(nt,t.outputs[0],(.1,(.03,.026,.022)),(.75,(1,1,1))),mx.inputs[7])
    pa=ramp(nt,noise(nt,pos(nt),14,8),(.3,(.60,.50,.35)),(.7,(.76,.67,.50))); nt.links.new(mul(nt,pa,mx.outputs[2]),b.inputs['Base Color']); b.inputs['Roughness'].default_value=.85; bump(nt,b,noise(nt,pos(nt),30,8),.25,.002); return m
def glow(name,c,s):
    m,nt,b=new(name); b.inputs['Emission Color'].default_value=(*c,1); b.inputs['Emission Strength'].default_value=s; b.inputs['Base Color'].default_value=(*c,1); return m
def paper(): 
    m,nt,b=new('paper'); g=attr(nt,'gr').outputs['Vector']; c=ramp(nt,noise(nt,pos(nt),7,6),(.3,(.58,.48,.34)),(.7,(.74,.65,.49))); nt.links.new(c,b.inputs['Base Color']); b.inputs['Roughness'].default_value=.9; bump(nt,b,noise(nt,pos(nt),40,6),.2,.001); return m
oak=wood('oak',(.045,.019,.0075),(.30,.140,.055)); oak2=wood('oak2',(.022,.0095,.0042),(.13,.060,.025)); beam=wood('beam',(.010,.0052,.0028),(.060,.030,.014),(.55,.85)); board=wood('board',(.040,.022,.012),(.26,.15,.085),(.38,.8),.75); pine=wood('pine',(.12,.060,.022),(.42,.25,.11)); box=wood('box',(.17,.08,.022),(.46,.27,.09),(.3,.5),.3)
iron=plain('iron',(.035,.030,.027),(.13,.115,.10),.42,12,.9,.4); lead=plain('lead',(.12,.12,.12),(.34,.33,.32),.42,30,.9); pewter=plain('pewter',(.18,.17,.15),(.42,.40,.36),.3,10,1,.1); black=plain('black',(.004,.0035,.003),(.012,.010,.009),.5); ink=plain('ink',(.002,.002,.002),(.004,.0035,.003),.12,20,0,.35,.002)
clay=plain('clay',(.16,.052,.020),(.33,.13,.052),.32,6); white=plain('white',(.52,.45,.34),(.72,.65,.53),.5,9); glass=plain('glass',(.012,.028,.010),(.03,.055,.02),.08,5,0,.1); leather=plain('leather',(.045,.018,.008),(.16,.070,.028),.48,9,0,.6,.003); balls=plain('balls',(.12,.060,.026),(.33,.19,.095),.55,14,0,.5,.003)
red=plain('red',(.16,.010,.008),(.34,.026,.016),.85,20,0,.5,.002,Sheen_Weight=.5); linen=plain('linen',(.36,.29,.19),(.55,.46,.33),.95,24,0,.5,.002); felt=plain('felt',(.006,.005,.005),(.02,.017,.015),.95,30,0,.3,.001,Sheen_Weight=.4); wrap=plain('wrap',(.10,.115,.13),(.20,.215,.23),.9,9,0,.5,.004); cord=plain('cord',(.17,.11,.055),(.38,.27,.15),.95,60,0,.8,.002)
books=plain('books',(.05,.012,.008),(.17,.055,.025),.5,7,0,.4,.002); bread=plain('bread',(.17,.070,.018),(.46,.25,.085),.75,16,0,.8,.006); stone=plain('stone',(.13,.12,.105),(.27,.25,.22),.6,5,0,.5,.004); parch=plain('parch',(.30,.20,.10),(.52,.39,.22),.6,6,0,.4,.004); wax=plain('wax',(.62,.48,.27),(.74,.60,.37),.4,8,0,.1,.001,Subsurface_Weight=.4); horn=glow('horn',(.40,.20,.06),.25); sponge=plain('sponge',(.25,.15,.05),(.5,.33,.13),.95,60,0,1,.006)
water,nt,b=new('water'); b.inputs['Base Color'].default_value=(.05,.045,.035,1); b.inputs['Roughness'].default_value=.03; b.inputs['Metallic'].default_value=0; bump(nt,b,noise(nt,pos(nt),9,2),.15,.004)
flame=glow('flame',(1,.42,.10),60); oilp=glow('oiled',(1,.62,.28),float(arg.get('pane',2.2))); wall=plaster(); pap=paper(); crush=pap
T={}
def put(m,*ids):
    for i in ids: T[i]=m
put(crush,0); put(iron,1,34,42,70,84,47,49,51,53,101); put(leather,33,89,99); put(box,19,20,21,107); put(cord,22,31,108); T[22]=linen; put(sponge,23); put(clay,24,56,57); put(bread,26); put(black,27,106,109,110); put(pewter,28); put(horn,29); put(red,30); put(wrap,32); put(pap,36,61,74); put(books,37,55); put(white,38,98); put(glass,39); put(lead,41,85,86); put(cord,43); put(oak2,48,50,52,54,40,44); put(felt,59); put(linen,60); put(pap,62,63); put(beam,67,133); put(flame,68,72,79,82,92); put(wax,69,73,80,83,93); put(cord,71); put(water,75); put(balls,87,90); put(ink,88,91,94,95,96); put(stone,81,97); put(parch,102,103); put(oak,104,105); put(box,76,77,78); T[111]=white; put(iron,112,113,114,115,116,117,118,119,120,121,130); put(oak2,122,123,126,127,128,129,131,132); put(oilp,125); put(wall,134,135); put(board,136); put(iron,100)
rng=np.random.default_rng(3)
for n,p in enumerate(d['parts']):
    a=p['at']; v=np.frombuffer(raw,np.float32,p['v']*3,a).reshape(-1,3); a+=p['v']*12; uv=np.frombuffer(raw,np.float32,p['uv']*2,a).reshape(-1,2); a+=p['uv']*8; ix=np.frombuffer(raw,np.int32,p['i'],a)
    m=M[p['m']]; mat=T.get(p['m'])
    if p['m']==124:
        if v[:,0].mean()>3 or v[:,0].mean()<.5: continue
        mat=oilp
    if mat is None: mat=printed(p['m'],m['art']) if 'art' in m else oak
    T[p['m']]=mat if p['m']!=124 else None
    key=np.round(v*2000).astype(np.int64); _,wid=np.unique(key,axis=0,return_inverse=True); wid=wid.ravel(); nw=wid.max()+1
    pts=np.zeros((nw,3),np.float32); pts[wid]=v; tri=wid[ix].reshape(-1,3); src=ix.reshape(-1,3); ok=(tri[:,0]!=tri[:,1])&(tri[:,1]!=tri[:,2])&(tri[:,0]!=tri[:,2]); tri=tri[ok]; src=src[ok]
    if len(tri)==0: continue
    e=np.concatenate([tri[:,[0,1]],tri[:,[1,2]]]); nc,lab=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(nw,nw)),directed=False)
    gr=np.zeros((nw,3),np.float32); rn=rng.random(nc).astype(np.float32)
    order=np.argsort(lab); cuts=np.searchsorted(lab[order],np.arange(nc+1))
    for c in range(nc):
        q=order[cuts[c]:cuts[c+1]]; P=pts[q]-pts[q].mean(0)
        if len(q)>3: _,_,vt=np.linalg.svd(P[:4000] if len(P)>4000 else P,full_matrices=False); P=P@vt.T
        gr[q]=P*100*np.array([.045,1.1,1.1])+rng.random(3)*50
    B=np.stack([pts[:,0],-pts[:,2],pts[:,1]],1)
    me=bpy.data.meshes.new('p%d'%n); me.vertices.add(nw); me.vertices.foreach_set('co',B.ravel()); k=len(tri); me.loops.add(k*3); me.loops.foreach_set('vertex_index',tri.astype(np.int32).ravel()); me.polygons.add(k); me.polygons.foreach_set('loop_start',np.arange(0,k*3,3,dtype=np.int32)); me.polygons.foreach_set('loop_total',np.full(k,3,np.int32))
    if len(uv): l=me.uv_layers.new(name='uv'); u=uv[src.ravel()].copy(); u[:,1]=1-u[:,1]; l.data.foreach_set('uv',u.astype(np.float32).ravel())
    at=me.attributes.new('gr','FLOAT_VECTOR','POINT'); at.data.foreach_set('vector',gr.ravel()); at=me.attributes.new('rnd','FLOAT','POINT'); at.data.foreach_set('value',rn[lab])
    me.update(); me.validate(); me.materials.append(mat); o=bpy.data.objects.new('p%d'%n,me); sc.collection.objects.link(o)
    if (mat in (iron,lead,pewter,clay,glass,white,balls,ink,wax,flame,bread,leather,cord) or 'art' in m or p['m'] in (22,30,60,48,50,52,54,59)): me.shade_smooth(); me.set_sharp_from_angle(angle=math.radians(38))
    if 'art' in m: o.modifiers.new('t','SOLIDIFY').thickness=.0003
def V(x,y,z): return Vector((x/100,-z/100,y/100))
def aim(o,to): o.rotation_euler=(to-o.location).to_track_quat('-Z','Y').to_euler()
def light(kind,at,to,power,col,size=.1,**k):
    l=bpy.data.lights.new('l',kind); l.energy=power; l.color=col
    for q,v in k.items(): setattr(l,q,v)
    if kind=='AREA': l.size=size
    elif kind=='SUN': l.angle=size
    else: l.shadow_soft_size=size
    o=bpy.data.objects.new('l',l); o.location=at; sc.collection.objects.link(o); 
    if to: aim(o,to)
    return o
F=lambda k,x: float(arg.get(k,x))
c=V(340,191,172); s=Vector((-1,.38,-.62)); light('SUN',c-s*5,c,F('sun',34),(1,.70,.40),.012)
light('AREA',V(372,196,172),V(200,120,120),F('sky',60),(1,.80,.58),.9)           # the bright sky at that window
light('AREA',V(-38,170,-175),V(0,100,60),F('back',26),(.62,.76,1),.8)               # cold light behind the press
for f in d['flames']: light('POINT',Vector((f[0],-f[2],f[1]+.02)),None,F('candle',5),(1,.50,.18),.012)
light('SPOT',V(312,212,168),V(10,112,34),F('key',420),(1,.68,.40),.16,spot_size=math.radians(F('cone',40)),spot_blend=.9)                # the film's own lamp, out of the picture
VIEWS=dict(a=((292,160,238),(36,104,10),80,290),b=((206,146,176),(-10,112,20),70,230),c=((128,132,214),(-20,118,20),70,220))
eye,look,fov,foc=VIEWS[VIEW]; cd=bpy.data.cameras.new('c'); cd.sensor_width=36; cd.angle=math.radians(fov); cd.dof.use_dof=True; cd.dof.focus_distance=foc/100; cd.dof.aperture_fstop=F('stop',4); cam=bpy.data.objects.new('c',cd); cam.location=V(*eye); aim(cam,V(*look)); sc.collection.objects.link(cam); sc.camera=cam
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(.75,.82,1,1); bg.inputs[1].default_value=.35
if HAZE>0:
    bpy.ops.mesh.primitive_cube_add(size=1,location=(.54,-.6,1.2)); q=bpy.context.object; q.scale=(5.68,4.4,2.4); m=bpy.data.materials.new('haze'); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); vs=nt.nodes.new('ShaderNodeVolumeScatter'); vs.inputs['Density'].default_value=HAZE; vs.inputs['Anisotropy'].default_value=.45; vs.inputs['Color'].default_value=(1,.95,.88,1); o=nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(vs.outputs[0],o.inputs['Volume']); q.data.materials.append(m)
sc.render.engine='CYCLES'; cy=sc.cycles; cy.device='CPU'; cy.samples=SPP; cy.use_adaptive_sampling=True; cy.adaptive_threshold=.03; cy.use_denoising=True; cy.denoiser='OPENIMAGEDENOISE'; cy.max_bounces=7; cy.diffuse_bounces=4; cy.glossy_bounces=3; cy.volume_bounces=0; cy.sample_clamp_indirect=4; cy.time_limit=F('limit',85); cy.use_light_tree=True
sc.render.resolution_x=W; sc.render.resolution_y=int(W/2.35); sc.render.filepath=D+'/'+OUT; sc.view_settings.view_transform='AgX'; sc.view_settings.look=arg.get('look','AgX - High Contrast').replace('_',' '); sc.view_settings.exposure=F('exp',0)
bpy.ops.render.render(write_still=True); print('done',OUT)
