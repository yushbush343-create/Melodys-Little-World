extends RefCounted
## Single additive animation owner for the original seated plush rig. Room
## supplies its deterministic legacy gait, blink, pet and cozy animation first.
## No imported geometry, materials, authored clips or original rig topology edited.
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
const PROP_NAMES := {"sip_tea":"TeaCup","hug_teddy":"ToyTeddy","read_letter":"Letter","play_ball":"PastelBall"}
const BLEND_SECONDS := 0.18
const PI2 := TAU
const PALE := Color("#FFF0D9")
const ROSE := Color("#D899AC")
const GOLD := Color("#D5A662")
const LEAF := Color("#A4C4B3")
const BROWN := Color("#705661")
var _model:Node3D
var _visual:Node3D
var _parts:Dictionary={}
var _extra_rest:Dictionary={}
var _support_feet:Array[MeshInstance3D]=[]
var _active_prop:Node3D
var _prop_id:=""
var _current:Dictionary={}
var _last_key:=""
var _blend_remaining:=0.0
var _blend_from:Dictionary={}

static func _options(rows:Array)->Array[Dictionary]:
 var result:Array[Dictionary]=[]
 for r in rows:
  result.append({"id":r[0],"label":r[1],"name":r[1],"description":r[2],"duration":r[3]})
 return result

static func get_idle_options()->Array[Dictionary]:return _options(IDLES)
static func get_emote_options()->Array[Dictionary]:return _options(EMOTES)
static func get_mood_options()->Array[Dictionary]:return _options(MOODS)
static func get_locomotion_options()->Array[Dictionary]:return _options(LOCOMOTIONS)
static func _has(rows:Array,id:Variant)->bool:
 if typeof(id)!=TYPE_STRING:return false
 for r in rows:
  if r[0]==id:return true
 return false
# Saves may name an idle that only the standing Collector models offer.
static func is_valid_idle(id:Variant)->bool:return _has(IDLES,id) or preload("res://scene/atelier_moves.gd").IDLES.has(id)
static func is_valid_emote(id:Variant)->bool:return _has(EMOTES,id)
static func is_valid_mood(id:Variant)->bool:return _has(MOODS,id)
static func is_valid_locomotion(id:Variant)->bool:return _has(LOCOMOTIONS,id)
static func duration(id:String)->float:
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
 _current={};_blend_from={};_last_key="";_blend_remaining=0.0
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
 for k in q:_add(p,k,q[k]*w)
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

