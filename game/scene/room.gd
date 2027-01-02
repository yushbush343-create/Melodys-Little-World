extends Node3D
## Private Strawberry Notions bedroom. Metres, +Z opens toward the player.
## Imported furniture is restored from the preceding QA0 APK.

const BEDROOM := preload("res://assets/room/strawberry_notions.scn")
const MELODY := preload("res://assets/local/my_melody.glb")
const Collection = preload("res://scene/character_collection.gd")
const Motion = preload("res://scene/character_motion.gd")
const Atelier = preload("res://scene/atelier_actor.gd")
const PICNIC := preload("res://assets/room/picnic_plate.scn")
const FLOOR_Y := 0.045
const STEP := 0.20
var walk_origin := Vector2(-3.24,-2.30)
var walk_size := Vector2i(33,23)
const IDLE_SECONDS := 8.5
const DYNAMIC_RADIUS := 0.55
const GRID_MARGIN := STEP * 0.51
const PET_DURATION := 1.35
const WALK_SPEED := 1.02
# Expanded furniture footprints account for the plush body's width.
const BLOCKED := [
	Rect2(-3.62,-1.99,2.76,3.86),
	Rect2(-3.62,1.51,1.91,0.99),
	Rect2(-1.20,-2.44,1.55,1.35),
	Rect2(0.75,-2.54,2.86,1.40),
	Rect2(1.53,-1.74,1.32,1.21)
]
const FURNISHED_PLACEMENT := [
	Rect2(-3.32,-1.68,2.14,3.21),
	Rect2(-3.31,1.70,1.48,.76),
	Rect2(-.93,-2.20,.98,.83),
	Rect2(1.03,-2.71,2.32,1.86),
	Rect2(1.78,-1.58,.85,.83)
]
const SPAWN := Vector3(.77,FLOOR_Y,.67)
var _template := "furnished"
var _bedroom: Node3D
var _picnic: Node3D
var _static_blocks: Array[Rect2] = []
var _character := Node3D.new()
var _visual: Node3D
var _model: Node3D
var _head: Node3D
var _eyes: Array[Node3D] = []
var _ears: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _rest: Dictionary = {}
var _grid := AStarGrid2D.new()
var _waypoints := PackedVector2Array()
var _index := 0
var _playing := false
var _clock := 0.0
var _idle_clock := 0.0
var _visit := 0
var _lean := 0.0
var _next_blink := 2.8
var _arms: Array[Node3D] = []
var _bow: Node3D
var _body: Node3D
var _anchors: Dictionary = {}
var _dynamic: Array[Rect2] = []
var _reduced_motion := false
var _pet_time := 0.0
var _stride_phase := 0.0
var _settle := 0.0
var _speed := 0.0
# The dev menu turns these; they are never saved.
var zip:=1.
var spring:=1.
var lift:=0.
var ghost:=false
var _pose_state := Motion.DEFAULT_IDLE
var _cozy_action := ""
var _cozy_remaining := 0.0
var _cozy_total := 0.0
var _pending_cozy := ""
var _collection = Collection.new()
var _motion = Motion.new()
var _atelier: Atelier
var _character_idle := Motion.DEFAULT_IDLE
var _character_mood := "neutral"
var _locomotion := "walk"
var _character_emote := ""
var _emote_elapsed := 0.0
var _emote_release := -1.0
var _idle_motion_time := 0.0
var _motion_delta:=0.0
var _idle_weight := 1.0
var _jump_elapsed := -1.0
var _studio := false
var _pace_preview_time:=0.0
# Saved shuffle switches are distinct from transient selections. Random
# performances never overwrite a player's manually selected pose or pace.
var _autonomy:Dictionary={}
var _auto_idle:=""
var _auto_locomotion:=""
var _auto_emote:=false
var _auto_idle_timer:=5.0
var _auto_emote_timer:=14.0
var _auto_rng:=RandomNumberGenerator.new()
const JUMP_TIME := .72
# Standing models were sculpted smaller than the furniture; this fits them to it.
const SIZES := {"small":1.12,"cozy":1.3,"big":1.45}
var _size:=1.3
# Set while she sits, lies or bathes: clip, seat height, and where she stood.
var _perch:Dictionary={}
var _arrive:=Callable()
signal petted
signal character_performance_changed
## A photo board must relinquish its camera as soon as another context releases her.
signal perch_released(clip:String)


func _ready() -> void:
	name = "StrawberryNotions"
	_auto_rng.randomize()
	var environment_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#eddbd4")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#fff9f4")
	env.ambient_light_energy = 0.39
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment_node.environment = env
	add_child(environment_node)
	var sun := DirectionalLight3D.new()
	sun.name = "AfternoonKey"
	sun.rotation_degrees = Vector3(-64,37,0)
	sun.light_color = Color("#fffaf4")
	sun.light_energy = 0.55
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 24.0
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 0.65
	add_child(sun)
	_bedroom = BEDROOM.instantiate() as Node3D
	add_child(_bedroom)
	_static_blocks.assign(BLOCKED)
	var plate := PICNIC.instantiate() as Node3D
	plate.name = "TeaBreakBiscuits"
	plate.position = Vector3(1.89,0.97,-1.83)
	plate.scale = Vector3.ONE * 1.25
	add_child(plate)
	_picnic = plate
	_character.name = "MyMelody"
	_character.position = SPAWN
	_character.rotation.y = 0.52
	add_child(_character)
	_visual = Node3D.new()
	_visual.name = "PlushMotion"
	_character.add_child(_visual)
	_model = MELODY.instantiate() as Node3D
	_visual.add_child(_model)
	refresh_character_render_layer()
	_ground_and_scale()
	_head = _pivot("Head")
	for label in ["Ear_L","Ear_R"]:
		var part := _pivot(label)
		if part:
			_ears.append(part)
	for label in ["Foot_L","Foot_R"]:
		var part := _pivot(label)
		if part:
			_feet.append(part)
	for label in ["Eye_L","Eye_R"]:
		var part := _pivot(label)
		if part:
			_eyes.append(part)
	_body = _pivot("Body")
	_bow = _pivot("Buttercup_Bow")
	for label in ["Arm_L","Arm_R"]:
		var part := _pivot(label)
		if part:
			_arms.append(part)
	_collection.setup(_model)
	_motion.initialize(_model,_visual)
	# The source's animation player is retained for editor/reference use only.
	# The live character controller is the sole owner of these pivot transforms.
	for player in _model.find_children("*","AnimationPlayer",true,false):
		player.stop()
		player.active = false
	_add_anchor("hat", "Head", Vector3(0,0.98,0))
	_add_anchor("bow", "Buttercup_Bow", Vector3.ZERO)
	_add_anchor("bag", "CH_BerryMail_Satchel", Vector3.ZERO)
	_add_anchor("neck", "Hood_ties", Vector3(0,0,0.51))
	# Garments follow the seated torso, not the independently animated head or paws.
	_add_anchor("dress", "Body", Vector3.ZERO)
	_add_anchor("wrist_left", "CH_Cuff_Left", Vector3.ZERO)
	_add_anchor("wrist_right", "CH_Cuff_Right", Vector3.ZERO)
	_build_walk_grid()
	_animate_plush()

