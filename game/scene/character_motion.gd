extends RefCounted
## Single additive animation owner for the original seated plush rig. Room
## supplies its deterministic legacy gait, blink, pet and cozy animation first.
## No imported geometry, materials, authored clips or original rig topology edited.
## Moves the Collector models know too are read from their table and bent onto
## her own round arms, so both Melodys always know the same things.
const Moves := preload("res://scene/atelier_moves.gd")
const Props := preload("res://scene/atelier_props.gd")
const UNIT := 3.165 # her sculpt is this much larger than the room shows it
const DEFAULT_IDLE := "upright"
const DEFAULT_MOOD := "neutral"
const DEFAULT_LOCOMOTION := "walk"
const IDLES := [
 ["upright","Stand tall (default)","Stands on her planted original paws, ears lifted.",4.8],
 ["seated","Gentle seated","The original sleepy seated breathing and blink.",6.0],
 ["sleepy","Drowsy","Dips, half-closes her eyes and slowly lifts her head.",7.0],
 ["ear_twitch","Listening ears","Alternating little ear flicks and head responses.",4.6],
 ["look_around","Look around","Explores left, up, then right without leaving the spot.",6.4],
 ["paw_groom","Paw grooming","Grooms first one soft mitten and then the other.",5.2],
 ["shy","Shy sit","A small sideways glance, warm cheeks and tucked paws.",5.6],
 ["daydream","Daydream","Looks up into an imaginary cloud, swaying softly.",7.2],
 ["toe_tap","Toe tapping","A slow, alternating little seated foot rhythm.",3.4],
 ["tummy_breathe","Soft tummy breaths","Gentle longer breaths with subtle torso expansion.",5.8],
 ["cuddle","Berry snuggle","Holds the berry closer in a repeated, relaxed cuddle.",5.1],
 ["listening","Attentive","Tilts the head and raises one inquisitive ear at a time.",5.0]
]
const EMOTES := [
 ["wave","Hello wave","Raises one mitten and waves three little times.",2.7],
 ["cheer","Little hooray","Two joyful bounces, raised paws and fluttering ears.",2.7],
 ["twirl","Happy twirl","Turns once with a skirt-safe soft bounce.",3.0],
 ["giggle","Giggle","Closes eyes in a repeated little shoulder laugh.",2.6],
 ["bow","Thank-you bow","Leans politely forward, then looks up.",2.4],
 ["curtsy","Little curtsy","A seated side dip and delicate mitten gesture.",2.9],
 ["heart_hands","Heart paws","Brings the mittens together in a warm heart gesture.",3.0],
 ["shy_blush","Hide a blush","A tiny embarrassed peep from behind one mitten.",3.3],
 ["surprised","Oh!","A tiny recoil, wide eyes and lifted ears.",1.9],
 ["pout","Pout","A lowered gaze and tucked mitten pout.",3.0],
 ["sniffle","Sniffle","Tucks one mitten near her cheek and quivers.",3.0],
 ["sleepy_yawn","Big yawn","A sleepy stretch with a soft, closed-eyed yawn.",3.6],
 ["ear_shake","Ear fluff","A brisk ear and head shake that settles slowly.",2.1],
 ["curious","What's that?","Leans toward one side, searching with the ears.",2.8],
 ["stretch","Morning stretch","Stretches both paws and extends the toes.",3.5],
 ["hop","Bunny hop","One anticipatory squash, little hop and landing.",1.85],
 ["skip","Skipping in place","Three alternating buoyant little steps.",3.4],
 ["clap","Tiny applause","Three gentle taps of the actual mittens.",2.6],
 ["sip_tea","Sip of tea","Lifts a tiny handmade flower cup for two sips.",4.3],
 ["berry_bite","Berry nibble","Raises the original strawberry for a happy nibble.",3.6],
 ["hug_teddy","Hug a teddy","Cuddles a little stitched toy bear in her right mitten.",4.0],
 ["read_letter","Read a letter","Holds a little love note and looks down to read.",4.1],
 ["blow_kiss","Send a kiss","Brings a mitten to her face, then sends the kiss.",2.8],
 ["play_ball","Play with ball","Balances and lifts a tiny pastel toy ball.",3.7]
]
const MOODS := [
 ["neutral","My usual self","Original expression, no extra pose.",0.0],
 ["happy","Happy","Bright eyes, a little smile and lifted ears.",0.0],
 ["sad","Blue","Lowered gaze and softer ears, not a wellbeing meter.",0.0],
 ["excited","Excited","Wide eyes, perky ears, paws ready.",0.0],
 ["curious","Curious","An attentive tilt and two different listening ears.",0.0],
 ["shy","Shy","A sideways peek and tucked mitten.",0.0],
 ["sleepy","Sleepy","Drowsy eyes, relaxed ears and a gentle dip.",0.0],
 ["grumpy","Grumpy","A small narrowed gaze and little turned-away pout.",0.0],
 ["calm","Calm","Relaxed eyes, shoulders and ears.",0.0]
]
const LOCOMOTIONS := [
 ["walk","Soft walk","The original distance-driven plush gait.",0.0],
 ["run","Little run","Quick forward tilt, lively ears and a longer stride.",0.0],
 ["sneak","Quiet steps","A careful low, small-footed tiptoe gait.",0.0],
 ["skip","Happy skips","Alternating side sway and springy high steps.",0.0]
]
const SITTING := ["seated","sleepy","ear_twitch","look_around","paw_groom","shy","daydream","toe_tap","tummy_breathe","cuddle","listening","seat_sit","seat_kick","seat_sit_floor","seat_tea","seat_chat","seat_bath","seat_bath_balls","seat_ride","seat_swing"]
const BLEND_SECONDS := 0.18
var _model:Node3D
var _visual:Node3D
var _parts:Dictionary={}
var _extra_rest:Dictionary={}
var _support_feet:Array[MeshInstance3D]=[]
var _active_prop:Node3D
var _sparks:Array[Node3D]=[]
var _prop_id:=""
var _tips:Dictionary={}
var _fx:=Moves.new()
var _current:Dictionary={}
var _last_key:=""
var _blend_remaining:=0.0
var _blend_from:Dictionary={}

