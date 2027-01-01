extends SceneTree
## Retain the existing Atelier smooth-motion cap on the real imported rig.
## v21 fast photo reactions used too-short spring intervals: both paws exceeded
## 5cm/sample on Say cheese; the right paw also exceeded it on Photobomb.
## Default sweeps all 60 Collectors. "first" is a diagnostic-only repro.
const Atelier=preload("res://scene/atelier_actor.gd")
const Moves=preload("res://scene/atelier_moves.gd")
const CLIPS:=["say_cheese","photo_bomb"]
const CAP:=.05
var checks:=0
var failed:=0

func _initialize()->void:run.call_deferred()
func ck(ok:bool,message:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL PHOTO_SMOOTH ",message)

func endpoints(actor:Node3D)->Array:
	return [actor._moves.paw("L"),actor._moves.paw("R"),
		actor._moves.nodes.Head.quaternion*Vector3(0,0,.3),
		actor._moves.nodes.Body.quaternion*Vector3(0,0,.2)]

func run()->void:
	var args:=OS.get_cmdline_user_args()
	if not (args.is_empty() or (args.size()==1 and args[0]=="first")):
		printerr("Use the full matrix or -- first for diagnosis only")
		quit(2)
		return
	# Preserve the existing flash, pop, expressions and whole clip length.
	var flash:=Moves.pose("say_cheese",1.85)
	var pop:=Moves.pose("photo_bomb",1.40)
	ck(is_equal_approx(float(Moves.row("say_cheese")[2]),3.) and is_equal_approx(float(Moves.row("photo_bomb")[2]),3.),"both full three-second clips")
	ck(flash.L.is_equal_approx(Moves.EYE) and flash.R.is_equal_approx(Moves.EYE) and flash.eyes==1.,"same flash pose and blink at 1.85s")
	ck(pop.L.is_equal_approx(Moves.UP) and pop.R.is_equal_approx(Moves.UP) and pop.get("air",0.)>.1 and pop.eyes<0.,"same lifted wide-eyed photobomb at 1.40s")
	var parent:=Node3D.new();root.add_child(parent)
	var requested:=60 if args.is_empty() else 1
	var completed:={}
	var clips:=0
	var samples:=0
	for i in requested:
		var id:="atelier_%02d"%(i+1)
		var before:=failed
		var actor:=Atelier.new();parent.add_child(actor)
		if not actor.setup(id):
			ck(false,"actual model loads "+id)
			actor.queue_free()
			await process_frame
			continue
		ck(actor.entry.id==id and not actor._model.find_children("*","MeshInstance3D",true,false).is_empty(),"actual model and meshes "+id)
		var feet:=[actor.find_child("Foot_L",true,false),actor.find_child("Foot_R",true,false)]
		for clip in CLIPS:
			actor.animate("idle",.5,0.,0.)
			actor.animate("idle",.5,0.,0.,.5)
			ck(not actor._player.has_animation(clip),"live procedural photo clip "+id+" "+clip)
			var prior:=[]
			var largest:=0.
			var peak:=0
			var limb:=0
			var bad:=0
			for frame in 181:
				actor.animate(clip,1./60.,0.,0.,frame/60.)
				var points:=endpoints(actor)
				for p:Vector3 in points:bad+=int(not p.is_finite())
				for foot:Node3D in feet:bad+=int(actor._model.to_local(foot.global_position).y<actor.Gaits.FOOT_Y-.004)
				# Existing smooth gate excludes the initial 12-frame clip blend.
				# Neither a prop spawn nor root-space jump is measured here.
				if frame>12:
					for k in points.size():
						var delta:float=points[k].distance_to(prior[k])
						if delta>largest:largest=delta;peak=frame;limb=k
				prior=points
				samples+=1
			ck(bad==0,"finite, on/above floor "+id+" "+clip)
			ck(largest<CAP,"%s %s %s %.6f m at %.3fs (must remain under %.2f)"%[id,clip,["left paw","right paw","head","body"][limb],largest,peak/60.,CAP])
			ck(actor._clip==clip,"actual selected motion completed "+id+" "+clip)
			clips+=1
		if failed==before:completed[id]=true
		print("PHOTO_SMOOTH_MODEL %s passed=%s"%[id,str(failed==before).to_lower()])
		actor.queue_free()
		await process_frame
	ck(completed.size()==requested and clips==requested*2 and samples==requested*362,"complete requested actual model and sample matrix")
	print("PHOTO_SMOOTH_RESULT models=%d clips=%d samples=%d checks=%d failed=%d"%[completed.size(),clips,samples,checks,failed])
	quit(1 if failed else 0)