func _add_anchor(slot: String, pivot_name: String, offset: Vector3) -> void:
	var pivot := _model.find_child(pivot_name,true,false) as Node3D
	if pivot == null:
		return
	var anchor := Marker3D.new()
	anchor.name = "Wardrobe_" + slot
	anchor.position = offset
	pivot.add_child(anchor)
	_anchors[slot] = anchor

func get_wardrobe_anchor(slot: String) -> Node3D:
	return _anchors.get(slot) as Node3D

func get_character_model() -> Node3D:
	return _model

func refresh_character_render_layer() -> void:
	# Only first-person camera excludes layer 2. All hero meshes remain loaded,
	# with the original geometry, shadows and materials.
	if not is_instance_valid(_model):return
	for mesh in _model.find_children("*","MeshInstance3D",true,false):
		mesh.layers=2

func get_tall()->float:
	return _size if _atelier else 1.

func set_character_size(id:String)->bool:
	if not SIZES.has(id):return false
	_size=SIZES[id]
	_lay_down()
	_mark_size()
	_animate_plush()
	return true

func _mark_size()->void:
	_character.set_meta("tall",get_tall())
	_character.set_meta("lift",0. if _perch.is_empty() else maxf(0.,_perch_transform().origin.y-(.45 if _perch.clip in ["lie","hammock"] else 0.)))

func perched()->String:return _perch.get("clip","")

## Photo poses are chosen on the modal stage, not by background room actions.
func photo_pose_owned()->bool:return perched().begins_with("pose_")

## Puts her on a seat, bed or tub: top of the seat in world space.
func perch(at:Vector3,yaw:float,clip:String,bed:=Callable())->void:
	if photo_pose_owned() and not clip.begins_with("pose_"):return
	unperch()
	if clip.begins_with("pose_"):steering=Vector2.ZERO
	if _turn:_turn.kill() # a leftover turn would spin her off the seat
	_cancel_performance()
	cancel_cozy_action()
	_clear_route()
	_perch={"clip":clip,"seat":at.y,"back":_character.position,"turn":_character.rotation.y,"bed":bed}
	_lay_down()
	var local:=to_local(at)
	_character.position=Vector3(local.x,FLOOR_Y,local.z)
	_character.rotation.y=yaw
	_idle_motion_time=0.
	_idle_clock=0.
	_mark_size()
	_animate_plush()

## Stands her back where she came from, outside the furniture's footprint.
func unperch()->void:
	if _perch.is_empty():return
	var released:=perched()
	if is_instance_valid(_perch.get("rocker")):_perch.rocker.quaternion=_perch.level
	_character.position=_perch.back
	_perch={}
	_mark_size()
	perch_released.emit(released)

## The furniture that sways under her: a pony, a cradle, a porch swing.
func rock_with(node:Node3D)->void:
	if _perch.is_empty() or photo_pose_owned() or not is_instance_valid(node):return
	_perch["rocker"]=node
	_perch["level"]=node.quaternion

func _rock()->float:
	return 0. if _reduced_motion else ({"swing":sin(_clock*1.9)*.055,"ride":sin(_clock*4.2)*.11,"hammock":sin(_clock*1.5)*.06}.get(_perch.clip,0.) as float)

func _rock_seat()->void:
	if not is_instance_valid(_perch.get("rocker")):return
	var axis:=_character.global_basis*(Vector3.BACK if _perch.clip=="hammock" else Vector3.RIGHT)
	var node:Node3D=_perch.rocker
	axis=(node.get_parent_node_3d().global_basis.orthonormalized()*Basis(_perch.level as Quaternion)).inverse()*axis
	node.quaternion=(_perch.level as Quaternion)*Quaternion(axis.normalized(),_rock())

## Moves her while she stays in the same pose: down a slide, up its steps.
func perch_to(at:Vector3)->void:
	if _perch.is_empty() or photo_pose_owned():return
	var local:=to_local(at)
	_perch.seat=at.y
	_character.position=Vector3(local.x,FLOOR_Y,local.z)
	_mark_size()

## Where she comes to rest: she is let go over the bed as head, hips and feet,
## and the lean that leaves her weight lowest on the real pillow and quilt wins.
const LIE := .44 # from the middle of the bed to her feet
const BACK := [[.66,.25,3.],[.20,.15,2.],[.05,.06,1.]] # height on her, depth of her back, weight
const PLUSH_BACK := [[.68,.27,3.],[.25,.24,2.],[.05,.07,1.]] # the original Melody is rounder
const SINK := .03
func _lay_down()->void:
	if _perch.get("clip","")!="lie":return
	var tall:=get_tall()
	var back:Array=BACK if _atelier else PLUSH_BACK
	var best:=INF
	for i in 26:
		var lean:float=i*.02
		var rise:=-INF
		for p in back:
			var z:float=(LIE-p[0]*cos(lean)+p[1]*sin(lean))*tall
			var under:float=(float(_perch.bed.call(z))-float(_perch.seat)) if _perch.bed.is_valid() else 0.
			rise=maxf(rise,under+(p[1]*cos(lean)-p[0]*sin(lean)-SINK)*tall)
		var weight:=0.
		for p in back:weight+=float(p[2])*(rise+float(p[0])*sin(lean)*tall)
		if weight<best:
			best=weight
			_perch["lean"]=lean
			_perch["rise"]=rise