static func _options(rows:Array)->Array[Dictionary]:
 var result:Array[Dictionary]=[]
 for r in rows:
  result.append({"id":r[0],"label":r[1],"name":r[1],"description":r[2],"duration":r[3]})
 return result

static func get_idle_options()->Array[Dictionary]:return _options(_with(IDLES,Moves.IDLES))
static func get_emote_options()->Array[Dictionary]:return _options(_with(EMOTES,Moves.EMOTES))
static func _with(own:Array,table:Dictionary)->Array:
 return own+table.keys().filter(func(id):return not _has(own,id)).map(func(id):return [id]+table[id].slice(0,3))
## The name of the shared clip behind an emote, idle or seat; empty if it is only hers.
static func _clip(id:String)->String:
 return id if Moves.EMOTES.has(id) else ("idle_"+id if not _has(IDLES,id) and not Moves.row("idle_"+id).is_empty() else "")
static func get_mood_options()->Array[Dictionary]:return _options(MOODS)
static func get_locomotion_options()->Array[Dictionary]:return _options(LOCOMOTIONS)
static func _has(rows:Array,id:Variant)->bool:
 if typeof(id)!=TYPE_STRING:return false
 for r in rows:
  if r[0]==id:return true
 return false
static func is_valid_idle(id:Variant)->bool:return _has(IDLES,id) or id is String and Moves.IDLES.has(id)
static func is_valid_emote(id:Variant)->bool:return _has(EMOTES,id) or id is String and Moves.EMOTES.has(id)
static func is_valid_mood(id:Variant)->bool:return _has(MOODS,id)
static func is_valid_locomotion(id:Variant)->bool:return _has(LOCOMOTIONS,id)
static func duration(id:String)->float:
 if Moves.EMOTES.has(id):return Moves.EMOTES[id][2]
 for r in EMOTES:
  if r[0]==id:return r[3]
 return 0.0
static func idle_duration(id:String)->float:
 for r in IDLES:
  if r[0]==id:return r[3]
 return IDLES[0][3]
func initialize(model:Node3D,visual:Node3D)->void:
 _model=model;_visual=visual
 _parts={};_extra_rest={};_support_feet=[]
 for foot_name in ["Left_seated_foot","Right_seated_foot"]:
  var foot:=model.find_child(foot_name,true,false) as MeshInstance3D
  if foot!=null:_support_feet.append(foot)
 for n in ["Head","Ear_L","Ear_R","Arm_L","Arm_R","Foot_L","Foot_R","Buttercup_Bow","Eye_L","Eye_R","Body","Strawberry","Blush_L","Blush_R","Embroidered_Smile"]:
  var part:=model.find_child(n,true,false) as Node3D
  if part==null:continue
  _parts[n]=part
  if n in ["Body","Strawberry","Blush_L","Blush_R","Embroidered_Smile"]:_extra_rest[n]=part.transform
 for s in ["L","R"]:
  # Her arm is one soft piece: the paw is its front end, seen from the shoulder.
  var arm:=_parts.get("Arm_"+s) as Node3D
  if arm==null:continue
  var seen:=_seen(arm)
  var box:=AABB(seen.origin,Vector3.ZERO)
  for m:MeshInstance3D in [arm]+arm.find_children("*","MeshInstance3D",true,false) if arm is MeshInstance3D else arm.find_children("*","MeshInstance3D",true,false):box=box.merge(_seen(m)*m.get_aabb())
  _tips[s]=seen.affine_inverse()*Vector3(box.get_center().x,box.get_center().y,box.end.z-.04)
 _current={};_blend_from={};_last_key="";_blend_remaining=0.0
