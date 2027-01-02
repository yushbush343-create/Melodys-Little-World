extends "res://scene/cottage_stitch.gd"
## The working furniture: bathroom, living room and playroom. Written in metres
## from the middle of the floor, front toward +Z, on the same part buffers and
## colour regions as the rest of the cottage. Water, flames and screens are not
## here: play/works.gd brings those to life at the spots named in SPOTS.
const ROWS := {
	"Bathroom":[["Shower","shower",98,99,216],["Toilet","toilet",48,72,93],["Petal basin","basin",58,50,96],["Washing machine","washer",64,64,97]],
	"Bedroom":[["Bunk bed","bunk",118,208,184]],
	"Kitchen":[["Treat machine","vending",80,74,189]],
	"Garden":[["Hammock","hammock",207,86,116]],
	"Living room":[["Sofa","sofa",173,84,90],["Bean bag","beanbag",90,90,70],["Television","tv",116,45,108],["Gramophone","gramophone",57,52,102],
		["Fireplace","fireplace",134,52,127],["Aquarium","aquarium",100,47,116],["Piano","piano",144,64,145]],
	"Playroom":[["Arcade machine","arcade",69,76,174],["Slide","slide",82,186,149],["Trampoline","trampoline",150,150,54],["Rocking pony","pony",54,102,96],
		["Play tent","tent",130,130,176],["Ball pit","ballpit",159,160,58],["Candy machine","candy",48,48,124],["Telescope","telescope",70,86,136]],
	"Pets":[["Pet basket","petbasket",74,62,38],["Pet house","pethouse",92,88,104],["Climbing tree","pettree",88,78,158],["Play tunnel","pettunnel",138,62,60],["Snack bowls","petbowls",62,34,24],["Pet bath","petbath",92,66,96]],
	"Fair":[["Claw cabinet","clawcab",84,78,200],["Pinball table","pinball",70,122,146],["Hockey table","airhockey",92,150,104],["Dance stage","dancefloor",164,122,176],
		["Macaron kart","kartseat",84,124,86],["Popcorn cart","popcart",112,66,170],["Prize cabinet","prizecase",112,46,190]],
	"Craft":[["Sewing table","sewtable",118,68,122],["Potter's wheel","potwheel",96,84,98],["Yarn nook","yarnnook",104,52,155],["Painting easel","painteasel",92,78,158],["Craft cabinet","craftcab",108,49,186],["Market stall","stallstand",172,99,210]],
	"Dream":[["Moon cradle","mooncradle",150,84,168],["Cloud daybed","cloudbed",186,104,118],["Snoozing clock","snoozeclock",66,48,196],["Mushroom tea table","mushtable",112,104,88],["Watering can fountain","canfountain",112,95,138],["Star mobile","starmobile",104,84,182]],
	"Photo":[["Studio camera","bigcamera",86,92,170],["Photo booth","photobooth",150,86,204],["Backdrop stand","backdrop",176,84,196],["Album table","albumtable",104,74,112],["String of photos","photoline",164,44,176]]
}
# Trim, handles and ears that reach past the frame each family is drawn to, in cm.
const TRIM := {"snoozeclock":Vector3(0,0,1),"sewtable":Vector3(0,0,2),"yarnnook":Vector3(0,1,0),"craftcab":Vector3(0,0,3),"stallstand":Vector3(0,0,1),"shower":Vector3(2,4,3),"toilet":Vector3(0,9,4),"washer":Vector3(0,7,2),"bunk":Vector3(2,0,2),"vending":Vector3(0,13,4),"hammock":Vector3(1,0,0),"sofa":Vector3(5,0,0),"beanbag":Vector3(0,8,0),"tv":Vector3(0,10,3),"gramophone":Vector3(7,6,2),"fireplace":Vector3(0,3,4),"aquarium":Vector3(0,0,3),"piano":Vector3(0,21,0),"arcade":Vector3(3,10,0),"slide":Vector3(0,3,0),"pony":Vector3(0,2,2),"ballpit":Vector3(3,0,4),"telescope":Vector3(0,0,8),"clawcab":Vector3(0,0,10),"pinball":Vector3(0,0,26),"airhockey":Vector3(3,0,0),"dancefloor":Vector3(0,0,2),"kartseat":Vector3(3,0,5),"prizecase":Vector3(0,0,2)}
# Where things happen on each kind, in metres from the floor middle.
const SPOTS := {
	"shower":{"tap":Vector3(0,1.90,-.10),"level":.10,"wide":.62,"fall":1.78},
	"toilet":{"tap":Vector3(0,.42,-.02),"level":.385,"wide":.22,"fall":.04},
	"basin":{"tap":Vector3(0,.915,-.02),"level":.775,"wide":.36,"fall":.14},
	"washer":{"drum":Vector3(0,.42,.27)},
	"tv":{"screen":Vector3(0,.655,.146),"size":Vector2(.80,.46)},
	"arcade":{"screen":Vector3(0,1.115,.146),"size":Vector2(.44,.36)},
	"aquarium":{"tank":Vector3(0,.80,0),"size":Vector3(.86,.44,.32)},
	"fireplace":{"fire":Vector3(0,.20,.05)},
	"gramophone":{"horn":Vector3(.02,.80,.10),"disc":Vector3(0,.475,.02)},
	"ballpit":{"level":.40,"wide":1.24},
	"candy":{"slot":Vector3(0,.42,.26)},
	"vending":{"slot":Vector3(0,.34,.38)},
	"pettree":{"nest":Vector3(-.17,1.2,-.05)},
	"slide":{"top":Vector3(0,1.02,-.60),"end":Vector3(0,.10,.86)}
}
const SWEETS := ["#F28BA6","#F6CF6B","#9BD9C0","#A9C8F5","#C9B0EE","#F7A678"]

# Fair pieces hold dozens of tiny toys: what is under 7.5 cm gets a lighter ball.
var _crumb:SphereMesh
var _tiny:=false
func dot(x,y,z,w,h,d,c:Color,group:="metal",angle:=0.0):
	var whole=bead
	var s:Vector3=host.scale3
	if _tiny and maxf(w*s.x,maxf(h*s.y,d*s.z))<.075:bead=_crumb
	super(x,y,z,w,h,d,c,group,angle)
	bead=whole

# Metres in, unit envelope out.
func p(x,y,z,w,h,d,slot:=0,mesh:="box",rot:=Vector3.ZERO,target=null):
	var s:Vector3=host.scale3
	# A rod or plate lying down is still given by the room it takes up.
	if mesh=="disk" and is_equal_approx(rot.x,PI*.5):host.part(x/s.x,y/s.y,z/s.z,w/s.x,d/s.y,h/s.z,slot,mesh,target,rot)
	elif mesh=="disk" and is_equal_approx(rot.z,PI*.5):host.part(x/s.x,y/s.y,z/s.z,h/s.x,w/s.y,d/s.z,slot,mesh,target,rot)
	else:host.part(x/s.x,y/s.y,z/s.z,w/s.x,h/s.y,d/s.z,slot,mesh,target,rot)

func q(x,y,z,w,h,d,c:Color,group:="trim",angle:=0.):
	var s:Vector3=host.scale3
	dot(x/s.x,y/s.y,z/s.z,w/s.x,h/s.y,d/s.z,c,group,angle)

func star(x,y,z,r,c:Color):
	for i in 5:
		var t:=TAU*i/5+PI*.5
		q(x+cos(t)*r*.55,y+sin(t)*r*.55,z,r*.95,r*.42,r*.3,c,"trim",t)
	q(x,y,z,r*.9,r*.9,r*.34,c)

func heart(x,y,z,r,c:Color):
	for s in [-1,1]:q(x+s*r*.32,y+r*.22,z,r*.86,r*1.0,r*.4,c,"trim",s*.7)
	q(x,y-r*.22,z,r*.72,r*.86,r*.38,c,"trim",PI*.25)

func petals(x,y,z,r,c:Color):
	for i in 6:
		var t:=TAU*i/6
		q(x+cos(t)*r*.62,y+sin(t)*r*.62,z,r*.8,r*.8,r*.35,c)
	q(x,y,z+r*.15,r*.72,r*.72,r*.45,HONEY)

# The four shapes each wear their own motif: heart, star, flower, bow.
func motif(x,y,z,r):
	match host.shape:
		0:heart(x,y,z,r,ROSE)
		1:star(x,y,z,r,HONEY)
		2:petals(x,y,z,r,MILK)
		_:
			for s in [-1,1]:
				q(x+s*r*.62,y+r*.08,z,r*1.1,r*.86,r*.42,accent,"body",s*.35)
				q(x+s*r*.32,y-r*.55,z,r*.42,r*.95,r*.3,accent,"body",s*.4)
			q(x,y,z+r*.16,r*.5,r*.55,r*.5,HONEY)

func feet(x,z,h,r,slot:=2):
	for i in [-1,1]:
		for j in [-1,1]:
			p(i*x,h*.5,j*z,r,h,r,slot,"disk")
			p(i*x,h*.22,j*z,r*1.5,h*.44,r*1.5,3,"ball")

# A row of soft scallops along x.
func scallops(y,z,wide,n,r,slot:=1):
	for i in n:p(((i+.5)/n-.5)*wide,y,z,wide/n*1.08,r,r*.5,slot,"ball")

func build(def:Dictionary,baker):
	if not _crumb:
		_crumb=SphereMesh.new()
		_crumb.radius=.5
		_crumb.height=1.
		_crumb.radial_segments=6
		_crumb.rings=2
	if not bead:
		bead=SphereMesh.new()
		bead.radius=.5
		bead.height=1.
		bead.radial_segments=8
		bead.rings=3
	host=baker
	section=host.body
	accent=[ROSE,LEAF,PLUM,Color("#d67645")][def.shape]
	contrast=def.thumbnail_color.lightened(.53)
	count=def.shape+2
	var trim:Vector3=TRIM.get(def.kind,Vector3.ZERO)*.01
	_tiny=(ROWS.Fair+ROWS.Craft+ROWS.Dream).any(func(row):return row[1]==def.kind)
	call(def.kind,def.size.x-trim.x,def.size.y-trim.z,def.height-trim.y)

func shower(w:float,d:float,h:float):
	p(0,.045,0,w,.09,d,1)
	p(0,.095,0,w*.86,.02,d*.86,0)
	for i in 4:
		for j in 4:p((i-1.5)*.195,.106,(j-1.5)*.195,.170,.012,.170,1 if (i+j)%2 else 0,"disk")
	q(0,.114,0,.09,.012,.09,Color("#C9B48A"),"metal")
	p(0,h*.5,-d*.47,w,h,.05,0)
	p(-w*.47,h*.5,0,.05,h,d,0)
	# Small tiles climb the two walls, a few of them with a flower.
	for i in 6:
		for j in 11:
			var y:=.20+j*.165
			if y>h-.12:continue
			p((i-2.5)*.147,y,-d*.442,.132,.150,.016,1 if (i+j)%2 else 0,"flat")
			p(-w*.442,y,(i-2.5)*.147,.016,.150,.132,0 if (i+j)%2 else 1,"flat")
			if (i*3+j*5)%11==0:petals((i-2.5)*.147,y,-d*.428,.036,Color("#FBD3DC"))
	for at in [Vector2(w*.47,d*.47),Vector2(w*.47,-d*.47),Vector2(-w*.47,d*.47)]:
		p(at.x,h*.5,at.y,.05,h,.05,3,"disk")
		p(at.x,h-.01,at.y,.09,.09,.09,3,"ball")
	p(0,h-.05,d*.47,w,.035,.035,3,"box")
	p(w*.47,h-.05,0,.035,.035,d,3,"box")
	# The curtain is tied back on the open side.
	for i in 5:
		var z:=-d*.40+i*.055
		p(w*.455,h*.56,z,.055,h*.78,.062,1 if i%2 else 0,"ball")
		p(w*.455,h-.055,z,.05,.05,.05,3,"ball")
	motif(w*.40,h*.46,-d*.18,.06)
	# Rain head like an open flower, on a curved arm.
	p(0,1.98,-.30,.035,.035,.36,3,"disk",Vector3(PI*.5,0,0))
	p(0,1.945,-.10,.05,.09,.05,3,"disk")
	for i in 8:
		var t:=TAU*i/8
		p(sin(t)*.105,1.905,-.10+cos(t)*.105,.105,.03,.105,3,"ball")
	p(0,1.90,-.10,.20,.035,.20,1,"disk")
	p(0,1.10,-d*.42,.035,1.6,.035,3,"disk")
	for s in [-1,1]:
		p(s*.12,1.02,-d*.40,.085,.085,.06,3,"ball")
		q(s*.12,1.02,-d*.36,.03,.03,.02,ROSE if s<0 else Color("#7CB8E8"))
	p(-.28,1.16,-d*.36,.26,.03,.13,2)
	for i in 3:
		p(-.36+i*.08,1.23,-d*.36,.055,.12,.055,[1,3,0][i],"disk")
		p(-.36+i*.08,1.305,-d*.36,.03,.04,.03,2,"disk")
	face(-.36/host.scale3.x,1.23/host.scale3.y,(-d*.36+.03)/host.scale3.z,.045)

func toilet(w:float,d:float,h:float):
	p(0,.10,.02,w*.52,.20,d*.52,0,"disk")
	p(0,.03,.02,w*.66,.06,d*.66,1,"disk")
	p(0,.26,-d*.24,w*.56,.34,d*.30,0)
	p(0,.27,.05,w*.82,.26,d*.64,0,"ball")
	p(0,.375,.06,w*.86,.05,d*.66,1,"disk")
	for i in 14:
		var t:=TAU*i/14
		p(sin(t)*w*.355,.405,.06+cos(t)*d*.275,.115,.045,.115,0 if host.shape%2 else 3,"ball")
	q(0,.395,.06,w*.52,.02,d*.40,WATER,"trim")
	p(0,.62,-d*.36,w*.94,.38,.18,0)
	p(0,.62,-d*.36,w*.80,.30,.20,1)
	p(0,.825,-d*.36,w,.05,.22,1)
	for i in 5:p((i-2)*w*.19,.80,-d*.24,w*.20,.045,.03,3,"ball")
	# The lid leans open: a padded heart, star, flower or bow seat back.
	p(0,.62,-d*.185,w*.80,.40,.045,1,"ball",Vector3(-.10,0,0))
	motif(0,.63,-d*.145,.075)
	p(w*.36,.74,-d*.235,.10,.03,.03,3,"disk",Vector3(0,0,PI*.5))
	q(w*.44,.74,-d*.225,.045,.045,.045,HONEY,"metal")
	p(-w*.20,.885,-d*.36,.12,.075,.12,1,"disk",Vector3(PI*.5,0,0))
	q(-w*.20,.885,-d*.26,.05,.05,.03,Color("#D9B48C"))
	petals(w*.18,.875,-d*.36,.035,ROSE)
	q(w*.18,.853,-d*.36,.07,.02,.07,LEAF)

func basin(w:float,d:float,h:float):
	p(0,.03,0,w*.60,.06,d*.62,1,"disk")
	p(0,.10,0,w*.44,.10,d*.46,0,"disk")
	p(0,.38,0,w*.24,.60,d*.28,0,"disk")
	for i in 6:
		var t:=TAU*i/6
		p(sin(t)*w*.115,.38,cos(t)*d*.13,.035,.54,.035,1,"disk")
	p(0,.66,0,w*.56,.12,d*.60,0,"ball")
	for i in 12:
		var t:=TAU*i/12
		p(sin(t)*w*.37,.755,cos(t)*d*.37,w*.27,.13,d*.27,0 if i%2 else 1,"ball")
	p(0,.755,0,w*.70,.06,d*.70,1,"disk")
	q(0,.79,0,w*.56,.02,d*.56,WATER)
	p(0,.86,-d*.38,.05,.16,.05,3,"disk")
	p(0,.94,-d*.24,.04,.04,.18,3,"disk",Vector3(PI*.5,0,0))
	p(0,.935,-d*.06,.055,.05,.055,3,"ball")
	for s in [-1,1]:
		p(s*.12,.83,-d*.38,.075,.05,.075,3,"ball")
		q(s*.12,.862,-d*.38,.03,.02,.03,ROSE if s<0 else Color("#7CB8E8"))
	motif(0,.62,d*.33,.055)
	q(.20,.81,.02,.085,.035,.06,Color("#FBD3DC"))
	q(.20,.835,.02,.05,.02,.035,MILK)

func washer(w:float,d:float,h:float):
	p(0,h*.5,0,w,h*.94,d*.90,0)
	p(0,h-.02,0,w*1.0,.04,d*.96,1)
	p(0,.04,0,w*.94,.08,d*.86,2)
	p(0,h-.12,d*.43,w*.92,.13,.05,1)
	p(0,.42,d*.445,.46,.46,.05,3,"disk",Vector3(PI*.5,0,0))
	p(0,.42,d*.46,.39,.39,.05,1,"disk",Vector3(PI*.5,0,0))
	q(0,.42,d*.475,.32,.32,.03,Color("#8FC9E6"))
	p(.235,.42,d*.475,.035,.12,.05,3,"ball")
	for s in [-1,1]:
		q(s*.115,.80,d*.475,.07,.07,.03,accent,"body")
		q(s*.115,.80,d*.49,.03,.03,.02,MILK)
	face(0,.80/host.scale3.y,d*.475/host.scale3.z,.09)
	p(-.23,.80,d*.465,.11,.055,.03,2)
	for i in 3:
		p(-.16+i*.07,h+.035,-.02,.26,.05,.30,[0,1,3][i],"ball")
	motif(.20,h+.03,.14,.04)