## Falls into the quilt and bounces twice.
func _drop()->float:
	if _reduced_motion:return 0.
	var t:=_idle_motion_time
	if t<.24:return .30*(1.-pow(t/.24,2.))
	if t<.54:return .07*sin(PI*(t-.24)/.30)
	return .018*sin(PI*(t-.54)/.18) if t<.72 else 0.

func _perch_transform()->Transform3D:
	if _perch.is_empty():return Transform3D.IDENTITY
	var tall:=get_tall()
	var up:float=_perch.seat-FLOOR_Y
	var flat:=Basis(Vector3.RIGHT,-PI*.5+float(_perch.get("lean",.23)))
	if _perch.clip=="lie":return Transform3D(flat,Vector3(0,up+float(_perch.get("rise",.06*tall))+_drop(),LIE*tall))
	if _perch.has("rocker"): # she and the seat turn as one, about the floor
		var lying:bool=_perch.clip=="hammock"
		var seated:=Transform3D(flat,Vector3(0,up+.06*tall,.58*tall)) if lying else Transform3D(Basis.IDENTITY,Vector3(0,up-(.185*tall if _atelier else .03),0))
		return Transform3D(Basis(Vector3.BACK if lying else Vector3.RIGHT,_rock()),Vector3.ZERO)*seated
	if _perch.clip=="hammock":
		var sway:=0. if _reduced_motion else sin(_clock*1.5)*.13
		return Transform3D(Basis(Vector3.BACK,sway)*flat,Vector3(-sway*.5,up+.06*tall,.58*tall))
	if _perch.clip in ["bounce","boing","shower","climb","work"] or _perch.clip.begins_with("pose_") and not Atelier.Moves.Poses.sits(_perch.clip):return Transform3D(Basis.IDENTITY,Vector3(0,up,0))
	var rock:=0. if _reduced_motion else ({"swing":sin(_clock*1.9)*.10,"ride":sin(_clock*4.2)*.16}.get(_perch.clip,0.) as float)
	return Transform3D(Basis(Vector3.RIGHT,rock),Vector3(0,up-(.185*tall if _atelier else .03),rock*.5))

## Puts her down at a free spot, or leaves her where she is.
func place(at:Vector2,yaw:float)->bool:
	if photo_pose_owned():return false
	if not _free(at) or _grid.is_point_solid(_map_cell(at)):return false
	unperch()
	_clear_route()
	_character.position=Vector3(at.x,FLOOR_Y,at.y)
	_character.rotation.y=yaw
	return true

var _turn:Tween

## Turns her toward a spot while she stands.
func face_point(world:Vector3)->void:
	if photo_pose_owned():return
	var to:=world-_character.global_position
	if Vector2(to.x,to.z).length()<.05:return
	var goal:=_character.rotation.y+angle_difference(_character.rotation.y,atan2(to.x,to.z))
	if _reduced_motion:_character.rotation.y=goal
	else:
		if _turn:_turn.kill()
		_turn=create_tween()
		_turn.tween_property(_character,"rotation:y",goal,.3).set_trans(Tween.TRANS_SINE)

func get_character_design()->Dictionary:
	return _atelier.get_state() if _atelier else _collection.get_state()

func get_atelier() -> Atelier:
	return _atelier

func set_character_design(raw:Dictionary)->bool:
	if Atelier.owns(raw):return _set_atelier(raw)
	if not _collection.apply(raw):return false
	if _atelier:
		_cancel_performance()
		_atelier.queue_free()
		_atelier=null
		_model.show()
		_mark_size()
	for part in _rest:
		_rest[part]=_collection.get_rest(part)
	_animate_plush()
	refresh_character_render_layer()
	return true

func _set_atelier(raw:Dictionary)->bool:
	if not Collection.is_valid_state(raw):return false
	if _atelier==null or _atelier.entry.id!=raw.model:
		var next:=Atelier.new()
		if not next.setup(raw.model):
			next.free()
			return false
		_cancel_performance()
		_motion.clear()
		if _atelier:_atelier.queue_free()
		_atelier=next
		_visual.add_child(next)
		# The seated hero stays loaded: its wardrobe and shape state live on it.
		_model.hide()
		_mark_size()
	_atelier.apply(raw)
	_animate_plush()
	return true

func get_idle_options()->Array[Dictionary]:
	if _atelier==null:return Motion.get_idle_options()
	return Motion.get_idle_options().filter(func(row):return row.id==Motion.DEFAULT_IDLE)+Atelier.get_idles()

func get_emote_options()->Array[Dictionary]:
	return _atelier.get_emotes() if _atelier else Motion.get_emote_options()

func get_mood_options()->Array[Dictionary]:
	return Motion.get_mood_options()

func _emote_duration(id:String)->float:
	return _atelier.duration(id) if _atelier else Motion.duration(id)

func get_character_performance()->Dictionary:
	return {"idle":_character_idle,"mood":_character_mood,"locomotion":_locomotion,"emote":_character_emote,"jumping":_jump_elapsed>=0.0,
		"active_idle":_effective_idle(),"active_locomotion":_effective_gait(),"autonomy":get_autonomy_options(),"autonomous":not _playing}

func get_autonomy_options()->Dictionary:
	return _autonomy.duplicate()

func set_autonomy_options(raw:Variant)->bool:
	if not raw is Dictionary or raw.size()>3:return false
	var clean:Dictionary={}
	for key in raw:
		if not key is String or key not in ["idle","emotes","movement"] or not raw[key] is bool:return false
		if raw[key]:clean[key]=true
	if clean==_autonomy:return true
	_autonomy=clean
	if not _autonomy.get("idle",false):_auto_idle=""
	if not _autonomy.get("movement",false):_auto_locomotion=""
	if not _autonomy.get("emotes",false) and _auto_emote:
		_cancel_performance()
	_auto_idle_timer=4.0
	_auto_emote_timer=13.0
	character_performance_changed.emit()
	return true

func _effective_idle()->String:
	if _cozy_action=="nap":return "seated"
	if _errand_left>0.:return _errand
	return _auto_idle if not _playing and not _studio and not _auto_idle.is_empty() else _character_idle

# A chore she is busy with for a few seconds: an idle played as an action.
var _errand:=""
var _errand_left:=0.