## Where a part stands inside her, in the tree or not.
func _seen(node:Node3D)->Transform3D:
 var out:=node.transform
 var up:=node.get_parent()
 while up is Node3D and up!=_visual:
  out=up.transform*out;up=up.get_parent()
 return out
func reset_extras()->void:
 # Legacy resets Head, eyes, ears, arms, bow, feet itself every tick. Body,
 # strawberry and face decoration are our additional reset responsibilities.
 for name in _extra_rest:
  var part:Node3D=_parts.get(name)
  if is_instance_valid(part):part.transform=_extra_rest[name]
func clear()->void:
 reset_extras()
 _current={};_blend_from={};_last_key="";_blend_remaining=0.0
 _remove_prop()
func _remove_prop()->void:
 if is_instance_valid(_active_prop):_active_prop.free()
 for spark in _sparks:spark.free()
 _sparks.clear()
 _active_prop=null;_prop_id=""

# Pose is a sparse dictionary with typed Vector3 offsets, additive Euler
# radians, unitless multiplicative scale deltas, and per-eye closure.
# Sparse defaults are exact zero, so the legacy seated/neutral/walk is unchanged.
static func _add(p:Dictionary,k:String,v:Variant)->void:
 p[k]=p.get(k,0.0 if typeof(v)==TYPE_FLOAT else Vector3.ZERO)+v
static func _r(p:Dictionary,k:String,rx:float=0.0,ry:float=0.0,rz:float=0.0)->void:_add(p,k+"R",Vector3(rx,ry,rz))
static func _t(p:Dictionary,k:String,x:float=0.0,y:float=0.0,z:float=0.0)->void:_add(p,k+"T",Vector3(x,y,z))
static func _s(p:Dictionary,k:String,x:float=0.0,y:float=0.0,z:float=0.0)->void:_add(p,k+"S",Vector3(x,y,z))
static func _eyes(p:Dictionary,l:float,r:float)->void:
 _add(p,"EL",l);_add(p,"ER",r)
static func _paws(p:Dictionary,raise:float,spread:float=0.0)->void:
 _r(p,"Arm_L",-raise,spread,-spread*.5);_r(p,"Arm_R",-raise,-spread,spread*.5)
static func _ears(p:Dictionary,l:float,r:float,back:float=0.0)->void:
 _r(p,"Ear_L",back,0,l);_r(p,"Ear_R",back,0,r)
static func _lean(p:Dictionary,v:float)->void:_r(p,"V",v,0,0)
static func _breath(p:Dictionary,t:float)->void:_s(p,"Body",-.018*t,.029*t,.018*t)
static func _smile(p:Dictionary,amount:float)->void:_s(p,"Embroidered_Smile",.08*amount,.36*amount,0.0)
static func _blush(p:Dictionary,amount:float)->void:
 _s(p,"Blush_L",.12*amount,.09*amount,.0);_s(p,"Blush_R",.12*amount,.09*amount,.0)
static func _merge(p:Dictionary,q:Dictionary,w:float=1.0)->void:
 if w==0.0:return
 for k in q:
  if k in ["pL","pR"]:p[k]=q[k] # a place to reach for, not a push
  elif k in ["wL","wR"]:p[k]=maxf(p.get(k,0.0),q[k]*w)
  else:_add(p,k,q[k]*w)
static func _pulse(x:float,center:float,width:float)->float:
 return 0.5+0.5*cos(PI*clampf(absf(x-center)/width,0.0,1.0))
static func _env(x:float,in_time:float=.18,out_time:float=.20)->float:
 return smoothstep(0.0,in_time,x)*(1.0-smoothstep(1.0-out_time,1.0,x))
static func stride_length(mode:String)->float:
 # Real world distance for a complete left/right foot cycle.
 return {"walk":.44,"run":.56,"sneak":.32,"skip":.50}.get(mode,.44)

static func sample_stance()->Dictionary:
 var p:Dictionary={}
 # Original unit-sphere feet under the plush hips. Sole support correction
 # accounts for the fitted model's actual scale, tilt and footprint.
 _t(p,"V",0,.13,0)
 _t(p,"Foot_L",.045,-.43,-.255);_t(p,"Foot_R",-.045,-.43,-.255)
 _r(p,"Foot_L",.66,0,-.03);_r(p,"Foot_R",.66,0,.03)
 _add(p,"stance",1.0)
 return p

func standing_weight()->float:return float(_current.get("stance",0.0))