func bunk(w:float,d:float,h:float):
	for x in [-1,1]:
		for z in [-1,1]:
			p(x*w*.46,h*.47,z*d*.475,.08,h*.94,.08,2,"disk" if host.shape%2 else "box")
			p(x*w*.46,h*.955,z*d*.475,.12,.12,.12,3,"ball")
	for y in [.30,1.12]:
		p(0,y,0,w*.94,.10,d*.95,2)
		p(0,y+.10,0,w*.86,.13,d*.92,1)
		p(0,y+.165,.18,w*.88,.09,d*.64,0,"box")
		for i in 6:p((i-2.5)*w*.145,y+.20,-.42,w*.15,.05,.12,1,"ball")
		p(0,y+.21,-d*.37,w*.66,.13,.32,1,"ball")
		for i in 4:
			for j in 3 if y>1. else 0:
				blossom_top((i-1.5)*.24/host.scale3.x,(y+.215)/host.scale3.y,(.02+j*.30)/host.scale3.z,.045,MILK)
	p(0,.62,-d*.47,w*.90,.52,.05,0,"ball")
	p(0,1.50,-d*.47,w*.90,.46,.05,0,"ball")
	motif(0,1.52,-d*.43,.09)
	motif(0,.66,-d*.43,.08)
	for s in [-1,1]:
		p(s*w*.46,1.46,-.12,.035,.05,d*.66,3)
		for i in 7:p(s*w*.46,1.34,-.66+i*.18,.035,.22,.035,1,"disk")
	for x in [.22,.50]:p(x,.62,d*.49,.04,1.24,.04,2,"disk")
	for i in 5:p(.36,.18+i*.23,d*.49,.30,.035,.05,3,"disk",Vector3(0,0,PI*.5))

func vending(w:float,d:float,h:float):
	p(0,h*.5,0,w,h*.95,d*.86,0)
	p(0,h-.03,0,w*.98,.10,d*.90,1,"ball")
	p(0,.05,0,w*.92,.10,d*.80,2)
	p(-.07,1.06,d*.43,w*.70,.98,.04,1)
	for r in 4:
		p(-.07,.70+r*.235,d*.455,w*.64,.02,.10,3)
		for i in 4:
			var c:=Color(SWEETS[(i+r*2)%6])
			q(-.26+i*.128,.775+r*.235,d*.465,.082,.12,.07,c)
			q(-.26+i*.128,.845+r*.235,d*.465,.05,.03,.05,MILK)
	p(.31,1.22,d*.455,.10,.34,.04,3)
	for i in 6:q(.29+(i%2)*.04,1.33-int(i/2)*.05,d*.485,.028,.028,.02,MILK)
	q(.31,1.10,d*.485,.05,.012,.02,COCOA)
	p(-.04,.34,d*.45,.46,.19,.05,2)
	p(-.04,.34,d*.475,.38,.12,.03,3)
	scallops(1.62,d*.44,w*.94,7,.10)
	face(0,1.665/host.scale3.y,d*.47/host.scale3.z,.10)
	motif(.30,.76,d*.46,.05)
	for s in [-1,1]:p(s*.17,h+.03,-.02,.14,.20,.10,0,"ball")

func hammock(w:float,d:float,h:float):
	for s in [-1,1]:
		p(s*w*.42,h*.47,0,.075,h*.96,.075,2,"disk",Vector3(0,0,s*.20))
		p(s*w*.36,.04,0,.09,.08,d*.96,2)
		p(s*w*.475,h*.94,0,.12,.12,.12,3,"ball")
		for i in 5:p(s*w*.375,.72,(i-2)*.115,.30,.012,.012,1,"box",Vector3(0,(i-2)*-.33*s,s*.75))
	p(0,.05,0,w*.72,.05,.07,2)
	# Striped cloth sagging between the posts.
	for i in 13:
		var x:=(i-6)*.098
		p(x,.38+x*x*.42,0,.112,.045,d*.80,0 if i%2 else 1,"box",Vector3(0,0,x*.80))
		for s in [-1,1]:p(x,.355+x*x*.42,s*d*.41,.045,.10,.03,3,"ball")
	p(-.46,.56,0,.24,.13,.44,3,"ball",Vector3(0,0,-.45))
	motif(.46,.54,d*.30,.045)

func sofa(w:float,d:float,h:float):
	feet(w*.42,d*.36,.10,.07)
	p(0,.22,0,w*.96,.24,d*.92,0)
	for i in 2:
		p((i-.5)*w*.40,.39,.05,w*.405,.18,d*.70,1,"ball")
		p((i-.5)*w*.40,.39,.05,w*.38,.13,d*.66,1)
		for j in 3:q((i-.5)*w*.40+(j-1)*.17,.472,.10,.03,.012,.03,HONEY)
	for i in host.shape+3:
		var n:float=host.shape+3
		p(((i+.5)/n-.5)*w*.86,.66,-d*.36,w*.90/n,.46,.20,0,"ball")
	p(0,.60,-d*.40,w*.90,.40,.12,0)
	for s in [-1,1]:
		p(s*w*.45,.42,.02,.18,.36,d*.84,0)
		p(s*w*.45,.60,.02,.22,.15,d*.90,0,"disk" if false else "ball")
		petals(s*w*.45,.60,d*.455,.05,MILK if host.shape!=2 else ROSE)
	scallops(.12,d*.46,w*.90,12,.07)
	p(-.40,.60,-.02,.30,.30,.13,3,"ball",Vector3(-.3,.3,.15))
	motif(-.385,.61,.06,.055)
	p(.42,.58,-.03,.28,.27,.13,1,"ball",Vector3(-.3,-.35,-.1))
	face(.40/host.scale3.x,.59/host.scale3.y,.045/host.scale3.z,.06)

func beanbag(w:float,d:float,h:float):
	p(0,.19,.02,w,.38,d*.96,0,"ball")
	p(0,.35,-.10,w*.84,.46,d*.72,0,"ball")
	for i in 7:
		var t:=PI*(i+.5)/7
		p(cos(t)*w*.44,.10,sin(t)*d*.44,.10,.10,.10,1,"ball")
	for i in 6:
		var t:=TAU*i/6
		p(sin(t)*.20,.46-.02*cos(t),-.10+cos(t)*.16,.025,.24,.025,1,"ball",Vector3(cos(t)*.9,0,-sin(t)*.9))
	p(0,.60,-.12,.10,.05,.10,3,"ball")
	for s in [-1,1]:p(s*.17,.60,-.22,.15,.20,.07,0,"ball",Vector3(0,0,-s*.25))
	face(0,.30/host.scale3.y,.44/host.scale3.z,.13)
	motif(.26,.40,.27,.05)

func tv(w:float,d:float,h:float):
	feet(w*.40,d*.34,.10,.05)
	p(0,.21,0,w*.96,.24,d*.92,2)
	for s in [-1,1]:
		p(s*w*.235,.21,d*.455,w*.42,.17,.03,0)
		q(s*w*.235,.21,d*.50,.045,.045,.03,HONEY,"metal")
	p(0,.345,0,w,.03,d,1)
	for i in 3:p(-.34+i*.05,.40,.06,.035,.09,.12,[0,3,1][i])
	p(0,.655,-.02,w*.86,.60,d*.52,0)
	p(0,.655,.10,w*.80,.54,.07,1)
	p(0,.655,.130,.82,.48,.012,2)
	# Rounded corners, ears for an aerial and a dial with a face.
	for s in [-1,1]:
		for t in [-1,1]:p(s*w*.40,.655+t*.265,-.02,.12,.12,d*.54,0,"ball")
		p(s*.16,.985,-.05,.10,.20,.07,0,"ball",Vector3(0,0,-s*.35))
		p(s*.165,.985,-.015,.055,.13,.03,3,"ball",Vector3(0,0,-s*.35))
	for i in 5:p((i-2)*.085,.387,.145,.05,.022,.03,3,"ball")
	motif(w*.36,.905,.13,.045)

func gramophone(w:float,d:float,h:float):
	feet(w*.36,d*.36,.05,.05)
	p(0,.13,0,w*.78,.16,d*.78,2)
	p(0,.26,0,w*.92,.12,d*.92,0)
	p(0,.35,0,w*.80,.08,d*.80,0)
	p(0,.415,0,w*.94,.05,d*.94,1)
	for s in [-1,1]:
		for z in [-1,1]:p(s*w*.42,.27,z*d*.42,.06,.24,.06,3,"disk")
	motif(0,.265,d*.47,.05)
	p(0,.452,.02,.36,.02,.36,3,"disk")
	q(0,.466,.02,.32,.014,.32,COCOA)
	# Morning-glory horn: rings widening along a bent stem.
	for i in 9:
		var k:=i/8.
		p(.02,.50+.24*k,-.17+.17*k*k,.045+.05*k,.055,.045+.05*k,3,"disk",Vector3(.25+.5*k,0,0))
	for i in 8:
		var t:=TAU*i/8
		p(.02+cos(t)*.14,.80+sin(t)*.14,.06,.15,.15,.09,0 if i%2 else 1,"ball")
	p(.02,.80,.04,.24,.20,.24,0,"cone",Vector3(-PI*.5,0,0))
	q(.02,.80,.10,.09,.09,.04,HONEY)
	p(.15,.49,-.12,.03,.09,.03,3,"disk")
	p(.10,.52,-.04,.02,.02,.20,3,"box",Vector3(0,-.6,0))
	p(w*.47,.26,0,.07,.022,.022,3)
	q(w*.52,.29,0,.04,.05,.04,HONEY,"metal")

func fireplace(w:float,d:float,h:float):
	p(0,.05,.02,w,.10,d,1)
	for s in [-1,1]:
		p(s*w*.36,.55,-.02,w*.25,.90,d*.76,0)
		p(s*w*.36,.55,d*.37,.13,.80,.05,1)
		motif(s*w*.36,.80,d*.40,.055)
		for i in 3:p(s*w*.36,.26+i*.13,d*.395,.07,.07,.03,3,"ball")
	p(0,.85,-.02,w*.50,.30,d*.76,0)
	p(0,.42,-d*.36,w*.50,.72,.06,2)
	for j in 5:
		for i in 4:p((i-1.5+(j%2)*.5)*.15,.17+j*.13,-d*.31,.14,.11,.03,2 if (i+j)%2 else 3)
	for i in 9:
		var t:=PI*i/8
		p(cos(t)*w*.235,.50+sin(t)*.19,d*.36,.10,.10,.06,1,"ball")
	p(0,1.03,0,w*1.0,.07,d*.96,1)
	scallops(.975,d*.40,w*.92,11,.09)
	for s in [-1,1]:
		p(s*.09,.155,.05,.075,.075,.30,2,"disk",Vector3(PI*.5,s*.4,0))
	p(0,.205,.05,.07,.07,.30,2,"disk",Vector3(PI*.5,.9,0))
	p(-w*.32,1.12,0,.09,.12,.09,3,"disk")
	for i in 3:petals(-w*.32+(i-1)*.05,1.20+(i%2)*.03,.01,.035,ROSE if i%2 else MILK)
	p(w*.33,1.10,0,.07,.07,.07,1,"disk")
	q(w*.33,1.16,0,.025,.05,.025,HONEY)
	p(0,1.13,-.03,.16,.13,.05,2)
	face(0,1.13/host.scale3.y,.0/host.scale3.z,.10)
	for s in [-1,1]:
		p(s*.18,.90,d*.40,.09,.15,.05,3 if s>0 else 0,"ball")
		p(s*.18+.03,.83,d*.41,.10,.06,.05,3 if s>0 else 0,"ball")
		p(s*.18,.96,d*.40,.10,.05,.06,1,"ball")

func aquarium(w:float,d:float,h:float):
	feet(w*.42,d*.36,.08,.05)
	p(0,.30,0,w*.96,.42,d*.92,2)
	for s in [-1,1]:
		p(s*w*.235,.30,d*.455,w*.42,.33,.03,0)
		motif(s*w*.235,.31,d*.49,.05)
	p(0,.535,0,w,.05,d,1)
	p(0,.585,0,w*.88,.05,d*.76,3)
	for x in [-1,1]:
		for z in [-1,1]:p(x*w*.44,.80,z*d*.38,.03,.50,.03,1,"disk")
	p(0,1.055,0,w*.94,.04,d*.86,1)
	p(0,1.10,0,w*.60,.06,d*.5,0,"ball")
	# Sand, shells, weed and a small castle.
	for i in 12:q((i-5.5)*.066,.615,.05*sin(i*2.1),.085,.03,.10,Color("#F3DDB0") if i%3 else MILK)
	for i in 7:
		var x:=-.38+i*.055+(.25 if i>3 else 0.)
		for j in 3:q(x+.012*sin(j*2.+i),.65+j*.06,-.07+.03*(i%2),.030,.075,.022,LEAF if i%2 else MINT)
	p(.02,.68,-.02,.09,.13,.09,1,"disk")
	p(.02,.775,-.02,.11,.09,.11,0,"cone")
	p(.10,.655,.0,.07,.09,.07,1,"disk")
	p(.10,.725,.0,.09,.07,.09,0,"cone")
	q(.02,.665,.03,.035,.055,.02,COCOA)
	q(-.17,.64,.07,.07,.05,.05,ROSE)

func piano(w:float,d:float,h:float):
	p(0,.62,-d*.24,w,1.18,d*.42,0)
	p(0,h-.02,-d*.24,w*1.0,.05,d*.50,1)
	p(0,.60,d*.10,w*.96,.12,d*.52,0)
	p(0,.68,d*.13,w*.86,.03,d*.30,1)
	for i in 21:p((i-10)*.057,.70,d*.15,.052,.022,d*.27,1)
	for i in 20:
		if i%7 in [2,6]:continue
		q((i-9.5)*.057,.722,d*.09,.032,.03,.12,COCOA)
	p(0,.76,-.01,w*.90,.10,.03,0)
	for s in [-1,1]:
		p(s*w*.455,.33,d*.28,.075,.62,.075,2,"disk")
		p(s*w*.455,.06,d*.28,.11,.12,.11,3,"ball")
		p(s*w*.46,.72,d*.12,.07,.16,d*.44,2,"ball")
		p(s*w*.30,.98,d*.0,.035,.03,.12,3)
		p(s*w*.30,1.05,d*.05,.035,.11,.035,1,"disk")
		q(s*w*.30,1.125,d*.05,.02,.045,.02,HONEY)
	p(0,.98,-.015,.52,.30,.03,1,"box",Vector3(-.15,0,0))
	for i in 5:
		q(-.18+i*.09,.97+.04*sin(i*1.7),.012,.028,.022,.02,COCOA)
		q(-.17+i*.09,1.005+.04*sin(i*1.7),.010,.006,.07,.012,COCOA)
	motif(0,.38,-.0,.09)
	p(0,.05,.02,.24,.03,.10,3)
	scallops(1.17,-.02,w*.94,14,.07,3)
	p(.42,1.28,-d*.24,.10,.12,.10,3,"disk")
	for i in 3:petals(.42+(i-1)*.055,1.37+(i%2)*.035,-d*.24+.02,.04,MILK if i%2 else ROSE)

func arcade(w:float,d:float,h:float):
	p(0,.40,-.02,w*.92,.80,d*.80,0)
	p(0,1.12,-d*.12,w*.92,.72,d*.60,0)
	p(0,1.52,-.02,w*.96,.22,d*.78,1)
	p(0,.06,0,w*.98,.12,d*.92,2)
	for s in [-1,1]:
		p(s*w*.47,.80,-.02,.05,1.50,d*.80,3,"box")
		p(s*w*.47,1.55,.0,.07,.16,d*.82,3,"ball")
		for i in 3:motif(s*w*.36,.24+i*.20,d*.385,.03)
	p(0,1.115,.12,.50,.42,.02,2)
	p(0,.83,d*.32,w*.86,.09,d*.34,1,"box",Vector3(.20,0,0))
	p(-.15,.90,d*.33,.02,.10,.02,3,"disk")
	q(-.15,.965,d*.33,.065,.065,.065,ROSE)
	for i in 4:q(.05+(i%2)*.09,.895-.0*(i/2),d*.27+int(i/2)*.075,.05,.03,.05,Color(SWEETS[i+1]))
	p(0,.42,d*.385,.24,.28,.03,1)
	for s in [-1,1]:q(s*.05,.46,d*.41,.022,.055,.02,COCOA)
	q(0,.36,d*.41,.09,.03,.02,HONEY)
	for i in 9:p((i-4)*.064,1.43,d*.365,.036,.036,.03,3,"ball")
	face(0,1.525/host.scale3.y,(d*.375)/host.scale3.z,.13)
	for s in [-1,1]:p(s*.15,1.66,-.02,.12,.16,.08,1,"ball",Vector3(0,0,-s*.3))

func slide(w:float,d:float,h:float):
	for x in [-1,1]:
		p(x*w*.42,.56,-d*.44,.06,1.12,.06,2,"disk")
		p(x*w*.42,.50,-d*.22,.06,1.00,.06,2,"disk")
		p(x*w*.42,1.24,-d*.33,.05,.05,.46,3,"disk",Vector3(PI*.5,0,0))
		for z in [-d*.44,-d*.22]:
			p(x*w*.42,1.13,z,.05,.28,.05,3,"disk")
			p(x*w*.42,1.30,z,.09,.09,.09,3,"ball")
	p(0,.99,-d*.33,w*.86,.06,.46,1)
	for i in 5:p(0,.14+i*.19,-d*.475,w*.80,.05,.09,1 if i%2 else 3)
	# The chute: overlapping cushions along a soft S.
	for i in 19:
		var k:=i/18.
		var y:=.12+.88*(1.-smoothstep(0.,1.,k))
		var z:=lerpf(-.42,.86,k)
		var tilt:=.88*sin(PI*k)
		p(0,y,z,w*.74,.05,.115,0,"box",Vector3(tilt,0,0))
		for x in [-1,1]:p(x*w*.40,y+.055,z,.085,.12,.13,1 if i%2 else 3,"ball")
	p(0,.05,d*.44,w*.80,.10,.16,2)
	p(0,.30,-.02,.06,.60,.06,2,"disk")
	motif(0,1.38,-d*.44,.10)
	p(0,1.28,-d*.44,w*.80,.05,.05,3,"disk",Vector3(0,0,PI*.5))