func busy(idle:String,seconds:float)->bool:
	if photo_pose_owned():return false
	if not get_idle_options().any(func(row):return row.id==idle):return false
	unperch()
	_cancel_performance()
	cancel_cozy_action()
	_clear_route()
	_errand=idle
	_errand_left=seconds
	_idle_motion_time=0.
	return true

# The Run button: hurries only while the stick is held, never saved.
var sprint:=false

func _effective_gait()->String:
	if sprint and not steering.is_zero_approx():return "run"
	return _auto_locomotion if not _playing and not _studio and not _auto_locomotion.is_empty() else _locomotion

func _reset_auto_runtime()->void:
	var changed:=not _auto_idle.is_empty() or not _auto_locomotion.is_empty() or _auto_emote
	_auto_idle=""
	_auto_locomotion=""
	if _auto_emote:_cancel_performance()
	_auto_idle_timer=5.0
	_auto_emote_timer=14.0
	if changed:character_performance_changed.emit()

func _choose_auto(rows:Array,current:String)->String:
	var choices:Array[String]=[]
	for row:Dictionary in rows:
		if row.id!=current:choices.append(row.id)
	return choices[_auto_rng.randi_range(0,choices.size()-1)] if not choices.is_empty() else current

func _tick_autonomy(dt:float,moving:bool)->void:
	if first_person or not _perch.is_empty() or _playing or _studio or not _cozy_action.is_empty() or _pet_time>0. or _jump_elapsed>=0. or moving or not _character_emote.is_empty():return
	if _autonomy.get("idle",false):
		_auto_idle_timer-=dt
		if _auto_idle_timer<=0.:
			_auto_idle=_choose_auto(get_idle_options(),_effective_idle())
			_idle_motion_time=0.
			_auto_idle_timer=_auto_rng.randf_range(5.,9.)
			character_performance_changed.emit()
	if _autonomy.get("emotes",false):
		_auto_emote_timer-=dt
		if _auto_emote_timer<=0.:
			var chosen:=_choose_auto(get_emote_options(),"")
			# Direct emote and autonomous action share the same actual rig path.
			if play_emote(chosen):_auto_emote=true
			_auto_emote_timer=_auto_rng.randf_range(13.,22.)


func set_character_idle(id:String)->bool:
	if not Motion.is_valid_idle(id):return false
	if _character_idle!=id or not _auto_idle.is_empty():
		_auto_idle=""
		_auto_idle_timer=5.
		_character_idle=id
		_idle_motion_time=0.
		_idle_weight=0.
		character_performance_changed.emit()
	return true

func set_character_mood(id:String)->bool:
	if not Motion.is_valid_mood(id):return false
	if _character_mood!=id:
		_character_mood=id
		character_performance_changed.emit()
	return true

func set_locomotion(id:String)->bool:
	if not Motion.is_valid_locomotion(id):return false
	if _locomotion!=id or not _auto_locomotion.is_empty():
		_auto_locomotion=""
		_locomotion=id
		character_performance_changed.emit()
	if _studio:
		_cancel_performance()
		_pace_preview_time=2.4
	return true

func play_emote(id:String)->bool:
	if photo_pose_owned():return false
	if not get_emote_options().any(func(row):return row.id==id):return false
	unperch()
	cancel_cozy_action()
	_clear_route()
	_pet_time=0.
	_idle_clock=0.
	_jump_elapsed=-1.
	_pace_preview_time=0.
	_auto_emote=false
	_character_emote=id
	_emote_elapsed=0.
	_emote_release=-1.
	character_performance_changed.emit()
	return true

func stop_emote()->void:
	if _character_emote.is_empty():return
	# Hold current pose phase and smoothly release its layer; never jump to
	# another keyframe or leave an object permanently in the paw.
	if _emote_release<0.:_emote_release=.18

func _cancel_performance()->void:
	var changed:=not _character_emote.is_empty() or _jump_elapsed>=0.
	_character_emote=""
	_auto_emote=false
	_emote_elapsed=0.
	_emote_release=-1.
	_jump_elapsed=-1.
	if changed:character_performance_changed.emit()

func request_jump()->bool:
	if photo_pose_owned():return false
	if _jump_elapsed>=0. or _reduced_motion:
		return false
	unperch()
	_cancel_performance()
	cancel_cozy_action()
	_pet_time=0.
	_pace_preview_time=0.
	_jump_elapsed=0.
	_idle_clock=0.
	character_performance_changed.emit()
	return true

func set_character_studio(active:bool)->void:
	if _studio==active:return
	_studio=active
	_reset_auto_runtime()
	_pace_preview_time=0.
	if not active:_lean=0.
	if active:
		unperch()
		_clear_route()
		cancel_cozy_action()
		_cancel_performance()
		_pet_time=0.
	_idle_clock=0.

func get_cozy_action() -> String:
	return _cozy_action

func request_cozy_action(action: String) -> bool:
	if photo_pose_owned():return false
	if not action in ["greet","nap","wander","tea"] or not is_instance_valid(_visual):
		return false
	unperch()
	_cancel_performance()
	if action=="wander":
		cancel_cozy_action()
		_clear_route()
		_idle_clock=IDLE_SECONDS
		return true
	_clear_route()
	_pet_time=0.0
	_idle_clock=0.0
	_cozy_action=action
	_cozy_total=5.5 if action=="nap" else (3.0 if action=="tea" else 2.1)
	_cozy_remaining=_cozy_total
	return true

func cancel_cozy_action() -> void:
	_cozy_action=""
	_cozy_remaining=0.0
	_pending_cozy=""
	_arrive=Callable()

func request_cozy_near(center:Vector3,half:Vector2,degrees:float,action:String)->bool:
	if photo_pose_owned():return false
	if not center.is_finite() or not half.is_finite() or not is_finite(degrees) or action not in ["nap","tea"]:return false
	if half.x<=0.0 or half.y<=0.0:return false
	if not _go_beside(center,half,degrees):return false
	_pending_cozy=action
	return true