static func sample_idle(id:String,time:float)->Dictionary:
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
 var t:=clampf(progress,0,1);var e:=_env(t)
 var a:=TAU*t;var s:=sin(a)
 match id:
  "wave":
   var wave:=sin(3.0*a)
   _t(p,"Arm_L",-.075,.035,.17);_r(p,"Arm_L",-.42,-.88+wave*.21,.19+wave*.21)
   _r(p,"Head",-.045,.10,.075);_ears(p,.04*wave,-.02,-.05)
   _smile(p,.28)
  "cheer":
   var j:=pow(maxf(0.0,sin(2.0*a)),1.15)
   _t(p,"V",0,.12*j,0);_s(p,"V",.035*(1-j),.04*j,.035*(1-j));_paws(p,.42,-.43);_t(p,"Arm_L",-.035,0,.15);_t(p,"Arm_R",.035,0,.15)
   _ears(p,.15+.11*sin(2*a),-.13-.10*sin(2*a),-.13)
   _r(p,"Head",-.12,0,.04*s);_eyes(p,-.08,-.08)
  "twirl":
   # Turn is an unwrapped full revolution with easing, not shortest-arc
   # interpolation, so no snap at +/- PI. Final visual yaw is exactly 2PI.
   _r(p,"V",.025,TAU*smoothstep(0.0,1.0,t)/maxf(.000001,e),.058*s)
   _t(p,"V",0,.045*pow(sin(PI*t),2),0);_paws(p,.25,-.095)
   _ears(p,.13,-.11,-.10);_r(p,"Head",-.05,0,.07*s)
  "giggle":
   var l:=.5+.5*sin(a*4)
   _r(p,"Head",.10+.065*l,0,.07*s);_r(p,"V",.032*l,0,.025*sin(a*3))
   _s(p,"V",.014*l,-.018*l,.016*l);_eyes(p,.82+.1*l,.82+.1*l)
   _paws(p,.31,.16);_smile(p,.45)
  "bow":
   _r(p,"V",.14,0,0);_r(p,"Head",.18,0,0)
   _s(p,"V",.015,-.037,.015);_ears(p,-.06,.05,.18);_eyes(p,.65,.65);_paws(p,.06,.12)
  "curtsy":
   _r(p,"V",.08,0,-.135);_s(p,"V",.028,-.071,.029)
   _r(p,"Head",.10,.07,.075);_r(p,"Arm_R",-.28,-.18,.12)
   _t(p,"Foot_R",.08,.016,.07);_ears(p,.10,-.08,.035);_eyes(p,.43,.40)
  "heart_hands":
   _r(p,"Arm_L",-.30,.34,-.16);_r(p,"Arm_R",-.30,-.34,.16);_t(p,"Arm_L",0,0,.20);_t(p,"Arm_R",0,0,.20)
   _r(p,"Head",.045,0,.05*s);_eyes(p,.36,.36);_blush(p,1.0)
   _t(p,"Strawberry",0,-.09,-.08)
  "shy_blush":
   _r(p,"Arm_R",-.44,-.43,.055);_t(p,"Arm_R",0,0,.22);_r(p,"Head",.145,-.16,.105)
   _eyes(p,.42+.32*maxf(s,0),.70);_ears(p,-.12,.03,.12);_blush(p,1.65)
  "surprised":
   var kick:=_pulse(t,.30,.28)
   _r(p,"Head",-.20*kick,0,-.065*s);_lean(p,-.075*kick)
   _t(p,"V",0,.027*kick,0);_ears(p,.185,-.19,-.145)
   _eyes(p,-.42*kick,-.42*kick);_paws(p,.22,-.07);_smile(p,-.60)
  "pout":
   _r(p,"Head",.18,.18,-.065);_r(p,"V",.045,0,-.03)
   _eyes(p,.45,.40);_smile(p,-.80);_ears(p,-.09,.055,.08)
   _paws(p,.04,.16)
  "sniffle":
   _r(p,"Arm_L",-.42,.36,-.02);_t(p,"Arm_L",0,0,.22);_r(p,"Head",.12+.05*sin(a*3),.07,.07)
   _eyes(p,.6,.43);_smile(p,-.78);_ears(p,-.10,.08,.065)
   _s(p,"V",.009*sin(a*4),-.011*sin(a*4),.009*sin(a*4))
  "sleepy_yawn":
   var stretch:=_pulse(t,.38,.34);var yawn:=_pulse(t,.61,.27)
   _r(p,"Head",-.17*stretch+.10*yawn,0,-.055);_ears(p,.12*stretch,-.11*stretch,.15*yawn)
   _paws(p,.69*stretch,.025);_eyes(p,.89*yawn+.08,.88*yawn+.08)
   _s(p,"Embroidered_Smile",-.24*yawn,.52*yawn,0)
   _s(p,"V",-.018*stretch,.045*stretch,.0)
  "ear_shake":
   var j:=sin(a*3.2)
   _r(p,"Head",.025,.15*j,.08*sin(a*3.2-.28))
   _r(p,"Ear_L",.17*sin(a*3.2-.62),0,.22*j)
   _r(p,"Ear_R",.15*sin(a*3.2-1.1),0,.20*sin(a*3.2-.4))
   _r(p,"Buttercup_Bow",0,0,-.08*sin(a*3.2-.6))
  "curious":
   _r(p,"Head",-.055+.08*sin(2*a),-.24*sin(a*.85),.18)
   _r(p,"V",.035,0,.05);_ears(p,.18+.04*s,-.05,-.08)
   _eyes(p,-.05,.02);_r(p,"Arm_L",-.18)
  "stretch":
   _paws(p,.45,-.59);_t(p,"Arm_L",-.04,.04,.16);_t(p,"Arm_R",.04,.04,.16);_r(p,"Head",-.13,0,-.028)
   _s(p,"V",-.027,.048,-.019);_ears(p,.165,-.17,-.08)
   _t(p,"Foot_L",-.085,.0,.15);_t(p,"Foot_R",.085,.0,.15);_eyes(p,.40,.40)
  "hop":
   var prep:=_pulse(t,.16,.15);var spring:=sin(PI*clampf((t-.25)/.48,0,1));var land:=_pulse(t,.78,.13)
   _t(p,"V",0,.22*spring,0);_s(p,"V",.044*(prep+land),-.09*(prep+land)+.055*spring,.04*(prep+land))
   _r(p,"Head",.08*prep-.075*spring,0,0);_ears(p,.09*spring,-.09*spring,.2*(prep+land)-.15*spring)
   _paws(p,.38*spring);_r(p,"Foot_L",-.18*spring);_r(p,"Foot_R",-.18*spring)
  "skip":
   var phase:=a*3.0;var j:=pow(absf(sin(phase)),1.4)
   _t(p,"V",0,.13*j,0);_r(p,"V",-.035,0,.095*sin(phase))
   _t(p,"Foot_L",0,.13*maxf(sin(phase),0),.035*sin(phase));_t(p,"Foot_R",0,.13*maxf(-sin(phase),0),-.035*sin(phase))
   _r(p,"Head",-.07,0,.055*sin(phase+.3));_ears(p,.13*sin(phase-.5),.13*sin(phase-.7),-.08)
   _paws(p,.30,-.10)
  "clap":
   var clap:=.5+.5*cos(a*3)
   _r(p,"Arm_L",-.29,.10+.23*clap,-.08-.08*clap);_t(p,"Arm_L",0,0,.20)
   _r(p,"Arm_R",-.29,-.10-.23*clap,.08+.08*clap);_t(p,"Arm_R",0,0,.20)
   _r(p,"Head",.02-.035*clap,0,.035*s);_smile(p,.35);_eyes(p,.1,.1)
   _t(p,"Strawberry",0,-.08,-.055)
  "sip_tea":
   var sip:=maxf(_pulse(t,.34,.15),_pulse(t,.66,.16))
   _r(p,"Arm_R",-.23-.12*sip,-.20-.34*sip,.015);_t(p,"Arm_R",0,-.025,.23);_r(p,"Head",.07+.06*sip,-.09,.045)
   _eyes(p,.30+.6*sip,.30+.6*sip);_r(p,"Arm_L",-.04,.105)
   _add(p,"prop",.95);_add(p,"propPitch",-.26*sip)
  "berry_bite":
   var b:=maxf(_pulse(t,.37,.16),_pulse(t,.65,.18))
   _t(p,"Strawberry",0,.18*b,.12*b);_r(p,"Strawberry",-.13*b)
   _paws(p,.27*b,.13);_t(p,"Arm_L",0,0,.12*b);_t(p,"Arm_R",0,0,.12*b);_r(p,"Head",.13*b,0,.04*s);_eyes(p,.76*b,.76*b)
   _smile(p,.22*sin(a*4))
  "hug_teddy":
   var cuddle:=.4+.6*pow(sin(PI*t),2)
   _r(p,"Arm_R",-.23,-.13,.025);_t(p,"Arm_R",0,0,.25);_r(p,"Arm_L",-.29,.24,-.06);_t(p,"Arm_L",0,0,.15)
   _t(p,"Strawberry",0,-.055,-.035);_r(p,"Head",.075*cuddle,-.075,.13)
   _eyes(p,.70*cuddle,.70*cuddle);_add(p,"prop",.96);_add(p,"propPitch",-.05)
  "read_letter":
   _r(p,"Arm_R",-.18,-.23,.055);_t(p,"Arm_R",0,0,.24);_r(p,"Arm_L",-.19,.08,-.045)
   _r(p,"Head",.17,-.06+.045*s,.045);_eyes(p,.21,.23)
   _add(p,"prop",.95);_add(p,"propPitch",.28+.045*sin(2*a))
  "blow_kiss":
   var raise:=_pulse(t,.34,.25);var send:=_pulse(t,.67,.27)
   _r(p,"Arm_L",-.34*raise-.26*send,.56*raise-.12*send,-.09*raise+.18*send);_t(p,"Arm_L",0,0,.23*raise+.1*send)
   _r(p,"Head",-.015,.065,.105);_eyes(p,.68*raise,.68*raise);_blush(p,.85)
   _smile(p,.34*send)
  "play_ball":
   var toss:=maxf(_pulse(t,.32,.17),_pulse(t,.68,.16))
   _r(p,"Arm_R",-.20-.13*toss,-.13,.10);_t(p,"Arm_R",0,0,.24);_r(p,"Arm_L",-.12,.12)
   _r(p,"Head",-.20*toss,-.08,-.045);_ears(p,.09*toss,-.08*toss,-.07)
   _eyes(p,-.08,-.08);_add(p,"prop",.96);_add(p,"propLift",.24*toss)
 if id in ["hop","skip","cheer","twirl"]:
  _add(p,"air",maxf(0.0,(p.get("VT",Vector3.ZERO) as Vector3).y))
 var out:Dictionary={};_merge(out,p,e)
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
  if typeof(example)==TYPE_VECTOR3:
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
 var stand:=1.0 if idle_id=="upright" else gait_weight
 if jump>=0.0:stand=maxf(stand,sin(PI*clampf(jump,0.0,1.0)))
 if reduced:
  if stand>0.0:_merge(target,sample_stance(),stand)
  target["EL"]=float(subdued.get("EL",0.0))
  target["ER"]=float(subdued.get("ER",0.0))
  if active:
   var cue:=sample_emote(emote_id,.5)
   target["EL"]=maxf(target.EL,cue.get("EL",0.0)*release)
   target["ER"]=maxf(target.ER,cue.get("ER",0.0)*release)
  _current=target
  _blend_from={};_blend_remaining=0.0;_last_key=""
  _apply_pose(_current)
  if stand>.025:_plant_feet(0.0)
  _remove_prop()
  return
 _merge(target,sample_stance(),stand)
 var expression_weight:=idle_weight*(1.0-emote_blend)
 if idle_id!="upright":expression_weight*=1.0-stand
 _merge(target,sample_idle(idle_id,idle_time),expression_weight)
 _merge(target,subdued,1.0-.92*emote_blend)
 var local_scale:=1.0/maxf(.05,absf(_model.scale.x))
 _merge(target,sample_locomotion(locomotion,stride,gait_weight,local_scale),1.0-emote_blend)
 if jump>=0.0:_merge(target,sample_jump(jump))
 if active:
  var acted:=sample_emote(emote_id,emote_progress)
  if emote_id=="twirl" and acted.has("VR") and release<.999:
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
 var strength:float=_current.get("prop",0.0)
 if active and PROP_NAMES.has(emote_id) and strength>.055:
  _show_prop(emote_id,strength,_current.get("propPitch",0.0),_current.get("propLift",0.0))
 else:_remove_prop()