func trampoline(w:float,d:float,h:float):
	for i in 8:
		var t:=TAU*i/8
		p(sin(t)*w*.42,.18,cos(t)*d*.42,.05,.36,.05,3,"disk")
		p(sin(t)*w*.42,.03,cos(t)*d*.42,.10,.06,.10,2,"ball")
	p(0,.365,0,w*.80,.03,d*.80,0,"disk")
	p(0,.383,0,w*.44,.012,d*.44,1,"disk")
	var petals_:int=5+host.shape
	for i in petals_:
		var t:=TAU*i/petals_
		q(sin(t)*.13,.392,cos(t)*.13,.15,.012,.15,ROSE if host.shape%2==0 else HONEY)
	for i in 28:
		var t:=TAU*i/28
		p(sin(t)*w*.435,.395,cos(t)*d*.435,.175,.085,.175,1 if i%2 else 3,"ball")
	for i in 14:
		var t:=TAU*(i+.5)/14
		p(sin(t)*w*.47,.31,cos(t)*d*.47,.13,.11,.05,0,"ball",Vector3(0,t,0))

func pony(w:float,d:float,h:float):
	for s in [-1,1]:
		for i in 11:
			var k:=(i-5)/5.
			p(s*w*.38,.035+k*k*.10,k*d*.45,.055,.05,.11,2,"box",Vector3(-k*.42,0,0))
		for z in [-1,1]:
			p(s*w*.27,.23,z*.21,.09,.36,.10,0,"ball",Vector3(z*-.12,0,s*.18))
			p(s*w*.33,.10,z*.23,.10,.07,.11,3,"ball")
	for z in [-1,1]:p(0,.10,z*.27,w*.78,.04,.05,2,"disk",Vector3(0,0,PI*.5))
	p(0,.46,-.02,w*.62,.30,.62,0,"ball")
	p(0,.62,.22,.18,.34,.20,0,"ball",Vector3(.45,0,0))
	p(0,.78,.31,.21,.21,.28,0,"ball",Vector3(.25,0,0))
	p(0,.735,.42,.16,.14,.13,1,"ball")
	for s in [-1,1]:
		p(s*.065,.905,.25,.055,.12,.04,0,"ball",Vector3(0,0,-s*.2))
		q(s*.103,.80,.385,.025,.05,.04,COCOA)
		q(s*.105,.815,.40,.01,.014,.014,MILK)
		q(s*.095,.755,.41,.03,.022,.05,ROSE)
		q(s*.03,.735,.485,.014,.018,.012,COCOA)
		p(s*.15,.70,.27,.13,.035,.035,3,"disk",Vector3(0,0,PI*.5))
	for i in 7:
		var k:=i/6.
		p(0,.90-.34*k,.20-.13*k,.085,.12,.11,3 if i%2 else 1,"ball")
	for i in 5:p(.02*sin(i*1.5),.50-.05*i,-.36-.025*i,.10,.12,.10,3 if i%2 else 1,"ball")
	p(0,.605,-.04,.30,.05,.30,1,"ball")
	p(0,.645,-.16,.26,.09,.06,3,"ball")
	for s in [-1,1]:motif(s*.0,.50,.30,.045)
	petals(.07,.90,.36,.03,MILK)

func tent(w:float,d:float,h:float):
	p(0,.02,0,w*.92,.04,d*.92,1,"disk")
	for i in 4:
		var t:=TAU*(i+.5)/4
		p(sin(t)*w*.31,h*.47,cos(t)*d*.31,.045,h*1.02,.045,2,"disk",Vector3(-cos(t)*.36,0,sin(t)*.36))
	# Three walls of leaning strips, the front parted like curtains.
	for side in 4:
		var turn:=TAU*side/4.
		for i in 9:
			var x:=(i-4)/4.
			if side==0 and absf(x)<.62:continue
			for j in 7:
				var k:=(j+.5)/7.
				var half:=lerpf(w*.45,.05,k)
				var at:=Vector3(x*half,.06+k*(h-.34),half).rotated(Vector3.UP,turn)
				p(at.x,at.y,at.z,half*.27+.012,(h-.34)/7.*1.16,.025,0 if i%2 else 1,"flat",Vector3(-.30,turn,0))
	for i in 9:
		var t:=TAU*i/9
		p(sin(t)*.10,h-.28,cos(t)*.10,.08,.08,.08,3,"ball")
	motif(0,h-.36,.17,.075)
	for i in 13:
		var k:=(i-6)/6.
		q(k*.42,.98-.0+.20*k*k+.0,.36-.05*absf(k),.055,.07,.03,Color(SWEETS[i%6]))
	p(0,.10,-.12,.60,.14,.50,3,"ball")
	p(-.26,.16,-.24,.32,.18,.24,1,"ball")
	p(.26,.17,-.22,.28,.20,.22,0,"ball")

func ballpit(w:float,d:float,h:float):
	p(0,.05,0,w*.90,.10,d*.90,1,"disk")
	for r in 3:
		for i in 22:
			var t:=TAU*(i+r*.5)/22
			p(sin(t)*w*.44,.09+r*.145,cos(t)*d*.44,.235,.17,.235,[0,1,3][r],"ball")
	for i in 11:
		var t:=TAU*i/11
		if i%2:petals(sin(t)*w*.485,.24,cos(t)*d*.485,.045,MILK)
	motif(0,.25,d*.470,.085)
	for i in 60:
		var t:=i*2.399
		var r:=sqrt((i+.5)/60.)*w*.37
		q(sin(t)*r,.33+.05*sin(i*1.9),cos(t)*r,.155,.155,.155,Color(SWEETS[i%6]),"trim")

func candy(w:float,d:float,h:float):
	p(0,.03,0,w*.90,.06,d*.90,2,"disk")
	p(0,.18,0,w*.20,.28,d*.20,3,"disk")
	for i in 6:
		var t:=TAU*i/6
		p(sin(t)*.14,.09,cos(t)*.14,.06,.06,.06,3,"ball")
	p(0,.47,0,w*.72,.32,d*.72,0,"disk")
	p(0,.33,0,w*.80,.04,d*.80,1,"disk")
	p(0,.63,0,w*.80,.05,d*.80,1,"disk")
	for i in 46:
		var t:=i*2.399
		var y:=-1.+2.*(i+.5)/46.
		if y>.62:continue
		var r:=sqrt(1.-y*y)
		q(sin(t)*r*.165,.84+y*.165,cos(t)*r*.165,.075,.075,.075,Color(SWEETS[i%6]))
	p(0,1.035,0,w*.52,.05,d*.52,3,"disk")
	p(0,1.10,0,w*.44,.12,d*.44,0,"ball")
	for s in [-1,1]:p(s*.10,1.15,0,.085,.15,.06,0,"ball",Vector3(0,0,-s*.3))
	p(0,.53,.17,.11,.11,.04,3,"disk",Vector3(PI*.5,0,0))
	p(0,.53,.195,.10,.025,.03,1)
	p(0,.42,.185,.13,.075,.07,3)
	q(0,.415,.222,.08,.045,.02,COCOA)
	motif(-.0,.475-.10,.185,.0001)
	face(0,1.10/host.scale3.y,(d*.215)/host.scale3.z,.10)

func telescope(w:float,d:float,h:float):
	for i in 3:
		var t:=TAU*i/3
		p(sin(t)*.19,.40,cos(t)*.19,.04,.86,.04,2,"disk",Vector3(-cos(t)*.42,0,sin(t)*.42))
		p(sin(t)*.36,.03,cos(t)*.36,.08,.06,.08,3,"ball")
	p(0,.42,0,.20,.025,.20,1,"disk")
	p(0,.80,0,.10,.12,.10,3,"disk")
	p(0,.86,0,.12,.12,.12,3,"ball")
	var lift:=PI*.5-.62
	for i in 4:
		var along:=-.26+i*.19
		p(0,.98+along*.58,along*.81,.12+i*.026,.21,.12+i*.026,0 if i%2 else 1,"disk",Vector3(lift,0,0))
	for i in 3:
		var along:=-.17+i*.19
		p(0,.98+along*.58,along*.81,.165+i*.022,.028,.165+i*.022,3,"disk",Vector3(lift,0,0))
	p(0,.98+.41*.58,.41*.81,.24,.05,.24,3,"disk",Vector3(lift,0,0))
	q(0,.98+.43*.58,.435*.81,.17,.10,.15,Color("#BFE3F2"))
	p(0,.80,-.27,.06,.10,.06,3,"disk",Vector3(lift,0,0))
	p(.10,1.02,.0,.035,.18,.035,3,"disk",Vector3(lift,0,0))
	star(-.10,1.02,.03,.05,HONEY)
	motif(0,.90,.10,.04)

# --- for the pets -------------------------------------------------------------
func pawprint(x,y,z,r,c:Color):
	q(x,y-r*.18,z,r*1.05,r*.86,r*.34,c)
	for i in 4:q(x+(i-1.5)*r*.46,y+r*(.62 if i in [1,2] else .34),z,r*.42,r*.52,r*.30,c)

# Ears tell the four shapes apart: cat, bear, bunny, and a bow for the last.
func ears(y,z,wide,r):
	for s in [-1,1]:
		match host.shape:
			0:
				p(s*wide,y+r*.55,z,r*1.15,r*1.5,r*.55,0,"cone",Vector3(0,0,-s*.30))
				p(s*wide,y+r*.45,z+r*.16,r*.62,r*.9,r*.34,1,"cone",Vector3(0,0,-s*.30))
			1:
				p(s*wide,y+r*.38,z,r*1.35,r*1.35,r*.62,0,"ball")
				p(s*wide,y+r*.38,z+r*.20,r*.80,r*.80,r*.40,1,"ball")
			2:
				p(s*wide*.72,y+r*1.15,z,r*.86,r*2.7,r*.55,0,"ball",Vector3(0,0,-s*.16))
				p(s*wide*.72,y+r*1.15,z+r*.18,r*.46,r*1.9,r*.32,1,"ball",Vector3(0,0,-s*.16))
	if host.shape==3:motif(0,y+r*.35,z+r*.2,r*.85)

func petbasket(w:float,d:float,h:float):
	p(0,.05,0,w*.86,.10,d*.86,2,"disk")
	# Two woven rows of fat braid, open at the front like a hug.
	for row in 3:
		for i in 26:
			var t:=TAU*(i+.5*(row%2))/26
			if cos(t)>.80 and row==2:continue
			p(sin(t)*w*.415,.075+row*.062,cos(t)*d*.40,.118,.080,.105,0 if (i+row)%2 else 3,"ball",Vector3(0,0,.35 if row%2 else -.35))
	p(0,.125,0,w*.74,.11,d*.72,1,"ball")
	for i in 12:
		var t:=TAU*i/12
		p(sin(t)*w*.30,.170,cos(t)*d*.28,.13,.055,.12,1,"ball")
	p(0,.182,-.02,w*.42,.05,d*.38,0,"ball")
	pawprint(0,.15,d*.415,.050,MILK)
	ears(.225,-d*.36,w*.25,.060 if host.shape==2 else .075)
	q(w*.20,.215,.10,.085,.07,.085,ROSE)
	q(w*.20,.215,.143,.03,.03,.02,MILK)

func pethouse(w:float,d:float,h:float):
	p(0,.03,0,w*.94,.06,d*.94,2)
	for s in [-1,1]:p(s*w*.41,.34,0,.06,.56,d*.78,0)
	p(0,.34,-d*.38,w*.80,.56,.06,0)
	for s in [-1,1]:p(s*w*.335,.34,d*.38,w*.19,.56,.06,0)
	p(0,.56,d*.38,w*.52,.13,.06,0)
	for i in 9: # an arch of round stones over the door
		var t:=PI*i/8
		p(cos(t)*w*.25,.36+sin(t)*.155,d*.415,.075,.075,.05,1,"ball")
	for s in [-1,1]:
		for i in 4:p(s*w*.25,.10+i*.075,d*.415,.075,.075,.05,1,"ball")
	p(0,.10,-.02,w*.66,.08,d*.60,1,"ball")
	p(0,.62,0,w*.86,.05,d*.84,1)
	# Roof tiles overlap in three rows of petals on each side.
	for s in [-1,1]:
		p(s*w*.235,.775,0,w*.60,.05,d*.92,3,"box",Vector3(0,0,-s*.62))
		for row in 4:
			for i in 6:p(s*(w*.430-row*.107),.670+row*.083,((i+.5)/6.-.5)*d*.90,.155,.045,d*.165,3 if (i+row)%2 else 0,"ball",Vector3(0,0,-s*.62))
	p(0,.70,-d*.36,w*.44,.20,.05,1)
	p(0,.70,d*.36,w*.44,.20,.05,1)
	motif(0,.735,d*.40,.050)
	for i in 7:p(0,.935,((i+.5)/7.-.5)*d*.90,.08,.07,d*.15,1,"ball")
	ears(.885,d*.30,w*.22,.062)
	p(w*.31,.86,-d*.18,.10,.24,.10,2)
	p(w*.31,.985,-d*.18,.13,.035,.13,3)
	for i in 5:
		q(-w*.355+i*.022,.075+.02*(i%2),d*.43,.045,.07,.045,LEAF)
	petals(-w*.36,.155,d*.44,.026,ROSE)
	petals(w*.36,.135,d*.44,.022,HONEY)
	q(w*.36,.085,d*.435,.09,.06,.05,LEAF)

func pettree(w:float,d:float,h:float):
	p(0,.035,0,w*.92,.07,d*.94,1,"disk")
	for post in [[-w*.24,-d*.10,1.02],[w*.24,-d*.06,.62]]:
		p(post[0],post[2]*.5+.05,post[1],.105,post[2],.105,2,"disk")
		for i in int(post[2]/.050): # rope wound round and round
			p(post[0],.10+i*.050,post[1],.128,.036,.128,3,"disk")
	p(w*.24,.70,-d*.06,w*.50,.06,d*.56,0,"disk")
	p(w*.24,.735,-d*.06,w*.44,.05,d*.50,1,"ball")
	for i in 14:
		var t:=TAU*i/14
		p(w*.24+sin(t)*w*.215,.695,-d*.06+cos(t)*d*.265,.09,.055,.08,1,"ball")
	# The top nest is a round face with ears.
	p(-w*.185,1.12,-d*.06,w*.56,.10,d*.62,0,"disk")
	for i in 18:
		var t:=TAU*i/18
		if cos(t)>.86:continue
		p(-w*.185+sin(t)*w*.255,1.19,-d*.06+cos(t)*d*.285,.105,.125,.10,0 if i%2 else 3,"ball")
	p(-w*.185,1.175,-d*.06,w*.44,.07,d*.48,1,"ball")
	for s in [-1,1]:p(-w*.185+s*w*.19,1.31,-d*.24,.12,.20 if host.shape!=2 else .32,.07,0,"ball" if host.shape!=0 else "cone",Vector3(0,0,-s*.2))
	# Steps like leaves, and a toy that swings.
	for i in 3:p(.02-i*.05,.24+i*.235,d*.17-i*.05,.25,.045,.19,1 if i%2 else 0,"ball")
	p(w*.40,.50,d*.14,.010,.34,.010,3,"disk")
	q(w*.40,.31,d*.14,.105,.105,.105,ROSE)
	star(w*.40,.31,d*.21,.026,HONEY)
	p(-w*.185,.93,d*.18,.010,.24,.010,3,"disk")
	q(-w*.185,.79,d*.18,.075,.06,.05,HONEY)
	q(-w*.155,.79,d*.18,.04,.055,.03,HONEY)
	for i in 6:
		var t:=TAU*i/6
		q(sin(t)*w*.37,.085,cos(t)*d*.37,.07,.035,.07,LEAF if i%2 else ROSE)
	motif(w*.24,.665,d*.235,.042)

func pettunnel(w:float,d:float,h:float):
	var n:=8
	for i in n: # a caterpillar of soft hoops
		var x:=((i+.5)/n-.5)*w*.92
		var big:=1.06 if i in [0,n-1] else (1. if i%2 else .95)
		for k in 12:
			var t:=PI*(-.12+1.24*k/11.)
			p(x,.26+sin(t)*.235*big,cos(t)*d*.385*big,w*.132,.125,.120,[0,1][i%2] if i not in [0,n-1] else 3,"ball")
	p(0,.03,0,w*.90,.05,d*.56,1)
	for i in n:p(((i+.5)/n-.5)*w*.90,.060,0,w*.09,.03,d*.50,0 if i%2 else 1,"ball")
	for i in 5:
		var x:=(i-2)*w*.19
		if host.shape==2:petals(x,.30,d*.445,.034,ROSE if i%2 else MILK)
		elif host.shape==1:star(x,.30,d*.445,.038,HONEY)
		elif host.shape==3:motif(x,.30,d*.440,.034)
		else:pawprint(x,.30,d*.450,.044,MILK)
	for s in [-1,1]: # its two feelers
		p(w*.40+s*.05,.538,s*.05,.018,.09,.018,3,"disk",Vector3(0,0,-s*.3))
		q(w*.40+s*.064,.576,s*.05,.05,.05,.05,ROSE)