## A shared clip, in the words of this rig.
static func sample_clip(clip:String,time:float)->Dictionary:
 var p:Dictionary={}
 var q:=Moves.pose(clip,time)
 # This original plush has an inset face and much lower shoulders than the
 # Collector rigs: frame her lower cheeks, leaving each eye and smile clear.
 if clip=="idle_seat_pose_bigheart":
  q["L"]=Vector3(.22,.175,.20)
  q["R"]=q["L"]
 var rad:=PI/180.0
 var b:Vector3=q.get("b",Vector3.ZERO);var s:Vector3=q.get("s",Vector3.ZERO)
 _r(p,"V",b.x*rad,b.y*rad,b.z*rad)
 _t(p,"V",s.x,s.y+q.air,s.z);_add(p,"air",float(q.air))
 var late:=Moves.pose(clip,time-.05);var h:Vector3=late.get("h",q.get("h",Vector3.ZERO))
 _r(p,"Head",h.x*rad,h.y*rad,h.z*rad)
 late=Moves.pose(clip,time-.11) # the ears follow the head
 var e:Vector3=late.get("e",Vector3.ZERO)
 var l:Vector3=(e+late.get("eL",Vector3.ZERO))*rad;var r:Vector3=(e+late.get("eR",Vector3.ZERO))*rad
 _r(p,"Ear_L",l.x,l.y,l.z);_r(p,"Ear_R",r.x,r.y,-r.z)
 var shut:float=q.get("eyes",0.0)
 if shut<0.0:shut*=.35
 _eyes(p,maxf(shut,q.get("kL",0.0)),maxf(shut,q.get("kR",0.0)))
 _smile(p,q.get("m",0.0));_blush(p,maxf(0.0,q.get("m",0.0))*.5)
 for side in ["L","R"]:
  if q.has("f"+side):
   var f:Vector3=q["f"+side]*UNIT
   _t(p,"Foot_"+side,-f.x if side=="L" else f.x,f.y,f.z);_r(p,"Foot_"+side,f.y*.5)
  if q.has(side):
   p["p"+side]=q[side];p["w"+side]=clampf(q.get("w"+side,1.0),0.0,1.0)
 return p

static func sample_idle(id:String,time:float)->Dictionary:
 if not _clip(id).is_empty():return sample_clip(_clip(id),time)
 var p:Dictionary={}
 if not is_valid_idle(id) or not is_finite(time):return p
 var a:=TAU*fposmod(time,idle_duration(id))/idle_duration(id)
 var s:=sin(a);var c:=cos(a)
 var slow:=(1.0-c)*.5
 match id:
  "upright":
   # Expression and breathing only. Standing itself remains independent of
   # this idle loop when the player begins to walk or presses an emote.
   _s(p,"V",-.008,.015+.004*s,-.008)
   _r(p,"Head",-.055+.019*s,.028*s,.018*c)
   _ears(p,.095+.036*s,-.08-.035*s,-.08)
   _paws(p,-.055,.035)
  "sleepy":
   _r(p,"V",.044+.025*s,0,.028*c);_r(p,"Head",.16+.14*slow,.03*c,.07*s)
   _ears(p,-.07,.027,.10+.06*slow);_eyes(p,.45+.47*slow,.49+.43*slow)
   _breath(p,s)
  "ear_twitch":
   var l:=pow(maxf(0.0,sin(a*2.0)),8.0)
   var r:=pow(maxf(0.0,sin(a*2.0-1.9)),8.0)
   _ears(p,.31*l,-.27*r,-.10*(l+r));_r(p,"Head",-.026*(l+r),.072*(l-r),.085*(r-l))
  "look_around":
   _r(p,"Head",-.08*sin(a+.5),.29*s,.055*sin(a-.3))
   _ears(p,.035+.095*maxf(s,0),-.035-.09*maxf(-s,0),-.035*slow)
  "paw_groom":
   var l:=pow(maxf(0,s),2.0);var r:=pow(maxf(0,-s),2.0)
   _r(p,"Arm_L",-.59*l,.15*l,-.14*l)
   _r(p,"Arm_R",-.59*r,-.15*r,.14*r)
   _r(p,"Head",.095*(l+r),.08*(l-r),.085*(l-r));_eyes(p,.25*l,.25*r)
  "shy":
   _r(p,"Head",.08,.18+.04*s,-.14+.021*c);_r(p,"V",.025,0,-.045)
   _r(p,"Arm_L",-.17,.13,.05);_r(p,"Arm_R",-.05,-.11,-.04)
   _ears(p,-.08,.14,.035);_eyes(p,.17+.05*s,.10);_blush(p,.65)
  "daydream":
   _r(p,"Head",-.18-.035*s,.17*s,.13*cos(a+.2));_r(p,"V",-.02,0,.038*s)
   _ears(p,.055*s,-.085*s,-.06);_eyes(p,.12*slow,.12*slow)
  "toe_tap":
   var l:=maxf(s,0.0);var r:=maxf(-s,0.0)
   _r(p,"Foot_L",-.21*l);_r(p,"Foot_R",-.21*r)
   _t(p,"Foot_L",0,.10*l,.05*l);_t(p,"Foot_R",0,.10*r,.05*r)
   _r(p,"Head",.025*sin(a*2),0,.055*s);_ears(p,.035*s,.035*s)
  "tummy_breathe":
   _breath(p,.6+.85*s);_r(p,"Head",-.028*s,0,.021*c)
   _s(p,"V",.008*s,.012*s,.008*s);_paws(p,.03*s)
  "cuddle":
   var f:=.35+.57*slow
   _r(p,"Head",.095*f,0,.07*s);_paws(p,.07*f,.19*f)
   _t(p,"Strawberry",0,.03*f,-.08*f);_eyes(p,.44*f,.44*f)
  "listening":
   _r(p,"Head",-.045-.035*cos(a*2),-.08*s,.17*s)
   _ears(p,.10+.14*maxf(s,0),-.09-.13*maxf(-s,0),-.08)
   _eyes(p,-.035,-.035)
 return p