func _apply_pose(p:Dictionary)->void:
 for key in p:
  if key in ["EL","ER","stance","air","prop","propPitch","propLift"]:continue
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

func _add_mesh(parent:Node3D,mesh:Mesh,at:Vector3,color:Color,scale:=Vector3.ONE,rotate:=Vector3.ZERO)->MeshInstance3D:
 var m:=MeshInstance3D.new();m.mesh=mesh;m.layers=2;m.position=at;m.scale=scale;m.rotation=rotate
 var mat:=StandardMaterial3D.new();mat.albedo_color=color;mat.roughness=.89
 m.material_override=mat;parent.add_child(m)
 return m
func _sphere(parent:Node3D,at:Vector3,size:Vector3,color:Color)->MeshInstance3D:
 var m:=SphereMesh.new();m.radius=.50;m.height=1.0;m.radial_segments=16;m.rings=8
 return _add_mesh(parent,m,at,color,size)
func _box(parent:Node3D,at:Vector3,size:Vector3,color:Color,angle:=0.0)->MeshInstance3D:
 var m:=BoxMesh.new();m.size=size
 return _add_mesh(parent,m,at,color,Vector3.ONE,Vector3(0,0,angle))
func _ring(parent:Node3D,at:Vector3,outer:float,inner:float,color:Color,rot:=Vector3.ZERO)->void:
 var m:=TorusMesh.new();m.outer_radius=outer;m.inner_radius=inner;m.rings=16;m.ring_segments=8
 _add_mesh(parent,m,at,color,Vector3.ONE,rot)