func petbowls(w:float,d:float,h:float):
	p(0,.02,0,w*.98,.04,d*.94,1)
	scallops(.03,d*.44,w*.96,9,.05,0)
	for s in [-1,1]:
		var x:float=s*w*.235
		p(x,.085,-.01,.250,.10,.250,0 if s<0 else 3,"ball")
		p(x,.115,-.01,.255,.035,.255,1,"disk")
		q(x,.128,-.01,.200,.02,.200,WATER if s>0 else Color("#C98F58"))
		motif(x,.075,.112,.026)
		if s<0:
			for i in 15:
				var t:=i*2.4
				var r:=.018*sqrt(i)
				q(x+sin(t)*r,.145+.012*(i%3),-.01+cos(t)*r,.034,.026,.034,[Color("#D9A066"),Color("#F6CF6B"),Color("#EE8F86")][i%3])
	ears(.145,-d*.30,w*.30,.036)
	q(w*.235,.142,.02,.04,.012,.03,LEAF)
	q(w*.240,.150,.02,.018,.014,.018,ROSE)

func petbath(w:float,d:float,h:float):
	for x in [-1,1]:
		for z in [-1,1]:p(x*w*.30,.05,z*d*.28,.09,.10,.09,3,"ball")
	p(0,.22,0,w*.92,.30,d*.90,0,"ball")
	p(0,.30,0,w*.94,.12,d*.92,0,"disk")
	for i in 22:
		var t:=TAU*i/22
		p(sin(t)*w*.445,.365,cos(t)*d*.435,.115,.075,.095,1,"ball")
	q(0,.366,0,w*.80,.02,d*.76,WATER)
	for i in 26:
		var t:=i*2.4
		var r:=.24+.10*sqrt(i/26.)
		q(sin(t)*r*w,.385+.012*(i%3),cos(t)*r*d,.07+.02*(i%3),.06+.02*(i%3),.07+.02*(i%3),MILK if i%4 else Color("#E3D7FA"))
	pawprint(0,.225,d*.445,.055,MILK)
	# A goose-neck shower ending in a flower, and a shelf of tiny bottles.
	p(0,.62,-d*.44,.035,.60,.035,3,"disk")
	p(0,.90,-d*.36,.035,.035,.17,3,"disk",Vector3(PI*.5,0,0))
	for i in 8:
		var t:=TAU*i/8
		p(sin(t)*.062,.875,-d*.24+cos(t)*.062,.068,.03,.068,1,"ball")
	p(0,.872,-d*.24,.10,.035,.10,3,"disk")
	p(-w*.33,.44,-d*.40,.20,.025,.10,2)
	for i in 3:
		q(-w*.33+(i-1)*.062,.49,-d*.40,.045,.085,.045,[ROSE,LEAF,HONEY][i])
		q(-w*.33+(i-1)*.062,.54,-d*.40,.022,.024,.022,MILK)
	q(w*.26,.415,.02,.12,.085,.10,HONEY)
	q(w*.28,.475,.04,.075,.075,.075,HONEY)
	q(w*.285,.470,.085,.035,.018,.03,Color("#F2933F"))
	ears(.365,-d*.30,w*.34,.05)

# --- from the prize shelf of the little fair ---------------------------------------
# A row of round bulbs that takes the sweet colours in turn.
func bulbs(a:Vector3,b:Vector3,n:int,r:=.032):
	for i in n:
		var e:=a.lerp(b,i/float(n-1))
		q(e.x,e.y,e.z,r,r,r,Color(SWEETS[(i+host.shape)%6]) if i%2 else HONEY)

# A small sitting toy, seen from the front.
func toy(x,y,z,r,c:Color,kind:=0):
	q(x,y+r*.55,z,r*1.05,r*1.05,r*.95,c,"body")
	q(x,y+r*1.45,z+r*.05,r*1.15,r*1.0,r*1.0,c,"body")
	for k in [-1,1]:
		match kind%3:
			0:q(x+k*r*.40,y+r*2.00,z,r*.40,r*.40,r*.24,c,"body")
			1:q(x+k*r*.26,y+r*2.25,z,r*.26,r*.80,r*.22,c,"body",-k*.12)
			2:q(x+k*r*.40,y+r*1.98,z,r*.30,r*.52,r*.22,c,"body",-k*.5)
		q(x+k*r*.36,y+r*.20,z+r*.42,r*.40,r*.34,r*.50,c.lightened(.25),"body")
	q(x,y+r*.55,z+r*.38,r*.62,r*.70,r*.30,MILK,"body")
	face(x/host.scale3.x,(y+r*1.45)/host.scale3.y,(z+r*.56)/host.scale3.z,r*.62)

func clawcab(w:float,d:float,h:float):
	p(0,.05,0,w*.98,.10,d*.96,2)
	p(0,.40,0,w*.94,.62,d*.90,0)
	p(0,.735,0,w,.06,d*.98,1)
	for x in [-1,1]:
		for z in [-1,1]:
			p(x*w*.45,1.17,z*d*.43,.05,.86,.05,3,"disk")
			p(x*w*.45,.80,z*d*.43,.085,.07,.085,1,"ball")
			p(x*w*.45,1.56,z*d*.43,.085,.07,.085,1,"ball")
	p(0,1.17,-d*.44,w*.88,.82,.03,1)
	for i in 5:motif((i-2)*w*.17,1.36+.06*(i%2),-d*.41,.035)
	p(0,1.63,0,w,.13,d*.98,0)
	p(0,1.715,0,w*.90,.05,d*.88,1)
	scallops(1.56,d*.485,w*.96,8,.075,1)
	# The kind cloud and its rail.
	p(0,1.53,0,w*.86,.03,.03,3,"disk",Vector3(0,0,PI*.5))
	p(.08,1.45,.03,.018,.14,.018,3,"disk")
	for e in [[0,0,.17],[-.085,-.015,.12],[.085,-.015,.12],[-.04,.045,.11],[.045,.040,.10]]:q(.08+e[0],1.345+e[1],.03,e[2],e[2]*.86,e[2]*.86,MILK,"body")
	face(.08/host.scale3.x,1.34/host.scale3.y,.115/host.scale3.z,.085)
	for k in [-1,0,1]:q(.08+k*.055,1.245,.03,.024,.10,.03,HONEY,"metal",k*.35)
	# The heap of toys, in three rows, each with ears of its own.
	for r in 3:
		for i in 4-r%2:
			var x:float=(i-(1.5 if r%2==0 else 1.))*w*.205
			toy(x,.765+.055*(2-r),(r-1)*d*.235,.070,Color(SWEETS[(i*2+r+host.shape)%6]),i+r)
	# Front: buttons, a stick, and the little door where toys come out.
	p(0,.655,d*.475,w*.80,.055,.13,1,"box",Vector3(.22,0,0))
	p(-w*.22,.72,d*.49,.022,.10,.022,3,"disk")
	q(-w*.22,.785,d*.49,.065,.065,.065,ROSE)
	for i in 3:q(w*(.08+.12*i),.698,d*.495,.060,.034,.060,Color(SWEETS[i+1]))
	p(-w*.16,.33,d*.455,w*.42,.34,.03,1)
	p(-w*.16,.33,d*.470,w*.32,.25,.03,2,"ball")
	motif(-w*.16,.33,d*.500,.055)
	face((w*.25)/host.scale3.x,.36/host.scale3.y,(d*.462)/host.scale3.z,.16)
	bulbs(Vector3(-w*.44,1.63,d*.50),Vector3(w*.44,1.63,d*.50),9)
	ears(1.735,0,w*.30,.105)
	motif(0,1.80,d*.10,.085)

func pinball(w:float,d:float,h:float):
	for x in [-1,1]:
		for z in [-1,1]:
			p(x*w*.40,.34,z*d*.41,.065,.66,.065,3,"disk",Vector3(0,0,0))
			p(x*w*.40,.035,z*d*.41,.10,.07,.10,1,"ball")
	p(0,.735,.02,w*.94,.16,d*.92,1,"box",Vector3(.075,0,0))
	p(0,.805,.02,w*.80,.05,d*.80,0,"box",Vector3(.075,0,0))
	for k in [-1,1]:p(k*w*.455,.815,.02,.05,.085,d*.94,1,"box",Vector3(.075,0,0))
	p(0,.775,d*.475,w*.94,.10,.05,1)
	# The play field tips toward her: z in -d/2..d/2, a little higher at the back.
	var at:=func(x:float,z:float,up_:float)->Vector3:return Vector3(x*w*.40,.838-(z*d*.40)*.075+up_,.02+z*d*.40)
	for e in [[-.45,-.42,0],[.42,-.50,1],[0,-.10,2]]:
		var c:Vector3=at.call(e[0],e[1],.0)
		p(c.x,c.y+.022,c.z,.055,.045,.055,1,"disk")
		q(c.x,c.y+.058,c.z,.115,.060,.115,Color(SWEETS[e[2]*2]),"body")
		for i in 5:q(c.x+cos(TAU*i/5.)*.034,c.y+.082,c.z+sin(TAU*i/5.)*.034,.018,.012,.018,MILK)
	for k in [-1,1]:
		var c:Vector3=at.call(k*.34,.70,.012)
		p(c.x,c.y,c.z,.150,.026,.040,3,"ball",Vector3(0,k*.42,0))
		q(c.x+k*.055,c.y+.012,c.z-.022,.040,.034,.040,HONEY)
		for i in 5:
			var g:Vector3=at.call(k*.90,-.70+i*.30,.014)
			q(g.x,g.y,g.z,.028,.028,.028,Color(SWEETS[(i+host.shape)%6]))
	for i in 9:
		var s:Vector3=at.call(sin(i*2.4)*.66,-.80+i*.17,.004)
		q(s.x,s.y,s.z,.030,.008,.030,HONEY if i%2 else MILK)
	var b:Vector3=at.call(.16,.34,.018)
	q(b.x,b.y,b.z,.044,.044,.044,Color("#EDEBF2"),"metal")
	p(w*.40,.76,d*.53,.03,.03,.12,3,"disk",Vector3(PI*.5,0,0))
	q(w*.40,.76,d*.585,.055,.055,.045,ROSE)
	# The back board: a sleeping moon over soft hills.
	p(0,1.10,-d*.43,w,.52,.12,0)
	p(0,1.10,-d*.375,w*.84,.42,.03,2)
	q(-.10,1.13,-d*.355,.22,.22,.04,HONEY)
	face(-.10/host.scale3.x,1.13/host.scale3.y,(-d*.355+.022)/host.scale3.z,.12)
	for i in 5:star(.05+.055*i,1.21-.045*absf(i-2),-d*.352,.022,MILK)
	for i in 4:q((i-1.5)*.145,.945,-d*.352,.19,.09,.03,Color(SWEETS[(i+2)%6]),"body")
	bulbs(Vector3(-w*.45,1.345,-d*.36),Vector3(w*.45,1.345,-d*.36),9,.030)
	ears(1.36,-d*.43,w*.32,.036)

func airhockey(w:float,d:float,h:float):
	for x in [-1,1]:
		for z in [-1,1]:
			p(x*w*.33,.33,z*d*.36,.13,.66,.13,1,"disk")
			p(x*w*.33,.05,z*d*.36,.19,.10,.19,3,"ball")
	p(0,.60,0,w*.90,.14,d*.92,0)
	p(0,.70,0,w*.98,.10,d*.98,1)
	p(0,.755,0,w*.84,.02,d*.88,1)
	for k in [-1,1]:
		p(k*w*.455,.78,0,.075,.075,d*.94,0,"ball")
		p(k*w*.29,.78,d*.462,w*.30,.075,.075,0,"ball")
		p(k*w*.29,.78,-d*.462,w*.30,.075,.075,0,"ball")
		q(0,.768,k*d*.415,w*.26,.006,.060,COCOA)
	for i in 21:q((i-10)*w*.038,.7675,0,.022,.005,.014,ROSE)
	for i in 26:q(cos(TAU*i/26.)*.13,.7675,sin(TAU*i/26.)*.13,.018,.005,.018,ROSE)
	for i in 7:
		for j in 11:
			if absf(j-5)>1 and (i+j)%2:q((i-3)*w*.115,.7665,(j-5)*d*.074,.010,.004,.010,MILK)
	for k in [-1,1]: # two paw mallets and a macaron
		p(k*.10,.788,k*d*.30,.125,.035,.125,3 if k<0 else 1,"disk")
		q(k*.10,.830,k*d*.30,.060,.075,.060,Color(SWEETS[0 if k<0 else 3]),"body")
		for i in 3:q(k*.10+(i-1)*.022,.868,k*d*.30-.004,.018,.012,.018,MILK)
	for i in 2:q(-.06,.776+i*.020,.10,.080,.018,.080,Color(SWEETS[2]),"body")
	q(-.06,.786,.10,.072,.010,.072,MILK)
	# An arch with the score at the far end.
	for k in [-1,1]:p(k*w*.40,.88,-d*.455,.045,.26,.045,3,"disk")
	p(0,.955,-d*.455,w*.70,.13,.07,0)
	for k in [-1,1]:
		q(k*w*.16,.955,-d*.425,.085,.085,.020,MILK)
		for i in 3:q(k*w*.16+(i-1)*.022,.955,-d*.415,.014,.014,.010,Color(SWEETS[1+i]))
	motif(0,.955,-d*.415,.040)
	for k in [-1,1]:
		for i in 4:motif(k*w*.462,.61,(i-1.5)*d*.21,.040)
	face(0,.60/host.scale3.y,(d*.465)/host.scale3.z,.18)

func dancefloor(w:float,d:float,h:float):
	p(0,.05,0,w*.98,.10,d*.98,0)
	p(0,.11,0,w*.92,.03,d*.90,1)
	for i in 5:
		for j in 4:
			var c:=Color(SWEETS[(i+j*2+host.shape)%6]).lightened(.25)
			q((i-2)*w*.175,.128,(j-1.5)*d*.205+.03,w*.165,.018,d*.19,c)
			if (i+j)%2==0:q((i-2)*w*.175,.138,(j-1.5)*d*.205+.03,.07,.008,.07,MILK)
	scallops(.055,d*.49,w*.96,12,.075,1)
	bulbs(Vector3(-w*.45,.125,d*.455),Vector3(w*.45,.125,d*.455),13,.036)
	for k in [-1,1]:
		p(k*w*.46,.86,-d*.42,.07,1.56,.07,3,"disk")
		p(k*w*.46,1.66,-d*.42,.12,.12,.12,1,"ball")
		# Curtains gathered with a tie.
		for i in 5:
			p(k*w*(.42-.040*i),1.20,-d*.41,.080,.78,.075,0 if i%2 else 1,"ball",Vector3(0,0,k*.055*i))
			p(k*w*(.425-.016*i),.52,-d*.41,.070,.78,.075,0 if i%2 else 1,"ball",Vector3(0,0,-k*.030*i))
		p(k*w*.40,.84,-d*.37,.20,.05,.05,3,"ball")
		motif(k*w*.39,.84,-d*.345,.045)
		# Speakers with round cheeks.
		p(k*w*.37,.30,-d*.27,.24,.36,.20,2)
		q(k*w*.37,.36,-d*.185,.17,.17,.05,COCOA)
		q(k*w*.37,.36,-d*.165,.085,.085,.05,Color(SWEETS[1]))
		q(k*w*.37,.205,-d*.180,.085,.085,.04,COCOA)
	p(0,1.55,-d*.42,w*.92,.11,.09,0)
	for i in 9:p((i-4)*w*.103,1.475,-d*.40,w*.112,.17,.06,1 if i%2 else 0,"ball")
	# A mirror ball made of small round panes.
	p(0,1.42,-d*.20,.012,.22,.012,3,"disk")
	p(0,1.535,-d*.31,.03,.03,d*.24,3,"disk",Vector3(PI*.5,0,0))
	q(0,1.24,-d*.20,.17,.17,.17,Color("#DCE4F2"),"metal")
	for i in 34:
		var y:=1.-2.*(i+.5)/34.
		var r:=sqrt(1.-y*y)
		q(sin(i*2.4)*r*.085,1.24+y*.085,-d*.20+cos(i*2.4)*r*.085,.030,.030,.030,MILK if i%3 else Color(SWEETS[i%6]).lightened(.3),"metal")
	bulbs(Vector3(-w*.42,1.56,-d*.365),Vector3(w*.42,1.56,-d*.365),11,.036)
	motif(0,1.66,-d*.40,.075)

func kartseat(w:float,d:float,h:float):
	for x in [-1,1]:
		for z in [-1,1]:
			p(x*w*.42,.15,z*d*.33,.13,.30,.30,2,"disk",Vector3(0,0,PI*.5))
			q(x*w*.488,.15,z*d*.33,.030,.17,.17,MILK)
			for i in 5:q(x*w*.498,.15+cos(TAU*i/5.)*.052,z*d*.33+sin(TAU*i/5.)*.052,.018,.040,.040,Color(SWEETS[(i+host.shape)%6]))
			q(x*w*.502,.15,z*d*.33,.022,.050,.050,HONEY)
	# Two shells with cream between them.
	p(0,.20,0,w*.76,.17,d*.94,0,"ball")
	p(0,.27,0,w*.74,.10,d*.92,1,"ball")
	for i in 30:
		var a:=TAU*i/30.
		p(sin(a)*w*.365,.265,cos(a)*d*.452,.075,.055,.075,0,"ball")
	p(0,.34,0,w*.74,.15,d*.90,0,"ball")
	p(0,.42,-.06,w*.50,.05,d*.42,1,"ball")
	p(0,.445,-.06,w*.42,.045,d*.34,3,"ball")
	# The padded back wears her motif.
	p(0,.58,-d*.27,w*.56,.42,.13,1,"ball",Vector3(-.14,0,0))
	p(0,.59,-d*.225,w*.42,.30,.10,3,"ball",Vector3(-.14,0,0))
	motif(0,.62,-d*.172,.065)
	for i in 9:
		var a:=PI*i/8.
		p(cos(a)*w*.285,.60+sin(a)*.185,-d*.275,.07,.07,.07,0,"ball")
	# Wheel, bonnet and a happy front.
	p(0,.47,d*.17,.035,.24,.035,3,"disk",Vector3(-.55,0,0))
	for i in 14:
		var a:=TAU*i/14.
		q(cos(a)*.105,.565+sin(a)*.085,d*.115-sin(a)*.055,.042,.042,.042,ROSE if i%2 else MILK)
	q(0,.565,d*.115,.05,.05,.03,HONEY)
	face(0,.315/host.scale3.y,(d*.452)/host.scale3.z,.24)
	for k in [-1,1]:
		q(k*w*.25,.33,d*.375,.095,.095,.06,HONEY)
		q(k*w*.25,.33,d*.400,.055,.055,.04,MILK)
		p(k*w*.13,.30,-d*.47,.055,.055,.12,3,"disk",Vector3(PI*.5,0,0))
	ears(.40,d*.30,w*.17,.085)
	motif(0,.445,d*.30,.045)