static func sample_mood(id:String)->Dictionary:
 var p:Dictionary={}
 match id:
  "happy":_eyes(p,-.08,-.08);_smile(p,.45);_r(p,"Head",-.035,0,.031);_ears(p,.085,-.075,-.04)
  "sad":_eyes(p,.31,.33);_smile(p,-.72);_r(p,"Head",.16,0,-.025);_ears(p,-.07,.06,.10);_paws(p,.025,.09)
  "excited":_eyes(p,-.17,-.17);_smile(p,.72);_r(p,"Head",-.083,0,0);_ears(p,.13,-.115,-.13);_paws(p,.06,-.06)
  "curious":_eyes(p,-.10,.02);_r(p,"Head",-.025,-.075,.15);_ears(p,.18,-.05,-.05)
  "shy":_eyes(p,.18,.10);_r(p,"Head",.07,.12,-.07);_blush(p,.65);_paws(p,.045,.14)
  "sleepy":_eyes(p,.55,.58);_r(p,"Head",.085,0,.04);_ears(p,-.04,.035,.125)
  "grumpy":_eyes(p,.45,.42);_r(p,"Eye_L",0,0,-.13);_r(p,"Eye_R",0,0,.13);_r(p,"Head",.08,-.15,.035);_paws(p,.04,.17);_smile(p,-.65)
  "calm":_eyes(p,.17,.17);_smile(p,.10);_ears(p,-.04,.035,.03);_r(p,"Head",.025,0,.02)
 return p

static func sample_emote(id:String,progress:float)->Dictionary:
 var p:Dictionary={}
 if not is_valid_emote(id) or not is_finite(progress):return p
 var t:=clampf(progress,0,1)
 if Moves.EMOTES.has(id):return sample_clip(id,t*duration(id))
 var a:=TAU*t
 match id:
  "wave":
   var wave:=sin(3.0*a)
   _t(p,"Arm_L",-.075,.035,.17);_r(p,"Arm_L",-.42,-.88+wave*.21,.19+wave*.21)
   _r(p,"Head",-.045,.10,.075);_ears(p,.04*wave,-.02,-.05)
   _smile(p,.28)
  "bow":
   _r(p,"V",.14,0,0);_r(p,"Head",.18,0,0)
   _s(p,"V",.015,-.037,.015);_ears(p,-.06,.05,.18);_eyes(p,.65,.65);_paws(p,.06,.12)
  "skip":
   var phase:=a*3.0;var j:=pow(absf(sin(phase)),1.4)
   _t(p,"V",0,.13*j,0);_r(p,"V",-.035,0,.095*sin(phase))
   _t(p,"Foot_L",0,.13*maxf(sin(phase),0),.035*sin(phase));_t(p,"Foot_R",0,.13*maxf(-sin(phase),0),-.035*sin(phase))
   _r(p,"Head",-.07,0,.055*sin(phase+.3));_ears(p,.13*sin(phase-.5),.13*sin(phase-.7),-.08)
   _paws(p,.30,-.10)
 if id=="skip":_add(p,"air",maxf(0.0,(p.get("VT",Vector3.ZERO) as Vector3).y))
 var out:Dictionary={};_merge(out,p,_env(t))
 return out

static func _foot_cycle(phase:float,duty:float,amplitude:float,height:float)->Vector3:
 # x is foot-local fore/aft position, y is nonnegative swing clearance,
 # z is sole pitch. While planted, z is LINEAR in distance phase, cancelling
 # forward actor travel to first order on straight routes. Swing returns it.
 if phase<duty:
  var u:=phase/duty
  return Vector3(amplitude*(1.0-2.0*u),0.0,.07*cos(PI*u))
 var u:float=(phase-duty)/(1.0-duty)
 return Vector3(lerpf(-amplitude,amplitude,smoothstep(0.0,1.0,u)),height*pow(sin(PI*u),1.35),-.18*sin(PI*u))

