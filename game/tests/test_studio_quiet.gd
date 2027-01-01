extends SceneTree
## Reduced motion disables loops, not a photographer's chosen pose. Exercises
## the original motion owner with an asset-free rig; visual fit is checked separately.
const Motion := preload("res://scene/character_motion.gd")
const Poses := preload("res://scene/atelier_poses.gd")
var checks:=0
var fails:=0
func expect(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		fails+=1
		print("FAIL ",label)
func _initialize()->void:run.call_deferred()
func run()->void:
	var motion:=Motion.new()
	var parent:=Node3D.new()
	var visual:=Node3D.new()
	var model:=Node3D.new()
	root.add_child(parent);parent.add_child(visual);visual.add_child(model)
	for side in ["L","R"]:
		var arm:=MeshInstance3D.new();arm.name="Arm_"+side
		arm.mesh=SphereMesh.new();arm.mesh.radius=.07;arm.mesh.height=.14
		arm.position=Vector3(.14 if side=="R" else -.14,.22,0)
		model.add_child(arm)
	motion.initialize(model,visual)
	var rest:=visual.transform
	var seen:={}
	for id in Poses.TABLE:
		var track:String="seat_pose_"+id
		var want:=Motion.sample_clip("idle_"+track,0.)
		motion.apply(track,.33,"",0.,1.,1./60.,true)
		var before:=motion._current.duplicate(true)
		for limb in ["L","R"]:
			if want.has("p"+limb):
				expect(before.get("p"+limb)==want["p"+limb],"%s: selected %s paw, not neutral"%[id,limb])
		var row:Array=Poses.TABLE[id]
		expect(is_instance_valid(motion._active_prop)==row[5].has("prop"),id+": photo prop retained exactly when requested")
		for spark in motion._sparks:expect(not spark.visible,id+": sparkles off")
		motion.apply(track,1.8,"",0.,1.,1./60.,true)
		expect(before==motion._current,id+": pose does not loop")
		seen[str(before)]=true
		visual.transform=rest
	expect(seen.size()==Poses.TABLE.size(),"all 60 poses remain distinguishable in reduced motion")
	motion.apply("upright",0.,"",0.,1.,1./60.,true)
	expect(not motion._current.has("pL") and motion._active_prop==null,"normal quiet idle is unchanged")
	motion.clear();parent.free()
	print("STUDIO_QUIET checks=%d failed=%d"%[checks,fails])
	quit(1 if fails else 0)