func _tea(parent:Node3D)->void:
 var m:=CylinderMesh.new();m.top_radius=.145;m.bottom_radius=.095;m.height=.24;m.radial_segments=24;m.rings=1;m.cap_top=false
 _add_mesh(parent,m,Vector3.ZERO,PALE)
 var inside:=CylinderMesh.new();inside.top_radius=.133;inside.bottom_radius=.105;inside.height=.02;inside.radial_segments=24;inside.rings=1
 _add_mesh(parent,inside,Vector3(0,.095,0),Color("#A76D4E"))
 _ring(parent,Vector3(0,.116,0),.148,.132,ROSE)
 _ring(parent,Vector3(.174,-.012,0),.095,.069,PALE,Vector3(PI/2.0,0,0))
 for i in 5:
  var ang:=TAU*i/5.0
  _sphere(parent,Vector3(-.035*sin(ang),.035*cos(ang),.128),Vector3(.046,.046,.024),ROSE)
 _sphere(parent,Vector3(0,0,.147),Vector3(.036,.036,.025),GOLD)
func _teddy(parent:Node3D)->void:
 var caramel:=Color("#D9A577");var milk:=Color("#F1D0A9")
 _sphere(parent,Vector3(0,-.09,0),Vector3(.28,.33,.20),caramel)
 _sphere(parent,Vector3(0,.139,.008),Vector3(.33,.29,.26),caramel)
 for side in [-1.0,1.0]:
  _sphere(parent,Vector3(side*.132,.241,.012),Vector3(.12,.13,.09),caramel)
  _sphere(parent,Vector3(side*.132,.243,.051),Vector3(.073,.08,.027),milk)
  _sphere(parent,Vector3(side*.161,-.045,.005),Vector3(.14,.22,.13),caramel)
  _sphere(parent,Vector3(side*.095,-.235,.048),Vector3(.16,.14,.15),caramel)
  _sphere(parent,Vector3(side*.064,.153,.124),Vector3(.029,.036,.018),BROWN)
  _sphere(parent,Vector3(side*.066,.163,.136),Vector3(.011,.012,.009),PALE)
  _sphere(parent,Vector3(side*.040,.016,.118),Vector3(.10,.060,.04),ROSE)
 _sphere(parent,Vector3(0,.098,.122),Vector3(.105,.082,.055),milk)
 _sphere(parent,Vector3(0,.122,.153),Vector3(.042,.029,.022),BROWN)
 _sphere(parent,Vector3(0,.016,.144),Vector3(.039,.049,.026),ROSE)