## Walks her next to a piece of furniture, then calls back once she is there.
func approach(center:Vector3,half:Vector2,degrees:float,done:Callable)->bool:
	if photo_pose_owned():return false
	_land()
	if _go_beside(center,half,degrees):
		_arrive=done
		return true
	# Crowded corner: the free spot closest to its edge will do.
	var spots:=[]
	for z in walk_size.y:
		for x in walk_size.x:
			var cell:=Vector2i(x,z)
			if _grid.is_point_solid(cell):continue
			var p:=_grid.get_point_position(cell)
			var spot:=to_global(Vector3(p.x,0,p.y))
			var off:=Vector2(spot.x-center.x,spot.z-center.z).rotated(deg_to_rad(degrees)).abs()-half
			var gap:=off.max(Vector2.ZERO).length()
			if gap<3.:spots.append([gap,spot])
	spots.sort()
	for row in spots.slice(0,24):
		if row[0]<1.1 and set_character_target(row[1]):
			_arrive=done
			return true
	if spots.is_empty():return false
	# Walled in by furniture: one big happy hop over it.
	_clear_route()
	_cancel_performance()
	cancel_cozy_action()
	face_point(spots[0][1])
	var from:=_character.position
	_goal=to_local(spots[0][1])
	_goal.y=FLOOR_Y
	_hop=create_tween()
	_hop.tween_method(func(k:float):_character.position=from.lerp(_goal,k)+Vector3(0,0. if _reduced_motion else sin(PI*k)*1.1,0),0.,1.,.01 if _reduced_motion else .7)
	_hop.tween_callback(func():
		_hop=null
		_settle=.32
		var then:=_arrive
		_arrive=Callable()
		if then.is_valid():then.call())
	_arrive=done
	return true

var _hop:Tween
var _goal:=Vector3.ZERO

## Ends a hop at once, on the far side.
func _land()->void:
	if _hop==null:return
	_hop.kill()
	_hop=null
	_character.position=_goal

func _go_beside(center:Vector3,half:Vector2,degrees:float)->bool:
	unperch()
	var angle:=deg_to_rad(degrees)
	var candidates:Array[Vector3]=[]
	for direction in [Vector2(0,1),Vector2(1,0),Vector2(-1,0),Vector2(0,-1)]:
		var distance:=half.y+.91 if direction.x==0.0 else half.x+.91
		var local:Vector2=(direction*distance).rotated(-angle)
		candidates.append(center+Vector3(local.x,0,local.y))
	candidates.sort_custom(func(a:Vector3,b:Vector3)->bool:return a.distance_squared_to(_character.global_position)<b.distance_squared_to(_character.global_position))
	for spot in candidates:
		if set_character_target(spot):return true
	return false

func get_pose_state() -> String:
	return _pose_state

func pet() -> bool:
	if photo_pose_owned():return false
	if not is_instance_valid(_visual) or _pet_time > 0.0:
		return false
	_cancel_performance()
	cancel_cozy_action()
	_clear_route()
	_idle_clock = 0.0
	_pet_time = PET_DURATION
	petted.emit()
	return true

func set_reduced_motion(value: bool) -> void:
	_reduced_motion = value
	if _visual:
		_animate_plush()

func _clear_route() -> void:
	_land()
	_waypoints.clear()
	_pending_cozy=""
	_arrive=Callable()
	_index = 0
	_speed = 0.0

func set_dynamic_blocks(raw: Array[Rect2]) -> bool:
	if not is_inside_tree() or raw.size() > 256:
		return false
	var proposed: Array[Rect2] = []
	var stands: Vector3 = _perch.get("back",_character.position)
	var current := Vector2(stands.x,stands.z)
	var center := _grid.get_point_position(_map_cell(current))
	for footprint in raw:
		if not footprint.position.is_finite() or not footprint.size.is_finite():
			return false
		if footprint.size.x <= 0.0 or footprint.size.y <= 0.0:
			return false
		var expanded := footprint.grow(DYNAMIC_RADIUS)
		if expanded.has_point(current) or expanded.grow(GRID_MARGIN).has_point(center):
			return false
		proposed.append(expanded)
	if proposed == _dynamic:
		return true
	unperch()
	_dynamic = proposed
	_clear_route()
	_build_walk_grid()
	return true

func _ground_and_scale() -> void:
	# Transform every mesh bounding box into the visual container's local space.
	# The source model is seated. Ground the lowest actual geometry, not its origin.
	var bounds: AABB
	var first := true
	for part in _model.find_children("*","MeshInstance3D",true,false):
		if part.mesh == null:
			continue
		var local_box: AABB = (_visual.global_transform.affine_inverse()*part.global_transform) * part.get_aabb()
		bounds = local_box if first else bounds.merge(local_box)
		first = false
	if first or bounds.size.y < 0.001:
		return
	# 1.27m high and ≤1.10m broad: larger than a cushion but fits the rug and corridor.
	var factor := minf(1.27/bounds.size.y,1.10/maxf(bounds.size.x,bounds.size.z))
	var center := bounds.get_center()
	_model.scale *= factor
	_model.position -= Vector3(center.x,bounds.position.y,center.z)*factor

func _pivot(label: String) -> Node3D:
	var part := _model.find_child(label,true,false) as Node3D
	if part:
		_rest[part] = part.transform
	return part

func get_template() -> String:
	return _template

func get_static_camera_boxes()->Array[AABB]:
	var boxes:Array[AABB]=[]
	if is_instance_valid(_bedroom) and _template=="furnished":
		for mesh in _bedroom.find_children("*","MeshInstance3D",true,false):
			if mesh.visible and String(mesh.name).substr(0,2) in ["04","05","06","07","08","09"]:
				boxes.append(mesh.global_transform*mesh.get_aabb())
	return boxes

func get_static_blocks() -> Array[Rect2]:
	return _static_blocks.duplicate()

func get_placement_blocks() -> Array[Rect2]:
	var result: Array[Rect2] = []
	if _template == "furnished":
		result.assign(FURNISHED_PLACEMENT)
	return result

func get_wall_placement_blocks(wall: String) -> Array[Rect2]:
	var result: Array[Rect2] = []
	if wall == "wall_back":
		result.append(Rect2(-2.08,1.22,2.90,2.17))
	elif wall == "wall_left" and _template == "furnished":
		result.append(Rect2(-.08,1.45,1.93,1.51))
	return result

