extends SceneTree
const Motion=preload("res://scene/character_motion.gd")
const Room=preload("res://scene/room.gd")
const NAMES:=["Head","Ear_L","Ear_R","Arm_L","Arm_R","Foot_L","Foot_R","Eye_L","Eye_R","Body","Strawberry","Embroidered_Smile"]
var checks:=0
var failed:=0
var room:Node3D
var actor:Node3D
var visual:Node3D
var originals:Array[MeshInstance3D]=[]
var parts:Dictionary={}
var rest:Dictionary={}
func _initialize()->void:_run.call_deferred()
func ck(ok:bool,label:String)->void:
 checks+=1
 if not ok:failed+=1;printerr("QA22 MOTION FAIL: ",label)
func frames(n:int)->void:
 for i in n:room._process(1.0/60.0)
func snapshots()->Array:
 var out:=[]
 for name in NAMES:out.append((parts[name] as Node3D).transform)
 out.append(visual.transform)
 return out
func actual_change(a:Array,b:Array)->float:
 var total:=0.0
 for i in a.size():
  var x:Transform3D=a[i];var y:Transform3D=b[i]
  total+=x.origin.distance_to(y.origin)+x.basis.x.distance_to(y.basis.x)+x.basis.y.distance_to(y.basis.y)+x.basis.z.distance_to(y.basis.z)
 return total
func finite_pose()->bool:
 for name in NAMES:
  var p:Node3D=parts[name]
  if not p.transform.is_finite() or absf(p.transform.basis.determinant())<.00001:return false
 return visual.transform.is_finite() and visual.position.y>=0 and visual.position.y<.65
func real_foot_floor()->float:
 var min_y:=INF
 for foot_name in ["Foot_L","Foot_R"]:
  var foot:Node3D=parts[foot_name]
  for mesh_node in foot.find_children("*","MeshInstance3D",true,false):
   var t:Transform3D=mesh_node.global_transform
   for si in mesh_node.mesh.get_surface_count():
    var vertices:PackedVector3Array=mesh_node.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
    for v in vertices:min_y=minf(min_y,(t*v).y)
 return min_y