func _letter(parent:Node3D)->void:
 _box(parent,Vector3(0,.147,-.015),Vector3(.27,.22,.014),PALE)
 for i in 3:_box(parent,Vector3(-.014,.165+i*.037,-.024),Vector3(.172-i*.035,.008,.005),BROWN)
 _box(parent,Vector3.ZERO,Vector3(.34,.26,.022),Color("#EEDCC3"))
 _box(parent,Vector3(0,.018,.016),Vector3(.32,.228,.008),PALE)
 for side in [-1.0,1.0]:
  _box(parent,Vector3(side*.073,.043,.022),Vector3(.202,.012,.008),Color("#CCAFA4"),side*.52)
  _box(parent,Vector3(side*.024,-.012,.029),Vector3(.045,.043,.013),ROSE,side*.42)
 _box(parent,Vector3(0,-.034,.029),Vector3(.044,.044,.012),ROSE,PI*.25)
func _ball(parent:Node3D)->void:
 _sphere(parent,Vector3.ZERO,Vector3(.295,.295,.295),ROSE)
 _ring(parent,Vector3.ZERO,.151,.132,PALE)
 _ring(parent,Vector3.ZERO,.151,.132,LEAF,Vector3(PI/2.0,0,0))
 _ring(parent,Vector3.ZERO,.151,.132,GOLD,Vector3(0,0,PI/2.0))
 _sphere(parent,Vector3(0,.138,0),Vector3(.063,.023,.063),PALE)
func _show_prop(id:String,strength:float,pitch:float,lift:float)->void:
 if not is_instance_valid(_parts.get("Arm_R")):return
 if _prop_id!=id or not is_instance_valid(_active_prop):
  _remove_prop()
  _active_prop=Node3D.new()
  _active_prop.name="Action"+PROP_NAMES[id];_active_prop.set_meta("qa22_emote_prop",id)
  var arm:Node3D=_parts["Arm_R"];arm.add_child(_active_prop)
  match id:
   "sip_tea":_tea(_active_prop)
   "hug_teddy":_teddy(_active_prop)
   "read_letter":_letter(_active_prop)
   "play_ball":_ball(_active_prop)
  _prop_id=id
 _active_prop.position=Vector3(-.06,.14+lift,.81)
 match id:
  "sip_tea":_active_prop.position=Vector3(-.095,.145,.805)
  "hug_teddy":_active_prop.position=Vector3(-.09,.185,.86)
  "read_letter":_active_prop.position=Vector3(-.10,.13,.88)
 _active_prop.rotation=Vector3(.48+pitch,-.075,0.0)
 _active_prop.scale=Vector3.ONE*smoothstep(.05,.76,strength)
