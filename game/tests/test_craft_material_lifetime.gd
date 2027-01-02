extends SceneTree
## Native exact authored product transitions, live swatch replacement, and bounded
## lifetime of retired per-instance override materials. Strict host runner rejects
## any renderer errors even when data assertions are green.
const Craft=preload("res://play/craft_data.gd")
const Stage=preload("res://ui/play/stage_view.gd")
const INITIAL=["#F28BA6","#FFF1DF","#8CCBB1"]
const SECOND=["#526ABF","#E4F7D0","#E190AA"]
var checks:=0
var failed:=0
func _init()->void:run.call_deferred()
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<=30:printerr("FAIL ",msg)
func product(kind:String)->Node3D:
	return load("res://assets/play/toy_made_"+kind+".scn").instantiate()
func preview(kind:String)->Control:
	var v=Stage.new(232.)
	var thing=product(kind)
	Craft.dress(thing,INITIAL)
	v._stage.add_child(thing)
	root.add_child(v)
	v._cam.make_current()
	return v
func collect_overrides(n:Node)->Array[WeakRef]:
	var refs:Array[WeakRef]=[]
	for mesh:MeshInstance3D in n.find_children("*","MeshInstance3D",true,false):
		for i in mesh.mesh.get_surface_count():
			var m=mesh.get_surface_override_material(i)
			if m!=null:refs.append(weakref(m))
	return refs
func alive(rs:Array[WeakRef])->bool:
	return rs.all(func(r):return r.get_ref()!=null)
func gone(rs:Array[WeakRef])->bool:
	return rs.all(func(r):return r.get_ref()==null)
func correctly_dyed(n:Node,colours:Array)->bool:
	var painted:=0
	for m:MeshInstance3D in n.find_children("*","MeshInstance3D",true,false):
		for i in m.mesh.get_surface_count():
			var base=m.mesh.surface_get_material(i)
			if not base is StandardMaterial3D:continue
			var k:=Craft.PARTS.find("#"+base.albedo_color.to_html(false).to_upper())
			if k<0:continue
			painted+=1
			var active=m.get_surface_override_material(i)
			if not active is StandardMaterial3D:return false
			var expected=Color(colours[k]);expected.a=base.albedo_color.a
			if not active.albedo_color.is_equal_approx(expected):return false
	return painted>0
func run()->void:
	var tested:=0
	for id in Craft.CRAFTS:
		for n in 5:
			var kind:="%s_%d"%[id,n]
			var old=preview(kind)
			var old_refs=collect_overrides(old)
			await process_frame
			root.remove_child(old)
			old.queue_free()
			var floor=Node3D.new()
			root.add_child(floor)
			var before=product(kind)
			floor.add_child(before)
			var outgoing_connections=before.tree_exiting.get_connections().size()
			Craft.dress(before,INITIAL)
			var replaced=collect_overrides(before)
			ck(not replaced.is_empty() and correctly_dyed(before,INITIAL),kind+" real first dye")
			Craft.dress(before,SECOND)
			ck(correctly_dyed(before,SECOND),kind+" immediate real swatch change")
			ck(before.tree_exiting.get_connections().size()==outgoing_connections+1,kind+" repeated dyes keep exactly one scoped exit handler")
			ck(alive(replaced),kind+" previous dyes retained during swatch replacement")
			await process_frame
			ck(alive(old_refs),kind+" outgoing preview materials survive renderer turn")
			before.hide()
			var after=product(kind)
			floor.add_child(after)
			Craft.dress(after,INITIAL)
			var outgoing=collect_overrides(floor)
			await process_frame
			floor.queue_free()
			var new=preview(kind)
			await process_frame
			ck(alive(outgoing),kind+" fading craft materials still live through transition")
			await process_frame
			root.remove_child(new)
			new.queue_free()
			for i in 5:await process_frame
			ck(gone(old_refs) and gone(replaced) and gone(outgoing),kind+" held resources released within five frames, no retained cache")
			tested+=1
	print("CRAFT_MATERIAL_LIFETIME products=%d checks=%d failed=%d"%[tested,checks,failed])
	quit(1 if failed else 0)