func _run()->void:
 room=Room.new();root.add_child(room);room.set_process(false);room.set_playing(true)
 actor=room.get_character();visual=actor.find_child("PlushMotion",true,false)
 for name in NAMES:
  parts[name]=actor.find_child(name,true,false);rest[name]=parts[name].transform
 for n in actor.find_children("*","MeshInstance3D",true,false):originals.append(n)
 var mesh_ids:Dictionary={}
 var triangles:=0
 for m in originals:
  mesh_ids[m]=m.mesh
  for i in m.mesh.get_surface_count():triangles+=int(m.mesh.surface_get_array_index_len(i)/3.0)
 ck(originals.size()==119 and triangles==142214,"original geometry and triangle count")
 ck(actor.find_children("*","AnimationPlayer",true,false).size()>=1,"authored original animation library preserved")
 ck(Motion.get_idle_options().size()==12 and Motion.get_emote_options().size()==24 and Motion.get_mood_options().size()==9 and Motion.get_locomotion_options().size()==4,"full motion and mood catalogs")
 ck(not Motion.is_valid_idle(null) and not Motion.is_valid_emote(23) and not Motion.is_valid_mood("unknown") and not Motion.is_valid_locomotion("fly"),"unknown inputs denied")
 var options:=Motion.get_idle_options();options[0].id="other"
 ck(Motion.get_idle_options()[0].id=="upright","metadata copied; standing listed first")
 var idle_unique:={}
 var ids:Dictionary=room.get_character_performance()
 ck(ids.idle=="upright" and ids.mood=="neutral" and ids.locomotion=="walk" and ids.emote=="","default static state")
 var spawn:=actor.position
 # No _process() call has executed: first shown frame is already raised,
 # original feet posed beneath her hips and actual sole planted.
 ck(room._motion.standing_weight()>.999 and visual.position.y>.075,"initial model display is standing before first tick")
 ck(absf(real_foot_floor()-actor.global_position.y)<.019,"first frame's standing sole is grounded")
 var initial_drop:float=parts.Foot_L.position.y
 var initial_z:float=parts.Foot_L.position.z
 room.reset_character_for_world()
 ck(room._motion.standing_weight()>.999 and absf(parts.Foot_L.position.y-initial_drop)<.001 and absf(parts.Foot_L.position.z-initial_z)<.001,"world reset has no seated flash")
 for option in Motion.get_idle_options():
  var id:String=option.id;var duration:float=option.duration
  ck(room.set_character_idle(id),"select idle "+id)
  var sample_seq:=[]
  for i in 25:sample_seq.append(Motion.sample_idle(id,duration*i/25.0))
  idle_unique[str(sample_seq).sha256_text()]=true
  ck(Motion.sample_idle(id,0.0)==Motion.sample_idle(id,duration),"idle wraps seamlessly "+id)
  frames(20);var start:=snapshots();frames(int(duration*24));var end:=snapshots()
  ck(actual_change(start,end)>.03,"actual live pivot changes "+id)
  ck(finite_pose() and actor.position==spawn,"idle keeps controller safely grounded "+id)
 ck(idle_unique.size()==12,"all 12 idle motions have distinct time-sampled signatures")
 room.set_character_idle("seated");frames(60)
 var seated_body_y:float=parts.Body.global_position.y
 var seated_foot_y:float=parts.Foot_L.position.y
 var seated_foot_z:float=parts.Foot_L.position.z
 var seated_height:=visual.position.y
 room.set_character_idle("upright");frames(80)
 ck(parts.Body.global_position.y>seated_body_y+.075 and visual.position.y>seated_height+.075,"standing actually elevates torso and full plush; not seated scaling")
 ck(parts.Foot_L.position.y<seated_foot_y-.25 and parts.Foot_L.position.z<seated_foot_z-.17,"both original paws repositioned below hips")
 var floor_error:=real_foot_floor()-actor.global_position.y
 ck(absf(floor_error)<.018,"actual source foot mesh ground contact")
 frames(85)
 ck(absf(real_foot_floor()-actor.global_position.y)<.018,"standing loop stays grounded")
 room.play_emote("wave");frames(65)
 ck(room._motion.standing_weight()>.99 and parts.Foot_L.position.y<seated_foot_y-.30,"default standing emote keeps upright stance")
 room.stop_emote();frames(30)
 ck(room.set_character_idle("seated"),"restore explicit original seated idle")
 frames(30)
 var mood_unique:={}
 for m in Motion.get_mood_options():
  ck(room.set_character_mood(m.id),"select mood "+m.id)
  mood_unique[str(Motion.sample_mood(m.id)).sha256_text()]=true
  frames(20);ck(finite_pose(),"valid mood pivots "+m.id)
 ck(mood_unique.size()==9,"nine unique persistent mood poses")
 room.set_character_mood("neutral")
 frames(40)
 var emote_unique:={}
 var hat:Node3D=room.get_wardrobe_anchor("hat")
 var wrist:Node3D=room.get_wardrobe_anchor("wrist_right")
 var held_seen:=0
 var left_paw:=actor.find_child("Left_mitten_embracing_berry",true,false) as Node3D
 var right_paw:=actor.find_child("Right_mitten_embracing_berry",true,false) as Node3D
 var mouth:Node3D=parts.Embroidered_Smile
 var left_rest:=actor.to_local(left_paw.global_position)
 for option in Motion.get_emote_options():
  var id:String=option.id;var duration:float=option.duration
  var samples:=[]
  for i in 25:samples.append(Motion.sample_emote(id,i/24.0))
  emote_unique[str(samples).sha256_text()]=true
  var before:=snapshots()
  var before_hat:=hat.global_transform
  var before_wrist:=wrist.global_transform
  ck(room.play_emote(id),"starts actual emote "+id)
  var motion:=0.0;var hat_change:=false;var wrist_change:=false;var valid:=true;var visible_prop:=false
  var front_clearance:=-INF;var hand_contact:=INF;var prop_to_mouth:=INF;var berry_to_mouth:=INF
  var min_sep:=INF;var max_sep:=0.0;var wave_extent:=0.0
  var half:=int(duration*60.0)
  for i in half:
   frames(1)
   if i%5==0:
    motion=maxf(motion,actual_change(before,snapshots()))
    hat_change=hat_change or not hat.global_transform.is_equal_approx(before_hat)
    wrist_change=wrist_change or not wrist.global_transform.is_equal_approx(before_wrist)
    valid=valid and finite_pose() and actor.position==spawn
    var separation:=left_paw.global_position.distance_to(right_paw.global_position)
    min_sep=minf(min_sep,separation);max_sep=maxf(max_sep,separation)
    wave_extent=maxf(wave_extent,left_rest.x-actor.to_local(left_paw.global_position).x)
    berry_to_mouth=minf(berry_to_mouth,(parts.Strawberry as Node3D).global_position.distance_to(mouth.global_position))
    var props:=actor.find_children("Action*","Node3D",true,false)
    for prop in props:
     if prop.has_meta("qa22_emote_prop"):
      var ms:=prop.find_children("*","MeshInstance3D",true,false)
      visible_prop=visible_prop or not ms.is_empty()
      valid=valid and prop.get_parent()==parts.Arm_R
      valid=valid and ms.size()<=24
      for mesh in ms:valid=valid and mesh.layers==2
      if prop.scale.x>.75:
       front_clearance=maxf(front_clearance,actor.to_local(prop.global_position).z-actor.to_local(mouth.global_position).z)
       hand_contact=minf(hand_contact,prop.global_position.distance_to(right_paw.global_position))
       prop_to_mouth=minf(prop_to_mouth,prop.global_position.distance_to(mouth.global_position))
  if Motion.PROP_NAMES.has(id):
   ck(visible_prop,"actual original lightweight held prop geometry "+id)
   ck(front_clearance>.022 and hand_contact<.13,"prop reaches actual front of face and hand contact "+id)
   if id=="sip_tea":ck(prop_to_mouth<.08,"cup actually approaches original mouth for sip")
   if visible_prop: held_seen+=1
  else:ck(not visible_prop,"no unrelated object created by emote "+id)
  if id=="wave":ck(wave_extent>.115,"wave moves mitten beyond seated silhouette")
  if id=="clap":ck(min_sep>.10 and min_sep<.155 and max_sep-min_sep>.07,"clapping palms make and break close contact")
  if id=="heart_hands":ck(min_sep>.10 and min_sep<.16,"heart paws touch softly rather than intersecting")
  if id=="berry_bite":ck(berry_to_mouth<.165,"original berry actually brought toward mouth")
  ck(motion>.17 and valid and hat_change and wrist_change,"emote visibly animates original rig/anchors "+id)
  frames(27)
  ck(room.get_character_performance().emote=="" and actor.find_children("*","MeshInstance3D",true,false).size()==119,"emote completes and removes temporary props "+id)
  ck(parts.Strawberry.transform.is_equal_approx(rest.Strawberry),"original berry returns to exact authored transform "+id)
 ck(emote_unique.size()==24 and held_seen==4,"24 unique motions / 4 articulated props")
 ck(room.play_emote("sip_tea"),"start prop emote for interruption")
 frames(85)
 ck(actor.find_children("ActionTeaCup","Node3D",true,false).size()==1,"one active teacup")
 room.stop_emote();frames(20)
 ck(actor.find_children("ActionTeaCup","Node3D",true,false).is_empty() and room.get_character_performance().emote=="","stop fades and removes cup")
 room.play_emote("play_ball");frames(67);room.pet();frames(30)
 ck(actor.find_children("ActionPastelBall","Node3D",true,false).is_empty() and room.get_pose_state()=="petted","pet interrupts and clears prop")
 frames(80)
 room.play_emote("read_letter");frames(86);room.set_reduced_motion(true)
 ck(visual.position.y==0.0 and visual.scale==Vector3.ONE and visual.rotation==Vector3.ZERO,"reduce motion immediately clears extra swing/bounce")
 ck(actor.find_children("ActionLetter","Node3D",true,false).is_empty(),"reduced motion releases prop")
 ck(not room.request_jump(),"motion reduction rejects direct jump")
 room.set_reduced_motion(false);room.stop_emote();frames(28)
 var gait_signatures:={}
 for gait in ["walk","run","sneak","skip"]:
  var sequence:=[]
  for i in 12:sequence.append(Motion.sample_locomotion(gait,TAU*i/12.,1.0))
  gait_signatures[str(sequence).sha256_text()]=true
 ck(gait_signatures.size()==4,"distinct distance-driven locomotion poses")
 ck(room.set_template("blank"),"blank actual route fixture")
 room.set_character_idle("upright");room.reset_character_for_world();frames(30)
 var stand_height:=visual.position.y
 var controller_y:=actor.position.y
 for gait in ["walk","run","sneak","skip"]:
  room.set_locomotion(gait)
  var from:Vector3=actor.global_position
  var target:=Vector3(.77,0.0,-1.54 if from.z>.0 else 1.55)
  ck(room.set_character_target(target),"travel actual room via "+gait)
  var floor_ok:=true;var stance_ok:=true;var locomotion_ok:=true
  var max_lift:=0.;var low_z:=INF;var high_z:=-INF;var max_pop:=0.;var last_height:=visual.position.y
  var traveled:=0.
  for i in 600:
   frames(1)
   max_pop=maxf(max_pop,absf(visual.position.y-last_height));last_height=visual.position.y
   if room._lean>.65:
    var left:Node3D=parts.Foot_L;var right:Node3D=parts.Foot_R
    max_lift=maxf(max_lift,absf(left.position.y-right.position.y))
    low_z=minf(low_z,left.position.z);high_z=maxf(high_z,left.position.z)
    stance_ok=stance_ok and room._motion.standing_weight()>.98 and minf(left.position.y,right.position.y)<seated_foot_y-.28
    locomotion_ok=locomotion_ok and finite_pose() and absf(actor.position.y-controller_y)<.00001
    if i%9==0:floor_ok=floor_ok and absf(real_foot_floor()-actor.global_position.y)<.025
   traveled=maxf(traveled,actor.global_position.distance_to(from))
   if room._index>=room._waypoints.size() and room._lean<.015:break
  ck(traveled>1.3 and actor.global_position.distance_to(Vector3(target.x,controller_y,target.z))<.045,"actual controller reached destination "+gait)
  ck(stance_ok and locomotion_ok and max_lift>.025 and high_z-low_z>.14,"two articulated walking paws remain beneath torso "+gait)
  ck(floor_ok and max_pop<.085,"actual planted sole and continuous travel pose "+gait)
  frames(30)
  ck(room._motion.standing_weight()>.98 and absf(real_foot_floor()-actor.global_position.y)<.022 and absf(visual.position.y-stand_height)<.045,"stops standing, not seated "+gait)
 # Seated is still explicitly selectable after travel. Moving from it rises,
 # stopping restores it gradually without changing the saved selection.
 room.set_character_idle("seated");frames(45)
 ck(room._motion.standing_weight()<.02 and visual.position.y<.035,"selectable seated after route")
 var from:Vector3=actor.position
 ck(room.set_character_target(Vector3(.77,0,-1.54 if from.z>0 else 1.55)),"explicit seated can rise to walk")
 frames(45)
 ck(room._motion.standing_weight()>.9 and minf(parts.Foot_L.position.y,parts.Foot_R.position.y)<seated_foot_y-.16,"moving from seated adopts actual standing gait")
 frames(440)
 ck(room.get_character_performance().idle=="seated" and room._motion.standing_weight()<.03,"explicit seated restores when travel ends")
 room.set_character_idle("upright");frames(35)
 room.set_reduced_motion(true);frames(15)
 ck(room._motion.standing_weight()>.99 and visual.position.y>.075 and absf(real_foot_floor()-actor.global_position.y)<.02,"reduced motion retains static standing silhouette")
 ck(visual.rotation==Vector3.ZERO and visual.scale==Vector3.ONE,"reduced standing has no animated sway or squash")
 room.set_reduced_motion(false);frames(20)
 var jump_start:=actor.position
 var grounded_height:=visual.position.y
 ck(room.request_jump(),"direct jump initiated")
 var peak:=0.0
 for i in 75:
  frames(1);peak=maxf(peak,visual.position.y)
 ck(peak-grounded_height>.24 and absf(visual.position.y-grounded_height)<.035 and actor.position==jump_start,"standing jump retains deliberate aerial arc, then planted floor")
 var exact:=true
 for m in originals:exact=exact and is_instance_valid(m) and m.mesh==mesh_ids[m]
 ck(exact and actor.find_children("*","MeshInstance3D",true,false).size()==119,"all original geometry resources survive every animation")
 room.free()
 print("QA22_MOTION_RESULT checks=",checks," failed=",failed)
 quit(1 if failed else 0)