func popcart(w:float,d:float,h:float):
	for k in [-1,1]:
		p(k*w*.30,.22,d*.36,.44,.44,.045,3,"disk",Vector3(PI*.5,0,0))
		p(k*w*.30,.22,d*.375,.36,.36,.045,1,"disk",Vector3(PI*.5,0,0))
		for i in 8:q(k*w*.30+cos(TAU*i/8.)*.115,.22+sin(TAU*i/8.)*.115,d*.415,.16,.022,.020,HONEY,"trim",TAU*i/8.)
		motif(k*w*.30,.22,d*.432,.036)
		p(k*w*.30,.10,-d*.34,.05,.20,.05,3,"disk")
		q(k*w*.30,.03,-d*.34,.075,.06,.075,HONEY)
	p(0,.62,0,w*.86,.40,d*.72,0)
	for i in 8:p((i-3.5)*w*.105,.62,d*.365,w*.052,.38,.020,1,"flat")
	p(0,.835,0,w*.92,.05,d*.82,1)
	p(-w*.485,.74,0,.03,.03,d*.60,3,"disk",Vector3(PI*.5,0,0))
	for z in [-1,1]:p(-w*.455,.74,z*d*.26,.08,.03,.03,3,"disk",Vector3(0,0,PI*.5))
	# The glass box: posts, a heap of corn, and the copper pot above it.
	for x in [-1,1]:
		for z in [-1,1]:p(x*w*.36,1.10,z*d*.29,.035,.50,.035,3,"disk")
	p(0,1.10,-d*.30,w*.72,.48,.025,1)
	for i in 74:
		var a:=i*2.4
		var r:=sqrt(i/74.)
		q(cos(a)*r*w*.31,.885+.17*(1.-r*r)+.012*(i%3),sin(a)*r*d*.23,.062,.054,.060,[Color("#FFF3C9"),Color("#FFE08A"),MILK][i%3],"body")
	p(.10,1.235,0,.21,.13,.20,3,"ball")
	q(.10,1.300,0,.17,.03,.16,Color("#F6C98A"),"metal")
	for i in 6:q(.10+cos(i*1.3)*.055,1.318+.010*(i%2),sin(i*1.3)*.050,.045,.040,.045,Color("#FFF3C9"),"body")
	# Striped roof with a scalloped edge.
	p(0,1.375,0,w*.84,.05,d*.76,1)
	for i in 9:
		var x:=(i-4)*w*.108
		p(x,1.47-.0045*(i-4)*(i-4),0,w*.112,.17-.008*absf(i-4),d*.90,0 if i%2 else 1,"ball")
		p(x,1.385,d*.42,w*.108,.12,.06,1 if i%2 else 0,"ball")
	motif(0,1.60,0,.080)
	for k in [-1,1]:motif(k*w*.19,1.545,.05,.040)
	# A sign with a face, and paper bags waiting.
	p(-w*.17,.64,d*.385,w*.40,.22,.03,1,"ball")
	face((-w*.17)/host.scale3.x,.64/host.scale3.y,(d*.385+.020)/host.scale3.z,.17)
	for i in 3:
		p(w*(.14+.11*i),.905,d*.33,.085,.12,.065,0 if i%2 else 1)
		for j in 4:q(w*(.14+.11*i)+(j-1.5)*.020,.975+.008*(j%2),d*.33,.036,.032,.044,Color("#FFF3C9"),"body")

func prizecase(w:float,d:float,h:float):
	p(0,.06,0,w*.98,.12,d*.96,2)
	p(0,.90,-d*.42,w*.92,1.58,.05,1)
	for k in [-1,1]:
		p(k*w*.455,.90,0,.06,1.60,d*.84,0)
		for i in 4:motif(k*w*.455,.33+i*.395,d*.435,.030)
	for i in 4:
		p(0,.135+i*.395,0,w*.90,.045,d*.84,0)
		scallops(.120+i*.395,d*.425,w*.86,7,.045,3)
	p(0,1.70,0,w,.12,d*.94,0)
	# Three shelves: plush friends, cups, and small wonders.
	for i in 4:toy((i-1.5)*w*.205,.165,.02,.088,Color(SWEETS[(i+host.shape)%6]),i)
	for i in 3:
		var x:=(i-1)*w*.27
		p(x,.590,0,.13,.045,.13,[0,2,1][i],"disk")
		q(x,.630,0,.045,.05,.045,HONEY,"metal")
		q(x,.710,0,.155,.13,.135,HONEY,"metal")
		q(x,.755,0,.150,.03,.135,Color("#FFE7A6"),"metal")
		for k in [-1,1]:q(x+k*.092,.715,0,.030,.085,.030,HONEY,"metal",k*.25)
		motif(x,.708,.072,.030)
		q(x,.795,0,.070,.070,.070,Color(SWEETS[i*2]),"body")
	for i in 5:
		var x:=(i-2)*w*.165
		if i%2==0:toy(x,.955,.02,.068,Color(SWEETS[(i+2+host.shape)%6]),i/2+1)
		else:
			p(x,.985,.0,.10,.06,.10,3,"disk")
			q(x,1.065,0,.125,.125,.125,Color("#CDE8F6"))
			q(x,1.035,.035,.080,.050,.060,MILK)
			q(x,1.075,.048,.030,.045,.030,Color(SWEETS[i]))
	for i in 4:
		var x:=(i-1.5)*w*.205
		p(x,1.405,0,.14,.12,.12,[0,2,3,1][i])
		q(x,1.405,.062,.022,.12,.010,MILK)
		q(x,1.470,0,.145,.014,.022,MILK)
		for k in [-1,1]:q(x+k*.026,1.490,0,.050,.036,.026,ROSE if i%2 else HONEY,"trim",k*.5)
	bulbs(Vector3(-w*.45,1.70,d*.48),Vector3(w*.45,1.70,d*.48),9)
	ears(1.76,0,w*.34,.050)
	motif(0,1.80,.03,.060)

# --- for making things by hand -----------------------------------------------------
# A spool of thread standing up, or lying along x.
func spool(x,y,z,r,c:Color,lying:=false):
	var turn:=Vector3(0,0,PI*.5) if lying else Vector3.ZERO
	for k in [-1,1]:
		if lying:p(x+k*r*.95,y,z,r*.34,r*1.9,r*1.9,1,"disk",turn)
		else:p(x,y+k*r*.95,z,r*1.9,r*.34,r*1.9,1,"disk")
	for k in 4:
		var e:float=(k-1.5)*r*.42
		if lying:q(x+e,y,z,r*.50,r*1.65,r*1.65,c.lightened(.10*(k%2)),"body")
		else:q(x,y+e,z,r*1.65,r*.50,r*1.65,c.lightened(.10*(k%2)),"body")

# A ball of yarn: three turns of thread around it, and a loose end.
func yarn(x,y,z,r,c:Color,tail:=0.):
	q(x,y,z,r*2.,r*2.,r*2.,c,"body")
	for k in 3:q(x+(k-1)*r*.30,y+(k-1)*r*.22,z+r*.86,r*.30,r*1.15,r*.24,c.lightened(.22),"body",(k-1)*.35+.6)
	if tail!=0.:
		for k in 5:q(x+tail*(r*1.1+k*r*.30),y-r*.86+sin(k*1.7)*r*.10,z+r*.4,r*.40,r*.16,r*.18,c.lightened(.12),"body")

func sewtable(w:float,d:float,h:float):
	var top:=.70
	# Curly iron legs with a treadle between them.
	for k in [-1,1]:
		p(k*w*.40,.03,0,.10,.06,d*.84,3)
		for z in [-1,1]:
			p(k*w*.40,.34,z*d*.22,.045,.64,.045,3,"disk")
			p(k*w*.40,.10,z*d*.36,.07,.07,.07,3,"ball")
		motif(k*w*.40,.40,d*.27,.060)
	p(0,.13,.04,w*.52,.035,d*.34,1,"box",Vector3(-.12,0,0))
	for i in 5:p((i-2)*w*.10,.155,.05,.030,.020,d*.28,0,"box",Vector3(-.12,0,0))
	p(0,.34,-d*.24,w*.76,.035,.035,3,"disk",Vector3(0,0,PI*.5))
	p(0,top,0,w*.96,.06,d*.92,0)
	scallops(top-.035,d*.455,w*.94,12,.075,1)
	# Two little drawers, one open with ribbon spilling out.
	for k in [-1,1]:
		var out:float=.07 if k==1 else 0.
		p(k*w*.33,top-.11,.02+out,w*.25,.15,d*.72,1)
		motif(k*w*.33,top-.11,d*.385+out,.034)
	for i in 6:q(w*(.27+.018*i),top-.03-.018*i,d*.40+.012*i,.045,.05,.03,Color(SWEETS[0]),"body",i*.5)
	# The machine: a sleeping cat with a needle for a whisker.
	var y:float=top+.03
	p(-.02,y+.03,-.02,.52,.06,.22,2)
	p(.17,y+.17,-.02,.13,.26,.15,0,"box")
	p(.17,y+.30,-.02,.15,.12,.17,0,"ball")
	p(-.01,y+.285,-.02,.40,.11,.14,0,"box")
	p(-.20,y+.25,-.02,.17,.20,.17,0,"ball")
	p(-.20,y+.10,.0,.012,.14,.012,3,"disk")
	p(-.20,y+.07,.0,.07,.012,.05,3)
	face(-.20/host.scale3.x,(y+.26)/host.scale3.y,.064/host.scale3.z,.062)
	for k in [-1,1]:
		q(-.20+k*.048,y+.345,-.02,.050,.070,.036,accent,"body",-k*.35)
		q(-.20+k*.048,y+.340,-.005,.026,.040,.020,ROSE,"body",-k*.35)
	motif(.02,y+.285,.056,.034)
	p(.265,y+.24,-.02,.035,.17,.17,3,"disk",Vector3(0,0,PI*.5))
	p(.290,y+.24,-.02,.030,.09,.09,1,"disk",Vector3(0,0,PI*.5))
	spool(.05,y+.395,-.02,.036,Color(SWEETS[2]))
	spool(.14,y+.415,-.02,.030,Color(SWEETS[4]))
	# Gingham on its way through, and what a sewing table collects.
	for i in 6:
		for j in 3:p(-.20+(i-2.5)*.048-.03,y+.066+.004*((i+j)%2),.085+j*.048,.048,.010,.048,0 if (i+j)%2 else 1,"flat")
	for i in 5:q(-.20+(i-2)*.048-.03,y+.035-.012*absf(i-2),.225,.052,.06,.02,ROSE if i%2 else MILK,"body")
	q(-w*.38,y+.05,.10,.12,.09,.12,ROSE,"body")
	q(-w*.38,y+.105,.10,.045,.035,.045,LEAF,"body")
	for i in 5:
		q(-w*.38+cos(i*1.3)*.035,y+.115,.10+sin(i*1.3)*.035,.006,.05,.006,MILK,"metal")
		q(-w*.38+cos(i*1.3)*.035,y+.142,.10+sin(i*1.3)*.035,.016,.016,.016,Color(SWEETS[i]))
	for i in 3:spool(-w*.40+i*.075,y+.040,-d*.32,.034,Color(SWEETS[(i*2+host.shape)%6]))
	q(w*.36,y+.05,.14,.13,.10,.13,Color("#CFE8F4"),"body")
	for i in 9:q(w*.36+cos(i*2.4)*.04,y+.095+.006*(i%3),.14+sin(i*2.4)*.04,.034,.018,.034,Color(SWEETS[i%6]))
	toy(w*.39,y+.0,-d*.24,.060,contrast,host.shape)

func potwheel(w:float,d:float,h:float):
	# A splash tray like a big flower, on a drum with a face.
	p(-.06,.05,-.02,.56,.10,.56,2,"disk")
	p(-.06,.26,-.02,.46,.36,.46,0,"disk")
	for i in 12:
		var a:=TAU*i/12.
		p(-.06+cos(a)*.215,.26,-.02+sin(a)*.215,.055,.34,.055,1 if i%2 else 0,"ball")
	p(-.06,.46,-.02,.62,.05,.62,1,"disk")
	for i in 14:
		var a:=TAU*i/14.
		p(-.06+cos(a)*.315,.50,-.02+sin(a)*.315,.135,.10,.135,0 if i%2 else 1,"ball")
	p(-.06,.52,-.02,.34,.04,.34,3,"disk")
	face(-.06/host.scale3.x,.28/host.scale3.y,.235/host.scale3.z,.085)
	# The pot in the making is a different one on each wheel.
	var clay:=Color("#D9A184")
	var wide:Array=[[.20,.25,.27,.24,.17,.13,.17],[.15,.20,.25,.28,.30,.31,.32],[.17,.17,.18,.19,.20,.21,.22],[.24,.28,.28,.22,.13,.12,.20]][host.shape]
	for i in 7:q(-.06,.565+i*.045,-.02,wide[i],.062,wide[i],clay.lightened(.05*(i%2)),"body")
	q(-.06,.865,-.02,wide[6]*.80,.026,wide[6]*.80,COCOA.lightened(.15),"body")
	motif(-.06,.565+.10,-.02+wide[2]*.5,.036)
	for k in [-1,1]:
		if host.shape==3:
			for i in 4:q(-.06+k*(.13+.035*sin(i*.95)),.70+i*.042,-.02,.040,.052,.040,clay,"body")
		if host.shape==2:q(-.06+k*.075,.885,-.02,.065,.090,.05,clay,"body",-k*.3)
	# Pedal, stool, water bowl, tools and a proud little row of finished cups.
	p(.10,.04,.30,.13,.045,.15,3,"box",Vector3(-.2,0,0))
	p(.33,.30,.22,.24,.06,.24,0,"disk")
	q(.33,.345,.22,.23,.07,.23,contrast,"body")
	for i in 3:p(.33+cos(TAU*i/3.)*.085,.14,.22+sin(TAU*i/3.)*.085,.035,.28,.035,2,"disk")
	p(.32,.30,-.24,.22,.60,.22,2,"disk")
	p(.32,.61,-.24,.27,.04,.27,1,"disk")
	p(.32,.66,-.24,.18,.09,.18,0,"disk")
	q(.32,.70,-.24,.155,.02,.155,WATER)
	for i in 3:
		q(.27+i*.045,.77,-.27,.014,.17,.014,HONEY,"metal",(i-1)*.18)
		q(.27+i*.045+(1-i)*.016,.86,-.27,.036,.044,.020,[MILK,ROSE,MINT][i],"body",(i-1)*.18)
	for i in 3:
		var at:=Vector3(-.40+i*.085,.05,.34-.05*absf(i-1))
		q(at.x,at.y,at.z,.075,.095,.075,Color(SWEETS[(i+host.shape)%6]),"body")
		q(at.x,at.y+.045,at.z,.058,.018,.058,COCOA,"body")

func yarnnook(w:float,d:float,h:float):
	p(0,.05,0,w*.98,.10,d*.94,2)
	p(0,.80,-d*.40,w*.92,1.34,.05,1)
	for k in [-1,1]:
		p(k*w*.45,.78,-.02,.065,1.42,d*.80,0)
		p(k*w*.45,1.50,-.02,.10,.09,.10,3,"ball")
		for i in 3:motif(k*w*.45,.40+i*.42,d*.385,.032)
	for i in 3:p(0,.52+i*.34,-.02,w*.86,.040,d*.76,0)
	p(0,1.47,-.02,w*.94,.07,d*.82,0)
	scallops(1.425,d*.375,w*.88,9,.085,3)
	# Pigeonholes full of yarn, no two neighbors the same colour.
	for row in 3:
		for i in 5:
			var c:=Color(SWEETS[(i*2+row+host.shape)%6])
			yarn((i-2)*w*.166,.615+row*.34,.0,.070,c)
			if (i+row)%2:yarn((i-2)*w*.166+.02,.725+row*.34,-.03,.050,Color(SWEETS[(i*2+row+3)%6]))
	# A basket below with a scarf on the needles, and a kitten who is helping.
	for i in 3:p(-w*.20,.135+i*.065,.05,w*.42+.015*i,.075,d*.62+.015*i,1 if i%2 else 3,"ball")
	yarn(-w*.30,.33,.06,.080,Color(SWEETS[0]))
	yarn(-w*.13,.32,.02,.075,Color(SWEETS[4]))
	for k in [-1,1]:
		q(-w*.20+k*.05,.40,.12,.016,.24,.016,HONEY,"metal",k*.55)
		q(-w*.20-k*.012,.495,.12,.036,.036,.036,ROSE)
	for j in 6:
		for i in 4:q(-w*.20+(i-1.5)*.036,.345-j*.036,.165+.010*j,.040,.040,.024,contrast if (j/2)%2 else accent,"body")
	toy(w*.20,.10,.05,.105,Color("#F3D9BE"),0)
	yarn(w*.35,.155,.10,.055,Color(SWEETS[2]),-1.)
	for i in 5:q(w*(.18-.20*i+.22),1.36+.012*absf(i-2),d*.40,.060,.075,.02,Color(SWEETS[(i+1)%6]),"body")