func set_template(value: String) -> bool:
	# World lifecycle clears editable layout first. The shell is shared; only
	# the authored furniture submeshes are hidden in the blank template.
	if value not in ["blank","furnished"] or not is_instance_valid(_bedroom):
		return false
	if value == _template:
		reset_character_for_world()
		return true
	if not _dynamic.is_empty():
		return false
	_template = value
	_static_blocks.clear()
	if value == "furnished":
		_static_blocks.assign(BLOCKED)
	for part in _bedroom.find_children("*","MeshInstance3D",true,false):
		if String(part.name).substr(0,2) in ["04","05","06","07","08","09"]:
			part.visible = value == "furnished"
	if is_instance_valid(_picnic):
		_picnic.visible = value == "furnished"
	reset_character_for_world()
	_build_walk_grid()
	return true

func reset_character_for_world() -> void:
	unperch()
	_reset_auto_runtime()
	_cancel_performance()
	_motion.clear()
	_pace_preview_time=0.
	_lean=0.
	_idle_weight=1.
	_idle_motion_time=0.
	cancel_cozy_action()
	_clear_route()
	_character.position = SPAWN
	_character.rotation.y = .52
	_pet_time = 0.
	_idle_clock = 0.
	_visit = 0
	_animate_plush()

func get_focus_point() -> Vector3:
	return Vector3(0,1.18,0)

func get_character() -> Node3D:
	return _character

func set_playing(value: bool) -> void:
	# True: direct guided control. False: autonomous play after an idle timeout.
	if _playing == value:
		return
	_playing = value
	_reset_auto_runtime()
	_idle_clock = 0.0
	character_performance_changed.emit()
	_clear_route()

func _build_walk_grid() -> void:
	_grid.region = Rect2i(Vector2i.ZERO,walk_size)
	_grid.cell_size = Vector2.ONE * STEP
	_grid.offset = walk_origin
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for iz in range(walk_size.y):
		for ix in range(walk_size.x):
			var cell := Vector2i(ix,iz)
			# AStarGrid2D.update() may preserve old solids if dimensions are
			# unchanged; explicitly reset every cell when a footprint moves.
			_grid.set_point_solid(cell,not _free(_grid.get_point_position(cell), true))

func _free(p: Vector2, grid_margin := false) -> bool:
	for r: Rect2 in _static_blocks:
		if r.has_point(p):
			return false
	for r in _dynamic:
		if (r.grow(GRID_MARGIN) if grid_margin else r).has_point(p):
			return false
	return true

# Parametric segment/slab intersection prevents even sub-cell-width obstacles
# from being tunneled through when moving between centres or to a final tap.
func _intersects_block(a: Vector2, b: Vector2, r: Rect2) -> bool:
	var d := b-a
	var low := 0.0
	var high := 1.0
	for axis in range(2):
		if absf(d[axis]) < 0.000001:
			if a[axis] < r.position[axis] or a[axis] > r.end[axis]:
				return false
			continue
		var t0 := (r.position[axis]-a[axis])/d[axis]
		var t1 := (r.end[axis]-a[axis])/d[axis]
		low = maxf(low,minf(t0,t1))
		high = minf(high,maxf(t0,t1))
		if low > high:
			return false
	return true

func _dynamic_line_free(a: Vector2, b: Vector2) -> bool:
	for obstacle in _dynamic:
		if _intersects_block(a,b,obstacle):
			return false
	return true

func _map_cell(p: Vector2) -> Vector2i:
	return Vector2i(((p-walk_origin)/STEP).round()).clamp(Vector2i.ZERO,walk_size-Vector2i.ONE)

func set_character_target(world_point: Vector3) -> bool:
	if photo_pose_owned():return false
	if not is_inside_tree() or not world_point.is_finite():
		return false
	_land()
	var local := to_local(world_point)
	var dest := Vector2(local.x,local.z)
	if not Rect2(walk_origin,Vector2(walk_size-Vector2i.ONE)*STEP).has_point(dest):
		return false
	if not _free(dest):
		return false
	unperch()
	var to_id := _map_cell(dest)
	var from_id := _map_cell(Vector2(_character.position.x,_character.position.z))
	if _grid.is_point_solid(to_id) or _grid.is_point_solid(from_id):
		return false
	var points := _grid.get_point_path(from_id,to_id)
	if points.is_empty():
		return false
	var current := Vector2(_character.position.x,_character.position.z)
	# Existing legacy paths skip the start centre. Prefer this path if it is
	# dynamically safe, otherwise route through the initial grid centre.
	points.append(dest)
	var start := 1 if points.size() > 2 else 0
	if not _dynamic_line_free(current, points[start]):
		start = 0
	var previous := current
	for i in range(start,points.size()):
		if not _dynamic_line_free(previous,points[i]):
			return false
		previous = points[i]
	_cancel_performance()
	_auto_locomotion=""
	cancel_cozy_action()
	_pet_time = 0.0
	_waypoints = points
	_index = start
	_idle_clock = 0.0
	return true

var first_person:=false
var steering:=Vector2.ZERO

func steer(axis:Vector2):
	if photo_pose_owned():
		steering=Vector2.ZERO
		return
	if steering.is_zero_approx() and not axis.is_zero_approx():
		unperch()
		_clear_route()
		_cancel_performance()
		cancel_cozy_action()
		_auto_locomotion=""
		_pet_time=0.
	elif not steering.is_zero_approx() and axis.is_zero_approx():
		_speed=0.
		_settle=.2
	steering=axis.limit_length()

func _slide(start:Vector2,step:Vector2)->Vector2:
	var end:=start
	for i in 2:
		var next:=end
		next[i]=clampf(end[i]+step[i],walk_origin[i],walk_origin[i]+(walk_size[i]-1)*STEP)
		if ghost:
			end=next
			continue
		if not _dynamic_line_free(end,next):continue
		var blocked:=false
		for box in _static_blocks:
			if _intersects_block(end,next,box):
				blocked=true
				break
		if not blocked:end=next
	return end

