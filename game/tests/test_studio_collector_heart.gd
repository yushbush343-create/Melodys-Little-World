extends SceneTree
## Front-view read of the real default outfit. A target at a hidden joint is
## not proof of a visible paw; sample the camera-facing plush surface instead.
## The independent studio screenshot is still required for visual acceptance.
const Actor := preload("res://scene/atelier_actor.gd")
var failures:=0
var passed:=0
var triangles:Dictionary={}
var geometry:Array=[]
func _initialize()->void:run.call_deferred()

func clear_at(pos:Vector3,view:Vector3,own:Node)->bool:
	var end:=pos.move_toward(view,.006) # avoid mistaking a near-contact seam for concealment
	for m:MeshInstance3D in geometry:
		if not m.is_visible_in_tree() or m==own or own.is_ancestor_of(m) or m.mesh==null:continue
		var inv:=m.global_transform.affine_inverse()
		var a:=inv*view
		var b:=inv*end
		if m.get_aabb().intersects_segment(a,b)==null:continue
		if not triangles.has(m.mesh):triangles[m.mesh]=m.mesh.generate_triangle_mesh()
		if not (triangles[m.mesh] as TriangleMesh).intersect_segment(a,b).is_empty():return false
	return true

func read_paw(actor:Actor,side:String,eye:Vector3)->float:
	var fore:Node3D=actor._moves.nodes["Forearm_"+side]
	var paw:=fore.get_node(Actor.BARE["Forearm_"+side]) as MeshInstance3D
	if paw==null or paw.mesh==null:return 0.
	var points:PackedVector3Array=paw.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var center:=paw.global_transform*paw.get_aabb().get_center()
	var visible_count:=0
	var front:=0
	for i in range(0,points.size(),maxi(1,points.size()/40)):
		var pt:=paw.global_transform*points[i]
		if pt.distance_to(eye)>=center.distance_to(eye):continue
		front+=1
		if clear_at(pt,eye,fore):visible_count+=1
	return float(visible_count)/maxi(front,1)

func run()->void:
	var ids:=OS.get_cmdline_user_args()
	if ids.is_empty() or ids==PackedStringArray(["all"]):
		ids.clear()
		for row:Dictionary in Actor.INDEX.data:ids.append(row.id)
	if ids.is_empty():
		push_error("No Collector models requested")
		quit(1)
		return
	for id in ids:
		var actor:=Actor.new()
		root.add_child(actor)
		if not actor.setup(id):
			failures+=1
			actor.free()
			continue
		actor.apply({"model":id})
		# A live sampled pose, not an authored journal or supplied target value.
		for i in 35:actor.animate("idle_seat_pose_bigheart",1./60.,0.,0.,float(i)/60.)
		var eye:=Vector3(0.,.68+sin(.06)*3.5,cos(.06)*3.5)
		geometry=actor._model.find_children("*","MeshInstance3D",true,false)
		var left:=read_paw(actor,"L",eye)
		var right:=read_paw(actor,"R",eye)
		# Chosen from an all-model sweep. Leave room for small loader rounding.
		# In the failing pose many costume/hood overlaps hid most of one paw.
		if left<.70 or right<.70:
			print("FAIL %s: front-visible left %.3f / right %.3f"%[id,left,right])
			failures+=1
		else:passed+=1
		triangles.clear();geometry.clear();actor.free()
	print("CREATOR_HEART models=%d passed=%d failed=%d"%[ids.size(),passed,failures])
	quit(1 if failures else 0)