static func sample_locomotion(mode:String,stride:float,lean:float,world_to_model:float=3.165)->Dictionary:
 var p:Dictionary={}
 if not is_valid_locomotion(mode):return p
 var power:=clampf(lean,0.0,1.0)
 var scale:=clampf(world_to_model,2.0,6.0)
 var duty:float={"walk":.58,"run":.52,"sneak":.67,"skip":.52}[mode]
 var height:float={"walk":.040,"run":.065,"sneak":.028,"skip":.065}[mode]
 var length:=stride_length(mode)
 var amplitude:=length*duty*.5*scale
 var sin_step:=sin(stride)
 var pulse:=pow(absf(sin_step),1.4)
 for i in 2:
  var foot_name:="Foot_L" if i==0 else "Foot_R"
  var phase:=fposmod(stride/TAU+i*.5,1.0)
  var step:=_foot_cycle(phase,duty,amplitude,height*scale)
  _t(p,foot_name,0,step.y,step.x)
  _r(p,foot_name,step.z)
 # Distinct locomotion body motion; the planted sole solver below owns the
 # support height. Keep the head and berry within original plush proportions.
 match mode:
  "walk":
   _r(p,"V",.018,0,.026*sin_step)
   _r(p,"Head",-.028,0,.028*sin_step)
   _ears(p,.055*sin(stride-.62),.048*sin(stride-.86),-.025)
  "run":
   _r(p,"V",.09,0,.043*sin_step)
   _r(p,"Head",-.075,0,.04*sin_step)
   _ears(p,.095*sin(stride-.7),.085*sin(stride-.96),-.11+.055*pulse)
   _r(p,"Arm_L",-.10*maxf(-sin_step,0.0));_r(p,"Arm_R",-.10*maxf(sin_step,0.0))
  "sneak":
   _s(p,"V",.022,-.04,.024)
   _r(p,"Head",.105,0,.02*sin_step);_r(p,"V",.07,0,-.016*sin_step)
   _ears(p,-.04,.035,.08);_eyes(p,.09,.09)
  "skip":
   _t(p,"V",0,.018*pulse,0);_add(p,"air",.018*pulse)
   _r(p,"V",-.020,0,.075*sin_step)
   _r(p,"Head",-.055,0,.05*sin_step)
   _ears(p,.12*sin(stride-.48),.12*sin(stride-.68),-.08)
   _r(p,"Arm_L",-.19*maxf(sin_step,0.0),.10);_r(p,"Arm_R",-.19*maxf(-sin_step,0.0),-.10)
 var result:Dictionary={};_merge(result,p,power);return result

static func sample_jump(progress:float)->Dictionary:
 var p:Dictionary={}
 if progress<0 or progress>1:return p
 var arc:=sin(PI*progress)
 _t(p,"V",0,.30*arc,0);_add(p,"air",.30*arc);_s(p,"V",-.02*arc,.045*arc,-.02*arc)
 _r(p,"Foot_L",-.16*arc);_r(p,"Foot_R",-.16*arc)
 _paws(p,.24*arc,-.06*arc);_ears(p,.085*arc,-.085*arc,-.15*arc)
 _r(p,"Head",-.10*arc)
 return p

static func _interpolate(a:Dictionary,b:Dictionary,k:float)->Dictionary:
 var out:Dictionary={};var keys:=a.keys()
 for key in b:
  if not keys.has(key):keys.append(key)
 for key in keys:
  var example:Variant=b.get(key,a.get(key))
  if key in ["pL","pR"]:out[key]=(a.get(key,example) as Vector3).lerp(b.get(key,example),k)
  elif typeof(example)==TYPE_VECTOR3:
   var left:Vector3=a.get(key,Vector3.ZERO);var right:Vector3=b.get(key,Vector3.ZERO)
   var v:=left.lerp(right,k)
   if key=="VR":v.y=lerp_angle(left.y,right.y,k)
   out[key]=v
  else:
   out[key]=lerpf(float(a.get(key,0.0)),float(b.get(key,0.0)),k)
 return out

