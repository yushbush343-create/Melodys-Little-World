#!/usr/bin/env python3
"""Fill game/ with the QA22B assets and the 60 models from ../assets/characters.
Run once after checkout, then import with Godot 4.8."""
import json,struct,glob,os,re,zipfile
G=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));Z=os.path.join(os.path.dirname(G),'assets','characters')
D=G+'/assets/atelier';os.makedirs(D,exist_ok=True)
with zipfile.ZipFile(Z+'/Melodys-Little-World-QA22B-Unreleased-Private-Checkpoint.zip') as z:
    for n in z.namelist():
        rel=n.split('/',1)[-1]
        if n.endswith('/') or not (rel.startswith('assets/') or rel.startswith('ui/') and re.search(r'\.(png|ttf)(\.import)?$',rel)):continue
        p=os.path.normpath(os.path.join(G,rel));assert p.startswith(G+os.sep)
        os.makedirs(os.path.dirname(p),exist_ok=True);open(p,'wb').write(z.read(n))
packs=sorted(glob.glob(Z+'/Melody-60-Upgrade-*-animated.zip'));assert len(packs)==6
for pack in packs:
    with zipfile.ZipFile(pack) as z:
        for n in z.namelist():
            if n.endswith('.glb'):open(D+'/'+os.path.basename(n),'wb').write(z.read(n))
imp=open(G+'/assets/local/my_melody.glb.import').read()
params=imp[imp.index('[params]'):].replace('create_shadow_meshes=true','create_shadow_meshes=false').replace('animation/fps=30','animation/fps=60').replace('animation/remove_immutable_tracks=true','animation/remove_immutable_tracks=false')
srgb=lambda c:round(255*(12.92*c if c<=.0031308 else 1.055*c**(1/2.4)-.055))
title=lambda s:re.sub(r'[_\s]+',' ',s).strip().capitalize()
side=lambda s:re.sub(r'[_ ]([lr])$',lambda m:{'l':' left','r':' right'}[m[1].lower()],s,flags=re.I)
label=lambda s:title(side(s))
dye=lambda s:label(re.sub(r'^[A-Z]\d+[_ ]|soft textile$|\s*\bl\b(?=\|)|\s*\br\b(?=\|)','',s).replace('__',' ').replace('|',' ').replace('·',' ').replace('•',' ').strip())
out=[]
for f in sorted(glob.glob(D+'/*.glb'),key=os.path.basename):
    b=open(f,'rb');b.read(12);n,_=struct.unpack('<II',b.read(8));j=json.loads(b.read(n))
    base=os.path.basename(f);stem=base[:-4]
    open(D+'/'+base+'.import','w').write('[remap]\n\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\n\n[deps]\n\nsource_file="res://assets/atelier/%s"\n\n%s'%(base,params))
    slots=[];owner={}
    for x in j['nodes']:
        if 'mesh' not in x:continue
        s=(x.get('extras')or{}).get('wardrobe_slot','')
        if s and s not in slots:slots.append(s)
        for p in j['meshes'][x['mesh']]['primitives']:
            m=p.get('material')
            if m is not None:owner.setdefault(m,set()).add(s)
    dyes=[];names=set()
    for i,m in enumerate(j['materials']):
        if i not in owner:continue
        assert m['name'] not in names,(base,m['name']);names.add(m['name'])
        c=m.get('pbrMetallicRoughness',{}).get('baseColorFactor',[1,1,1,1])
        o=owner[i];dyes.append([m['name'],'#%02X%02X%02X'%tuple(srgb(v) for v in c[:3]),next(iter(o)) if len(o)==1 else ''])
    pick=[d[1] for d in dyes if d[0].lower().startswith('hood')] or [d[1] for d in dyes if 'hood' in d[0].lower()] or [dyes[0][1]]
    clip=[a['name'] for a in j['animations']];sig=[c for c in clip if c not in('neutral','idle','wave','ear_twitch','walk','bow')];assert len(sig)==1 and len(clip)==7,clip
    out.append({'id':'atelier_'+stem[:2],'name':title(stem[3:]),'file':base,'swatch':pick[0],'signature':sig[0].removesuffix('_loop'),'slots':[[x,label(x)] for x in sorted(slots)],'dyes':[[d[0],dye(d[0]),d[1],d[2]] for d in sorted(dyes,key=lambda d:d[2])]})
assert len(out)==60
json.dump(out,open(D+'/index.json','w'),separators=(',',':'),ensure_ascii=False)
print(sum(len(o['slots']) for o in out),'slots',sum(len(o['dyes']) for o in out),'dyes',[o['swatch'] for o in out])
