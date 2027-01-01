extends RefCounted
## Sewn-paper transfers, clipped against the actual catalogue section triangles.
## Coordinates/pitch are section-local metres. Never modify the source meshes.
const Catalog = preload("res://scene/catalog.gd")
const MAX_STICKERS := 6
const MAX_VERTICES := 12288
const MAX_SOURCE_INDICES := 98304
const MAX_DISTANCE := 100.0
const KINDS := ["heart", "star", "berry", "daisy", "bow", "moon"]
const SECTIONS := ["Body", "Drawer", "Bulb"]
const KEYS := ["id","kind","section","p","n","angle","size","color"]
const MARK := &"qa21_surface_sticker"
const INK_DEPTH := 0.00038
const MASK_SIZE := 96
# These are solid artwork channels, NOT submitted or external SVG. R=swatch,
# G=ivory paper/thread, B=sage leaf, black=stitch shadow; mixed hues are allowed.
const MOTIFS := {
 "heart": """<path d="M48 82C41 76 14 57 12 39 9 17 34 7 48 26 62 6 87 18 84 39 82 55 60 75 48 82Z" fill="#f00" stroke="#0f0" stroke-width="5"/><path d="M21 40C17 25 31 19 39 25M24 49Q34 65 47 72" fill="none" stroke="#0f0" stroke-width="2.5" stroke-dasharray="4 4"/><path d="M57 27q5-5 10-4" fill="none" stroke="#ad0" stroke-width="4"/>""",
 "star": """<path d="M48 8Q50 8 52 13L62 33 83 36Q90 37 85 43L68 59 71 82Q72 88 66 85L48 75 27 85Q22 88 23 81L27 59 11 43Q6 38 13 36L35 33 44 13Q46 8 48 8Z" fill="#f00" stroke="#0f0" stroke-width="4"/><path d="m44 31 4-9 5 12M19 41l10-2M31 73l2-9" fill="none" stroke="#0f0" stroke-width="2.8"/><path d="m53 57 2-4 2 4 4 2-4 2-2 4-2-4-4-2z" fill="#0f0"/>""",
 "berry": """<path d="M47 86C36 84 13 51 16 34 20 17 39 20 47 23 67 15 81 23 81 40 81 57 58 84 47 86Z" fill="#f00" stroke="#0f0" stroke-width="5"/><path d="M48 29q-10-1-17-12 10 0 15 5-1-9 2-14 4 5 4 13 7-6 15-5-3 8-11 12l8 5q-11 2-17-4-6 6-16 5z" fill="#00f" stroke="#0f0" stroke-width="2"/><g fill="#0f0"><ellipse cx="29" cy="41" rx="2" ry="3.6"/><ellipse cx="46" cy="43" rx="2" ry="3.6"/><ellipse cx="66" cy="40" rx="2" ry="3.6"/><ellipse cx="35" cy="55" rx="2" ry="3.6"/><ellipse cx="57" cy="54" rx="2" ry="3.6"/><ellipse cx="46" cy="67" rx="2" ry="3.6"/></g>""",
 "daisy": """<g fill="#f00" stroke="#0f0" stroke-width="4"><path d="M41 40C20 16 39 3 48 12 57 0 76 18 56 40 83 23 96 43 82 52 94 59 78 77 56 59 69 87 44 96 39 78 21 89 14 65 36 55 9 61 4 40 18 34 25 31 34 33 41 40Z"/></g><circle cx="48" cy="49" r="12" fill="#0f0"/><g fill="#820"><circle cx="44.5" cy="48" r="1.6"/><circle cx="52.5" cy="48" r="1.6"/></g><path d="M46 53q3 3 5 0" fill="none" stroke="#820" stroke-width="1.4"/>""",
 "bow": """<path d="M39 49 23 76 35 74 39 83 50 58 58 84 64 74 76 76 58 49" fill="#c00" stroke="#0f0" stroke-width="4"/><path d="M44 39C32 30 19 17 12 24 7 30 7 57 13 64 20 70 36 56 46 50L53 50C65 58 79 69 86 63 92 54 91 30 85 23 78 16 61 32 53 39Z" fill="#f00" stroke="#0f0" stroke-width="4"/><path d="m16 35 23 8-22 12m63-22-22 10 19 9" stroke="#a00" stroke-width="3" fill="none"/><rect x="40" y="36" width="16" height="19" rx="7" fill="#0f0"/><path d="m45 40-1 8" stroke="#ad0" stroke-width="2"/>""",
 "moon": """<path d="M68 13C41 11 19 28 18 50 16 74 42 91 65 80 77 74 84 64 86 54 75 64 61 66 51 57 36 44 42 22 68 13Z" fill="#f00" stroke="#0f0" stroke-width="4"/><path d="M27 46q-4 17 12 28" fill="none" stroke="#0f0" stroke-width="2.7" stroke-dasharray="4 4"/><path d="m74 22 2.8 7.5 7.2 2.8-7.2 2.8L74 43l-2.8-7.9-7.6-2.8 7.6-2.8z" fill="#0f0"/>"""
}
const MASK_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ink_mask : filter_linear_mipmap, repeat_disable;
uniform vec4 swatch : source_color = vec4(0.8,0.27,0.43,1.0);
uniform vec4 paper : source_color = vec4(1.0,0.955,0.827,1.0);
uniform vec4 leaf : source_color = vec4(0.32,0.60,0.46,1.0);
void fragment() {
 vec4 m = texture(ink_mask, UV);
 ALBEDO = clamp(swatch.rgb*m.r + paper.rgb*m.g + leaf.rgb*m.b, vec3(0.0),vec3(1.0));
 ROUGHNESS = 0.91;
 ALPHA = m.a;
 ALPHA_SCISSOR_THRESHOLD = 0.43;
}
"""
static var _textures := {} # At most six immutable masks, independent of room/items/colours.
static var _shader: Shader

static func _number(x: Variant) -> bool:
 return (typeof(x) == TYPE_FLOAT or typeof(x) == TYPE_INT) and is_finite(float(x))

static func _vec(a: Array) -> Vector3:
 return Vector3(float(a[0]),float(a[1]),float(a[2]))

static func _arr(v: Vector3) -> Array:
 return [v.x,v.y,v.z]

static func _vec_ok(a: Variant) -> bool:
 return a is Array and a.size()==3 and _number(a[0]) and _number(a[1]) and _number(a[2])

static func _id_ok(s: String) -> bool:
 if s.length()<3 or s.length()>14 or not s.begins_with("_s"): return false
 for i in range(2,s.length()):
  var c := s.unicode_at(i)
  if not ((c>=48 and c<=57) or (c>=65 and c<=90) or (c>=97 and c<=122)): return false
 return true

static func is_valid(sku:String, raw:Variant) -> bool:
 if not raw is Array or raw.size()>MAX_STICKERS: return false
 var def := Catalog.get_def(sku)
 if def.is_empty(): return false
 if raw.is_empty(): return true
 var seen := {}
 for r in raw:
  if not r is Dictionary or r.size()!=KEYS.size() or not r.has_all(KEYS): return false
  for field in ["id","kind","section","color"]:
   if typeof(r[field])!=TYPE_STRING: return false
  if not _id_ok(r.id) or seen.has(r.id) or not r.kind in KINDS or not r.section in SECTIONS: return false
  seen[r.id] = true
  if r.section=="Drawer" and def.interactive not in ["drawer","fold","blind","curtain","window"]: return false
  if r.section=="Bulb" and def.interactive!="lamp": return false
  if not _vec_ok(r.p) or not _vec_ok(r.n) or not _number(r.angle) or not _number(r.size): return false
  var p := _vec(r.p)
  var n := _vec(r.n)
  if absf(p.x)>def.size.x*0.5+0.006 or absf(p.z)>def.size.y*0.5+0.006 or p.y< -0.006 or p.y>def.height+0.006: return false
  if absf(n.length()-1.0)>0.005 or r.angle< -180.0 or r.angle>180.0 or r.size<0.035 or r.size>0.22: return false
  var rgb:String = r.color
  if rgb.length()!=7 or not rgb.begins_with("#"): return false
  for k in range(1,7):
   if not rgb.substr(k,1) in "0123456789abcdefABCDEF": return false
 return true

static func canonical(sku:String, raw:Variant) -> Array:
 if not is_valid(sku,raw): return []
 var clean := []
 for r in raw:
  clean.append({"id":r.id,"kind":r.kind,"section":r.section,"p":_arr(_vec(r.p)),"n":_arr(_vec(r.n).normalized()),"angle":float(r.angle),"size":float(r.size),"color":r.color.to_upper()})
 return clean

static func hit_item(node:Node3D,camera:Camera3D,screen:Vector2) -> Dictionary:
 if not is_instance_valid(camera) or not camera.is_inside_tree() or not screen.is_finite(): return {}
 return hit_ray(node,camera.project_ray_origin(screen),camera.project_ray_normal(screen),minf(camera.far,MAX_DISTANCE))

static func _indices(a:Array, v:PackedVector3Array) -> PackedInt32Array:
 return a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX]!=null else PackedInt32Array(range(v.size()))

## Möller–Trumbore. Keep the true geometric normal of the struck triangle, not
## an interpolated highlight normal that can point behind adjacent tiny fillets.
static func _ray_mesh(mesh:Mesh, o:Vector3, d:Vector3, maximum:float, expected_normal:=Vector3.ZERO) -> Dictionary:
 var best := maximum
 var tri:=-1
 var surface:=-1
 var normal := Vector3.ZERO
 var epsilon:=.000002 if expected_normal==Vector3.ZERO else .0004
 if mesh==null or mesh.get_surface_count()>8: return {}
 for si in mesh.get_surface_count():
  if mesh is ArrayMesh and mesh.surface_get_primitive_type(si)!=Mesh.PRIMITIVE_TRIANGLES: continue
  var a:=mesh.surface_get_arrays(si)
  var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
  if v.size()>MAX_SOURCE_INDICES: return {}
  var ix:=_indices(a,v)
  if ix.size()>MAX_SOURCE_INDICES: return {}
  for i in range(0,ix.size()-2,3):
   var p:=v[ix[i]]
   var e1:=v[ix[i+1]]-p
   var e2:=v[ix[i+2]]-p
   var h:=d.cross(e2)
   var det:=e1.dot(h)
   # Clockwise source triangles: det < 0 on a front-facing hit.
   if det>= -1e-11: continue
   var s:=o-p
   var u:=s.dot(h)/det
   if u< -epsilon or u>1.0+epsilon: continue
   var q:=s.cross(e1)
   var w:=d.dot(q)/det
   if w< -epsilon or u+w>1.0+epsilon: continue
   var t:=e2.dot(q)/det
   if t<0 or t>=best: continue
   var candidate:=e2.cross(e1).normalized()
   if expected_normal!=Vector3.ZERO and candidate.dot(expected_normal)<.975: continue
   best=t
   normal=candidate
   tri=i
   surface=si
 if normal==Vector3.ZERO: return {}
 return {"p":o+d*best,"n":normal,"t":best,"tri":tri,"surface":surface}

static func hit_ray(node:Node3D,origin:Vector3,direction:Vector3,max_distance:float=MAX_DISTANCE) -> Dictionary:
 if not is_instance_valid(node) or not node.is_inside_tree() or not node.is_visible_in_tree() or not origin.is_finite() or not direction.is_finite() or direction.length_squared()<1e-12: return {}
 var dir:=direction.normalized()
 var best:=minf(max_distance,MAX_DISTANCE)
 var result:Dictionary={}
 for label in SECTIONS:
  var section:=node.get_node_or_null(NodePath(label)) as MeshInstance3D
  if section==null or section.mesh==null or not section.is_visible_in_tree(): continue
  var t:=section.global_transform
  if absf(t.basis.determinant())<1e-10: continue
  var inv:=t.affine_inverse()
  var o:=inv*origin
  # Keep this vector unnormalised: t stays in WORLD metres under any item scale.
  var d:=inv.basis*dir
  var bounds:=section.mesh.get_aabb().grow(.00001)
  if not bounds.has_point(o) and bounds.intersects_segment(o,o+d*best)==null: continue
  var hit:=_ray_mesh(section.mesh,o,d,best)
  if hit.is_empty(): continue
  best=hit.t
  result={"section":label,"p":_arr(hit.p),"n":_arr(hit.n),"distance":best}
 return result

static func mask_image(kind:String) -> Image:
 if not MOTIFS.has(kind): return null
 var im:=Image.new()
 var svg:='<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96"><g stroke-linejoin="round" stroke-linecap="round">'+str(MOTIFS[kind])+'</g></svg>'
 if im.load_svg_from_string(svg)!=OK: return null
 im.generate_mipmaps()
 return im

static func _material(kind:String,color:String) -> ShaderMaterial:
 if not _textures.has(kind):
  var im:=mask_image(kind)
  if im==null: return null
  _textures[kind]=ImageTexture.create_from_image(im)
 if _shader==null:
  _shader=Shader.new()
  _shader.code=MASK_SHADER
 var mat:=ShaderMaterial.new()
 mat.shader=_shader
 mat.set_shader_parameter(&"ink_mask",_textures[kind])
 mat.set_shader_parameter(&"swatch",Color(color))
 return mat

# Clip a triangle against the six planes of a shallow, oriented stamp volume.
# Clipped vertices remain on that exact triangle, never on a floating quad.
static func _clip(poly:PackedVector3Array,axis:int,sign_value:float,limit:float) -> PackedVector3Array:
 var out:=PackedVector3Array()
 if poly.is_empty(): return out
 var prev:=poly[-1]
 var dp:=limit-sign_value*prev[axis]
 for cur in poly:
  var dc:=limit-sign_value*cur[axis]
  if (dp<0)!=(dc<0): out.append(prev.lerp(cur,dp/(dp-dc)))
  if dc>=0: out.append(cur)
  prev=cur
  dp=dc
 return out

static func _anchor(mesh:Mesh,p:Vector3,n:Vector3)->Dictionary:
 var anchor:=_ray_mesh(mesh,p+n*.00025,-n,.0005,n)
 if anchor.is_empty() or (anchor.p as Vector3).distance_to(p)>.00022: return {}
 return anchor

## For disk recovery only: a plausible but empty interior point must not hide
## a good backup. Appearance/patterns change materials, never base topology.
static func valid_anchors(sku:String,stickers:Variant,original:=false) -> bool:
 if not is_valid(sku,stickers): return false
 if stickers.is_empty(): return true
 var item:=Catalog.create(sku,0,"plush",false,{},{},original)
 if item==null: return false
 var ok:=true
 for r in stickers:
  var section:=item.get_node_or_null(NodePath(r.section)) as MeshInstance3D
  if section==null or _anchor(section.mesh,_vec(r.p),_vec(r.n).normalized()).is_empty():
   ok=false
   break
 item.free()
 if not ok and not original and sku.begins_with("home_"):return valid_anchors(sku,stickers,true)
 return ok

static func _leader(parent:Array[int],index:int)->int:
 while parent[index]!=index:
  parent[index]=parent[parent[index]]
  index=parent[index]
 return index

## Weld coincident import/UV seam vertices solely for patch traversal; never
## connect overlapping components merely because they're within projection depth.
static func _island(v:PackedVector3Array,ix:PackedInt32Array,lo:Vector3,hi:Vector3,n:Vector3,anchor_tri:int)->PackedInt32Array:
 var points:={}
 var owner:={}
 var parent:Array[int]=[]
 var candidates:=PackedInt32Array()
 var seed:=-1
 for i in range(0,ix.size()-2,3):
  var a:=v[ix[i]];var b:=v[ix[i+1]];var c:=v[ix[i+2]]
  if maxf(a.x,maxf(b.x,c.x))<lo.x or minf(a.x,minf(b.x,c.x))>hi.x or maxf(a.y,maxf(b.y,c.y))<lo.y or minf(a.y,minf(b.y,c.y))>hi.y or maxf(a.z,maxf(b.z,c.z))<lo.z or minf(a.z,minf(b.z,c.z))>hi.z: continue
  if (c-a).cross(b-a).normalized().dot(n)<.33: continue
  var k:=candidates.size()
  candidates.append(i);parent.append(k)
  if i==anchor_tri: seed=k
  var ids:Array[int]=[]
  for pt:Vector3 in [a,b,c]:
   var key:=Vector3i((pt*1000000.0).round())
   if not points.has(key):points[key]=points.size()
   ids.append(points[key])
  for j in 3:
   var l:=ids[j];var r:=ids[(j+1)%3]
   if l==r:continue
   var edge:int=mini(l,r)*(MAX_SOURCE_INDICES+1)+maxi(l,r)
   if owner.has(edge):parent[_leader(parent,k)]=_leader(parent,int(owner[edge]))
   else:owner[edge]=k
 var out:=PackedInt32Array()
 if seed<0:return out
 var component:=_leader(parent,seed)
 for i in candidates.size():
  if _leader(parent,i)==component:out.append(candidates[i])
 return out

static func _patch(section:MeshInstance3D,r:Dictionary,layer:int) -> MeshInstance3D:
 var mesh:=section.mesh
 var p:=_vec(r.p)
 var n:=_vec(r.n).normalized()
 var hit:=_anchor(mesh,p,n)
 if hit.is_empty(): return null
 var right:=Vector3.UP.cross(n)
 if right.length_squared()<.025: right=Vector3.RIGHT.slide(n)
 right=right.normalized().rotated(n,deg_to_rad(r.angle))
 var up:=n.cross(right).normalized()
 var basis:=Basis(right,up,n)
 var to_stamp:=basis.transposed()
 var h:float=r.size*.5
 var depth:=clampf(r.size*.14,.005,.026)
 var half_extent:Vector3=right.abs()*h+up.abs()*h+n.abs()*depth
 var lo:=p-half_extent
 var hi:=p+half_extent
 var verts:=PackedVector3Array()
 var normals:=PackedVector3Array()
 var uv:=PackedVector2Array()
 var lift:=n*(INK_DEPTH+layer*.00006)
 for si in mesh.get_surface_count():
  if si!=hit.surface: continue
  var a:=mesh.surface_get_arrays(si)
  var source:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
  var ix:=_indices(a,source)
  var sn:PackedVector3Array=a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL]!=null else PackedVector3Array()
  for i in _island(source,ix,lo,hi,n,hit.tri):
   var ia:=ix[i];var ib:=ix[i+1];var ic:=ix[i+2]
   var v0:=source[ia];var v1:=source[ib];var v2:=source[ic]
   var face:=(v2-v0).cross(v1-v0).normalized()
   var a0:=to_stamp*(v0-p);var b0:=to_stamp*(v1-p);var c0:=to_stamp*(v2-p)
   var poly:=PackedVector3Array([a0,b0,c0])
   for axis in 3:
    var lim:=depth if axis==2 else h
    poly=_clip(poly,axis,1.0,lim)
    poly=_clip(poly,axis,-1.0,lim)
    if poly.size()<3: break
   if poly.size()<3: continue
   var ab:=Vector2(b0.x-a0.x,b0.y-a0.y)
   var ac:=Vector2(c0.x-a0.x,c0.y-a0.y)
   var area:=ab.cross(ac)
   if absf(area)<1e-12: continue
   for j in range(1,poly.size()-1):
    if (poly[j]-poly[0]).cross(poly[j+1]-poly[0]).length_squared()<1e-18: continue
    if verts.size()+3>MAX_VERTICES: return null
    for v in [poly[0],poly[j],poly[j+1]]:
     var q:Vector3=v
     verts.append(p+basis*q+lift)
     var point:=Vector2(q.x-a0.x,q.y-a0.y)
     var wb:=point.cross(ac)/area
     var wc:=ab.cross(point)/area
     var shade:=face
     if sn.size()==source.size():
      shade=(sn[ia]*(1.0-wb-wc)+sn[ib]*wb+sn[ic]*wc).normalized()
     normals.append(shade)
     uv.append(Vector2(.5+q.x/r.size,.5-q.y/r.size))
 if verts.is_empty(): return null
 var mat:=_material(r.kind,r.color)
 if mat==null: return null
 var arrays:=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=verts
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_TEX_UV]=uv
 var patch:=ArrayMesh.new()
 patch.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var decal:=MeshInstance3D.new()
 decal.name="Transfer"+r.id
 decal.mesh=patch
 decal.material_override=mat
 decal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 decal.set_meta(MARK,r.id)
 return decal

static func attach(node:Node3D,sku:String,stickers:Array) -> bool:
 if not is_instance_valid(node) or node.get_meta(&"catalog_id","")!=sku or not is_valid(sku,stickers): return false
 var staged:=[]
 for r in stickers:
  var section:=node.get_node_or_null(NodePath(r.section)) as MeshInstance3D
  var patch:MeshInstance3D=null
  if section!=null and section.mesh!=null: patch=_patch(section,r,staged.size())
  if patch==null:
   for pair in staged: pair[1].free()
   return false
  staged.append([section,patch])
 for label in SECTIONS:
  var section:=node.get_node_or_null(NodePath(label)) as MeshInstance3D
  if section==null: continue
  for child in section.get_children():
   if child.has_meta(MARK): child.free()
 for pair in staged: pair[0].add_child(pair[1])
 return true