func apply(idle_id:String,idle_time:float,emote_id:String,emote_progress:float,weight:float,dt:float,reduced:bool,locomotion:String="",stride:float=0.0,lean:float=0.0,jump:float=-1.0,mood:String="neutral",release_weight:float=1.0)->void:
 if not is_instance_valid(_model) or not is_instance_valid(_visual):return
 var idle_weight:=clampf(weight,0.0,1.0)
 var gait_weight:=clampf(lean,0.0,1.0)
 var release:=clampf(release_weight,0.0,1.0)
 var target:Dictionary={}
 var active:=is_valid_emote(emote_id)
 var emote_blend:=_env(clampf(emote_progress,0,1))*release if active else 0.0
 var subdued:=sample_mood(mood)
 # Standing is posture, not optional idle flair. Every actual gait transitions
 # to the same stance. Default standing stays fully planted through locomotion,
 # stationary emotes, and reduced-motion changes. Intentional seated/rest
 # selections remain selectable whenever grounded and not traveling.
 var stand:=gait_weight if idle_id in SITTING or Moves.Poses.sits(idle_id.trim_prefix("seat_")) else 1.0
 if jump>=0.0:stand=maxf(stand,sin(PI*clampf(jump,0.0,1.0)))
 if reduced:
  if stand>0.0:_merge(target,sample_stance(),stand)
  # The player still chooses a shape for her photo. Hold it at frame zero;
  # reduced motion suppresses the sway and sparkles, not the pose or prop.
  var studio_clip:=_clip(idle_id) if idle_id.begins_with("seat_pose_") and not active else ""
  if not studio_clip.is_empty():_merge(target,sample_clip(studio_clip,0.))
  target["EL"]=maxf(float(target.get("EL",0.0)),float(subdued.get("EL",0.0)))
  target["ER"]=maxf(float(target.get("ER",0.0)),float(subdued.get("ER",0.0)))
  if active:
   var cue:=sample_emote(emote_id,.5)
   target["EL"]=maxf(target.EL,cue.get("EL",0.0)*release)
   target["ER"]=maxf(target.ER,cue.get("ER",0.0)*release)
  _current=target
  _blend_from={};_blend_remaining=0.0;_last_key=""
  _apply_pose(_current)
  if stand>.025:_plant_feet(maxf(0.0,float(target.get("air",0.0))))
  if studio_clip.is_empty():_remove_prop()
  else:
   for side in ["L","R"]:
    if target.has("p"+side):_aim(side,target["p"+side],target.get("w"+side,1.0))
   _stage(studio_clip,0.,1.,true)
  return
 _merge(target,sample_stance(),stand)
 var expression_weight:=idle_weight*(1.0-emote_blend)
 if idle_id in SITTING or Moves.Poses.sits(idle_id.trim_prefix("seat_")):expression_weight*=1.0-stand
 _merge(target,sample_idle(idle_id,idle_time),expression_weight)
 _merge(target,subdued,1.0-.92*emote_blend)
 var local_scale:=1.0/maxf(.05,absf(_model.scale.x))
 _merge(target,sample_locomotion(locomotion,stride,gait_weight,local_scale),1.0-emote_blend)
 if jump>=0.0:_merge(target,sample_jump(jump))
 if active:
  var acted:=sample_emote(emote_id,emote_progress)
  if acted.has("VR") and release<.999:
   var turn:Vector3=acted.VR;turn.y=wrapf(turn.y,-PI,PI);acted.VR=turn
  _merge(target,acted,release)
 var key:=idle_id+"|"+mood+"|"+locomotion+"|"+(emote_id if active else "")
 if _last_key.is_empty():
  # First display/reopened room is already standing, no seated flash.
  _last_key=key;_current=target;_blend_from={};_blend_remaining=0.0
 elif _last_key!=key:
  _last_key=key;_blend_from=_current.duplicate();_blend_remaining=BLEND_SECONDS
 if _blend_remaining>0.0:
  _blend_remaining=maxf(0.0,_blend_remaining-clampf(dt,0.0,.12))
  _current=_interpolate(_blend_from,target,smoothstep(0,1,1.0-_blend_remaining/BLEND_SECONDS))
 else:_current=target
 _apply_pose(_current)
 if standing_weight()>.025:
  _plant_feet(maxf(0.0,float(_current.get("air",0.0))))
 for s in ["L","R"]:
  if _current.has("p"+s):_aim(s,_current["p"+s],_current.get("w"+s,0.0))
 var clip:=_clip(emote_id) if active else ("" if gait_weight>.1 else _clip(idle_id))
 _stage(clip,emote_progress*duration(emote_id) if active else idle_time,release if active else 1.0)

## Bends and slides one soft arm until its paw is where the move wants it.
func _aim(s:String,target:Vector3,weight:float)->void:
 var arm:=_parts.get("Arm_"+s) as Node3D
 if weight<=0.0 or not _tips.has(s) or not is_instance_valid(arm):return
 var body:=_seen(arm.get_parent())
 var d:=target-Vector3(.148,.17,0)
 # Her head is bigger and her shoulders lower: reach further up for the face.
 var goal:=body*arm.position+Vector3(d.x*(-1.3 if s=="L" else 1.3),d.y*1.6+minf(.28,maxf(0.0,target.y-.10)*1.6),d.z*1.25+.07)
 var from:Vector3=arm.transform*(_tips[s] as Vector3)-arm.position
 var to:=body.affine_inverse()*goal-arm.position
 var turn:=Basis(Quaternion.IDENTITY.slerp(Quaternion(from.normalized(),to.normalized()),weight))
 arm.basis=turn*arm.basis
 arm.position+=(to-turn*from).limit_length(.55)*weight

