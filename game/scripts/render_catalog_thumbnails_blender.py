"""Developer-only Blender contact sheet renderer for original Godot catalog meshes.
Run via render_catalog_thumbnails.sh. No room/hero/third-party source is opened."""
import bpy, json, struct, sys
from pathlib import Path
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
if len(args)!=2:
    raise RuntimeError("Expected exported catalog GLB and output PNG")
source, output=map(Path,args)
# Blender 4.3 lacks Godot's visibility extension; remove only that extension
# from this adjacent temporary proof file, never from any shipped game model.
raw=source.read_bytes()
size=struct.unpack_from('<I',raw,12)[0]
doc=json.loads(raw[20:20+size])
for field in ('extensionsRequired','extensionsUsed'):
    if field in doc:
        doc[field]=[v for v in doc[field] if v!='KHR_node_visibility']
for node in doc['nodes']:
    node.get('extensions',{}).pop('KHR_node_visibility',None)
payload=json.dumps(doc,separators=(',',':')).encode()
payload+=b' '*(-len(payload)%4)
tail=raw[20+size:]
adjusted=source.with_name('catalog-blender-compatible.glb')
adjusted.write_bytes(struct.pack('<4sII',b'glTF',2,20+len(payload)+len(tail))+struct.pack('<I4s',len(payload),b'JSON')+payload+tail)
from mathutils import Vector
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(adjusted))
ids=[doc['nodes'][i]['name'] for i in doc['nodes'][doc['scenes'][0]['nodes'][0]]['children']]
if len(ids)!=40:
    raise RuntimeError('Expected the 40-item atlas layout; update metadata and grid together.')
print('IDS',ids)
# Force a proven explicit vertex-colour shader, independently of glTF importer defaults.
for material in bpy.data.materials:
    material.use_nodes=True
    nodes=material.node_tree.nodes
    bs=next((n for n in nodes if n.type=='BSDF_PRINCIPLED'),None)
    if bs:
        bs.inputs['Roughness'].default_value=.84
        bs.inputs['Metallic'].default_value=0
        if not bs.inputs['Base Color'].is_linked:
            vc=nodes.new('ShaderNodeVertexColor')
            vc.layer_name='COLOR_0'
            material.node_tree.links.new(vc.outputs['Color'],bs.inputs['Base Color'])
direction=Vector((5,-7,5)).normalized()
rotation=(-direction).to_track_quat('-Z','Y')
right=rotation@Vector((1,0,0))
up=rotation@Vector((0,1,0))
def iter_mesh(node):
    if node.type=='MESH': yield node
    for child in node.children:
        yield from iter_mesh(child)
def corners(o):
    return [m.matrix_world@Vector(c) for m in iter_mesh(o) for c in m.bound_box]
for i,id in enumerate(ids):
    o=bpy.data.objects.get(id)
    if not o:
        raise RuntimeError('Missing '+id)
    bpy.context.view_layer.update()
    pts=corners(o)
    u=[p.dot(right) for p in pts]; v=[p.dot(up) for p in pts]
    scale=1.65/max(max(u)-min(u),max(v)-min(v))
    o.scale*=scale
    bpy.context.view_layer.update()
    pts=corners(o)
    vals=[[p.dot(axis) for p in pts] for axis in (right,up,direction)]
    middle=right*((max(vals[0])+min(vals[0]))/2)+up*((max(vals[1])+min(vals[1]))/2)+direction*((max(vals[2])+min(vals[2]))/2)
    goal=right*((i%8-3.5)*2)+up*((2-i//8)*2)
    mat=o.matrix_world.copy();mat.translation+=goal-middle;o.matrix_world=mat
    for obj in o.children_recursive:
        if obj.type=='LIGHT':obj.hide_render=True
# Camera
bpy.ops.object.camera_add(location=direction*26)
cam=bpy.context.object;cam.rotation_euler=rotation.to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=16
scene=bpy.context.scene;scene.camera=cam
def area(loc,power,size):
    bpy.ops.object.light_add(type='AREA',location=loc)
    l=bpy.context.object;l.rotation_euler=(-l.location).to_track_quat('-Z','Y').to_euler()
    l.data.energy=power;l.data.shape='DISK';l.data.size=size
area(direction*12-right*7+up*8,2600,16)
area(direction*9+right*8-up*3,1600,16)
scene.world.color=(.35,.35,.35)
scene.render.engine='CYCLES';scene.cycles.samples=96
scene.cycles.use_denoising=False
scene.render.resolution_x=1280;scene.render.resolution_y=800;scene.render.resolution_percentage=100
scene.render.film_transparent=True
scene.render.image_settings.file_format='PNG';scene.render.filepath=str(output)
scene.view_settings.view_transform='Standard';scene.view_settings.exposure=-.35
bpy.ops.render.render(write_still=True)

