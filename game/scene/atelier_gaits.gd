extends RefCounted
## Run, sneak and skip for the standing Collector rig. The GLBs only carry a
## walk, and all sixty share one skeleton of plain nodes, so one planar leg
## solver keys the clips. Each clip is one looping cycle, one second long.
const KEYS := 24
const FOOT_Y := .084 # Ankle height at rest.
# duty: part of the cycle a foot is planted; step: metres it travels planted.
# base/dip/air: body height at rest, mid-stance and mid-flight. Angles: degrees.
const GAITS := {
	"run":{"duty":.32,"step":.105,"base":-.015,"dip":-.006,"air":.036,"lift":.024,"toe":36.,"lean":17.,"arm":-12.,"swing":30.,"elbow":-42.,"out":4.,"ears":-15.,"flap":6.,"tilt":2.},
	"sneak":{"duty":.62,"step":.10,"base":-.024,"dip":-.004,"air":.0,"lift":.022,"toe":16.,"lean":9.,"arm":-34.,"swing":7.,"elbow":-26.,"out":5.,"ears":-7.,"flap":2.,"tilt":5.},
	"skip":{"duty":.30,"step":.11,"base":-.010,"dip":-.010,"air":.095,"lift":.032,"toe":24.,"lean":3.,"arm":-4.,"swing":36.,"elbow":-18.,"out":13.,"ears":-4.,"flap":18.,"tilt":8.},
}

## Ground covered by one cycle, in unscaled model metres.
static func stride(gait:String)->float:return GAITS[gait].step/GAITS[gait].duty

static func add_to(player:AnimationPlayer)->void:
	var library:=player.get_animation_library("")
	if library.has_animation("run"):return # Shared by every instance of the scene.
	for gait in GAITS:library.add_animation(gait,_build(player,GAITS[gait]))

static func _build(player:AnimationPlayer,g:Dictionary)->Animation:
	var walk:=player.get_animation("walk")
	var root:=player.get_node(player.root_node)
	var out:=Animation.new()
	out.length=1.
	out.loop_mode=Animation.LOOP_LINEAR
	var poses:=[]
	for k in KEYS:poses.append(_pose(g,float(k)/KEYS,root.get_node("MelodyStandingRig/Body")))
	for i in walk.get_track_count():
		var path:=walk.track_get_path(i)
		var type:=walk.track_get_type(i)
		var node:=root.get_node(path) as Node3D
		var track:=out.add_track(type)
		out.track_set_path(track,path)
		var rest:Variant={Animation.TYPE_POSITION_3D:node.position,Animation.TYPE_ROTATION_3D:node.quaternion,Animation.TYPE_SCALE_3D:node.scale}[type]
		var moves:bool=poses[0].has(node.name) and type==Animation.TYPE_ROTATION_3D
		var bobs:bool=node.name=="Body" and type==Animation.TYPE_POSITION_3D
		if not moves and not bobs:
			out.track_insert_key(track,0.,rest)
			continue
		for k in KEYS+1:
			var pose:Dictionary=poses[k%KEYS]
			out.track_insert_key(track,float(k)/KEYS,rest*Quaternion.from_euler(pose[node.name]) if moves else rest+Vector3.UP*pose.height)
	return out

static func _pose(g:Dictionary,phase:float,body:Node3D)->Dictionary:
	var half:=fmod(phase,.5)
	var height:float=g.base
	if half<g.duty:height+=g.dip*sin(PI*half/minf(g.duty,.5))
	else:height+=g.air*sin(PI*(half-g.duty)/(.5-g.duty))
	var lean:=deg_to_rad(g.lean)
	var swing:=cos(TAU*(phase-g.duty*.5+.25)) # +1 as the left leg reaches ahead.
	var beat:=cos(2.*TAU*phase)
	var pose:={"height":height,"Body":Vector3(lean,0,0)} # Yaw or roll would drag the planted foot.
	pose["Head"]=Vector3(-lean*.7,0,deg_to_rad(g.tilt)*swing)
	for side in [["L",0.,1.],["R",.5,-1.]]:
		var s:String=side[0]
		pose["Arm_"+s]=Vector3(deg_to_rad(g.arm+g.swing*swing*side[2]),0,-deg_to_rad(g.out)*side[2])
		pose["Forearm_"+s]=Vector3(deg_to_rad(g.elbow),0,0)
		pose["Ear_"+s]=Vector3(deg_to_rad(g.ears+g.flap*beat),0,deg_to_rad(g.flap*.5*beat)*side[2])
		_leg(pose,g,s,fposmod(phase-side[1],1.),height,lean,body)
	return pose

static func _leg(pose:Dictionary,g:Dictionary,s:String,phase:float,height:float,lean:float,body:Node3D)->void:
	var leg:Node3D=body.get_node("Leg_"+s)
	var shin:Node3D=leg.get_node("Shin_"+s)
	var thigh_v:=shin.position
	var shin_v:Vector3=shin.get_node("Foot_"+s).position
	var z:float=g.step*(.5-phase/g.duty)
	var y:=FOOT_Y
	var toe:=0.
	if phase>=g.duty:
		var t:float=(phase-g.duty)/(1.-g.duty)
		z=-g.step*.5*cos(PI*t)
		y+=g.lift*sin(PI*t)
		toe=deg_to_rad(g.toe)*sin(PI*t)
	z+=leg.position.z+thigh_v.z+shin_v.z # Hips sit up to 2 cm fore or aft per model.
	var hip:=body.position+Vector3.UP*height+leg.position.rotated(Vector3.RIGHT,lean)
	var reach:=Vector2(z-hip.z,hip.y-y) # Forward, down.
	var a:=thigh_v.length()
	var b:=shin_v.length()
	var d:=clampf(reach.length(),absf(a-b)+.001,a+b-.0001)
	var aim:=atan2(reach.x,reach.y)
	var thigh:=aim+acos(clampf((a*a+d*d-b*b)/(2.*a*d),-1.,1.))
	var lower:=aim-acos(clampf((b*b+d*d-a*a)/(2.*b*d),-1.,1.))
	# Turning about +X swings a hanging bone backwards, hence rest minus target.
	var thigh_turn:=atan2(thigh_v.z,-thigh_v.y)-thigh
	var shin_turn:=atan2(shin_v.z,-shin_v.y)-lower
	pose["Leg_"+s]=Vector3(thigh_turn-lean,0,0)
	pose["Shin_"+s]=Vector3(shin_turn-thigh_turn,0,0)
	pose["Foot_"+s]=Vector3(toe-shin_turn,0,0)