func _paw(s:String)->Vector3:
 var arm:Node3D=_parts["Arm_"+s]
 return _seen(arm)*(_tips[s] as Vector3)

## The thing a move brings out, its sparkles, and her berry tucked away meanwhile.
func _stage(clip:String,time:float,strength:float,still:=false)->void:
 var move:=Moves.row(clip)
 if move.is_empty() or _tips.size()<2:
  _remove_prop();return
 var options:Dictionary=move[4]
 var berry:=_parts.get("Strawberry") as Node3D
 var busy:=maxf(_current.get("wL",0.0),_current.get("wR",0.0))
 if is_instance_valid(berry):berry.scale*=maxf(.001,1.0-smoothstep(.05,.5,busy))
 if _prop_id!=clip:
  _remove_prop();_prop_id=clip
  if options.has("prop"):
   _active_prop=Props.build(options.prop);_active_prop.name="ActionProp";_active_prop.set_meta("qa22_emote_prop",clip)
   _visual.add_child(_active_prop)
  if options.has("fx"):
   for i in 7:
    _sparks.append(Props.sprite(options.fx[0],Color(options.fx[1]) if not options.fx[1].is_empty() else Color.from_hsv(i/7.,.45,.95),[.06,.085,.07][i%3]*(.5 if options.fx[0]=="b" else 1.)))
    _visual.add_child(_sparks[i])
  for part in [_active_prop]+_sparks:
   if part:
    for m in part.find_children("*","GeometryInstance3D",true,false):
     m.layers=2
     if part!=_active_prop:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # no smudges on her face
 var loops:=clip.begins_with("idle_")
 if _active_prop:
  var hand:String=options.hand
  var at:=(_paw("L")+_paw("R"))*.5+Vector3(0,.03,.07)
  if hand=="B":at=Vector3(-.08,.20,.30)
  elif hand!="2":at=_paw(hand)+Props.PLACE.get(options.prop,[Vector3(0,.02,.03),Vector3.ZERO])[0]
  _fx.fly(_active_prop,at,options,time,move[2],loops)
  _active_prop.scale*=maxf(.01,strength)*1.6
 for i in _sparks.size():
  _sparks[i].visible=not still
  if still:continue
  _fx.spark(_sparks[i],i,options.fx[2],time,move[2],loops)
  _sparks[i].position.x-=.08

func _apply_pose(p:Dictionary)->void:
 for key in p:
  if key in ["EL","ER","stance","air","pL","pR","wL","wR"]:continue
  var suffix:String=key.right(1);var name:String=key.left(key.length()-1)
  var node:Node3D=_visual if name=="V" else _parts.get(name)
  if not is_instance_valid(node):continue
  var v:Vector3=p[key]
  if not v.is_finite():continue
  match suffix:
   "R":
    if not is_zero_approx(v.x):node.rotate_object_local(Vector3.RIGHT,v.x)
    if not is_zero_approx(v.y):node.rotate_object_local(Vector3.UP,v.y)
    if not is_zero_approx(v.z):node.rotate_object_local(Vector3.BACK,v.z)
   "T":node.position+=v
   "S":node.scale*=Vector3(maxf(.2,1+v.x),maxf(.2,1+v.y),maxf(.2,1+v.z))
 _visual.position.y=maxf(0.0,_visual.position.y)
 for pair in [["Eye_L","EL"],["Eye_R","ER"]]:
  var eye:Node3D=_parts.get(pair[0])
  if is_instance_valid(eye):eye.scale.y*=clampf(1.0-float(p.get(pair[1],0.0)),.08,1.35)

func _plant_feet(airborne:float=0.0)->void:
 # The imported original feet are unit-sphere ellipsoidal meshes. World
 # support of each ellipse along gravity is the norm of its basis Y row,
 # which respects fitted model scale, nonuniform foot shape and rotation.
 # No posed-vertex traversal and no accumulated adjustments.
 if _support_feet.size()!=2 or not _visual.is_inside_tree():return
 var floor_y:=(_visual.get_parent() as Node3D).global_position.y
 var lowest:=INF
 for foot in _support_feet:
  if not is_instance_valid(foot):return
  var t:=foot.global_transform
  var b:=foot.mesh.get_aabb()
  var r:=b.size*.5
  var support:=Vector3(t.basis.x.y*r.x,t.basis.y.y*r.y,t.basis.z.y*r.z).length()
  lowest=minf(lowest,(t*b.get_center()).y-support)
 _visual.position.y=maxf(0.0,_visual.position.y+clampf(floor_y+airborne-lowest,-.25,.25))