func _process(delta: float) -> void:
	_errand_left=maxf(0.,_errand_left-delta)
	if not _visual:
		return
	var dt := clampf(delta,0.0,0.1)
	_motion_delta=dt
	_clock += dt
	_idle_motion_time+=dt
	_pace_preview_time=maxf(0.,_pace_preview_time-dt)
	if not _character_emote.is_empty():
		if _emote_release>=0.:
			_emote_release=maxf(0.,_emote_release-dt)
		else:
			_emote_elapsed+=dt
		if _emote_release==0. or _emote_elapsed>=_emote_duration(_character_emote):
			_character_emote=""
			_auto_emote=false
			_emote_elapsed=0.
			_emote_release=-1.
			_idle_clock=0.
			character_performance_changed.emit()
	if _jump_elapsed>=0.:
		_jump_elapsed+=dt
		if _jump_elapsed>=JUMP_TIME:
			_jump_elapsed=-1.
			character_performance_changed.emit()
	_pet_time = maxf(_pet_time-dt,0.0)
	if _cozy_remaining>0.0:
		_cozy_remaining=maxf(0.0,_cozy_remaining-dt)
		if _cozy_remaining<=0.0:
			_cozy_action=""
			_idle_clock=0.0
	var manual:=not steering.is_zero_approx()
	var moving := manual or _index < _waypoints.size()
	if manual:_idle_clock=0.
	else:_tick_autonomy(dt,moving)
	var gait:=_effective_gait()
	if moving:
		var old := Vector2(_character.position.x,_character.position.z)
		var target := old+steering if manual else _waypoints[_index]
		var distance := old.distance_to(target)
		var remaining := distance
		if _index < _waypoints.size()-1:
			remaining += target.distance_to(_waypoints[_index+1])
			# Preserve the proven walking controller. Faster and specialty paces
			# use limited extra forward lookahead to avoid decelerating at every
			# grid waypoint, while still checking every actual displacement.
			if gait!="walk":
				for next_index in range(_index+2,mini(_waypoints.size(),_index+10)):
					remaining+=_waypoints[next_index-1].distance_to(_waypoints[next_index])
					if remaining>1.3:break
		var pace:=_gait_pace(gait)
		var desired := minf(pace,maxf(0.24,sqrt(3.8*remaining)))
		_speed = move_toward(_speed,desired,dt*(6.0 if gait=="run" else 3.8))
		if manual:_speed=pace*steering.length()
		var step := _slide(old,steering*dt*pace) if manual else old.move_toward(target,dt*_speed)
		if manual and step.is_equal_approx(old):moving=false
		var displacement := step-old
		if not _dynamic_line_free(old,step):
			_clear_route()
			moving = false
		elif displacement.length_squared()>0.000001:
			_character.rotation.y = lerp_angle(_character.rotation.y,atan2(displacement.x,displacement.y),1.0-exp(-dt*8.0))
			_character.position = Vector3(step.x,FLOOR_Y,step.y)
			# Distance, not wall time, governs gait (no sliding at standstill).
			_stride_phase = fposmod(_stride_phase+displacement.length()*TAU/Motion.stride_length(gait),TAU)
		if moving and not manual and step.distance_to(target)<0.004:
			_index += 1
			if _index >= _waypoints.size():
				_settle = 0.32
				_speed = 0.0
				moving = false
				if not _pending_cozy.is_empty():
					var next:=_pending_cozy
					request_cozy_action(next)
				elif _arrive.is_valid():
					var done:=_arrive
					_arrive=Callable()
					done.call()
	elif not first_person and _perch.is_empty() and not _studio and not _playing and _pet_time <= 0.0 and _cozy_action.is_empty() and _character_emote.is_empty() and _jump_elapsed<0.:
		_idle_clock += dt
		if _idle_clock>IDLE_SECONDS:
			var spots := [Vector3(0.77,0,0.67),Vector3(1.75,0,1.43),Vector3(-0.47,0,1.16),Vector3(2.70,0,0.12)]
			for i in range(spots.size()):
				_visit = (_visit+1)%spots.size()
				if set_character_target(to_global(spots[_visit])):
					if _autonomy.get("movement",false):
						_auto_locomotion=_choose_auto(Motion.get_locomotion_options(),gait)
						character_performance_changed.emit()
					break
			_idle_clock = 0.0
	var pace_preview:=_studio and _pace_preview_time>0. and not _reduced_motion
	if pace_preview:
		var frequency:float={"walk":2.3,"run":4.2,"sneak":1.5,"skip":2.8}[_locomotion]
		_stride_phase=fposmod(_stride_phase+frequency*TAU*dt,TAU)
	_lean = lerpf(_lean,1.0 if moving or pace_preview else 0.0,1.0-exp(-dt*8.0))
	if _lean < 0.0001:
		_lean = 0.0
	_settle = maxf(_settle-dt,0.0)
	_pose_state = _cozy_action if not _cozy_action.is_empty() else ("petted" if _pet_time > 0.0 else ("walking" if moving else ("settling" if _settle > 0.0 else _effective_idle())))
	_idle_weight=lerpf(_idle_weight,0.0 if moving or pace_preview or _pet_time>0. or not _cozy_action.is_empty() else 1.0,1.-exp(-dt*8.))
	if not _character_emote.is_empty():_pose_state=_character_emote
	elif _jump_elapsed>=0.:_pose_state="jump"
	elif (moving or pace_preview) and gait!="walk":_pose_state=gait
	if not _perch.is_empty():_pose_state=_perch.clip
	_animate_plush()

func _gait_pace(gait:String)->float:
	var pace:float={"walk":WALK_SPEED,"run":1.85,"sneak":.57,"skip":1.18}.get(gait,WALK_SPEED)
	pace*=zip
	return pace*Atelier.PACE*get_tall() if _atelier else pace

func _animate_atelier() -> void:
	var clip:="idle"
	var time:=_idle_motion_time
	if not _perch.is_empty():clip="idle_seat_"+_perch.clip
	elif not _character_emote.is_empty() and _emote_release<0.:
		clip=_character_emote
		time=_emote_elapsed
	elif _lean>.3:clip=_effective_gait()
	elif _pet_time>0.:clip="ear_twitch"
	elif _cozy_action=="greet":clip="wave"
	elif _cozy_action=="tea":
		clip="sip_tea"
		time=_cozy_total-_cozy_remaining
	elif _cozy_action=="nap":clip="idle_sleepy"
	elif Atelier.Moves.IDLES.has(_effective_idle()):clip="idle_"+_effective_idle()
	if _reduced_motion and Atelier.Moves.row(clip).is_empty():clip="neutral"
	var hop:=sin(PI*_jump_elapsed/JUMP_TIME)*.30*spring if _jump_elapsed>=0. else 0.
	hop+=lift
	var tall:=get_tall()
	_visual.transform=_perch_transform()*Transform3D(Basis.from_scale(Vector3.ONE*tall),Vector3(0,maxf(0.,hop),0))
	_atelier.animate(clip,_motion_delta,(_speed if _speed>0. else _gait_pace(_effective_gait()))/tall,1. if _cozy_action=="nap" else 0.,time,_character_mood,_reduced_motion)

