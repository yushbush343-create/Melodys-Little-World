extends RefCounted
## The photo studio's sixty poses. Each is held alive: she breathes, sways and
## twinkles between two close shapes, so no picture of her looks frozen.
const UP := Vector3(.32,.27,.07)
const HIGH := Vector3(.24,.34,.05)
const OUT := Vector3(.35,.13,.06)
const LOW := Vector3(.31,-.02,.08)
const FWD := Vector3(.13,.12,.21)
const CHEEK := Vector3(.23,.14,.19)
const CHIN := Vector3(.07,.13,.215)
const MOUTH := Vector3(.05,.16,.21)
const EYE := Vector3(.265,.25,.16)
const HEART := Vector3(.045,.11,.19)
const BELLY := Vector3(.07,.03,.18)
const HIP := Vector3(.215,.01,.06)
const BEHIND := Vector3(.10,.02,-.15)
const HOLD := Vector3(.25,.06,.17)
const TWO := Vector3(.08,.07,.20)
const GROUPS := {"cute":"Cute","silly":"Silly","sit":"Sitting","star":"Showtime","hold":"With a thing"}
# id: [name, group, seconds, pose, how far it sways from there, options]
const TABLE := {
	"peace":["Peace!","cute",1.9,{"R":EYE,"L":HIP,"h":Vector3(-3,0,13),"e":Vector3(0,0,7),"kL":1.,"m":1.2},{"h":Vector3(2,4,4),"b":Vector3(0,0,3)},{"fx":["a","#F6CF6B","pop"]}],
	# Two-link Collector arms: reach in front of the lower cheeks, not into the hood.
	"bigheart":["Big heart","cute",2.2,{"L":Vector3(.22,.16,.24),"R":Vector3(.22,.16,.24),"h":Vector3(-4,0,5),"eyes":1.,"m":1.2},{"b":Vector3(0,0,5),"h":Vector3(0,0,-10)},{"fx":["h","#EF8FA8","rise"]}],
	"tinyheart":["Tiny heart","cute",2.4,{"L":HEART,"R":HEART,"h":Vector3(-2,0,8),"e":Vector3(0,0,6),"m":1.},{"h":Vector3(3,0,-6)},{"fx":["h","#F28BA6","pop"]}],
	"cheeks":["Squishy cheeks","cute",2.0,{"L":CHEEK,"R":CHEEK,"h":Vector3(5,0,7),"m":1.1},{"h":Vector3(0,0,-14),"e":Vector3(0,0,8)},{}],
	"coy":["Look back","cute",2.8,{"b":Vector3(0,-58,3),"h":Vector3(-4,44,6),"L":BEHIND,"R":CHIN,"e":Vector3(0,0,8),"m":.8},{"h":Vector3(3,4,4),"b":Vector3(0,3,2)},{}],
	"blowkiss":["Flying kiss","cute",2.0,{"R":MOUTH,"L":HIP,"h":Vector3(-5,-8,9),"eyes":1.,"m":.7},{"R":Vector3(.10,-.03,.06),"h":Vector3(-3,6,0)},{"fx":["h","#E27D95","away"]}],
	"shytoes":["Shy toes","cute",2.6,{"L":BELLY,"R":BELLY,"h":Vector3(10,14,7),"e":Vector3(6,0,10),"fR":Vector3(-.03,0,.05),"m":.5,"eyes":.3},{"h":Vector3(3,-5,3),"b":Vector3(0,7,0)},{}],
	"flowerchin":["Little flower","cute",2.4,{"L":CHIN,"R":CHIN,"h":Vector3(-5,0,0),"e":Vector3(0,0,13),"m":1.2},{"h":Vector3(3,0,9),"e":Vector3(0,0,6)},{"fx":["s","#F9A9BC","rise"]}],
	"curtsey":["Little princess","cute",2.8,{"L":LOW,"R":LOW,"h":Vector3(9,0,7),"s":Vector3(0,-.03,0),"fL":Vector3(-.04,0,-.06),"eyes":1.,"m":.9},{"s":Vector3(0,.025,0),"h":Vector3(-5,0,-4)},{"fx":["s","#F6CF6B","late"]}],
	"wink":["Cheeky wink","cute",2.0,{"R":CHEEK,"L":BEHIND,"h":Vector3(-2,-8,-13),"kR":1.,"m":1.2},{"b":Vector3(0,0,-4),"h":Vector3(2,0,3)},{"fx":["s","#FFE08A","pop"]}],
	"prayer":["Pretty please","cute",1.8,{"L":HEART,"R":HEART,"h":Vector3(7,0,10),"e":Vector3(5,0,11),"eyes":-1.,"m":.6},{"h":Vector3(-4,0,-4),"s":Vector3(0,.012,0)},{}],
	"sunbeam":["Sunbathing smile","cute",3.2,{"L":OUT,"R":OUT,"h":Vector3(-16,0,0),"eyes":1.,"m":1.1,"e":Vector3(-6,0,9)},{"h":Vector3(3,0,5),"b":Vector3(-3,0,2)},{"fx":["s","#FFD45E","rise"]}],
	"hugself":["Cozy hug","cute",2.8,{"L":Vector3(-.03,.07,.19),"R":Vector3(-.03,.10,.20),"h":Vector3(9,0,8),"eyes":1.,"m":.9},{"b":Vector3(0,0,5),"h":Vector3(2,0,-9)},{}],
	"peekpaw":["Peeking","cute",2.2,{"L":Vector3(.17,.27,.2),"R":EYE+Vector3(0,-.08,0),"h":Vector3(4,0,-7),"eyes":-.4,"m":.7},{"R":Vector3(.03,-.03,0),"h":Vector3(0,0,6)},{}],
	"tiptoe":["Up on tiptoe","cute",1.7,{"air":.05,"L":BEHIND,"R":BEHIND,"h":Vector3(-10,0,6),"m":1.1,"eyes":-.5},{"air":.05,"h":Vector3(-3,0,-6)},{}],
	"flap":["Flappy paws","silly",.8,{"L":OUT,"R":OUT,"h":Vector3(-6,0,7),"m":1.2,"eyes":1.,"air":.02},{"L":Vector3(-.02,.15,0),"R":Vector3(-.02,.15,0),"air":.07,"h":Vector3(0,0,-14)},{}],
	"monster":["Rawr!","silly",1.4,{"L":UP+Vector3(-.03,-.02,.1),"R":UP+Vector3(-.03,-.02,.1),"h":Vector3(-4,0,8),"m":1.3,"eyes":-.7},{"b":Vector3(6,0,0),"h":Vector3(0,0,-16)},{}],
	"flex":["So strong","silly",1.6,{"L":UP+Vector3(.02,-.04,0),"R":UP+Vector3(.02,-.04,0),"h":Vector3(-5,-12,0),"m":.9,"eyes":.4,"s":Vector3(0,-.02,0)},{"L":Vector3(-.05,.04,0),"R":Vector3(-.05,.04,0),"s":Vector3(0,.02,0)},{"fx":["a","#F6CF6B","pop"]}],
	"dab":["Dab","silly",1.5,{"L":Vector3(.36,.30,.02),"R":Vector3(-.10,.20,.20),"h":Vector3(15,-20,-14),"b":Vector3(3,0,-7),"eyes":1.,"m":.8},{"b":Vector3(0,0,-3),"L":Vector3(0,.03,0)},{}],
	"dizzy":["All dizzy","silly",1.9,{"h":Vector3(6,0,15),"L":LOW,"R":UP,"b":Vector3(0,0,7),"eyes":.6,"m":.5},{"h":Vector3(-8,0,-30),"b":Vector3(0,0,-14)},{"fx":["s","#FFE08A","rise"]}],
	"statue":["Museum statue","silly",3.0,{"R":HIGH,"L":HIP,"h":Vector3(-8,-28,0),"b":Vector3(0,18,-4),"fL":Vector3(.03,0,.07),"m":.1,"eyes":.5},{"b":Vector3(0,0,1)},{}],
	"tongue":["Nyeh","silly",1.3,{"L":EYE,"R":EYE,"h":Vector3(-4,0,12),"kL":1.,"m":1.3},{"h":Vector3(6,0,-5)},{}],
	"grumpy":["Tiny grump","silly",2.2,{"L":Vector3(0,.05,.20),"R":Vector3(0,.07,.21),"h":Vector3(9,-16,0),"e":Vector3(12,0,2),"m":-1.1,"eyes":.5},{"s":Vector3(0,.012,0),"h":Vector3(3,0,0)},{}],
	"shock":["No way!","silly",1.1,{"L":CHEEK,"R":CHEEK,"h":Vector3(-9,0,0),"e":Vector3(-9,0,-9),"eyes":-1.,"m":-.3},{"air":.03,"h":Vector3(-3,0,3)},{"fx":["a","#F6CF6B","pop"]}],
	"zombie":["Sleepwalker","silly",2.4,{"L":FWD+Vector3(0,.06,.03),"R":FWD+Vector3(0,.06,.03),"h":Vector3(11,0,12),"eyes":1.,"b":Vector3(3,0,3)},{"b":Vector3(0,0,-7),"h":Vector3(0,0,-9)},{"fx":["s","#B79BD9","rise"]}],
	"noodle":["Noodle wiggle","silly",1.0,{"L":UP,"R":LOW,"b":Vector3(0,0,9),"h":Vector3(0,0,-13),"m":1.2},{"L":Vector3(0,-.27,0),"R":Vector3(0,.27,0),"b":Vector3(0,0,-18),"h":Vector3(0,0,26)},{}],
	"detective":["Case solved","silly",2.4,{"R":CHIN,"L":Vector3(.02,.03,.19),"h":Vector3(5,16,8),"kL":.6,"m":.5},{"h":Vector3(3,-7,0)},{}],
	"airguitar":["Rock star","silly",.9,{"L":OUT+Vector3(-.02,.05,.07),"R":BELLY,"h":Vector3(11,0,8),"b":Vector3(-4,10,0),"eyes":1.,"m":1.2},{"R":Vector3(0,.06,0),"h":Vector3(-15,0,0)},{"fx":["s","#B79BD9","pop"]}],
	"floorsit":["Floor sit","sit",3.2,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":HIP,"R":HIP,"h":Vector3(-4,0,7),"m":1.},{"h":Vector3(3,0,-10),"fL":Vector3(0,.02,0)},{}],
	"toetouch":["Toe touch","sit",2.0,{"fL":Vector3(.03,.13,.15),"fR":Vector3(.03,.13,.15),"L":FWD,"R":FWD,"b":Vector3(5,0,0),"h":Vector3(-6,0,5),"m":1.1},{"fL":Vector3(0,.04,0),"b":Vector3(4,0,0)},{}],
	"kneehug":["Hug my knees","sit",3.0,{"fL":Vector3(0,.13,.11),"fR":Vector3(0,.13,.11),"L":TWO,"R":TWO,"h":Vector3(10,0,9),"eyes":1.,"m":.8},{"b":Vector3(0,0,4),"h":Vector3(0,0,-5)},{}],
	"picnic":["Picnic wave","sit",1.4,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"R":UP,"L":HIP,"h":Vector3(-4,0,-8),"m":1.2},{"R":Vector3(.05,.03,0),"h":Vector3(0,0,5)},{}],
	"dream":["Daydreaming","sit",3.4,{"fL":Vector3(.02,.12,.15),"fR":Vector3(.02,.12,.15),"L":CHEEK,"R":CHEEK,"h":Vector3(-11,12,5),"m":.7},{"h":Vector3(3,-5,6),"e":Vector3(0,0,7)},{"fx":["s","#B79BD9","rise"]}],
	"kicky":["Kicking feet","sit",1.0,{"fL":Vector3(.01,.19,.16),"fR":Vector3(.01,.08,.15),"L":HIP,"R":HIP,"h":Vector3(-4,0,6),"m":1.1},{"fL":Vector3(0,-.11,0),"fR":Vector3(0,.11,0),"h":Vector3(0,0,-12)},{}],
	"sulk":["Time out","sit",2.8,{"fL":Vector3(.02,.11,.14),"fR":Vector3(.02,.11,.14),"L":CHEEK,"R":CHEEK,"h":Vector3(12,0,0),"e":Vector3(10,0,14),"m":-.8,"eyes":.35},{"h":Vector3(3,0,3)},{}],
	"nod":["Nodding off","sit",3.6,{"fL":Vector3(.03,.11,.15),"fR":Vector3(.03,.11,.15),"L":BELLY,"R":BELLY,"h":Vector3(8,0,9),"eyes":1.,"e":Vector3(8,0,12)},{"h":Vector3(9,0,4)},{"fx":["s","#B79BD9","rise"]}],
	"storytime":["Story time","sit",3.0,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":TWO,"R":TWO,"h":Vector3(12,-5,0),"m":.9},{"h":Vector3(0,10,0)},{"prop":"book","hand":"2","tilt":-20.}],
	"sitcheer":["Sitting cheer","sit",1.1,{"fL":Vector3(.03,.14,.15),"fR":Vector3(.03,.14,.15),"L":UP,"R":UP,"h":Vector3(-8,0,5),"eyes":1.,"m":1.3},{"L":Vector3(0,.04,0),"R":Vector3(0,.04,0),"s":Vector3(0,.03,0),"h":Vector3(0,0,-10)},{}],
	"meditate":["Inner peace","sit",4.0,{"fL":Vector3(-.03,.06,.14),"fR":Vector3(-.03,.06,.14),"L":OUT+Vector3(-.05,-.08,.08),"R":OUT+Vector3(-.05,-.08,.08),"air":.10,"eyes":1.,"m":.6},{"air":.06,"h":Vector3(-3,0,0)},{"fx":["a","#F6CF6B","pop"]}],
	"tada":["Ta-da!","star",2.0,{"L":UP,"R":UP,"h":Vector3(-9,0,6),"m":1.3,"fR":Vector3(.03,.05,.07)},{"b":Vector3(0,0,4),"h":Vector3(0,0,-6)},{"fx":["a","#F6CF6B","pop"]}],
	"ballet":["Ballerina","star",2.6,{"L":HIGH+Vector3(-.09,.03,.04),"R":HIGH+Vector3(-.09,.03,.04),"fR":Vector3(-.04,.13,.02),"air":.04,"h":Vector3(-7,10,4),"eyes":1.,"m":.8},{"b":Vector3(0,14,0),"air":.02},{"fx":["s","#F9A9BC","rise"]}],
	"arabesque":["Swan dance","star",2.8,{"L":OUT+Vector3(0,.10,0),"R":OUT,"b":Vector3(16,20,0),"fL":Vector3(.02,.13,-.16),"h":Vector3(-17,0,5),"m":.9},{"L":Vector3(0,.04,0),"R":Vector3(0,-.04,0),"b":Vector3(-3,0,0)},{}],
	"jump":["Star jump","star",1.5,{"air":.20,"L":UP,"R":UP,"fL":Vector3(.08,.05,0),"fR":Vector3(.08,.05,0),"h":Vector3(-9,0,5),"m":1.3,"e":Vector3(0,0,15)},{"air":.10,"h":Vector3(0,0,-10)},{"fx":["a","#F6CF6B","pop"]}],
	"superhero":["Superhero","star",1.8,{"R":HIGH+Vector3(-.03,.05,.05),"L":HIP,"air":.24,"b":Vector3(12,16,-8),"h":Vector3(-14,-8,4),"fL":Vector3(0,.04,-.12),"fR":Vector3(0,.09,-.14),"m":1.1},{"air":.06,"b":Vector3(0,0,4)},{}],
	"catwalk":["Runway","star",2.0,{"R":HIP,"L":LOW+Vector3(0,.02,-.05),"b":Vector3(0,-20,6),"h":Vector3(-4,18,-9),"fL":Vector3(-.05,0,.09),"m":.6,"eyes":.3},{"b":Vector3(0,6,-9),"h":Vector3(0,-4,8)},{}],
	"cheerlead":["Go team!","star",1.0,{"R":HIGH,"L":HIP,"fL":Vector3(.06,.12,.05),"h":Vector3(-7,0,-9),"m":1.3},{"R":Vector3(.06,-.03,0),"air":.06,"fL":Vector3(.02,.05,0)},{"fx":["s","#8FC0F5","pop"]}],
	"bow":["Take a bow","star",2.6,{"R":BELLY,"L":OUT+Vector3(0,0,-.10),"b":Vector3(17,0,0),"h":Vector3(9,0,4),"eyes":1.,"m":.9},{"b":Vector3(-5,0,0)},{"fx":["h","#F9A9BC","late"]}],
	"point":["You there!","star",1.8,{"R":FWD+Vector3(.02,.08,.05),"L":HIP,"h":Vector3(-3,-7,8),"kL":1.,"m":1.2},{"R":Vector3(0,.02,.03),"b":Vector3(0,0,-3)},{}],
	"singer":["Big solo","star",1.7,{"R":MOUTH+Vector3(.03,-.03,.02),"L":UP+Vector3(.03,-.03,0),"h":Vector3(-12,0,-8),"eyes":1.,"m":1.4},{"L":Vector3(0,.05,0),"b":Vector3(0,0,6)},{"fx":["s","#C9A2E8","rise"]}],
	"rocket":["Blast off","star",1.3,{"L":HIGH+Vector3(-.14,.04,.03),"R":HIGH+Vector3(-.14,.04,.03),"air":.17,"h":Vector3(-13,0,0),"fL":Vector3(-.03,-.0,-.02),"fR":Vector3(-.03,0,-.02),"m":1.2,"eyes":-.5},{"air":.10},{"fx":["s","#FFD45E","pop"]}],
	"bouquet":["For you","hold",2.4,{"L":TWO,"R":TWO,"h":Vector3(5,0,9),"e":Vector3(0,0,8),"m":1.,"eyes":.3},{"b":Vector3(4,0,0),"h":Vector3(0,0,-5)},{"prop":"flower","hand":"2"}],
	"teatime":["Tea break","hold",2.8,{"L":TWO,"R":TWO,"h":Vector3(6,0,5),"eyes":1.,"m":.8},{"L":Vector3(-.01,.05,0),"R":Vector3(-.01,.05,0),"h":Vector3(4,0,0)},{"prop":"tea","hand":"2","fx":["b","#F4FBFF","rise"]}],
	"snapshot":["I have a camera too","hold",2.0,{"L":TWO+Vector3(0,.07,0),"R":TWO+Vector3(0,.07,0),"h":Vector3(4,0,8),"kL":1.,"m":1.},{"b":Vector3(3,0,0),"h":Vector3(0,0,4)},{"prop":"camera","hand":"2","fx":["a","#EAF6FF","pop"]}],
	"wandup":["Make a wish","hold",1.9,{"R":UP+Vector3(-.02,.04,.05),"L":HIP,"h":Vector3(-9,-8,-6),"m":1.1},{"R":Vector3(-.10,.02,.04),"b":Vector3(0,0,-4)},{"prop":"wand","hand":"R","fx":["a","#F6CF6B","rise"]}],
	"balloony":["Floating off","hold",2.6,{"R":HIGH,"L":OUT,"air":.16,"h":Vector3(-10,0,-7),"fL":Vector3(.02,.03,.05),"m":1.2},{"air":.09,"b":Vector3(0,0,-7),"fR":Vector3(.02,.05,.04)},{"prop":"balloon","hand":"R"}],
	"rainy":["Under my umbrella","hold",2.8,{"R":Vector3(.37,.25,.08),"L":BEHIND,"h":Vector3(-4,0,-9),"m":1.},{"b":Vector3(0,9,0),"h":Vector3(0,-5,4)},{"prop":"umbrella","hand":"R","fx":["b","#CDEBFA","fall"]}],
	"lolly":["Lollipop day","hold",1.8,{"R":MOUTH+Vector3(.07,-.03,.02),"L":BEHIND,"h":Vector3(4,-7,-9),"eyes":1.,"m":1.1},{"R":Vector3(.06,.0,0),"h":Vector3(0,0,7)},{"prop":"lollipop","hand":"R"}],
	"birthday":["Birthday wish","hold",2.4,{"L":TWO,"R":TWO,"h":Vector3(8,0,0),"eyes":1.,"m":.9},{"h":Vector3(5,0,6)},{"prop":"cake","hand":"2","fx":["a","#F6CF6B","rise"]}],
	"bestbear":["Me and teddy","hold",2.4,{"L":HEART+Vector3(.03,-.02,.02),"R":HEART+Vector3(.03,-.02,.02),"h":Vector3(9,0,10),"eyes":1.,"m":1.1},{"b":Vector3(0,0,6),"h":Vector3(0,0,-6)},{"prop":"teddy","hand":"2","fx":["h","#EF8FA8","rise"]}],
	"surprise":["Gift for a friend","hold",2.0,{"L":TWO+Vector3(0,.03,.02),"R":TWO+Vector3(0,.03,.02),"h":Vector3(-4,0,8),"e":Vector3(0,0,8),"m":1.3},{"s":Vector3(0,.02,0),"h":Vector3(0,0,-7)},{"prop":"gift","hand":"2","fx":["s","#F6CF6B","pop"]}],
}
## Distance and vertical framing (in Melody heights) of exceptional square
## menu cards. Move an airborne pose UP in camera space instead of making
## the whole character tiny; low handheld props get room below the paws.
const POSTCARD_FRAME := {
	"dab":Vector2(.82,.045),"storytime":Vector2(.84,-.095),
	"superhero":Vector2(.85,.195),"rocket":Vector2(.84,.170),
	"bouquet":Vector2(.80,-.065),"balloony":Vector2(.88,.210),
	"nod":Vector2(.84,-.115),"picnic":Vector2(.83,-.105),
	"floorsit":Vector2(.82,-.105),"kicky":Vector2(.83,-.105),
}
static func postcard_frame(id:String)->Vector2:
	return POSTCARD_FRAME.get(id,Vector2(.74,0.))

static var ROWS := _rows()

static func _rows()->Dictionary:
	var out:={}
	for id in TABLE:
		var r:Array=TABLE[id]
		var far:Dictionary=r[3].duplicate()
		for field in r[4]:far[field]=far[field]+r[4][field] if far.has(field) else r[4][field]
		out["seat_pose_"+id]=[r[0],"",r[2],[[0.,r[3]],[r[2]*.5,far]],r[5]]
	return out

static func sits(clip:String)->bool:return TABLE.has(clip.trim_prefix("pose_")) and TABLE[clip.trim_prefix("pose_")][3].has("fL") and TABLE[clip.trim_prefix("pose_")][1]=="sit"