func painteasel(w:float,d:float,h:float):
	# Three legs, a tray, and a canvas that is almost done.
	for k in [-1,1]:
		p(k*w*.30,.70,.08,.055,1.38,.055,2,"box",Vector3(-.10,0,k*.10))
		p(k*w*.375,.035,.145,.085,.07,.085,3,"ball")
	p(0,.70,-.18,.050,1.36,.050,2,"box",Vector3(.22,0,0))
	p(0,.035,-.325,.080,.07,.080,3,"ball")
	p(0,1.40,.0,.09,.24,.05,2)
	motif(0,1.50,.045,.050)
	p(0,.52,.17,w*.80,.045,.15,0)
	scallops(.495,.245,w*.78,8,.055,1)
	var y:float=.95
	p(0,y,.115,.70,.76,.040,1,"box")
	p(0,y,.135,.64,.70,.030,3,"box")
	# The four paintings: a sunny hill, a night sea, a flower field, a cake.
	var sky:Color=[Color("#8CC8EC"),Color("#5C6BB0"),Color("#F8BE92"),Color("#F2A5BD")][host.shape]
	var land:Color=[Color("#8FCB8A"),Color("#7FC3DE"),Color("#A8D58F"),Color("#C9B0EE")][host.shape]
	for i in 4:
		for j in 4:q((i-1.5)*.140,y-.02+j*.100,.178+.002*((i+j)%2),.250,.190,.016,sky.lightened(.04*j),"body")
	for i in 5:q((i-2)*.115,y-.17+.028*sin(i*1.4),0.190,0.200,.24,.014,land.lightened(.06*(i%2)),"body")
	match host.shape:
		0:
			q(.17,y+.21,0.198,.13,.13,.014,HONEY)
			for i in 8:q(.17+cos(TAU*i/8.)*.095,y+.21+sin(TAU*i/8.)*.095,0.198,.050,.018,.012,HONEY,"trim",TAU*i/8.)
			for k in [-1,1]:q(-.12+k*.035,y+.10,0.200,.040,.12,.014,MILK,"body",-k*.12)
			q(-.12,y+.0,0.202,.15,.14,.016,MILK,"body")
			for k in [-1,1]:q(-.12+k*.032,y+.005,0.212,.018,.024,.008,COCOA)
			q(-.12,y-.022,0.212,.020,.014,.008,ROSE)
		1:
			q(-.15,y+.20,0.198,.14,.14,.012,Color("#FFF0B8"))
			q(-.115,y+.215,0.204,.115,.115,.010,sky)
			for i in 6:star((i-2)*.095,y+.12+.09*(i%3),0.200,.022,Color("#FFF0B8"))
			q(.06,y-.10,0.202,.24,.13,.016,Color("#8FA5D8"),"body")
			q(.18,y-.05,0.202,.07,.09,.014,Color("#8FA5D8"),"body",-.5)
			q(-.005,y-.09,0.214,.018,.022,.008,COCOA)
		2:
			for i in 9:petals((i-4)*.062,y-.11-.055*(i%3),0.200,.034,Color(SWEETS[i%6]))
			q(.02,y+.17,0.198,.10,.07,.012,ROSE,"body",.5)
			q(-.05,y+.17,0.198,.10,.07,.012,HONEY,"body",-.5)
		3:
			for j in 3:q(0,y-.13+j*.105,0.202,.34-.08*j,.13,.018,[ROSE,MILK,Color("#F9B7C8")][j],"body")
			for i in 5:q((i-2)*.062,y-.075,0.216,.050,.050,.010,MILK,"body")
			q(0,y+.155,0.206,.062,.070,.016,ROSE)
			q(.012,y+.20,0.206,.030,.022,.012,LEAF,"trim",.5)
	# Paint tubes and brushes on the tray, a palette on a stool, and drips.
	for i in 5:
		var c:=Color(SWEETS[(i+host.shape)%6])
		q((i-2)*.115,.565,.185,.050,.050,.10,MILK,"metal")
		q((i-2)*.115,.565,.225,.052,.052,.045,c,"body")
	p(w*.36,.17,.22,.20,.34,.20,2,"disk")
	p(w*.36,.35,.22,.235,.035,.235,0,"disk")
	q(w*.36,.385,.22,.22,.030,.19,Color("#E9C79C"),"body")
	for i in 6:q(w*.36+cos(i*.9)*.070,.402,.22+sin(i*.9)*.058,.042,.024,.042,Color(SWEETS[i]),"body")
	p(-w*.40,.09,.23,.13,.17,.13,1,"disk")
	for i in 4:
		q(-w*.40+(i-1.5)*.026,.24,.23,.014,.20,.014,Color("#C99A5B"),"metal",(1.5-i)*.14)
		q(-w*.40+(i-1.5)*.042,.345,.23,.030,.055,.030,Color(SWEETS[(i*2)%6]),"body",(1.5-i)*.14)
	for i in 4:q(-.14+i*.10,.010,.27-.05*(i%2),.075,.014,.060,Color(SWEETS[(i+2)%6]),"body")

func craftcab(w:float,d:float,h:float):
	p(0,.06,0,w*.98,.12,d*.96,2)
	p(0,.96,0,w*.94,1.70,d*.80,0)
	p(0,1.79,0,w,.08,d*.96,1)
	scallops(1.745,d*.44,w*.94,10,.080,3)
	# Below: twelve small drawers, each with the thing it holds on the front.
	for row in 3:
		for i in 4:
			var x:=(i-1.5)*w*.225
			var y:float=.24+row*.215
			p(x,y,d*.41,w*.205,.185,.045,1 if (row+i)%2 else 3)
			var c:=Color(SWEETS[(row*2+i+host.shape)%6])
			match (row*4+i)%6:
				0:
					q(x,y+.02,d*.44,.075,.075,.022,c)
					for k in 4:q(x+[-.012,.012][k%2],y+.02+[-.012,.012][k/2],d*.455,.011,.011,.008,COCOA)
				1:spool(x,y+.02,d*.44,.030,c)
				2:yarn(x,y+.02,d*.435,.036,c)
				3:heart(x,y+.02,d*.44,.042,c)
				4:star(x,y+.02,d*.44,.040,c)
				5:petals(x,y+.02,d*.44,.036,c)
			p(x,y-.065,d*.445,.055,.022,.022,3,"ball")
	# Above: an open hutch with rolls of paper, jars and a mirror-bright row of scissors.
	p(0,1.30,d*.36,w*.86,.80,.10,2)
	p(0,1.30,d*.385,w*.82,.76,.075,1)
	for y in [.94,1.30]:p(0,y,d*.43,w*.86,.035,.085,0)
	for i in 7:
		var x:=(i-3)*w*.115
		var tall:float=.20+.03*((i*2)%3)
		q(x,.965+tall*.5,d*.44,.070,tall,.050,Color(SWEETS[(i+host.shape)%6]),"body")
		q(x,.965+tall*.62,d*.468,.060,.030,.014,MILK,"body")
		q(x,.970+tall,d*.44,.040,.024,.034,COCOA.lightened(.5),"body")
	for i in 5:
		var x:=(i-2)*w*.165
		var c:=Color(SWEETS[(i*2+1+host.shape)%6])
		if i%2==0:
			q(x,1.395,d*.44,.115,.145,.050,Color("#DDF0F6"),"metal")
			for k in 6:q(x+((k%3)-1)*.030,1.355+(k/3)*.034,d*.468,.032,.032,.014,Color(SWEETS[(k+i)%6]))
			q(x,1.480,d*.44,.090,.030,.050,c,"body")
			motif(x,1.435,d*.470,.018)
		else:
			for s in [-1,1]:
				q(x+s*.022,1.460,d*.45,.020,.13,.012,Color("#DDE3EA"),"metal",s*.22)
				q(x+s*.030,1.370,d*.45,.050,.056,.018,c,"body")
				q(x+s*.030,1.370,d*.462,.024,.028,.010,MILK,"body")
	bulbs(Vector3(-w*.40,1.64,d*.43),Vector3(w*.40,1.64,d*.43),9,.028)

func stallstand(w:float,d:float,h:float):
	# Counter with a gathered cloth, crates under it, striped roof above.
	p(0,.42,.02,w*.90,.72,d*.62,1)
	for i in 10:p((i-4.5)*w*.0924,.42,d*.345,w*.096,.70,.060,0 if i%2 else 1,"ball")
	p(0,.80,.03,w*.98,.06,d*.80,2)
	scallops(.765,d*.425,w*.96,6,.085,3)
	for x in [-1,1]:
		for z in [-1,1]:
			p(x*w*.455,1.02,z*d*.36,.055,2.0,.055,2,"disk")
			for i in 3:q(x*w*.455,1.0+i*.30,z*d*.36,.064,.050,.064,MILK if i%2 else ROSE,"body",.4)
	for i in 9:
		var x:=(i-4)*w*.108
		p(x,1.86,.02,w*.112,.20,d*.98,0 if i%2 else 1,"ball")
		p(x,1.755,d*.455,w*.108,.17,.050,1 if i%2 else 0,"ball")
	p(0,1.93,0,w*.80,.10,d*.50,3,"ball")
	motif(0,2.02,.02,.075)
	# The sign smiles; buttons and thread hang where a lamp would.
	p(0,1.52,d*.36,w*.44,.21,.05,2,"ball")
	p(0,1.52,d*.375,w*.40,.17,.05,1,"ball")
	face(0,1.52/host.scale3.y,(d*.375+.030)/host.scale3.z,.15)
	for k in [-1,1]:motif(k*w*.155,1.53,d*.375+.028,.034)
	for i in 7:
		var x:=(i-3)*w*.125
		if absf(i-3)<2:continue
		q(x,1.62,d*.36,.008,.12,.008,HONEY,"metal")
		if i%2:spool(x,1.52,d*.36,.034,Color(SWEETS[i%6]))
		else:q(x,1.52,d*.36,.074,.074,.026,Color(SWEETS[i%6]))
	# Handmade goods: plush, cups, candles, soap, bouquets and a money frog.
	for i in 3:toy(-w*.36+i*.15,.83,-.06,.082,Color(SWEETS[(i+host.shape)%6]),i)
	for i in 3:
		var x:=-w*.36+i*.13
		q(x,.875,.20,.085,.085,.085,Color(SWEETS[(i*2+1)%6]),"body")
		q(x,.915,.20,.066,.016,.066,COCOA,"body")
		q(x+.048,.875,.20,.026,.050,.020,Color(SWEETS[(i*2+1)%6]),"body")
	for i in 3:
		var x:=.06+i*.095
		var tall:float=.09+.035*((i+host.shape)%3)
		p(x,.84,.22,.085,.022,.085,3,"disk")
		q(x,.85+tall*.5,.22,.058,tall,.058,Color(SWEETS[(i+3)%6]).lightened(.2),"body")
		q(x,.875+tall,.22,.022,.044,.022,HONEY)
	for i in 3:
		var x:=.10+i*.17
		for k in 5:
			var at:=Vector3(x+cos(k*1.26+.3)*.046,.985+.036*sin(k*1.26+.3),-.05+.02*(k%2))
			q(at.x,at.y,at.z,.066,.062,.040,Color(SWEETS[(k+i)%6]),"body")
			q(at.x,at.y,at.z+.018,.026,.026,.018,HONEY)
		q(x,.885,-.06,.085,.13,.075,[ROSE,MINT,Color("#C9B0EE")][i],"body")
		q(x,.905,-.02,.060,.026,.022,MILK,"body")
	q(w*.40,.895,.18,.15,.13,.14,LEAF.lightened(.25),"body")
	for k in [-1,1]:
		q(w*.40+k*.040,.965,.20,.052,.052,.048,LEAF.lightened(.25),"body")
		q(w*.40+k*.040,.970,.222,.024,.028,.012,COCOA)
	q(w*.40,.890,.250,.070,.012,.010,COCOA)
	for i in 3:q(w*.40-.05+i*.045,.840,.285,.040,.014,.040,HONEY,"metal")
	# Paper bags and a crate of ribbon by the feet.
	for k in [-1,1]:
		p(k*w*.36,.09,d*.42,.24,.16,.10,2)
		for i in 3:yarn(k*w*.36+(i-1)*.070,.190,d*.42,.040,Color(SWEETS[(i+k+1)%6]))

# --- from the sleepy garden ----------------------------------------------------------
# A small cloud: one big puff and its friends.
func cloudlet(x,y,z,r,c:Color,wink:=false):
	q(x,y,z,r*1.9,r*1.25,r*1.2,c,"body")
	for k in [-1,1]:
		q(x+k*r*.85,y-r*.12,z,r*1.1,r*.85,r*.95,c,"body")
		q(x+k*r*.38,y+r*.42,z-r*.05,r*1.0,r*.95,r*.95,c,"body")
	if wink:face(x/host.scale3.x,y/host.scale3.y,(z+r*.60)/host.scale3.z,r*.62)

# A sleepy letter Z, flat to the front.
func zed(x,y,z,r,c:Color):
	for k in [-1,1]:q(x,y+k*r*.5,z,r*1.15,r*.26,r*.26,c,"body")
	q(x,y,z,r*1.45,r*.26,r*.26,c,"body",.72)

func mooncradle(w:float,d:float,h:float):
	# Two rockers, a crescent to lie in and a nightcap on its tip.
	for s in [-1,1]:
		for i in 7:
			var a:=(i-3)*.227
			p(sin(a)*w*.66,.035+(1.-cos(a))*.62,s*d*.36,.245,.060,.060,3,"box",Vector3(0,0,a))
		p(0,.15,s*d*.36,.07,.20,.06,3,"disk")
		for k in [-1,1]:p(k*.34,.17,s*d*.36,.055,.20,.055,3,"disk",Vector3(0,0,k*.4))
	var n:=14
	for i in n:
		var t:=float(i)/(n-1)
		var a:=lerpf(-3.78,.62,t)
		var fat:=.10+.27*sin(PI*clampf(t*.94+.03,0.,1.))
		var x:=cos(a)*w*.37
		var y:=.80+sin(a)*.56
		p(x,y,0,fat*1.15,fat*1.15,d*(.42+.42*sin(PI*t)),0,"ball",Vector3(0,0,a))
	# Quilt and pillow in the crook of the moon.
	for i in 7:p((i-3)*.115,.475+absf(i-3.)*absf(i-3.)*.011,0,.125,.13,d*.74,1 if i%2 else 2,"ball")
	for i in 7:q((i-3)*.115,.460+absf(i-3.)*absf(i-3.)*.011,d*.37,.10,.09,.05,HONEY,"body")
	p(-.34,.66,0,.20,.27,d*.56,1,"ball",Vector3(0,0,.5))
	motif(-.30,.66,d*.30,.050)
	toy(.27,.58,.05,.075,contrast,host.shape)
	face(-w*.330/host.scale3.x,.90/host.scale3.y,d*.335/host.scale3.z,.085)
	# The cap hangs from the top horn.
	var tx:=cos(-3.78)*w*.37
	p(tx,1.17,0,.26,.10,.26,1,"ball")
	for i in 5:p(tx+.01+i*.035,1.23+i*.055-.012*i*i,0,.21-i*.034,.13,.21-i*.034,2,"ball",Vector3(0,0,-i*.22))
	p(tx+.19,1.26,0,.09,.09,.09,1,"ball")
	# Stars on threads from the other horn.
	p(.44,1.30,-.10,.03,.66,.03,3,"disk")
	p(.35,1.62,-.05,.24,.03,.03,3,"disk",Vector3(0,0,PI*.5))
	for i in 3:
		p(.26+i*.09,1.53-.06*(i%2),-.05,.008,.16+.10*(i%2),.008,3,"disk")
		if i==1:cloudlet(.35,1.38,-.05,.060,MILK,true)
		else:star(.26+i*.09,1.42,-.05,.040,HONEY if i else Color(SWEETS[host.shape]))

func cloudbed(w:float,d:float,h:float):
	# The cloud itself: puffs all round, flat enough to lie on.
	p(0,.20,0,w*.84,.30,d*.76,0,"ball")
	for i in 14:
		var a:=TAU*i/14.
		var r:=.17+.035*sin(i*2.3)
		p(cos(a)*w*.405,.19+.02*sin(i*1.7),sin(a)*d*.375,r*1.9,r*1.65,r*1.55,0,"ball")
	for i in 5:p((i-2)*w*.17,.045,0,.17,.09,d*.5,1,"ball")
	p(0,.345,.02,w*.80,.13,d*.68,1,"ball")
	# A headboard of bigger puffs, and its sleepy face in front.
	for i in 5:
		var up:float=[.20,.36,.44,.33,.18][i]
		p((i-2)*w*.19,.46+up*.45,-d*.36,w*.26,.34+up*.55,.26,0,"ball")
	motif(0,.80,-d*.36+.15,.085)
	p(0,.20,d*.40,.50,.34,.19,0,"ball")
	face(0,.20/host.scale3.y,d*.492/host.scale3.z,.13)
	# Rainbow blanket, folded back.
	for i in 6:q(w*.06+i*w*.058,.405-.006*absf(i-2.5),.03,w*.064,.07,d*.70,Color(SWEETS[i]),"body")
	for i in 7:q(w*.030,.415,(i-3)*d*.095,.07,.075,d*.105,MILK,"body")
	# A star pillow and a crescent one.
	p(-w*.27,.47,-.02,.38,.17,.50,2,"ball",Vector3(0,0,.12))
	star(-w*.19,.60,.14,.085,HONEY)
	for k in 7:
		var a:=-1.9+k*.55
		q(-w*.34+cos(a)*.10,.60+sin(a)*.10,-.12,.05+.045*sin(PI*k/6.),.05+.045*sin(PI*k/6.),.07,accent,"body")
	# Silver drops under it, rain that forgot to fall.
	for i in 6:
		var x:=(i-2.5)*w*.14
		q(x,.075+.02*(i%2),d*.46,.040,.055,.035,Color("#A9D6F5"),"body")
		q(x,.110+.02*(i%2),d*.46,.016,.040,.016,Color("#A9D6F5"),"body")
	toy(w*.30,.43,-.16,.085,contrast,host.shape+1)
	for i in 3:zed(-w*.10+i*.11,.98+i*.055,-d*.30,.030+i*.010,accent)