func _animate_plush() -> void:
	_rock_seat()
	if _atelier:
		_animate_atelier()
		return
	_motion.reset_extras()
	var motion := 0.0 if _reduced_motion else 1.0
	var breath := sin(_clock*2.0)
	var stride := sin(_stride_phase)
	var lift := pow(absf(stride),1.4)*_lean
	var settle := sin(PI*clampf(_settle/0.32,0.0,1.0))
	var pet_progress := clampf(1.0-_pet_time/PET_DURATION,0.0,1.0)
	var cozy_progress:=1.0-_cozy_remaining/maxf(.01,_cozy_total)
	var cozy_blend:=sin(PI*clampf(cozy_progress,0.0,1.0)) if not _cozy_action.is_empty() else 0.0
	var nap:=cozy_blend if _cozy_action=="nap" else 0.0
	var greet:=cozy_blend if _cozy_action=="greet" else 0.0
	var tea:=cozy_blend if _cozy_action=="tea" else 0.0
	var affection := sin(PI*pet_progress)
	if _pet_time <= 0.0:
		affection = 0.0
	# A soft toy's brief bounces, dip and recovery. The sculpt retains its
	# seated feet in rest pose, never a human-shaped rig or substitute mesh.
	_visual.position = Vector3(0,maxf(0.0,(0.061*lift + 0.018*settle + 0.024*affection)*motion),0)
	_visual.rotation = Vector3((0.016*_lean+nap*.09)*motion,0.0,(0.036*stride*_lean+nap*.10+sin(_clock*10.0)*greet*.035)*motion)
	_visual.scale = Vector3(1.0+(-0.004*breath-0.008*lift+0.013*affection)*motion,1.0+(0.009*breath+0.018*lift-0.025*affection-0.010*settle)*motion,1.0+(-0.004*breath-0.006*lift+0.012*affection)*motion)
	if _head:
		_head.transform = _rest[_head]
		_head.rotate_object_local(Vector3.FORWARD,(sin(_clock*1.29)*0.023+stride*0.044*_lean-0.10*affection)*motion)
		_head.rotate_object_local(Vector3.UP,sin(_clock*.71)*0.07*(1.0-_lean)*motion)
		_head.rotate_object_local(Vector3.RIGHT,(-0.07*_lean+0.02*lift-0.085*affection+nap*.12+sin(_clock*7.0)*greet*.06+tea*.10)*motion)
	for i in range(_ears.size()):
		var ear := _ears[i]
		ear.transform = _rest[ear]
		ear.rotate_object_local(Vector3.BACK,(sin(_clock*2.0+i*1.57)*0.023+sin(_stride_phase-.42-i*.5)*0.105*_lean+affection*0.067*(1.0-2.0*i))*motion)
		ear.rotate_object_local(Vector3.RIGHT,(sin(_stride_phase-.81+i*.7)*0.065*_lean+affection*.095+nap*.12+greet*sin(_clock*8.0+i)*.09)*motion)
	if _bow:
		_bow.transform = _rest[_bow]
		_bow.rotate_object_local(Vector3.BACK,(0.027*sin(_stride_phase-.57)*_lean+0.03*affection)*motion)
	for i in range(_feet.size()):
		var foot := _feet[i]
		foot.transform = _rest[foot]
		# The standing gait owns heel placement and swing; no doubled old
		# seated-foot displacement on top of the new grounded cycle.
	for i in range(_arms.size()):
		var arm := _arms[i]
		arm.transform = _rest[arm]
		# Melody really holds the berry, so limit arm motions near her prop.
		arm.rotate_object_local(Vector3.RIGHT,(-sin(_stride_phase+i*PI)*0.047*_lean-0.065*affection)*motion)
		arm.rotate_object_local(Vector3.FORWARD,((1.0-2.0*i)*0.055*affection+(0.10+sin(_clock*12.0)*.06)*greet*(1.0 if i==0 else 0.0))*motion)
	# Asymmetric deterministic blink intervals; relaxed, closed eyes during pet.
	var since := _clock-_next_blink
	if since>0.19:
		_next_blink = _clock+3.4+0.7*sin(_clock*0.51)
		since = -1.0
	var blink := sin(PI*clampf(since/0.19,0.0,1.0)) if since>=0.0 else 0.0
	blink = maxf(blink,smoothstep(0.12,0.30,pet_progress)*(1.0-smoothstep(0.62,0.84,pet_progress)) if _pet_time > 0.0 else 0.0)
	if _cozy_action=="nap":blink=maxf(blink,smoothstep(0.0,.22,cozy_progress)*(1.0-smoothstep(.79,1.0,cozy_progress)))
	for eye in _eyes:
		eye.transform = _rest[eye]
		eye.scale.y *= 1.0-0.91*blink

	_motion.apply(_effective_idle() if _perch.is_empty() else "seat_"+_perch.clip,_idle_motion_time,_character_emote,0.0 if _character_emote.is_empty() else clampf(_emote_elapsed/maxf(.01,Motion.duration(_character_emote)),0.,1.),_idle_weight,_motion_delta,_reduced_motion,_effective_gait() if _lean>.0001 else "",_stride_phase,_lean,_jump_elapsed/JUMP_TIME if _jump_elapsed>=0. else -1.,_character_mood,clampf(_emote_release/.18,0.,1.) if _emote_release>=0. else 1.)
	# Posed on the floor first, then lifted onto the seat as she is. Her sculpt stands a little off center.
	if not _perch.is_empty():_visual.transform=_perch_transform()*Transform3D(Basis.IDENTITY,Vector3(.08,0,.06))*_visual.transform

func set_custom_shell(enabled:bool):
	_bedroom.visible=not enabled


func set_room_margin(extra:float):
	walk_origin=Vector2(-3.24,-2.30)-Vector2.ONE*extra
	walk_size=Vector2i(33,23)+Vector2i.ONE*roundi(2*extra/STEP)
	_build_walk_grid()
