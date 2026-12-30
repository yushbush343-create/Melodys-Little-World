extends SceneTree
const S=preload("res://scene/surface_stickers.gd")
const Catalog=preload("res://scene/catalog.gd")
var checks:=0
var failed:=0
func ck(ok:bool,label:String)->void:
 checks+=1
 if not ok:
  failed+=1
  printerr("QA21 STICKER FAIL: ",label)
func _initialize()->void: _run.call_deferred()
func record(hit:Dictionary,id:String="_s1",kind:String="heart")->Dictionary:
 return {"id":id,"kind":kind,"section":hit.section,"p":hit.p.duplicate(),"n":hit.n.duplicate(),"angle":0.0,"size":.16,"color":"#C95182"}
func fixture(mesh:Mesh,sku:String)->Node3D:
 var item:=Node3D.new();item.set_meta("catalog_id",sku)
 var sec:=MeshInstance3D.new();sec.name="Body";sec.mesh=mesh
 item.add_child(sec);return item
func _run()->void:
 var sku_old="home_farm_sink_0"
 var old=Catalog.create(sku_old,0,"plush",false,{},{},true)
 root.add_child(old)
 var pin=record(S.hit_ray(old,Vector3(.21,.32,2),Vector3.FORWARD))
 old.free()
 var fresh=Catalog.create(sku_old)
 ck(not S.attach(fresh,sku_old,[pin]),"fixture requires previous sink surface")
 fresh.free()
 ck(S.valid_anchors(sku_old,[pin]),"previous cottage sink decal remains valid")
 var t:=Time.get_ticks_msec()
 var box:=BoxMesh.new();box.size=Vector3(.47,.42,.24)
 var item:=fixture(box,"ribbon_stool");root.add_child(item)
 item.position=Vector3(.43,.53,-.35);item.rotation_degrees=Vector3(2,33,-7);item.scale=Vector3(1.2,.97,1.1)
 var body:=item.get_node("Body") as MeshInstance3D
 var point:=Vector3(.04,.038,.12);var front:=body.to_global(point)
 var outward:=body.global_transform.basis.inverse().transposed()*Vector3.BACK;outward=outward.normalized()
 var cam:=Camera3D.new();root.add_child(cam);cam.position=front+outward*2;cam.look_at(front);cam.current=true
 var hit:=S.hit_item(item,cam,cam.unproject_position(front))
 ck(not hit.is_empty(),"camera ray hits actual rotated/scaled furniture")
 if hit.is_empty(): _finish(t);return
 ck((S._vec(hit.p)-point).length()<.0001 and S._vec(hit.n).dot(Vector3.BACK)>.999 and hit.section=="Body","section-local hit position / geometric normal")
 ck(S.hit_ray(item,front+outward*2,-outward,1.0).is_empty(),"intervening nearer distance enforced")
 ck(S.hit_ray(item,front+outward*2,outward).is_empty(),"ray directed away misses")
 var r:=record(hit)
 ck(S.is_valid("ribbon_stool",[r]) and not S.is_valid("not_a_sku",[r]),"strict sku known")
 var badcases:=[[r,r],{},null]
 for v in [["angle",181.0],["angle",NAN],["size",0.23],["size",false],["n",[0,0,.8]],["n",[INF,0,1]],["p",[5,0,0]],["p",[0,"0",0]],["kind","../../load"],["id","_s"],["id","_sA/9"],["id","_s0000000000000"],["section","Drawer"],["color","#1a000G"],["color","#+12345"],["color","#123"]]:
  var bad:=r.duplicate(true);bad[v[0]]=v[1];badcases.append([bad])
 var extra:=r.duplicate(true);extra["url"]="bad";badcases.append([extra])
 for bad in badcases: ck(not S.is_valid("ribbon_stool",bad),"reject bad fields/count/section")
 var six:=[]
 for i in S.KINDS.size():
  var x:=record(hit,"_s"+str(i),S.KINDS[i]);x.color="#a74878";x.angle=i*24-60;six.append(x)
 ck(S.is_valid("ribbon_stool",six),"six valid unique")
 ck(not S.is_valid("ribbon_stool",six+[r]),"seventh denied")
 var clean:=S.canonical("ribbon_stool",six)
 ck(clean.size()==6 and clean[0].color=="#A74878","canonical color")
 clean[0].p[0]=1.0
 ck(six[0].p[0]!=1.0,"copy independent")
 var src:=body.mesh
 ck(S.attach(item,"ribbon_stool",six),"attach six")
 ck(body.mesh==src and body.get_child_count()==6,"source unchanged / all six")
 var signatures:={}
 for i in S.KINDS.size():
  var im:=S.mask_image(S.KINDS[i]);ck(im!=null,"original mask rasterizes")
  if im==null: continue
  var opaque:=0;var holes:=0
  for y in range(0,96,3):
   for x in range(0,96,3):
    if im.get_pixel(x,y).a>.5: opaque+=1
    else: holes+=1
  signatures[im.get_data().hex_encode().sha256_text()]=true
  ck(opaque>110 and holes>200,"recognizable cut silhouette "+S.KINDS[i])
 ck(signatures.size()==6,"six visually distinct alpha artwork masks")
 if body.get_child_count()==6:
  var first:=body.get_child(0) as MeshInstance3D
  var a:=first.mesh.surface_get_arrays(0)
  var verts:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
  var tex:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
  var bounded:=verts.size()>0 and verts.size()<=S.MAX_VERTICES
  for i in verts.size():
   bounded=bounded and absf(verts[i].z-(.12+S.INK_DEPTH))<.00005 and tex[i].x>=-.00001 and tex[i].y>=-.00001 and tex[i].x<=1.00001 and tex[i].y<=1.00001
  ck(bounded,"flat patch stays on exact plane / square clip / bounded output")
  ck(first.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and first.material_override.get_shader_parameter("swatch")==Color("#a74878"),"custom swatch and no floating shadow")
  var lost:=r.duplicate(true);lost.id="_snew";lost.p[2]=.06
  ck(S.is_valid("ribbon_stool",[lost]) and not S.attach(item,"ribbon_stool",[r,lost]),"reject geometric anchor in empty space")
  ck(body.get_child(0)==first and body.get_child_count()==6,"failed replacement was atomic")
  var more:=S.hit_item(item,cam,cam.unproject_position(front))
  ck(not more.is_empty() and absf(more.distance-hit.distance)<.0001,"sticker itself never becomes hit surface")
 ck(S.attach(item,"ribbon_stool",[]) and body.get_child_count()==0,"remove only own transfers")
 var orb:=SphereMesh.new();orb.radius=.19;orb.height=.38;orb.radial_segments=64;orb.rings=32
 var curved:=fixture(orb,"ribbon_stool");root.add_child(curved)
 var sphere_hit:=S.hit_ray(curved,Vector3(.043,.063,1),Vector3.FORWARD)
 ck(not sphere_hit.is_empty(),"curved mesh hit")
 if not sphere_hit.is_empty():
  var rr:=record(sphere_hit,"_spatch","berry");rr.size=.20
  ck(S.attach(curved,"ribbon_stool",[rr]),"curved surface patch")
  var patch:=curved.get_node_or_null("Body/Transfer_spatch") as MeshInstance3D
  if patch!=null:
   var verts:PackedVector3Array=patch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   var p:=S._vec(rr.p);var n:=S._vec(rr.n);var low:=INF;var high:=-INF;var max_radius_error:=0.0
   for v in verts:
    var d:float=(v-p).dot(n);low=minf(low,d);high=maxf(high,d)
    max_radius_error=maxf(max_radius_error,absf((v-n*S.INK_DEPTH).length()-.19))
   ck(verts.size()>80 and high-low>.008 and max_radius_error<.001,"curvature retained: not a planar billboard")
 curved.free();item.free();cam.free()
 # A narrow front label plate and a wide panel only 4 mm behind it, baked
 # into one Body mesh. A plain projector would incorrectly paint both.
 var flats:=PackedVector3Array()
 for shape in [[.045,.124],[.23,.12]]:
  var x:float=shape[0];var z:float=shape[1]
  var a0:=Vector3(-x,.03,z);var b0:=Vector3(-x,.22,z)
  var c0:=Vector3(x,.03,z);var d0:=Vector3(x,.22,z)
  flats.append_array([a0,b0,c0,b0,d0,c0])
 var arrays:=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=flats
 var layered_mesh:=ArrayMesh.new();layered_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var layered:=fixture(layered_mesh,"ribbon_stool");root.add_child(layered)
 var layerhit:=S.hit_ray(layered,Vector3(.018,.115,1),Vector3.FORWARD)
 ck(not layerhit.is_empty() and absf(S._vec(layerhit.p).z-.124)<.00001,"closest of adjacent real faces picked")
 if not layerhit.is_empty():
  var lr:=record(layerhit,"_sel","star");lr.size=.20;lr.angle=27.
  ck(S.attach(layered,"ribbon_stool",[lr]),"thin surface island projected")
  var lp:=layered.get_node_or_null("Body/Transfer_sel") as MeshInstance3D
  if lp!=null:
   var vv:PackedVector3Array=lp.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   var no_bleed:=not vv.is_empty()
   for pp in vv: no_bleed=no_bleed and absf(pp.z-.124-S.INK_DEPTH)<.00005 and absf(pp.x)<=.04501
   ck(no_bleed,"no colour on close disconnected rear slat, even in same ArrayMesh")
 layered.free()
 var dresser:=Catalog.create("scallop_dresser");root.add_child(dresser)
 var drawer:=dresser.get_node("Drawer") as MeshInstance3D
 var bb:=drawer.mesh.get_aabb();var dh:={}
 for yf in [.5,.35,.65,.2,.8]:
  for xf in [.25,.5,.75,.13,.85]:
   var anchor:=bb.position+Vector3(bb.size.x*xf,bb.size.y*yf,bb.size.z)
   var h:=S.hit_ray(dresser,drawer.to_global(anchor)+Vector3.BACK,Vector3.FORWARD)
   if not h.is_empty() and h.section=="Drawer": dh=h;break
  if not dh.is_empty(): break
 ck(not dh.is_empty(),"actual dresser frontmost section is moving drawer")
 if not dh.is_empty():
  var dr:=record(dh,"_sdrawer","bow")
  ck(S.valid_anchors("scallop_dresser",[dr]),"canonical catalog surfaces validate for disk recovery")
  var missing:=dr.duplicate(true);missing.p=[0,.005,0]
  ck(not S.valid_anchors("scallop_dresser",[missing]),"in-bounds off-surface disk anchor invalid")
  ck(S.attach(dresser,"scallop_dresser",[dr]),"actual dresser sticker")
  var deco:=drawer.get_node_or_null("Transfer_sdrawer") as MeshInstance3D
  if deco!=null:
   var w:=deco.global_position
   Catalog.apply_state(dresser,"scallop_dresser",true)
   ck((deco.global_position-w).distance_to(Vector3(0,0,.19))<.00001,"sticker follows drawer by .19m")
   var staged:=Catalog.create("scallop_dresser",3,"clay",true)
   ck(S.attach(staged,"scallop_dresser",[dr]),"off-tree alternate variant/style/open state accepts same anchor")
   staged.free()
 dresser.free()
 # For each SKU find a real exterior surface (silhouette holes are intentionally
 # missed), then reconstruct the same transfer on a separately constructed item.
 var across:=0
 for d in Catalog.get_defs():
  var actual:=Catalog.create(d.id);root.add_child(actual);var h:={}
  for y in [.45,.72,.25,.88,.11]:
   for x in [.0,.19,-.19,.33,-.33]:
    h=S.hit_ray(actual,Vector3(d.size.x*x,d.height*y,2),Vector3.FORWARD)
    if not h.is_empty():break
   if not h.is_empty():break
  if h.is_empty():h=S.hit_ray(actual,Vector3(0,2,0),Vector3.DOWN)
  var ok:=not h.is_empty()
  if ok:
   var tr:=record(h,"_sabc","daisy");tr.size=.065
   ok=S.is_valid(d.id,[tr]) and S.attach(actual,d.id,[tr])
  ck(ok,"real source anchor/project stamp on "+str(d.id))
  if ok:across+=1
  actual.free()
 print("QA21_STICKERS_SKUS actual=",across)
 _finish(t)
func _finish(start:int)->void:
 print("QA21_STICKERS_RESULT checks=",checks," failed=",failed," elapsed_ms=",Time.get_ticks_msec()-start)
 quit(1 if failed else 0)