func snoozeclock(w:float,d:float,h:float):
	feet(w*.34,d*.32,.10,.10,3)
	p(0,.25,0,w*.94,.32,d*.88,0)
	p(0,.42,0,w*.98,.05,d*.94,3)
	p(0,.80,0,w*.68,.74,d*.70,0)
	p(0,.80,d*.355,w*.50,.60,.02,2)
	for s in [-1,1]:
		p(s*w*.30,.80,d*.33,.055,.72,.055,1,"disk")
		for k in 3:p(s*w*.30,.56+k*.24,d*.33,.075,.03,.075,3,"disk")
	# The pendulum is a moon on a ribbon, the weights are acorns.
	p(0,.92,d*.375,.018,.30,.018,3,"disk")
	for k in 9:
		var a:=-2.2+k*.50
		var fat:=.030+.045*sin(PI*k/8.)
		q(.012+cos(a)*.062,.70+sin(a)*.062,d*.385,fat,fat,.030,HONEY,"metal")
	for s in [-1,1]:
		p(s*.11,.98,d*.375,.010,.20,.010,3,"disk")
		q(s*.11,.83,d*.375,.060,.085,.045,Color("#C98B55"),"body")
		q(s*.11,.875,d*.375,.070,.035,.055,Color("#8A5A3C"),"body")
	p(0,1.19,0,w*.98,.06,d*.94,3)
	# The head: a round dial, cheeks, closed eyes and two hands for a moustache.
	p(0,1.47,0,w*.90,.56,d*.80,0,"ball")
	p(0,1.47,d*.26,.47,.47,.12,1,"disk",Vector3(PI*.5,0,0))
	for i in 12:
		var a:=TAU*i/12.
		q(sin(a)*.200,1.47+cos(a)*.200,d*.262+.062,.030 if i%3 else .044,.030 if i%3 else .044,.018,Color(SWEETS[i%6]),"body")
	face(0,1.485/host.scale3.y,(d*.262+.064)/host.scale3.z,.135)
	for s in [-1,1]:
		for k in 3:q(s*(.022+k*.030),1.412+.007*k*k-.004*k,d*.262+.070,.040-.008*k,.020,.016,Color("#6B4A52"),"body",s*.25*k)
	# Nightcap, with a bell, and a mouse that has moved in below.
	p(0,1.715,0,w*.70,.11,d*.72,1,"ball")
	for i in 6:p(i*i*.0085,1.765+i*.034-.0012*i*i,0,w*(.60-i*.085),.10,d*(.60-i*.085),2,"ball",Vector3(0,0,-i*.16))
	q(.250,1.885,0,.075,.075,.075,HONEY,"metal")
	star(-.07,1.80,d*.285,.034,HONEY)
	p(0,.25,d*.445,.17,.20,.02,2,"ball")
	toy(0,.17,d*.44,.050,contrast,0)
	motif(-w*.33,.25,d*.45,.040)
	motif(w*.33,.25,d*.45,.040)
	for i in 2:zed(.20+i*.055,1.60+i*.075,d*.30,.022+i*.008,accent)

func mushtable(w:float,d:float,h:float):
	# One wide cap for a top, on a stalk with a face, with four little stools growing out.
	p(0,.26,0,.30,.52,.30,1,"disk")
	p(0,.10,0,.44,.22,.44,1,"ball")
	for i in 9:
		var a:=TAU*i/9.
		p(cos(a)*.16,.50,sin(a)*.16,.09,.06,.09,1,"ball")
	face(0,.27/host.scale3.y,.155/host.scale3.z,.12)
	p(0,.60,0,w*.72,.20,d*.72,0,"ball")
	p(0,.625,0,w*.66,.045,d*.66,0,"disk")
	p(0,.652,0,w*.60,.016,d*.60,1,"disk")
	for i in 10:
		var a:=TAU*i/10.
		q(cos(a)*w*.345,.60-.03*(i%2),sin(a)*d*.345,.095-.03*(i%2),.050,.095-.03*(i%2),MILK,"body")
	for i in 4:
		var a:=PI*.25+PI*.5*i
		var x:=cos(a)*w*.375
		var z:=sin(a)*d*.375
		p(x,.10,z,.12,.20,.12,1,"disk")
		p(x,.235,z,.27,.14,.27,2,"ball")
		p(x,.29,z,.19,.05,.19,1,"ball")
		for k in 5:q(x+cos(a+k*1.26)*.105,.262,z+sin(a+k*1.26)*.105,.040,.030,.040,MILK,"body")
	# Tea for two beetles and whoever else wakes up.
	var y:=.662
	q(0,y+.075,0,.17,.14,.16,ROSE,"body")
	q(0,y+.150,0,.10,.035,.10,MILK,"body")
	q(0,y+.178,0,.03,.03,.03,HONEY,"metal")
	for k in 4:q(.085+k*.016,y+.065+k*.017,0,.045-.006*k,.035,.035,ROSE,"body",.7)
	for k in 7:
		var a:=PI*.5+PI*k/6.
		q(-.090+cos(a)*.040,y+.080+sin(a)*.045,0,.020,.020,.018,ROSE,"body")
	motif(0,y+.085,.082,.028)
	for i in 3:
		var a:=.5+TAU*i/3.
		var x:=cos(a)*.23
		var z:=sin(a)*.22
		var c:=Color(SWEETS[(i*2+host.shape)%6])
		q(x,y+.008,z,.115,.014,.115,MILK,"body")
		q(x,y+.038,z,.070,.055,.070,c,"body")
		q(x,y+.062,z,.056,.012,.056,Color("#B9794F"),"body")
		q(x+.042,y+.038,z,.020,.030,.012,c,"body")
	q(-.02,y+.012,.20,.15,.016,.11,LEAF,"body")
	for i in 3:
		q(-.065+i*.045,y+.035,.20,.040,.030,.040,Color(SWEETS[i+1]),"body")
		q(-.065+i*.045,y+.054,.20,.020,.018,.020,ROSE,"body")
	# A snail on his way up. He left on Tuesday.
	q(w*.14,.700,-d*.15,.075,.030,.035,Color("#F3D9B0"),"body")
	q(w*.14-.005,.735,-d*.15,.060,.060,.042,Color(SWEETS[4]),"body")
	for k in [-1,1]:q(w*.14+.035,.725,-d*.15+k*.010,.008,.030,.008,Color("#F3D9B0"),"body")

func canfountain(w:float,d:float,h:float):
	# A basin like a big flower, and a can on a stump that never runs dry.
	p(0,.10,0,w*.80,.18,d*.84,1,"disk")
	for i in 12:
		var a:=TAU*i/12.
		p(cos(a)*w*.405,.15,sin(a)*d*.400,.20,.20,.20,0 if i%2 else 2,"ball")
	p(0,.205,0,w*.70,.02,d*.72,1,"disk")
	q(0,.215,0,w*.68,.02,d*.70,Color("#9FD8F2"),"body")
	for i in 7:q(cos(i*2.1)*w*(.10+.03*i),.228,sin(i*2.1)*d*(.10+.03*i),.10-.006*i,.008,.05,Color("#E4F7FF"),"body")
	# Lily pads, a lotus and a small boat made from a walnut.
	for i in 3:
		var x:float=[-.27,-.14,.30][i]
		var z:float=[.16,.28,-.08][i]
		q(x,.230,z,.15-.02*i,.016,.13-.02*i,LEAF,"body")
	petals(-.27,.262,.16,.050,ROSE)
	q(.13,.245,.26,.10,.055,.065,Color("#B9794F"),"body")
	q(.13,.305,.26,.008,.10,.008,Color("#8A5A3C"))
	q(.155,.315,.26,.045,.060,.008,MILK,"body")
	# The stump.
	p(-.10,.42,-d*.16,.26,.46,.26,3,"disk")
	for k in 5:
		var a:=TAU*k/5.
		p(-.10+cos(a)*.13,.24,-d*.16+sin(a)*.12,.11,.12,.11,3,"ball")
	q(-.10,.655,-d*.16,.24,.02,.24,Color("#F0D2A4"),"body")
	q(-.10,.667,-d*.16,.13,.012,.13,Color("#D9AE7C"),"body")
	# The can, tipped and smiling.
	p(-.11,.90,-d*.16,.42,.42,.36,0,"ball",Vector3(0,0,-.22))
	p(-.11,.90,-d*.16,.435,.055,.375,2,"ball",Vector3(0,0,-.22))
	p(-.07,1.105,-d*.16,.27,.05,.25,2,"disk",Vector3(0,0,-.22))
	face(-.10/host.scale3.x,.925/host.scale3.y,(-d*.16+.180)/host.scale3.z,.12)
	for i in 6:p(.06+i*.050,.90+i*.034-.003*i*i,-d*.16,.10-.009*i,.10-.009*i,.10-.009*i,0,"ball")
	p(.355,1.000,-d*.16,.07,.17,.17,2,"ball",Vector3(0,0,.35))
	for k in 19:
		var a:=PI*.32+PI*1.2*k/18.
		p(-.25+cos(a)*.17,1.02+sin(a)*.19,-d*.16,.055,.055,.055,2,"ball")
	# Water in the air: five threads of drops that end in rings.
	for j in 5:
		for k in 8:
			var t:=k/7.
			q(.385+.05*t+(j-2)*.018*t,.985+.03*t-.76*t*t,-d*.16+(j-2)*(.030+.050*t),.022,.045+.02*t,.022,Color("#BDE8FA"),"body",.25)
		q(.435+(j-2)*.018,.232,-d*.16+(j-2)*.080,.060,.008,.045,Color("#F2FCFF"),"body")
	# What grows when a fountain is this careless.
	for i in 5:
		var a:=.4+i*1.05
		var x:=cos(a)*w*.44
		var z:=sin(a)*d*.42
		q(x,.33,z,.014,.17,.014,LEAF)
		q(x+.02,.30,z,.05,.018,.02,LEAF,"body",.6)
		petals(x,.42,z,.042,Color(SWEETS[(i+host.shape)%6]))
	motif(-.10,1.20,-d*.16,.055)
	toy(-.10,1.215,-d*.18,.055,contrast,host.shape)

func starmobile(w:float,d:float,h:float):
	# A bent branch over a round cushion, with a whole night hanging from it.
	p(0,.045,0,w*.66,.09,d*.80,3,"disk")
	p(.03,.15,.03,w*.60,.19,d*.70,0,"ball")
	for i in 12:
		var a:=TAU*i/12.
		p(.03+cos(a)*w*.285,.115,.03+sin(a)*d*.335,.085,.085,.085,1,"ball")
	motif(.03,.245,.14,.055)
	var last:=Vector3.ZERO
	for i in 15:
		var t:=i/14.
		var a:=PI*(1.02-t*.80)
		var at:=Vector3(-.02+cos(a)*.40,.10+1.18*minf(1.,t*2.1)+maxf(0.,sin(a)-.35)*.72,-d*.22*(1.-t))
		p(at.x,at.y,at.z,.070-.030*t,.13,.070-.030*t,3,"ball",Vector3(0,0,.35-t*1.5))
		if i>0:
			var mid:=(at+last)*.5
			p(mid.x,mid.y,mid.z,.064-.028*t,.14,.064-.028*t,3,"ball",Vector3(0,0,.35-t*1.5))
		if i%3==2:
			q(at.x-.05,at.y+.05,at.z,.10,.045,.03,LEAF,"body",.6)
			q(at.x+.04,at.y+.06,at.z+.02,.08,.040,.03,LEAF,"body",-.5)
		if i%4==3:petals(at.x,at.y+.04,at.z+.045,.032,ROSE)
		last=at
	# The ring, and everything that hangs from it.
	for i in 14:
		var a:=TAU*i/14.
		p(.10+cos(a)*.24,1.43,sin(a)*.24,.075,.030,.075,2,"ball")
	for k in 4:
		var a:=PI*.5*k+.4
		p(.10+cos(a)*.12,1.53,sin(a)*.12,.008,.25,.008,1,"disk",Vector3(sin(a)*.95,0,-cos(a)*-.95))
	p(.10,1.645,0,.055,.055,.055,3,"ball")
	for i in 8:
		var a:=TAU*i/8.+.2
		var x:=.10+cos(a)*.24
		var z:=sin(a)*.24
		var long:=.16+.11*((i*3)%4)
		p(x,1.42-long*.5,z,.007,long,.007,1,"disk")
		for k in 2:q(x,1.40-long*(.35+.3*k),z,.020,.020,.020,Color(SWEETS[(i+k)%6]),"metal")
		var y:=1.38-long
		match i%4:
			0:star(x,y,z,.050,HONEY)
			1:cloudlet(x,y,z,.055,MILK,true)
			2:
				for k in 7:
					var b:=-1.9+k*.55
					q(x+cos(b)*.045,y+sin(b)*.045,z,.020+.028*sin(PI*k/6.),.020+.028*sin(PI*k/6.),.026,Color(SWEETS[1]),"body")
			3:toy(x,y-.04,z,.034,Color(SWEETS[(i+host.shape)%6]),i/4)
	# The big one in the middle sleeps with its mouth open.
	p(.10,1.20,0,.007,.44,.007,1,"disk")
	p(.10,.94,0,.20,.20,.16,1,"ball")
	face(.10/host.scale3.x,.945/host.scale3.y,.082/host.scale3.z,.085)
	p(.10,1.035,0,.17,.05,.14,2,"ball")
	for i in 4:p(.11+i*.018,1.065+i*.020,0,.12-i*.026,.05,.10-i*.022,2,"ball",Vector3(0,0,-i*.2))
	q(.185,1.120,0,.032,.032,.032,MILK,"body")
	for s in [-1,1]:petals(.03+s*.19,.27,-.12+s*.05,.040,Color(SWEETS[host.shape+1]))
	toy(-.10,.22,.10,.060,contrast,host.shape)

# --- the photo corner -------------------------------------------------------
const SHOTS := [["#A9DCF6","#A5D99A"],["#FFD3DF","#F7A1B8"],["#6E6BB8","#C9B0EE"],["#FFE7A8","#F7A678"]]
# A small photo with a white edge: sky, hill, and someone smiling in it.
func print_stock(x:float,y:float,z:float,w:float,h:float,d:float,c:Color,angle:=0.):
	# A photograph is a thin rectangular print, not a bead on the clothesline.
	section.use_part("body")
	section.add(host.primitive.call("flat"),Vector3(x,y,z)+host.offset,Vector3(w,h,d),c,Vector3(0,0,angle))

func photo_stem(a:Vector3,b:Vector3,r:float,slot:int,compact:=false):
	var delta:=b-a
	var middle:=(a+b)*.5
	p(middle.x,middle.y,middle.z,r,delta.length()+.006,r,slot,"photo_petal_beam" if compact else "box",Quaternion(Vector3.UP,delta.normalized()).get_euler())

func photo(x,y,z,s,i,angle:=0.):
	print_stock(x,y,z,s*.95,s*1.14,.014,MILK,angle)
	var c:Array=SHOTS[i%4]
	print_stock(x,y+s*.09,z+.008,s*.77,s*.72,.010,Color(c[0]),angle)
	q(x,y-s*.13,z+.013,s*.70,s*.28,.010,Color(c[1]),"body",angle)
	for k in [-1,1]:q(x+k*s*.11,y+s*.25,z+.016,s*.11,s*.34,.010,ROSE if i%2 else MILK,"body",-k*.14)
	q(x,y+s*.03,z+.018,s*.40,s*.34,.012,ROSE if i%2 else MILK,"body")
	for k in [-1,1]:q(x+k*s*.085,y+s*.03,z+.026,s*.055,s*.08,.008,COCOA)
	q(x,y-s*.035,z+.026,s*.07,s*.045,.008,HONEY)

func bigcamera(w:float,d:float,h:float):
	# Three turned legs, a bellows body with a face, and a flash like a flower.
	for k in 3:
		var a:=PI*.5+TAU*k/3.
		var lean:=Vector3(-sin(a)*.24,0,cos(a)*.24)
		p(cos(a)*w*.25,.47,sin(a)*d*.24,.060,.96,.060,2,"box",lean)
		p(cos(a)*w*.38,.045,sin(a)*d*.36,.10,.09,.10,3,"ball")
		p(cos(a)*w*.245,.50,sin(a)*d*.235,.080,.05,.080,3,"ball")
	p(0,.93,0,.26,.07,.26,3,"disk")
	p(0,.99,0,.14,.09,.14,2,"disk")
	p(0,1.24,-.06,.62,.46,.34,0)
	p(0,1.24,-.06,.645,.10,.355,1)
	for k in 4:p(0,1.24,.13+k*.045,.48-.035*k,.38-.030*k,.050,3 if k%2 else 2)
	p(0,1.24,.315,.30,.30,.09,3,"disk",Vector3(PI*.5,0,0))
	p(0,1.24,.345,.235,.235,.08,2,"disk",Vector3(PI*.5,0,0))
	q(0,1.24,.390,.19,.19,.03,Color("#4A4468"),"body")
	q(-.035,1.28,.405,.060,.050,.012,MILK,"body")
	for k in [-1,1]:
		q(k*.215,1.30,.118,.036,.050,.020,COCOA)
		q(k*.245,1.235,.116,.060,.034,.016,ROSE)
	p(-.20,1.50,-.06,.10,.06,.10,3,"disk")
	p(-.20,1.545,-.06,.075,.05,.075,1,"ball")
	p(.19,1.52,-.06,.035,.13,.035,3,"disk")
	for i in 8:
		var t:=TAU*i/8.
		p(.19+cos(t)*.085,1.597+sin(t)*.065,-.03,.085,.070,.045,1,"ball")
	q(.19,1.597,.0,.085,.085,.050,Color("#FFF3B8"),"body")
	motif(0,1.515,.085,.060)
	# The cloth she ducks under, and the bulb she squeezes.
	for k in 5:p((k-2)*.125,1.20-.03*(k%2),-.30,.17,.56,.10,1,"ball")
	var last:=Vector3(.30,1.22,.03)
	for k in 7:
		var point:=Vector3(.33+.020*sin(k*1.2),1.16-k*.070,.03+.022*sin(k*.7))
		photo_stem(last,point,.018,2)
		last=point
	q(last.x,last.y-.045,last.z,.085,.115,.085,ROSE,"body")
	# Silhouettes tell four handmade cameras apart at inventory scale.
	match host.shape:
		1: # brass take-up and feed reels on the visible cheek of the case
			for z in [-.15,.04]:
				p(.335,1.35,z,.07,.14,.14,3,"disk",Vector3(0,0,PI*.5))
				q(.374,1.35,z,.018,.055,.055,COCOA,"metal")
		2: # a pressed-flower shade around the round glass
			for k in 7:
				var t:=TAU*k/7.
				q(cos(t)*.138,1.24+sin(t)*.138,.365,.080,.080,.016,[ROSE,MILK][k%2],"trim")
		3: # a square leather grip joined at both ends; a little ribbon at its top
			p(.369,1.215,-.075,.033,.25,.037,2)
			for y in [1.095,1.335]:p(.334,y,-.075,.095,.035,.040,3)
			for k in [-1,1]:q(.371,1.36+k*.025,-.08,.037,.066,.046,ROSE,"trim",k*.65)

func photobooth(w:float,d:float,h:float):
	# Open-roof kiosk with a folded stage curtain: taller ears can extend
	# into the skylight, not through a ceiling, without resizing the model.
	p(0,.05,0,w,.10,d,2)
	var panel:=-w*.365
	p(panel,1.0,-d*.015,w*.195,1.80,d*.87,0)
	p(w*.469,1.0,-d*.025,w*.030,1.80,d*.85,0)
	p(w*.040,1.0,-d*.468,w*.88,1.80,.037,1)
	p(0,1.90,d*.375,w*.99,.13,d*.14,3)
	p(0,1.90,-d*.44,w*.99,.13,d*.075,3)
	p(panel,1.90,-d*.02,w*.195,.13,d*.82,3)
	p(w*.469,1.90,-d*.02,w*.035,.13,d*.82,3)
	scallops(1.82,d*.445,w*.96,11,.11,1)
	# At 3% of the booth width both ears fit, not just the stool pivot.
	p(w*.03,.30,-.02,.10,.42,.10,3,"disk")
	p(w*.03,.53,-.02,.36,.10,.36,2,"disk")
	p(w*.06,1.74,d*.38,w*.76,.030,.030,3)
	for k in 6:
		var x:=w*(.355+.018*k)
		p(x,1.19,d*.385+.008*cos(k*.9),.043,1.06,.047,1 if k%2 else 2,"disk")
		q(x,1.74,d*.385,.030,.047,.032,HONEY)
	# A ribbon and two loose tails show the drape has been tied aside.
	p(w*.403,1.13,d*.416,.152,.033,.026,3)
	for sign_ in [-1.,1.]:
		photo_stem(Vector3(w*.405,1.12,d*.417),Vector3(w*.405+.026*sign_,1.05,d*.420),.008,3)
	var z:=d*.415
	p(panel,1.36,z,.311,.43,.03,3)
	p(panel,1.36,z+.012,.263,.363,.03,1)
	photo(panel,1.36,z+.032,.215,1)
	for i in 10:
		var t:=TAU*i/10.
		q(panel+cos(t)*.170,1.36+sin(t)*.238,z+.018,.037,.037,.037,[HONEY,Color("#FFF3B8")][i%2],"body")
	var strip:=panel-.050
	p(strip,.80,z,.106,.38,.030,3)
	q(strip,.80,z+.018,.080,.346,.014,MILK,"body")
	for i in 3:photo(strip,.901-i*.102,z+.024,.074,i+1)
	var button:=panel+.086
	p(button,.86,z,.085,.081,.037,3)
	q(button,.86,z+.022,.059,.021,.015,COCOA,"body")
	q(button,.70,z+.008,.057,.057,.040,ROSE,"body")
	motif(panel,.42,z+.020,.066)
	p(0,1.985,d*.35,.15,.05,.05,3)
	p(panel,1.985,d*.10,.248,.07,.18,2)
	for i in 5:motif((i-2)*w*.20,1.905,d*.455,.036)
	# Film border and four illustrated advertisements face the side of the booth.
	# Kept inside the footprint so the kiosk still sits flush beside a wall.
	var side:=w*.484
	p(side,1.08,-.035,.012,1.03,.40,2,"flat")
	for k in [-1,1]:
		for j in 7:p(side+.007,.67+j*.137,-.035+k*.166,.009,.047,.026,1,"flat")
	for j in 3:
		var y:=.80+j*.284
		p(side+.009,y,-.035,.010,.23,.244,1,"flat")
		p(side+.014,y+.016,-.035,.007,.156,.204,0,"flat")
		match host.shape:
			0,2:
				for k in [-1,1]:q(side+.019,y+.042,-.035+k*.027,.005,.058,.019,[ROSE,HONEY][host.shape/2],"trim")
				q(side+.020,y-.003,-.035,.007,.067,.089,MILK,"trim")
			_:
				for k in 5:
					var t:=TAU*k/5.
					q(side+.018,y+sin(t)*.029,-.035+cos(t)*.029,.006,.041,.041,[ROSE,MILK,HONEY][(k+j)%3],"trim")

func backdrop(w:float,d:float,h:float):
	# Painted cloth on a roller, running down onto the floor, and two lamps.
	for k in [-1,1]:
		p(k*w*.455,.93,-d*.34,.050,1.80,.050,2,"disk")
		p(k*w*.455,.03,-d*.30,.13,.06,.32,3)
		p(k*w*.455,1.87,-d*.34,.10,.10,.10,3,"ball")
	p(0,1.82,-d*.34,w*.93,.10,.10,3,"disk",Vector3(0,0,PI*.5))
	p(0,1.02,-d*.345,w*.80,1.56,.030,1)
	p(0,.03,.02,w*.80,.030,d*.72,1)
	p(0,.13,-d*.315,w*.80,.20,.09,1,"ball")
	p(0,.033,d*.37,w*.81,.040,.05,3)
	# Each shape is painted with another view.
	var zz:=-d*.345+.022
	var c:Array=SHOTS[host.shape]
	for i in 6:q((i-2.5)*w*.118,1.22,zz,w*.19,1.05,.016,Color(c[0]).lightened(.05*(i%3)),"body")
	for i in 5:q((i-2)*w*.145,.50+.05*sin(i*1.9),zz+.006,w*.25,.48,.018,Color(c[1]).lightened(.07*(i%2)),"body")
	match host.shape:
		0:
			for g in 5:
				var r:=.56-.055*g
				for i in 13:
					var t:=PI*(i+.5)/13.
					q(cos(t)*r,.72+sin(t)*r,zz+.016,.055,r*.27,.012,[ROSE,Color("#F7A678"),HONEY,Color("#9BD9C0"),Color("#A9C8F5")][g],"body",t)
			for k in [-1,1]:
				for j in 3:q(k*.52+(j-1)*.09,.72+.04*(j%2),zz+.024,.15,.13,.014,MILK,"body")
		1:
			for i in 9:heart(-.50+.25*(i%5)+(.125 if i>4 else 0.),1.62-.24*(i/5)-.03*(i%2),zz+.018,.060,[ROSE,MILK][i%2])
			for i in 5:petals((i-2)*.25,.62+.07*(i%2),zz+.022,.070,MILK)
		2:
			q(-.30,1.45,zz+.016,.30,.30,.014,Color("#FFF0B8"),"body")
			q(-.22,1.49,zz+.022,.25,.25,.012,Color(c[0]),"body")
			for i in 10:star(-.55+.12*i,1.10+.22*(i%4),zz+.018,.030+.010*(i%3),HONEY)
		_:
			q(.30,1.46,zz+.016,.24,.24,.014,HONEY,"body")
			for i in 10:q(.30+cos(TAU*i/10.)*.17,1.46+sin(TAU*i/10.)*.17,zz+.016,.075,.024,.012,HONEY,"body",TAU*i/10.)
			for i in 6:
				q(-.50+.2*i,.66,zz+.020,.014,.30,.010,LEAF,"body")
				petals(-.50+.2*i,.83+.05*(i%2),zz+.024,.055,[ROSE,MILK,HONEY][i%3])
	for k in [-1,1]:
		p(k*w*.44,.60,d*.24,.035,1.16,.035,2,"disk")
		p(k*w*.43,.025,d*.24,.22,.05,.22,3,"disk")
		p(k*w*.425,1.24,d*.22,.21,.21,.17,0,"ball")
		p(k*w*.405,1.24,d*.245,.17,.17,.06,1,"ball")
		q(k*w*.395,1.24,d*.262,.10,.10,.045,Color("#FFF3B8"),"body")
	motif(0,1.84,-d*.34+.065,.055)

func albumtable(w:float,d:float,h:float):
	# A round table with the big album open on it, glue, ribbon and a tiny camera.
	match host.shape:
		0: # a spool pedestal, like the spines of a stack of photo reels
			p(0,.05,0,.56,.10,.56,2,"disk")
			p(0,.34,0,.16,.56,.16,2,"disk")
			for y in [.18,.50]:p(0,y,0,.21,.06,.21,3,"disk")
		1: # four fluted bobbin legs and a little drawer under the album
			for sx in [-1,1]:
				for sz in [-1,1]:
					var x:float=sx*.27;var z:float=sz*.15
					p(x,.31,z,.070,.60,.070,2,"disk")
					for y in [.045,.17,.50]:
						p(x,y,z,.112,.060,.112,3,"ball")
			p(0,.53,0,.60,.15,.28,0)
			p(0,.53,.145,.52,.095,.025,1)
			q(0,.53,.173,.068,.054,.045,HONEY,"metal")
		2: # an open flower pedestal, made of curved raised petals
			p(0,.05,0,.50,.10,.43,2,"disk")
			for j in 6:
				var a:=TAU*j/6.
				var last:=Vector3(cos(a)*.046,.08,sin(a)*.046)
				for step in range(1,7):
					var t:=step/6.
					var rad:=.046+.220*sin(PI*t*.84)
					var pt:=Vector3(cos(a)*rad,.08+.54*t,sin(a)*rad*.76)
					photo_stem(last,pt,.059,1 if j%2 else 3,true)
					last=pt
		3: # crossing trestles with a low shelf for her unused prints
			for sz in [-1,1]:
				for sx in [-1,1]:
					photo_stem(Vector3(.30*sx,.03,.136*sz),Vector3(-.24*sx,.61,.136*sz),.067,2)
					p(.30*sx,.035,.136*sz,.12,.07,.10,3)
			p(0,.15,0,.60,.047,.30,0)
			for j in 3:p(-.09+j*.006,.19+j*.023,.020,.27,.017,.17,3 if j==0 else 1)
	p(0,.66,0,w*.96,.07,d*.96,0,"disk")
	for i in 16:
		var t:=TAU*i/16.
		p(cos(t)*w*.447,.625,sin(t)*d*.430,.17,.13,.09,1,"ball",Vector3(0,-t+PI*.5,0))
	p(0,.705,.02,.66,.030,.44,3)
	for k in [-1,1]:
		q(k*.165,.735,.02,.31,.035,.41,MILK,"body")
		# The photos lie flat in it.
		for j in 2:
			var x:float=k*.165+(j-.5)*.145
			var zz:float=.02+(.07 if j==(0 if k<0 else 1) else -.07)
			var c:Array=SHOTS[(j+k+1)%4]
			q(x,.756,zz,.135,.012,.155,Color("#FFFFFF"),"body")
			q(x,.762,zz-.008,.110,.010,.110,Color(c[0]),"body")
			q(x,.766,zz+.018,.100,.010,.050,Color(c[1]),"body")
			q(x,.770,zz-.006,.052,.010,.050,ROSE if j else MILK,"body")
	for i in 5:q(0,.755,-.14+i*.08,.026,.030,.020,HONEY)
	# Glue with a cap like a strawberry.
	q(-.38,.775,-.10,.080,.14,.080,Color("#FFF1C9"),"body")
	q(-.38,.868,-.10,.070,.085,.070,ROSE,"body")
	q(-.38,.905,-.10,.065,.022,.065,LEAF,"body")
	# A roll of ribbon, scissors' place taken by a heart, and the camera.
	p(.385,.725,.10,.13,.05,.13,1,"disk")
	p(.385,.755,.10,.055,.03,.055,3,"disk")
	p(.34,.79,-.14,.19,.13,.09,0)
	q(.34,.79,-.088,.085,.085,.045,Color("#4A4468"),"body")
	q(.325,.805,-.062,.026,.022,.010,MILK,"body")
	for k in [-1,1]:q(.34+k*.065,.815,-.090,.014,.020,.012,COCOA)
	p(.34,.868,-.14,.070,.035,.060,3)
	# A lamp shaped like a flower bends over the work.
	var wire:=Vector3(-.26,.70,-.25)
	for i in range(1,9):
		var t:=i/8.
		var at:=Vector3(-.26+.20*t,.70+.32*sin(t*PI*.54),-.25+.05*t)
		photo_stem(wire,at,.022,3)
		wire=at
	for i in 7:
		var t:=TAU*i/7.
		p(-.06+cos(t)*.060,1.02,-.20+sin(t)*.060,.075,.060,.075,1,"ball")
	q(-.06,.992,-.20,.075,.065,.075,Color("#FFF3B8"),"body")
	motif(0,.63,d*.454,.050)

func photoline(w:float,d:float,h:float):
	# Two branches in pots, a cord between them, and the week's photos pegged up.
	for k in [-1,1]:
		p(k*w*.419,.13,0,.22,.24,.22,0,"disk")
		p(k*w*.419,.245,0,.245,.055,.245,3,"disk")
		q(k*w*.419,.275,0,.19,.030,.19,COCOA,"body")
		for i in 6:p(k*(w*.419-.012*i*(i%2)),.38+i*.235,0,.055-.004*i,.26,.055-.004*i,2,"disk",Vector3(0,0,k*.07*(1 if i%2 else -1)))
		for i in 7:
			var t:=i*2.4
			q(k*w*.419+cos(t)*.075,.62+i*.165,sin(t)*.065,.095,.055,.050,LEAF.lightened(.12*(i%3)),"body",t)
		petals(k*w*.419,1.66,.045,.060,[ROSE,HONEY,MILK,Color("#C9B0EE")][host.shape])
		motif(k*w*.419,.13,.115,.045)
		for j in 2:petals(k*(w*.419-.05),.98+.36*j,.05,.034,MILK)
		match host.shape:
			1: # spool-shaped feet and a brass finial
				for y in [.033,.090,.198]:p(k*w*.419,y,0,.235,.033,.235,3,"disk")
				p(k*w*.419,1.61,0,.14,.15,.14,3,"ball")
			2: # broad, layered leaves open from each pot
				for j in 4:
					var x:float=k*w*.419-k*(.024+j*.035)
					q(x,.28+.04*j,.045,.101,.18,.065,LEAF.lightened(.08*j),"body",-k*(.35+.19*j))
				petals(k*(w*.419-.125),.52,.055,.068,ROSE)
			3: # a freestanding ladder braces the string with two ribbon-crosses
				var xout:float=k*w*.419;var xin:float=xout-k*.19
				photo_stem(Vector3(xin,.17,-.045),Vector3(xin,1.51,-.045),.038,2)
				for end in [0,1]:
					var yl:float=.26+end*.62
					photo_stem(Vector3(xin,yl,-.045),Vector3(xout,yl+.54,-.035),.026,3)
					photo_stem(Vector3(xout,yl,-.035),Vector3(xin,yl+.54,-.045),.026,3)
	for row in 2:
		var y:float=1.52-row*.58
		var n:=17
		var last:=Vector2.ZERO
		for i in n:
			var t:float=i/float(n-1)*2.-1.
			var at:=Vector2(t*w*.415,y-.11*(1.-t*t))
			if i:
				var mid:=(at+last)*.5
				q(mid.x,mid.y,.02,at.distance_to(last)*1.15,.014,.014,Color("#B98A62"),"body",(at-last).angle())
			last=at
		for i in 4:
			var t:float=(i+.5)/4.*2.-1.
			var x:float=t*w*.36
			var top:float=y-.11*(1.-pow(t*.87,2.))
			photo(x,top-.145,.030,.215,i+row*3+host.shape,[-.06,.05,-.03,.07][(i+row)%4])
			q(x,top-.012,.050,.026,.065,.030,[HONEY,ROSE,Color("#9BD9C0"),Color("#A9C8F5")][(i+row)%4],"body")
