extends "res://scripts/atelier_tailor_two.gd"
## Little pictures in the round for the themed sets: about one unit wide, middle
## at the origin, facing +Z. motif() scales them onto anything.

# Colours a motif brings along, unless its theme repaints them.
const PAINT := {"Camera":"#F7A1B8","Camera light":"#FFF3EE","Camera lens":"#4A4468","Film can":"#8ECFC4","Film can rim":"#F6CF6B","Film":"#4E4468","Film window":"#FFD9E4","Photo paper":"#FFFDF8","Photo sky":"#A9DCF6","Photo hill":"#A5D99A","Photo heart":"#F0718F","Can":"#7FC6B4","Can rim":"#F6D58A","Water":"#A9DDF6","Clay pot":"#E29A6E","Clay rim":"#F0B48C","Sprout":"#86CB7C","Sprout light":"#B9E59A","Bellflower":"#8FA8F0","Bellflower light":"#C9D6FF","Pillow":"#FFE3EC","Pillow piping":"#F29CB6","Sheep wool":"#FFFDF7","Sheep face":"#F3D9C4","Night cloth":"#7C76CF","Night band":"#FFF6E6","Spool wood":"#E3B07C","Thread":"#F0718F","Thread light":"#F9A9BE","Button":"#F6C95B","Button rim":"#E9A93A","Stitch holes":"#7A4B3A","Silver blade":"#DCE4EE","Handles":"#8FD0C8","Palette wood":"#EBC79A","Pencil":"#FFD257","Pencil stripe":"#F2B02F","Pencil tip":"#F3D6AE","Glass jar":"#DDF1FA","Paint":"#7FB4F2","Shiny pony":"#FFF9F2","Mane":"#F58FA8","Saddle":"#8A5FA8","Popcorn":"#FFF3CF","Popcorn box":"#F0566F","Shiny dragon":"#8EDDD0","Dragon belly":"#FFF3D6","Dragon mane":"#F7A1A8","Bun":"#FFFAF2","Bun blush":"#FFB3BE","Bamboo":"#D9A96B","Eyes":"#3A2B35","Glow shine":"#FFFFFF","Blush":"#FFA9B8","Strawberry":"#F0566F","Seeds":"#FFE9A8","Leaves":"#7CC08A","Stem":"#7BB36A",
	"Fluff white":"#FFFFFF","Cream":"#FFF8EC","Porcelain":"#FFFDFA","Gold trim":"#EDC062","Silver trim":"#DDE6F2","Glow stars":"#FFE58A","Petals":"#FFB7D3","Petal hearts":"#F8C44E","Daisies":"#FFFFFF",
	"Pearl beads":"#FFF6EE","Shells":"#FFC7B8","Starfish":"#FF9D7A","Shiny whale":"#7DB6E8","Fluff bunny":"#FFFFFF","Satin ears":"#FFB3C6","Honey":"#FFCB4D","Stripes":"#6A4A3F","Glass wings":"#BFD8FF","Glass honey":"#FFB938",
	"Shiny cap":"#E9566B","Snail shell":"#D9A06B","Skin":"#F8DFC2","Acorn":"#B9793F","Acorn cap":"#7B4A2C","Porcelain ghost":"#FFFFFF","Glow face":"#FFD35C","Pumpkin":"#FF9A4D","Velvet bat":"#6F5A9C",
	"Fluff clouds":"#FFFFFF","Red arc":"#FF9DAE","Yellow arc":"#FFE08A","Green arc":"#9BDDAE","Blue arc":"#8FC0F5","Balloon":"#FF9FBE","Balloon light":"#FFF3E4","Basket":"#C08A55",
	"Candy swirl":"#F0718F","Candy white":"#FFFAF5","Wrapper":"#FFE3EC","Stick":"#FFF9F0","Candy pink":"#F991B5","Glass gummy":"#FF7E9D","Glow snow":"#DDF1FF","Shiny penguin":"#5C6A93","Belly":"#FFF8EE","Beak":"#FFA552","Knit":"#F0708A",
	"Glass cup":"#FFF1E4","Milk tea":"#D9A679","Boba pearls":"#4B3028","Straw":"#FF9FBE","Caramel":"#B5652F","Custard":"#FFDF8E","Lavender":"#A98BE0","Lavender light":"#CDB8F5","Glass butterfly":"#C4A7FF","Paper":"#FFF6E6","Wax seal":"#E8566D",
	"Koi":"#FF7B4F","Koi light":"#FFFFFF","Glow paper":"#FF9C7A","Lantern ribs":"#C9464F","Pinwheel a":"#FF9FBE","Pinwheel b":"#9BD3F5","Planet":"#FFB08A","Planet band":"#FFE3C2","Rocket":"#FFFFFF","Rocket red":"#EF5A72","Glass window":"#8FD0FF",
	"Fluff cat":"#F6C08D","Whiskers":"#6A4A3F","Fishbone":"#FFFDF4","Coffee":"#8A5638","Fluff bear":"#C68B5C","Muzzle":"#FBE6CC","Crust":"#D9964F","Cookie":"#E0A868","Chocolate":"#6B412E",
	"Shiny frog":"#8FD088","Lotus":"#FFB7D3","Lotus light":"#FFE3EF","Lily pad":"#7CC98A","Glass drops":"#8FCBFF","Roses":"#F0718F","Ruby gem":"#E8446A","Peach":"#FFB59A","Peach blush":"#FF8C8C","Fluff bird":"#9CCBF2",
	"Shiny notes":"#8B6BC9","Glass potion":"#C58BFF","Glow bubbles":"#E9FFB8","Cork":"#C08A55","Glass crystal":"#A7E3F5","Book cover":"#7E5BB5","Umbrella a":"#FF9FBE","Umbrella b":"#FFF3E4","Duck":"#FFDF6B","Heart":"#F56F95",
	"Lemon":"#FFE14D","Lemon rind":"#F8C62E","Melon flesh":"#FF6F7F","Melon rind":"#6CC079","Melon seeds":"#40302C","Cherry":"#E23F5B","Bread":"#FFE7BE","Jam":"#E0455F","Tea":"#C98A4E","Satin bow":"#F4809F","Dango green":"#B7DB95","Dango pink":"#FFB9CC"}

func motif(id:String,x:Transform3D,size:float,thick:=1.)->void:
	var old:=detail
	# Small ones need fewer facets to look as round.
	detail=clampf(.32+size*5.,.4,1.)
	put(x*Transform3D(Basis.from_scale(Vector3(size,size,size*thick)),Vector3.ZERO),func():_draw(id))
	detail=old

var detail:=1.
func ball(part:String,p:Vector3,size:Vector3,fine:=10,turn:=Vector3.ZERO)->void:super(part,p,size,maxi(3,roundi(fine*detail)),turn)

func _cheeks(y:float,z:float,gap:float,size:float)->void:look(Vector3(0,y,z),gap,size)

func _draw(id:String)->void:
	match id:
		"pony":
			ball("Shiny pony",Vector3(-.02,-.02,0),Vector3(.52,.34,.28))
			ball("Shiny pony",Vector3(.24,.16,0),Vector3(.20,.40,.20),10,Vector3(0,0,-28))
			ball("Shiny pony",Vector3(.36,.30,0),Vector3(.30,.21,.20),10,Vector3(0,0,-14))
			for k in [-1.,1.]:
				petal("Shiny pony",X(Vector3(.27,.38,k*.06),Vector3(k*12,0,8)),.08,.13,.2,.7)
				ball("Eyes",Vector3(.37,.34,k*.095),Vector3(.045,.065,.03),6)
				ball("Glow shine",Vector3(.36,.36,k*.108),Vector3.ONE*.018,4)
				ball("Blush",Vector3(.43,.27,k*.080),Vector3(.07,.05,.03),6)
				# Prancing: front legs up, back legs stretched.
				cord("Shiny pony",smooth([Vector3(.14,-.10,k*.08),Vector3(.28,-.18-.05*k,k*.09),Vector3(.24,-.34-.04*k,k*.09)]),[.055,.042,.036])
				cord("Shiny pony",smooth([Vector3(-.18,-.10,k*.08),Vector3(-.26,-.22,k*.09),Vector3(-.24-.05*k,-.38,k*.09)]),[.062,.044,.036])
				ball("Gold trim",Vector3(.24,-.37-.04*k,k*.09),Vector3(.09,.07,.09),6)
				ball("Gold trim",Vector3(-.24-.05*k,-.41,k*.09),Vector3(.09,.07,.09),6)
				star("Gold trim",X(Vector3(-.02,-.02,k*.150),Vector3(0,0 if k>0 else 180,0)),.13)
			for i in 6:ball("Mane",Vector3(.26-.055*i,.40-.075*i,0),Vector3(.13,.12,.11),7)
			for i in 5:ball("Mane",Vector3(-.28-.045*i,.04-.075*i,0),Vector3(.13,.14,.10),7)
			ball("Saddle",Vector3(-.03,.13,0),Vector3(.26,.10,.30),8)
			cord("Gold trim",[Vector3(-.03,-.50,0),Vector3(-.03,.56,0)],.020,false,8)
			ball("Gold trim",Vector3(-.03,.57,0),Vector3.ONE*.075,7)
		"popcorn":
			sheet("Popcorn box",[-.46,-.45,.08].map(func(y):return PackedVector3Array(range(24).map(func(j):
				var p=outline("square",24)[j]
				var w:float=.56+.20*(y+.46)
				return Vector3(p.x*w,y,p.y*w)))))
			for f in 4:
				for i in 2:petal("Porcelain",X(Vector3.ZERO,Vector3(0,f*90,0))*X(Vector3((i-.5)*.26,-.43,.272),Vector3(-6,0,0)),.10,.50,.0)
			for i in 26:
				var a:=i*2.4
				var r:=.30*sqrt(fmod(i*.618,1.))
				ball("Popcorn",Vector3(sin(a)*r,.14+.26*(1.-r/.30*.8)+.02*sin(i*3.),cos(a)*r),Vector3(.17,.15,.17),6)
				if i%3==0:ball("Petal hearts",Vector3(sin(a)*r*1.08,.20+.26*(1.-r/.30*.8),cos(a)*r*1.08),Vector3(.08,.06,.08),5)
			_cheeks(-.16,.305,.13,.075)
		"dragon":
			# A cloud-riding baby: one curling body, big head, stubby horns.
			var line:=smooth([Vector3(-.40,.10,-.04),Vector3(-.44,-.16,0),Vector3(-.20,-.34,.02),Vector3(.10,-.30,.04),Vector3(.20,-.10,.03),Vector3(.10,.10,0)])
			cord("Shiny dragon",line,[.05,.115,.150])
			for i in line.size():
				if i%3==0 and i>2:ball("Dragon mane",line[i]+Vector3(-.01,.10+.02*(i%2),-.05),Vector3(.08,.11,.06),6)
			ball("Dragon mane",Vector3(-.40,.18,-.04),Vector3(.18,.20,.12),7)
			ball("Shiny dragon",Vector3(.10,.22,.04),Vector3(.44,.36,.36))
			ball("Dragon belly",Vector3(.12,.13,.18),Vector3(.26,.17,.17))
			look(Vector3(.12,.25,.205),.11,.070)
			for k in [-1.,1.]:
				cord("Gold trim",smooth([Vector3(.10+k*.09,.36,.02),Vector3(.10+k*.15,.47,-.01),Vector3(.10+k*.12,.55,-.01)]),[.032,.026,.014])
				petal("Dragon mane",X(Vector3(.10+k*.19,.27,.0),Vector3(-6,k*20,-k*66)),.12,.20,.3,.4)
				cord("Gold trim",smooth([Vector3(.12+k*.09,.13,.25),Vector3(.12+k*.22,.10,.27),Vector3(.12+k*.27,.17,.25)]),[.012,.010,.005])
				ball("Shiny dragon",Vector3(.10+k*.12,-.16,.13),Vector3(.10,.13,.10),7)
			for i in 3:ball("Dragon mane",Vector3(.10,.42-.03*i,-.02-.07*i),Vector3(.12,.13,.12),7)
			for s in [[-.24,-.42,.20],[-.04,-.46,.25],[.18,-.42,.21]]:ball("Fluff clouds",Vector3(s[0],s[1],.05),Vector3(s[2],s[2]*.7,s[2]*.9),8)
			ball("Pearl beads",Vector3(.10,-.18,.22),Vector3.ONE*.11,8)
		"bun":
			for y in [-.34,-.20]:
				turn("Bamboo",[Vector2(0,y-.06),Vector2(.42,y-.06),Vector2(.44,y),Vector2(.42,y+.06),Vector2(.36,y+.06),Vector2(.36,y+.01),Vector2(0,y+.01)],28)
				for i in 18:ball("Crust",Vector3(sin(TAU*i/18)*.435,y,cos(TAU*i/18)*.435),Vector3(.045,.12,.045),4)
			turn("Bun",[Vector2(0,-.18),Vector2(.27,-.18),Vector2(.34,-.06),Vector2(.31,.10),Vector2(.17,.22),Vector2(.04,.30),Vector2(0,.31)],32,10,.045)
			ball("Bun blush",Vector3(0,.27,0),Vector3(.16,.13,.16),8)
			_cheeks(.0,.325,.11,.075)
			for k in [-1.,1.]:cord("Fluff white",smooth([Vector3(k*.12,.36,0),Vector3(k*.16,.44,.02),Vector3(k*.10,.52,0)]),[.020,.018,.006])
			leaf("Leaves",X(Vector3(.10,.24,.10),Vector3(-30,30,-30)),.20)
		"strawberry":
			berry(X(Vector3(0,.40,0)),.92,"Strawberry","Seeds","Leaves")
			blossom("Daisies","Petal hearts",X(Vector3(.20,.40,.22),Vector3(-20,20,0)),.34)
		"milk":
			sheet("Porcelain",[-.48,-.47,.10,.18].map(func(y):return PackedVector3Array(range(24).map(func(j):
				var p=outline("square",24)[j]
				return Vector3(p.x*.62,y,p.y*.52)))))
			sheet("Shiny cap",[PackedVector3Array(range(24).map(func(j):return Vector3(outline("square",24)[j].x*.64,.16,outline("square",24)[j].y*.54))),PackedVector3Array(range(24).map(func(j):return Vector3(outline("square",24)[j].x*.60,.40,outline("square",24)[j].y*.05)))])
			ball("Shiny cap",Vector3(0,.43,0),Vector3(.60,.12,.06),8)
			_cheeks(-.12,.265,.13,.075);berry(X(Vector3(0,-.20,.27)),.17)
			cord("Straw",[Vector3(.14,.25,.06),Vector3(.20,.58,.06),Vector3(.32,.62,.06)],.030,false,8)
		"blossom":
			# Two lobes a petal, so each ends in a notch.
			for i in 10:petal("Petals",X(Vector3.ZERO,Vector3(0,0,72.*(i/2)+(-10. if i%2 else 10.)))*X(Vector3(0,.05,.004*(i%2)),Vector3(16,-10. if i%2 else 10.,0)),.27,.47,.14,.12)
			for i in 5:ball("Petal hearts",Vector3(sin(TAU*(i+.5)/5.),cos(TAU*(i+.5)/5.),.9)*.11,Vector3.ONE*.06,5)
			ball("Petal hearts",Vector3(0,0,.05),Vector3.ONE*.13,6)
		"daisy":daisy("Daisies","Petal hearts",X(Vector3.ZERO),1.05,11)
		"rose":
			rose("Roses",X(Vector3(0,.02,0)),.72)
			for a in [150.,210.,270.]:leaf("Leaves",X(Vector3(0,0,-.05),Vector3(0,0,a)),.58)
		"teacup":
			turn("Porcelain",[Vector2(0,-.30),Vector2(.17,-.29),Vector2(.30,-.10),Vector2(.36,.14),Vector2(.345,.15),Vector2(.28,-.08)],32)
			turn("Tea",[Vector2(0,.08),Vector2(.32,.08)],24)
			cord("Gold trim",ring(.352,32).map(func(p):return p+Vector3(0,.145,0)),.018,true,6)
			turn("Porcelain",[Vector2(0,-.33),Vector2(.30,-.33),Vector2(.48,-.25)],36,10,.04)
			cord("Porcelain",smooth([Vector3(.33,.08,0),Vector3(.54,.08,0),Vector3(.50,-.12,0),Vector3(.28,-.14,0)]),.035,false,8)
			blossom("Petals","Petal hearts",X(Vector3(0,-.05,.31),Vector3(12,0,0)),.24)
			for i in 3:cord("Fluff white",smooth([Vector3(.12*(i-1),.20,0),Vector3(.12*(i-1)+.05,.30,0),Vector3(.12*(i-1)-.03,.40,0),Vector3(.12*(i-1)+.03,.50,0)]),[.022,.018,.004],false,6)
		"dango":
			cord("Stick",[Vector3(0,-.56,0),Vector3(0,.52,0)],.025,false,6)
			for i in 3:ball(["Dango green","Cream","Dango pink"][i],Vector3(0,-.20+.27*i,0),Vector3.ONE*.33,12)
			_cheeks(.08,.155,.06,.045)
		"shell":
			for i in 9:petal("Shells" if i%2 else "Cream",X(Vector3(0,-.38,0),Vector3(0,0,(i-4)*17.)),.30,.86-.035*absf(i-4.),.02)
			ball("Shells",Vector3(0,-.40,.02),Vector3(.34,.18,.14),8);ball("Pearl beads",Vector3(0,-.24,.13),Vector3.ONE*.20,12)
		"starfish":
			star("Starfish",X(Vector3.ZERO),1.05)
			for i in 5:
				for k in 3:ball("Cream",Vector3(sin(TAU*i/5.),cos(TAU*i/5.),0)*(.15+.11*k)+Vector3(0,0,.16-.035*k),Vector3.ONE*(.07-.012*k),5)
			_cheeks(.02,.17,.085,.055)
		"whale":
			ball("Shiny whale",Vector3(-.05,-.05,0),Vector3(.86,.62,.58),16);ball("Belly",Vector3(-.10,-.16,.02),Vector3(.72,.44,.54),12)
			for s in [-1.,1.]:petal("Shiny whale",X(Vector3(.36,.08,0),Vector3(0,0,-40.+s*36.)),.20,.36,.1,.4)
			petal("Shiny whale",X(Vector3(.04,-.14,.26),Vector3(60,0,-150)),.16,.26,.2)
			look(Vector3(-.20,-.02,.255),.13,.065)
			for i in 3:cord("Glass drops",smooth([Vector3(-.05,.26,0),Vector3(-.05+(i-1)*.08,.42,0),Vector3(-.05+(i-1)*.20,.42-.05*absf(i-1.),0)]),[.030,.026,.040],false,6)
		"bunny":
			for s in [-1.,1.]:
				ball("Fluff bunny",Vector3(s*.16,.36,-.02),Vector3(.20,.52,.14),12,Vector3(0,0,-s*10.));ball("Satin ears",Vector3(s*.165,.36,.045),Vector3(.10,.36,.05),9,Vector3(0,0,-s*10.))
			ball("Fluff bunny",Vector3(0,-.08,0),Vector3(.78,.66,.56),16);_cheeks(-.06,.265,.16,.085)
			bow("Satin bow",X(Vector3(.22,.20,.20),Vector3(-15,10,-16)),.34)
		"crescent","moon":
			moon("Glow stars",X(Vector3.ZERO,Vector3(0,0,-18)),1.05);star("Gold trim",X(Vector3(.20,.10,.04)),.30);cord("Gold trim",[Vector3(.20,.22,.04),Vector3(.20,.42,.02)],.010,false,5)
		"star":
			star("Glow stars",X(Vector3.ZERO),1.05);_cheeks(.0,.165,.11,.065)
		"bee":
			for i in 5:ball("Stripes" if i%2 else "Honey",Vector3((i-2)*.15-.02,-.04,0),Vector3(.22,[.36,.50,.55,.48,.30][i],[.36,.50,.55,.48,.30][i]),12)
			for s in [-1.,1.]:petal("Glass wings",X(Vector3(.05,.18,s*.05),Vector3(s*24.,0,-10.+s*16.)),.32,.44,.05)
			look(Vector3(-.24,.0,.225),.085,.055)
			for s in [-1.,1.]:cord("Stripes",smooth([Vector3(-.30,.14,s*.08),Vector3(-.40,.30,s*.10),Vector3(-.46,.32,s*.12)]),[.016,.014,.036],false,5)
		"honeypot":
			turn("Honey",[Vector2(0,-.44),Vector2(.30,-.42),Vector2(.40,-.12),Vector2(.30,.16)],32);cord("Honey",ring(.31,32).map(func(p):return p+Vector3(0,.17,0)),.055,true,8)
			ball("Glass honey",Vector3(0,.19,0),Vector3(.58,.14,.58),12)
			for i in 6:cord("Glass honey",[Vector3(sin(i*1.05),0,cos(i*1.05))*.34+Vector3(0,.18,0),Vector3(sin(i*1.05),0,cos(i*1.05))*.40+Vector3(0,.04-.10*absf(sin(i*2.)),0)],[.05,.04,.055],false,7)
			cord("Stick",[Vector3(.05,.20,0),Vector3(.26,.56,0)],.028,false,7);pad("Cream","heart",X(Vector3(0,-.14,.385)),Vector2(.30,.28),.05,30)
		"toadstool":
			turn("Cream",[Vector2(0,-.46),Vector2(.20,-.44),Vector2(.15,-.20),Vector2(.17,.05)],24)
			turn("Shiny cap",[Vector2(0,.44),Vector2(.28,.36),Vector2(.46,.10),Vector2(.44,.0),Vector2(.16,.02)],36);frill("Cream",func(a):return Vector3(sin(a),0,cos(a))*.17+Vector3(0,.0,0),9,.08,.10)
			for q in [[0.,.16,.12],[.8,.24,.10],[-.8,.24,.10],[1.6,.12,.12],[-1.6,.12,.12],[.25,.35,.08],[2.6,.2,.12],[-2.6,.2,.12]]:ball("Daisies",Vector3(sin(q[0]),0,cos(q[0]))*(.47-.62*maxf(0.,q[1]-.08))+Vector3(0,q[1],0),Vector3(q[2],q[2],.09),7,Vector3(0,rad_to_deg(q[0]),0))
			_cheeks(-.20,.155,.075,.050)
		"snail":
			cord("Skin",smooth([Vector3(.40,-.34,0),Vector3(.05,-.34,0),Vector3(-.28,-.32,0),Vector3(-.36,-.05,0),Vector3(-.36,.06,0)]),[.05,.13,.12],false,10)
			ball("Skin",Vector3(-.36,.08,0),Vector3(.28,.28,.28),10);ball("Snail shell",Vector3(.10,.0,0),Vector3(.62,.60,.34),14)
			for s in [-1.,1.]:swirl("Cream",X(Vector3(.10,.0,s*.17)),.50,2.2);cord("Skin",[Vector3(-.38,.18,s*.07),Vector3(-.42,.36,s*.11)],[.022,.018,.036],false,6)
			look(Vector3(-.37,.08,.13),.055,.040)
		"acorn":
			turn("Acorn",[Vector2(0,-.46),Vector2(.14,-.38),Vector2(.30,-.10),Vector2(.30,.08)],24);turn("Acorn cap",[Vector2(0,.34),Vector2(.24,.28),Vector2(.36,.10),Vector2(.28,.04)],30,15,.03)
			cord("Acorn cap",[Vector3(0,.32,0),Vector3(.05,.48,0)],.035,false,6);_cheeks(-.10,.285,.10,.060);leaf("Leaves",X(Vector3(.05,.40,0),Vector3(0,0,-62)),.40)
		"ghost":
			sheet("Porcelain ghost",range(14).map(func(i):
				var t=i/13.
				return PackedVector3Array(range(40).map(func(j):
					var a=TAU*j/40.
					var r=.36*sin(minf(1.,t*1.7+.02)*PI*.5)*(1.+.12*t*t*cos(a*5.))+.05*t
					return Vector3(sin(a)*r,.42-.84*t+.05*t*t*cos(a*5.),cos(a)*r*.85)))))
			_cheeks(.10,.30,.12,.085)
			for s in [-1.,1.]:ball("Porcelain ghost",Vector3(s*.36,-.02,.08),Vector3(.20,.13,.13),8,Vector3(0,0,s*30.))
			bow("Satin bow",X(Vector3(.12,.38,.10),Vector3(-20,10,-14)),.30)
		"pumpkin":
			for i in 9:put(X(Vector3.ZERO,Vector3(0,40.*i,0)),func():ball("Pumpkin",Vector3(0,-.06,.20),Vector3(.32,.62,.44),10))
			cord("Stem",smooth([Vector3(0,.18,0),Vector3(.02,.34,0),Vector3(.12,.42,0)]),[.07,.05,.045],false,7);leaf("Leaves",X(Vector3(.02,.26,.02),Vector3(30,0,70)),.34)
			for s in [-1.,1.]:pad("Glow face","heart",X(Vector3(s*.15,.0,.40),Vector3(0,s*18.,0)),Vector2(.13,.12),.04,20)
			cord("Glow face",smooth([Vector3(-.17,-.13,.40),Vector3(-.06,-.21,.42),Vector3(.06,-.21,.42),Vector3(.17,-.13,.40)]),.025,false,6)
		"bat":
			for s in [-1.,1.]:
				sheet("Velvet bat",range(7).map(func(i):
					var t=i/6.
					return PackedVector3Array(range(7).map(func(j):
						var v=j/6.
						return Vector3(s*(.14+.42*t),.18*sin(t*2.6)+.10-(.34*(1.-t*.55))*v+.07*v*absf(sin(t*PI*2.)),-.04*t)))),false)
				petal("Velvet bat",X(Vector3(s*.11,.14,0),Vector3(0,0,-s*16.)),.15,.22,.1,.8)
			ball("Velvet bat",Vector3(0,.0,0),Vector3(.44,.44,.36),12);_cheeks(.02,.165,.085,.062)
		"cloud":
			puff("Fluff clouds",Vector3.ZERO,Vector3(.92,.66,.42),9);_cheeks(-.02,.235,.14,.070)
		"rainbow":
			for i in 4:cord(["Red arc","Yellow arc","Green arc","Blue arc"][i],range(17).map(func(k):return Vector3(-cos(PI*k/16.),sin(PI*k/16.),0)*(.44-.085*i)+Vector3(0,-.20,0)),.046,false,8)
			for s in [-1.,1.]:puff("Fluff clouds",Vector3(s*.33,-.24,.03),Vector3(.38,.26,.24),7)
		"hotair":
			for i in 10:sheet("Balloon" if i%2 else "Balloon light",range(11).map(func(k):
				var u=PI*(.02+.86*k/10.)
				return PackedVector3Array(range(5).map(func(j):
					var a=TAU*(i+j/4.)/10.
					return Vector3(sin(a)*sin(u)*.40,.14+cos(u)*.40,cos(a)*sin(u)*.40)))),false)
			for i in 4:cord("Gold trim",[Vector3(sin(TAU*i/4.+.8)*.15,-.22,cos(TAU*i/4.+.8)*.15),Vector3(sin(TAU*i/4.+.8)*.09,-.38,cos(TAU*i/4.+.8)*.09)],.012,false,5)
			turn("Basket",[Vector2(0,-.54),Vector2(.10,-.53),Vector2(.13,-.38),Vector2(.11,-.38)],16);pad("Heart","heart",X(Vector3(0,.16,.395)),Vector2(.26,.25),.05,28)
		"candy":candy(X(Vector3.ZERO,Vector3(0,0,-24)),.62)
		"lollipop":
			pad("Candy pink","circle",X(Vector3(0,.16,0)),Vector2(.66,.66),.13,36,true);swirl("Candy white",X(Vector3(0,.16,.11)),.58,2.4)
			cord("Stick",[Vector3(0,-.16,0),Vector3(0,-.56,0)],.032,false,7);bow("Satin bow",X(Vector3(0,-.20,.05)),.32)
		"gummy":
			ball("Glass gummy",Vector3(0,-.16,0),Vector3(.50,.54,.42),12);ball("Glass gummy",Vector3(0,.22,0),Vector3(.52,.46,.44),12)
			for s in [-1.,1.]:
				ball("Glass gummy",Vector3(s*.20,.42,0),Vector3(.19,.19,.15),8);ball("Glass gummy",Vector3(s*.27,-.05,.10),Vector3(.18,.26,.18),8,Vector3(0,0,s*36.));ball("Glass gummy",Vector3(s*.17,-.40,.10),Vector3(.24,.20,.28),8)
			_cheeks(.24,.215,.10,.055)
		"snowflake":
			snowflake("Glow snow",X(Vector3.ZERO),1.05)
			for i in 6:ball("Silver trim",Vector3(sin(TAU*i/6.),cos(TAU*i/6.),0)*.52,Vector3.ONE*.075,6)
		"penguin":
			ball("Shiny penguin",Vector3(0,-.04,0),Vector3(.68,.86,.60),15);ball("Belly",Vector3(0,-.10,.09),Vector3(.50,.68,.48),12)
			for s in [-1.,1.]:petal("Shiny penguin",X(Vector3(s*.31,.10,0),Vector3(0,0,s*150.)),.18,.40,.1,.3);ball("Beak",Vector3(s*.14,-.46,.12),Vector3(.22,.09,.26),7)
			look(Vector3(0,.12,.315),.10,.060,false);ball("Beak",Vector3(0,.04,.35),Vector3(.13,.07,.12),7)
			cord("Knit",ring(.33,28).map(func(p):return p+Vector3(0,.0-.02,0)),.05,true,7);ribbon("Knit",[Vector3(.14,-.04,.34),Vector3(.18,-.28,.36)],.13)
		"mitten":
			ball("Knit",Vector3(0,.06,0),Vector3(.52,.66,.30),12);ball("Knit",Vector3(.26,-.02,.02),Vector3(.20,.34,.20),8,Vector3(0,0,-34));fluff("Fluff white",range(12).map(func(i):return Vector3(sin(TAU*i/12.)*.20,-.28,cos(TAU*i/12.)*.11)),.17);snowflake("Silver trim",X(Vector3(0,.10,.15)),.34)
		"boba":
			turn("Milk tea",[Vector2(0,-.46),Vector2(.23,-.45),Vector2(.30,.10),Vector2(.0,.12)],28);turn("Glass cup",[Vector2(0,-.49),Vector2(.25,-.48),Vector2(.34,.18)],28);ball("Glass cup",Vector3(0,.18,0),Vector3(.70,.34,.70),12)
			for i in 12:ball("Boba pearls",Vector3(sin(i*2.4)*.22,-.39+.085*(i/5),cos(i*2.4)*.22),Vector3.ONE*.115,7)
			cord("Straw",[Vector3(.02,-.20,0),Vector3(.16,.60,0)],.042,false,8);cord("Straw",ring(.345,30).map(func(p):return p+Vector3(0,.18,0)),.022,true,6);_cheeks(-.10,.300,.11,.060)
		"pudding":
			turn("Custard",[Vector2(0,-.34),Vector2(.42,-.33),Vector2(.32,.14),Vector2(0,.16)],30);turn("Caramel",[Vector2(0,.20),Vector2(.30,.19),Vector2(.35,.10),Vector2(.345,.02)],36,8,.05)
			for k in 3:ball("Cream",Vector3(0,.22+.06*k,0),Vector3(.28-.08*k,.12,.28-.08*k),8)
			ball("Cherry",Vector3(0,.44,0),Vector3.ONE*.17,10);cord("Stem",smooth([Vector3(0,.50,0),Vector3(.03,.58,0),Vector3(.10,.62,0)]),.012,false,5);_cheeks(-.12,.405,.12,.065)
		"matcha":
			for a in [0.,52.,-52.]:leaf("Leaves",X(Vector3(0,-.34,0),Vector3(0,0,a)),.80-.10*absf(signf(a)))
			for a in [0.,52.,-52.]:put(X(Vector3(0,-.34,.03),Vector3(0,0,a)),func():cord("Stem",[Vector3.ZERO,Vector3(0,.34,.03),Vector3(0,.58,.09)],[.022,.016,.006],false,5))
			ball("Boba pearls",Vector3(0,-.32,.08),Vector3.ONE*.16,8)
		"lavender":
			for k in 3:
				var lean:float=(k-1)*17.
				put(X(Vector3(0,-.50,0),Vector3(0,0,-lean)),func():
					cord("Stem",[Vector3.ZERO,Vector3(0,.90,0)],.018,false,5)
					for i in 8:
						for s in 3:ball("Lavender" if (i+s)%2 else "Lavender light",Vector3(sin(TAU*s/3.+i)*.07,.42+.074*i,cos(TAU*s/3.+i)*.07)*Vector3(1.-.05*i,1,1.-.05*i),Vector3(.11,.14,.11)*(1.-.06*i),4))
			bow("Satin bow",X(Vector3(0,-.24,.08)),.36)
		"butterfly":butterfly("Glass butterfly","Lavender light","Gold trim",X(Vector3.ZERO),.98)
		"letter":
			pad("Paper","square",X(Vector3.ZERO),Vector2(.94,.66),.05,40,true);cord("Gold trim",[Vector3(-.42,.27,.045),Vector3(0,-.04,.065),Vector3(.42,.27,.045)],.014,false,6)
			pad("Wax seal","scallop",X(Vector3(0,-.03,.05)),Vector2(.28,.28),.05,40);pad("Cream","heart",X(Vector3(0,-.03,.09)),Vector2(.13,.12),.02,20)
		"goldfish":
			ball("Koi",Vector3(-.10,0,0),Vector3(.62,.50,.42),14);ball("Koi light",Vector3(-.14,-.08,.03),Vector3(.48,.34,.38),10)
			for a in [-60.,-95.,-130.]:petal("Koi",X(Vector3(.16,0,0),Vector3(0,0,a)),.26,.48,.25)
			for i in 3:petal("Koi",X(Vector3(-.14+.10*i,.20,0),Vector3(0,0,-14.-10.*i)),.14,.24,.1)
			for s in [-1.,1.]:petal("Koi",X(Vector3(-.06,-.08,s*.18),Vector3(s*50.,0,-140)),.16,.24,.2)
			look(Vector3(-.26,.04,.17),.09,.060)
		"lantern":
			turn("Glow paper",[Vector2(.10,.34),Vector2(.32,.24),Vector2(.40,.0),Vector2(.32,-.24),Vector2(.10,-.34)],30)
			for y in [-.24,-.12,0.,.12,.24]:cord("Lantern ribs",ring(sqrt(1.-pow(y/.40,2.))*.405,30).map(func(p):return p+Vector3(0,y,0)),.010,true,5)
			for y in [.36,-.36]:cord("Gold trim",ring(.11,18).map(func(p):return p+Vector3(0,y,0)),.030,true,6)
			for i in 6:cord("Lantern ribs",[Vector3(sin(i*1.05)*.03,-.36,cos(i*1.05)*.03),Vector3(sin(i*1.05)*.05,-.58,cos(i*1.05)*.05)],.012,false,4)
			cord("Gold trim",[Vector3(0,.36,0),Vector3(0,.52,0)],.014,false,5)
		"pinwheel":
			for i in 8:put(X(Vector3.ZERO,Vector3(0,0,45.*i)),func():sheet("Pinwheel a" if i%2 else "Pinwheel b",[PackedVector3Array([Vector3(0,0,.03),Vector3(0,.05,.03),Vector3(0,.10,.03)]),PackedVector3Array([Vector3(.05,.26,.0),Vector3(.0,.32,.09),Vector3(-.02,.30,.14)]),PackedVector3Array([Vector3(.26,.42,.0),Vector3(.16,.48,.03),Vector3(.06,.40,.12)])],false))
			ball("Gold trim",Vector3(0,0,.08),Vector3.ONE*.15,9);cord("Stick",[Vector3(0,-.04,-.03),Vector3(0,-.62,-.03)],.022,false,6)
		"planet":
			ball("Planet",Vector3.ZERO,Vector3.ONE*.64,16)
			for y in [-.10,.09]:cord("Planet band",ring(sqrt(.1024-y*y)*1.0,32).map(func(p):return p+Vector3(0,y,0)),.030,true,6)
			put(X(Vector3.ZERO,Vector3(20,0,18)),func():
				cord("Gold trim",ring(.50,48),.030,true,7,.5);cord("Glow stars",ring(.42,48),.014,true,5))
			_cheeks(.0,.315,.10,.060)
		"bobbin":
			for k in [-1.,1.]:
				ball("Spool wood",Vector3(0,k*.36,0),Vector3(.66,.16,.66),14)
				ball("Spool wood",Vector3(0,k*.43,0),Vector3(.44,.10,.44),12)
			for i in 7:cord("Thread" if i%2 else "Thread light",ring(.27+.02*sin(i*.5),24).map(func(p):return p+Vector3(0,-.25+i*.083,0)),.050,true,7)
			cord("Thread",smooth([Vector3(.26,.22,.10),Vector3(.44,.30,.14),Vector3(.50,.10,.16),Vector3(.38,-.10,.18),Vector3(.52,-.30,.16)]),.020,false,6)
			cord("Gold trim",[Vector3(.30,.58,.20),Vector3(-.34,-.52,.36)],.018,false,6)
			ball("Glow shine",Vector3(-.12,.12,.30),Vector3(.06,.10,.03),6)
			look(Vector3(0,.0,.315),.09,.060)
		"button":
			ball("Button",Vector3.ZERO,Vector3(.94,.94,.24),20)
			cord("Button rim",ring(.40,36).map(func(p):return Vector3(p.x,p.z,.07)),.055,true,8)
			for q in [[-1,1],[1,1],[-1,-1],[1,-1]]:ball("Stitch holes",Vector3(q[0]*.085,q[1]*.085+.13,.115),Vector3(.075,.075,.03),8)
			for k in [-1.,1.]:cord("Thread",[Vector3(-k*.085,.215,.128),Vector3(k*.085,.045,.128)],.020,false,6)
			look(Vector3(0,-.10,.118),.10,.060)
			ball("Glow shine",Vector3(-.24,.26,.10),Vector3(.13,.08,.04),7)
		"scissors":
			for k in [-1.,1.]:
				sheet("Silver blade",[PackedVector3Array([Vector3(k*.02,-.04,k*.02),Vector3(k*.02,-.04,k*.02+.05)]),PackedVector3Array([Vector3(k*.15,.04,k*.02),Vector3(k*.15,.04,k*.02+.05)]),PackedVector3Array([Vector3(k*.24,.52,k*.02),Vector3(k*.24,.52,k*.02+.05)]),PackedVector3Array([Vector3(k*.02,-.04,k*.02),Vector3(k*.02,-.04,k*.02+.05)])],false)
				cord("Silver blade",[Vector3(-k*.05,-.08,k*.02),Vector3(k*.11,.24,k*.02),Vector3(k*.23,.54,k*.02)],[.055,.050,.012],false,8)
				cord("Handles",ring(.155,20).map(func(p):return Vector3(p.x-k*.20,p.z*1.15-.30,k*.02)),.058,true,8)
			ball("Gold trim",Vector3(0,.0,.07),Vector3(.11,.11,.07),8)
			pad("Heart","heart",X(Vector3(0,-.02,.105)),Vector2(.15,.14),.04,20)
			bow("Satin bow",X(Vector3(.20,-.50,.06)),.26)
		"palette":
			ball("Palette wood",Vector3(0,0,0),Vector3(.98,.80,.13),18)
			ball("Palette wood",Vector3(.28,-.20,0),Vector3(.50,.44,.12),14)
			ball("Cork",Vector3(.24,-.16,.060),Vector3(.16,.13,.03),10)
			for i in 6:
				var a:=.35+i*.62
				ball(["Red arc","Yellow arc","Green arc","Blue arc","Dango pink","Shiny notes"][i],Vector3(cos(a)*.34,sin(a)*.26+.02,.075),Vector3(.17,.15,.09),9)
				ball("Glow shine",Vector3(cos(a)*.34-.03,sin(a)*.26+.05,.118),Vector3(.04,.03,.015),5)
			look(Vector3(-.06,.02,.068),.10,.060)
			cord("Stick",[Vector3(.10,-.42,.10),Vector3(.44,.42,.14)],.026,false,7)
			ball("Gold trim",Vector3(.455,.455,.14),Vector3(.075,.11,.075),8,Vector3(0,0,-22))
			ball("Heart",Vector3(.495,.560,.14),Vector3(.10,.18,.09),9,Vector3(0,0,-22))
		"pencil":
			put(X(Vector3.ZERO,Vector3(0,0,-24)),func():
				cord("Pencil",[Vector3(0,-.32,0),Vector3(0,.22,0)],.155,false,6)
				for k in [-1.,1.]:cord("Pencil stripe",[Vector3(k*.085,-.32,.105),Vector3(k*.085,.20,.105)],.020,false,5)
				cord("Pencil tip",[Vector3(0,.20,0),Vector3(0,.42,0),Vector3(0,.47,0)],[.155,.045,.030],false,10)
				ball("Heart",Vector3(0,.485,0),Vector3(.075,.13,.075),8)
				cord("Silver blade",ring(.150,20).map(func(p):return p+Vector3(0,-.35,0)),.036,true,7)
				cord("Silver blade",ring(.150,20).map(func(p):return p+Vector3(0,-.41,0)),.030,true,7)
				ball("Dango pink",Vector3(0,-.49,0),Vector3(.29,.22,.29),12)
				look(Vector3(0,-.04,.150),.075,.055))
			cord("Glow stars",smooth([Vector3(.22,.50,.0),Vector3(.36,.56,0),Vector3(.40,.44,0),Vector3(.52,.50,0)]),.018,false,6)
		"paintpot":
			sheet("Glass jar",[-.44,-.40,.02,.14,.20].map(func(y):return PackedVector3Array(ring([.24,.31,.32,.26,.27][[-.44,-.40,.02,.14,.20].find(y)],28).map(func(p):return p+Vector3(0,y,0)))))
			ball("Paint",Vector3(0,-.16,0),Vector3(.58,.50,.58),14)
			ball("Paint",Vector3(0,.19,0),Vector3(.52,.09,.52),14)
			for q in [[-.16,.02,.12],[.05,-.06,.10],[.20,.06,.09]]:cord("Paint",smooth([Vector3(q[0],.21,.24),Vector3(q[0],.10,.31),Vector3(q[0],q[1],.33)]),[q[2]*.42,q[2]*.45,q[2]*.55])
			cord("Gold trim",ring(.27,28).map(func(p):return p+Vector3(0,.15,0)),.024,true,7)
			for q in [[-.10,-14.,"Red arc"],[.02,3.,"Yellow arc"],[.13,17.,"Blue arc"]]:put(X(Vector3(q[0],.18,0),Vector3(0,0,-q[1])),func():
				cord("Stick",[Vector3.ZERO,Vector3(0,.24,0)],.026,false,6);ball("Gold trim",Vector3(0,.25,0),Vector3(.07,.08,.07),7);ball(q[2],Vector3(0,.34,0),Vector3(.10,.17,.08),8))
			look(Vector3(0,-.20,.310),.10,.062)
		"toycamera":
			ball("Camera",Vector3(0,-.04,0),Vector3(.88,.62,.36),18)
			ball("Camera light",Vector3(0,-.16,.01),Vector3(.90,.22,.37),16)
			ball("Camera",Vector3(0,.27,0),Vector3(.34,.22,.24),12)
			ball("Glow shine",Vector3(0,.28,.105),Vector3(.20,.11,.05),8)
			ball("Gold trim",Vector3(.29,.27,0),Vector3(.15,.10,.15),9)
			cord("Gold trim",ring(.205,26).map(func(q):return Vector3(q.x,q.z-.03,.185)),.034,true,7)
			ball("Camera lens",Vector3(0,-.03,.17),Vector3(.35,.35,.13),14)
			ball("Glow shine",Vector3(-.06,.04,.232),Vector3(.10,.08,.03),7)
			look(Vector3(-.30,.05,.150),.075,.052)
			bow("Satin bow",X(Vector3(-.30,.30,.06),Vector3(0,0,14)),.24)
			cord("Satin bow",smooth([Vector3(-.43,.02,0),Vector3(-.56,-.20,.02),Vector3(-.40,-.44,.03),Vector3(-.22,-.36,.06)]),[.026,.024,.022,.020],false,6)
		"filmroll":
			ball("Film can",Vector3(-.14,0,0),Vector3(.54,.70,.50),16)
			for y in [-.31,.31]:
				cord("Film can rim",ring(.185,24).map(func(q):return q+Vector3(-.14,y,0)),.045,true,7)
				ball("Film can rim",Vector3(-.14,y*1.18,0),Vector3(.16,.13,.16),9)
			var strip:=[Vector3(.10,0,.16),Vector3(.26,.03,.14),Vector3(.38,-.02,.06),Vector3(.50,-.05,.10),Vector3(.60,.02,.15)]
			for i in 4:
				var mid:Vector3=(strip[i]+strip[i+1])*.5
				var tilt:=Vector3(0,rad_to_deg(atan2(-(strip[i+1].z-strip[i].z),strip[i+1].x-strip[i].x)),rad_to_deg(atan2(strip[i+1].y-strip[i].y,.14)))
				ball("Film",mid,Vector3(.21,.50,.05),9,tilt)
				ball("Film window",mid+Vector3(0,0,.022),Vector3(.12,.25,.03),8,tilt)
				for k in [-1.,1.]:ball("Photo paper",mid+Vector3(0,k*.185,.018),Vector3(.045,.040,.03),5)
			look(Vector3(-.16,.02,.245),.10,.066)
		"snapshot":
			for k in 2:
				var x:=X(Vector3(.10-.14*k,.05-.05*k,-.06+.09*k),Vector3(0,0,-13+19*k),1.)
				petal("Photo paper",x*X(Vector3(0,-.44,0)),.66,.86,.05)
				ball("Photo paper",x*Vector3(0,-.03,0),Vector3(.66,.80,.07),12,Vector3(0,0,-13+19*k))
				ball("Photo sky",x*Vector3(0,.06,.026),Vector3(.50,.48,.05),12,Vector3(0,0,-13+19*k))
				ball("Photo hill",x*Vector3(0,-.08,.034),Vector3(.44,.19,.05),10,Vector3(0,0,-13+19*k))
			for k in [-1.,1.]:ball("Photo heart",Vector3(-.04+k*.045,.135,.085),Vector3(.125,.165,.06),10,Vector3(0,0,k*34.))
			look(Vector3(-.01,-.085,.088),.085,.056)
			ball("Gold trim",Vector3(-.06,.40,.08),Vector3(.12,.17,.08),8,Vector3(0,0,8))
			for q in [[-.40,.30,.09],[.42,-.30,.07]]:ball("Pearl beads",Vector3(q[0],q[1],.06),Vector3.ONE*q[2],7)
		"wateringcan":
			ball("Can",Vector3(.04,-.10,0),Vector3(.60,.56,.46),16)
			cord("Can rim",ring(.205,24).map(func(q):return q+Vector3(.04,.15,0)),.034,true,7)
			cord("Can rim",ring(.262,24).map(func(q):return Vector3(q.x+.04,-.30,q.z*.8)),.030,true,7)
			cord("Can",smooth([Vector3(-.18,-.20,0),Vector3(-.36,-.04,0),Vector3(-.46,.20,0)]),[.080,.055,.045],false,8)
			ball("Can rim",Vector3(-.48,.235,0),Vector3(.20,.09,.18),10,Vector3(0,0,38))
			cord("Can",smooth([Vector3(.24,.10,0),Vector3(.50,.12,0),Vector3(.50,-.20,0),Vector3(.28,-.26,0)]),.036,false,7)
			for i in 3:ball("Water",Vector3(-.56+.05*(i-1),.10-.10*absf(i-1.),.05*(i-1)),Vector3(.060,.090,.060),7)
			for k in [-1.,1.]:petal("Sprout",X(Vector3(.04+k*.05,.18,0),Vector3(0,0,-k*38.)),.18,.28,.05)
			look(Vector3(.02,-.08,.226),.11,.070)
			ball("Glow shine",Vector3(-.13,.06,.17),Vector3(.07,.10,.03),6)
		"sprout":
			ball("Clay pot",Vector3(0,-.24,0),Vector3(.56,.46,.50),16)
			cord("Clay rim",ring(.25,26).map(func(q):return q+Vector3(0,-.06,0)),.058,true,8)
			ball("Cork",Vector3(0,-.05,0),Vector3(.44,.10,.44),12)
			cord("Sprout",smooth([Vector3(0,-.04,0),Vector3(.03,.12,0),Vector3(0,.26,0)]),[.040,.032,.030],false,7)
			for k in [-1.,1.]:
				petal("Sprout" if k<0 else "Sprout light",X(Vector3(0,.24,0),Vector3(-12,0,-k*58.)),.27,.42,.07)
				cord("Sprout light" if k<0 else "Sprout",[Vector3(k*.04,.27,.035),Vector3(k*.27,.40,.045)],.012,false,5)
			look(Vector3(0,-.24,.245),.11,.070)
			bow("Satin bow",X(Vector3(.17,-.05,.25),Vector3(0,18,-8)),.20)
		"bellflower":
			cord("Sprout",smooth([Vector3(.16,-.52,-.02),Vector3(.20,-.05,-.02),Vector3(.08,.40,-.02),Vector3(-.14,.44,0),Vector3(-.20,.30,0)]),[.034,.032,.028,.022,.018],false,7)
			petal("Sprout",X(Vector3(.17,-.40,0),Vector3(0,0,-52)),.17,.42,.05)
			petal("Sprout light",X(Vector3(.17,-.44,0),Vector3(0,0,46)),.15,.34,.05)
			ball("Bellflower",Vector3(-.20,.10,0),Vector3(.40,.42,.38),14)
			for i in 6:
				var a:=TAU*i/6.
				ball("Bellflower light",Vector3(-.20+cos(a)*.155,-.10,sin(a)*.150),Vector3(.17,.15,.17),9)
			ball("Gold trim",Vector3(-.20,-.19,0),Vector3(.085,.10,.085),8)
			look(Vector3(-.20,.09,.185),.085,.058)
			for q in [[.25,.20,.20],[.28,-.08,.16]]:
				ball("Bellflower light",Vector3(q[0]+.03,q[1],.03),Vector3(q[2],q[2]*1.1,q[2]),9)
				ball("Bellflower",Vector3(q[0]+.03,q[1]+q[2]*.34,.03),Vector3(q[2]*.7,q[2]*.5,q[2]*.7),8)
		"dreampillow":
			ball("Pillow",Vector3(0,-.04,0),Vector3(.74,.54,.34),18)
			for q in [[-1,1],[1,1],[1,-1],[-1,-1]]:
				ball("Pillow",Vector3(q[0]*.28,-.04+q[1]*.19,0),Vector3(.27,.24,.20),10)
				ball("Pillow piping",Vector3(q[0]*.395,-.04+q[1]*.29,0),Vector3(.085,.085,.085),7)
			for k in [-1.,1.]:
				for i in 3:petal("Fluff clouds",X(Vector3(k*.34,.02-.05*i,-.06),Vector3(0,0,-k*(48.+i*30.))),.13,.32-.05*i,.05)
			_cheeks(-.05,.168,.14,.075)
			star("Gold trim",X(Vector3(.20,.20,.13),Vector3(-12,8,-12)),.17)
		"dreamsheep":
			puff("Sheep wool",Vector3(.03,-.06,0),Vector3(.84,.60,.50),11)
			for q in [[-.16,.12],[.22,.12],[-.16,-.12],[.22,-.12]]:ball("Cork",Vector3(q[0],-.42,q[1]),Vector3(.11,.17,.11),8)
			ball("Sheep face",Vector3(-.16,.06,.22),Vector3(.36,.34,.26),14)
			for k in [-1.,1.]:ball("Sheep face",Vector3(-.16+k*.21,.11,.18),Vector3(.18,.09,.08),8,Vector3(0,0,-k*22.))
			puff("Sheep wool",Vector3(-.16,.24,.19),Vector3(.30,.17,.22),6)
			look(Vector3(-.16,.05,.345),.085,.058)
			moon("Glow stars",X(Vector3(.27,.30,.05),Vector3(0,0,-20)),.30)
		"nightcap":
			ball("Night cloth",Vector3(-.03,.02,0),Vector3(.60,.56,.52),16)
			cord("Night cloth",smooth([Vector3(-.04,.12,0),Vector3(.10,.40,0),Vector3(.34,.34,.02),Vector3(.43,.08,.04)]),[.23,.16,.10,.045],false,12)
			cord("Night band",ring(.275,26).map(func(q):return Vector3(q.x-.03,-.20,q.z*.88)),.085,true,9)
			puff("Night band",Vector3(.44,-.02,.05),Vector3(.20,.20,.20),7)
			look(Vector3(-.05,-.195,.315),.09,.058)
			for q in [[-.15,.10,.235,.13],[.10,.14,.235,.10],[.19,.38,.115,.08]]:star("Gold trim",X(Vector3(q[0],q[1],q[2]),Vector3(-16,0,q[0]*40.)),q[3])
		"rocket":
			turn("Rocket",[Vector2(0,.52),Vector2(.16,.30),Vector2(.23,.0),Vector2(.17,-.28),Vector2(0,-.30)],28);turn("Rocket red",[Vector2(0,.56),Vector2(.10,.42),Vector2(.165,.29)],28)
			for i in 4:put(X(Vector3.ZERO,Vector3(0,90.*i+45.,0)),func():petal("Rocket red",X(Vector3(0,-.02,.18),Vector3(150,0,0)),.10,.42,-.3,.4))
			ball("Glass window",Vector3(0,.08,.205),Vector3(.20,.20,.09),10);cord("Gold trim",ring(.105,24).map(func(p):return Vector3(p.x,p.z+.08,.215)),.020,true,6)
			for i in 3:petal("Glow stars",X(Vector3((i-1)*.07,-.28,0),Vector3(0,0,180+(i-1)*12.)),.13,.26-.06*absf(i-1.),.05,.6)
		"cat":
			for s in [-1.,1.]:petal("Fluff cat",X(Vector3(s*.24,.10,0),Vector3(0,0,-s*16.)),.34,.40,.0,.7);petal("Satin ears",X(Vector3(s*.24,.14,.05),Vector3(0,0,-s*16.)),.20,.28,.0,.7)
			ball("Fluff cat",Vector3(0,-.08,0),Vector3(.84,.68,.58),16);_cheeks(-.06,.275,.17,.085)
			for s in [-1.,1.]:
				for k in 2:cord("Whiskers",[Vector3(s*.28,-.14-.06*k,.22),Vector3(s*.50,-.11-.10*k,.20)],[.011,.009,.004],false,4)
			for k in 3:cord("Whiskers",[Vector3((k-1)*.09,.25,.09),Vector3((k-1)*.08,.14,.20)],[.010,.022,.006],false,5)
		"fishbone":
			cord("Fishbone",[Vector3(-.24,0,0),Vector3(.34,0,0)],.032,false,7);ball("Fishbone",Vector3(-.34,0,0),Vector3(.30,.30,.16),10);ball("Eyes",Vector3(-.36,.03,.08),Vector3(.06,.07,.03),6)
			for i in 4:cord("Fishbone",[Vector3(-.10+.12*i,.19-.03*i,0),Vector3(-.13+.12*i,0,0),Vector3(-.10+.12*i,-.19+.03*i,0)],[.028,.030,.028],false,6)
			for s in [-1.,1.]:ball("Fishbone",Vector3(.40,s*.09,0),Vector3(.12,.24,.09),7,Vector3(0,0,-s*32.))
		"coffee":
			turn("Porcelain",[Vector2(0,-.40),Vector2(.24,-.38),Vector2(.32,-.10),Vector2(.31,.16),Vector2(.28,.15)],30);turn("Coffee",[Vector2(0,.11),Vector2(.29,.11)],24)
			cord("Porcelain",smooth([Vector3(.29,.06,0),Vector3(.50,.05,0),Vector3(.48,-.18,0),Vector3(.27,-.20,0)]),.045,false,8);put(X(Vector3(0,.12,.02),Vector3(-90,0,0)),func():pad("Cream","heart",X(Vector3.ZERO),Vector2(.32,.30),.03,26))
			paw("Coffee",X(Vector3(0,-.12,.31)),.26)
			for i in 2:cord("Fluff white",smooth([Vector3(.14*i-.07,.22,0),Vector3(.14*i-.02,.34,0),Vector3(.14*i-.10,.44,0),Vector3(.14*i-.05,.54,0)]),[.022,.020,.004],false,6)
		"bear":
			for s in [-1.,1.]:ball("Fluff bear",Vector3(s*.28,.26,0),Vector3(.28,.28,.18),10);ball("Satin ears",Vector3(s*.28,.26,.07),Vector3(.16,.16,.08),8)
			ball("Fluff bear",Vector3(0,-.04,0),Vector3(.80,.72,.60),16);ball("Muzzle",Vector3(0,-.14,.24),Vector3(.32,.24,.18),10);ball("Eyes",Vector3(0,-.08,.335),Vector3(.10,.07,.05),7);look(Vector3(0,.03,.29),.17,.075,false)
		"croissant":
			for i in 7:
				var a:=lerpf(-1.9,1.9,i/6.)
				ball("Crust",Vector3(sin(a*.62)*.42,-.12+cos(a*.62)*.20,0),Vector3(.26,.52-.10*absf(i-3.),.38-.06*absf(i-3.)),9,Vector3(0,0,-rad_to_deg(a*.5)))
			look(Vector3(0,.10,.195),.10,.055)
		"cookie":
			pad("Cookie","scallop",X(Vector3.ZERO),Vector2(.94,.94),.14,64,true)
			for i in 9:ball("Chocolate",Vector3(sin(i*2.4),cos(i*2.4),0)*(.13+.030*i)+Vector3(0,0,.115-.0075*i),Vector3(.12,.11,.07),6,Vector3(0,0,i*50.))
			_cheeks(-.02,.14,.11,.055)
		"frog":
			ball("Shiny frog",Vector3(0,-.08,0),Vector3(.86,.64,.60),16);ball("Belly",Vector3(0,-.22,.07),Vector3(.62,.36,.50),10)
			for s in [-1.,1.]:ball("Shiny frog",Vector3(s*.22,.22,.06),Vector3(.30,.30,.28),10);ball("Daisies",Vector3(s*.22,.23,.13),Vector3(.21,.21,.17),9);ball("Eyes",Vector3(s*.21,.23,.20),Vector3(.12,.14,.07),8);ball("Blush",Vector3(s*.30,-.08,.235),Vector3(.13,.08,.04),7)
			cord("Eyes",smooth([Vector3(-.20,-.06,.265),Vector3(-.10,-.13,.29),Vector3(.10,-.13,.29),Vector3(.20,-.06,.265)]),.016,false,5)
		"lotus":
			for row in 3:
				for i in [8,7,5][row]:petal(["Lotus","Lotus light","Lotus"][row],X(Vector3(0,-.18,0),Vector3(0,360.*(i+.5*(row%2))/[8,7,5][row],0))*X(Vector3(0,0,.05),Vector3([68.,42.,18.][row],0,0)),.26,[.50,.50,.46][row],-.20,.45)
			ball("Petal hearts",Vector3(0,-.02,0),Vector3(.18,.16,.18),8)
		"drop":
			pad("Glass drops","drop",X(Vector3.ZERO),Vector2(.86,.96),.24,40,true);_cheeks(-.16,.20,.085,.055);ball("Glow shine",Vector3(-.12,.10,.14),Vector3(.07,.13,.04),6)
		"crown":
			turn("Gold trim",[Vector2(.36,-.28),Vector2(.38,-.24),Vector2(.38,-.10)],40)
			for i in 7:
				var a:=TAU*i/7.
				put(X(Vector3(sin(a),0,cos(a))*.38+Vector3(0,-.14,0),Vector3(0,rad_to_deg(a),0)),func():petal("Gold trim",X(Vector3.ZERO,Vector3(12,0,0)),.32,.42,.0,.8);ball("Pearl beads",Vector3(0,.42,.09),Vector3.ONE*.10,7);ball("Ruby gem",Vector3(0,-.03,.03),Vector3(.10,.10,.05),7))
			cord("Fluff white",ring(.39,30).map(func(p):return p+Vector3(0,-.28,0)),.055,true,7)
		"key":
			pad("Gold trim","heart",X(Vector3(0,.30,0)),Vector2(.12,.11),.05,20,true);cord("Gold trim",outline("heart",40).map(func(p):return Vector3(p.x*.42,p.y*.40+.28,0)),.050,true,8);cord("Gold trim",[Vector3(0,.12,0),Vector3(0,-.52,0)],.042,false,8)
			for y in [-.46,-.32]:cord("Gold trim",[Vector3(0,y,0),Vector3(.18,y,0)],.036,false,7)
			ball("Ruby gem",Vector3(0,.08,.02),Vector3.ONE*.13,8)
		"peach":
			for s in [-1.,1.]:ball("Peach",Vector3(s*.12,-.04,0),Vector3(.62,.74,.62),14,Vector3(0,0,s*8.))
			ball("Peach blush",Vector3(.13,.10,.02),Vector3(.52,.44,.56),12);for a in [58.,-58.]:leaf("Leaves",X(Vector3(0,.32,0),Vector3(10,0,a)),.44)
			cord("Stem",[Vector3(0,.28,0),Vector3(.03,.46,0)],.032,false,6);_cheeks(-.04,.315,.13,.065)
		"bird":
			ball("Fluff bird",Vector3(0,-.04,0),Vector3(.68,.66,.62),14);ball("Belly",Vector3(-.04,-.16,.08),Vector3(.46,.42,.48),10);look(Vector3(-.06,.06,.275),.12,.065,false);ball("Beak",Vector3(-.06,-.01,.32),Vector3(.11,.08,.14),7)
			for s in [-1.,1.]:petal("Fluff bird",X(Vector3(s*.31,.02,-.02),Vector3(0,0,s*132.)),.24,.36,.2)
			for a in [-18.,8.,30.]:petal("Fluff bird",X(Vector3(0,.26,0),Vector3(0,0,a)),.08,.22,.2,.4)
		"note":
			for s in [-1.,1.]:ball("Shiny notes",Vector3(s*.25-.06,-.32+.05*s,0),Vector3(.30,.23,.18),10,Vector3(0,0,24));cord("Shiny notes",[Vector3(s*.25+.07,-.28+.05*s,0),Vector3(s*.25+.07,.32+.06*s,0)],.030,false,7)
			for y in [0.,-.13]:ribbon("Shiny notes",[Vector3(-.19,.26+y,0),Vector3(.33,.38+y,0)],.11)
			star("Glow stars",X(Vector3(-.32,.30,.02)),.24)
		"bell":
			turn("Gold trim",[Vector2(0,.36),Vector2(.14,.32),Vector2(.22,.05),Vector2(.40,-.26),Vector2(.42,-.32),Vector2(.30,-.28)],32);ball("Gold trim",Vector3(0,-.33,0),Vector3.ONE*.18,8)
			bow("Satin bow",X(Vector3(0,.36,.06)),.66);cord("Pearl beads",ring(.33,30).map(func(p):return p+Vector3(0,-.13,0)),.024,true,6)
		"locket":
			pad("Gold trim","heart",X(Vector3.ZERO),Vector2(.94,.90),.16,44,true);pad("Heart","heart",X(Vector3(0,.01,.09)),Vector2(.62,.58),.12,40);beads("Pearl beads",outline("heart",90).map(func(p):return Vector3(p.x*.80,p.y*.77,.13)),18,.070)
			moon("Gold trim",X(Vector3(0,.0,.21)),.26)
		"potion":
			turn("Glass potion",[Vector2(0,-.46),Vector2(.28,-.42),Vector2(.40,-.16),Vector2(.28,.08),Vector2(.11,.20),Vector2(.11,.36)],32);ball("Glow bubbles",Vector3(0,-.18,0),Vector3(.62,.36,.62),12)
			for i in 6:ball("Glow bubbles",Vector3(sin(i*2.4)*.18,-.02+.07*(i%4),cos(i*2.4)*.16),Vector3.ONE*(.07+.02*(i%3)),6)
			cord("Gold trim",ring(.12,20).map(func(p):return p+Vector3(0,.20,0)),.030,true,6);ball("Cork",Vector3(0,.42,0),Vector3(.24,.20,.24),9);pad("Paper","star",X(Vector3(0,-.18,.385)),Vector2(.28,.28),.03,30)
		"crystal":
			for q in [[0.,.0,.34,.94],[-22.,-.16,.24,.66],[24.,.17,.24,.62],[-46.,-.22,.17,.42],[48.,.23,.17,.40]]:crystal("Glass crystal",X(Vector3(q[1],-.44,0),Vector3(0,0,-q[0])),q[2],q[3])
			ball("Silver trim",Vector3(0,-.42,0),Vector3(.62,.18,.36),9);for i in 3:star("Glow stars",X(Vector3([-.3,.32,.05][i],[.28,.22,.02][i],.18)),.17)
		"spellbook":
			for s in [-1.,1.]:
				put(X(Vector3.ZERO,Vector3(0,s*-16.,0)),func():pad("Book cover","square",X(Vector3(s*.24,0,-.03)),Vector2(.52,.72),.05,30,true);pad("Paper","square",X(Vector3(s*.23,0,.02)),Vector2(.46,.64),.07,30))
			star("Glow stars",X(Vector3(-.23,.04,.12)),.30);moon("Gold trim",X(Vector3(.24,.04,.12)),.32);ribbon("Satin bow",[Vector3(.02,.30,.10),Vector3(.02,-.20,.12),Vector3(.06,-.52,.10)],.08)
		"umbrella":
			for i in 8:sheet("Umbrella a" if i%2 else "Umbrella b",range(7).map(func(k):
				var u=PI*.5*k/6.
				return PackedVector3Array(range(5).map(func(j):
					var a=TAU*(i+j/4.)/8.
					return Vector3(sin(a)*sin(u)*.50,.04+cos(u)*.38-.05*sin(u)*absf(sin(a*4.))+.05*sin(u),cos(a)*sin(u)*.50)))),false)
			cord("Stick",smooth([Vector3(0,.42,0),Vector3(0,.0,0),Vector3(0,-.40,0),Vector3(.07,-.52,0),Vector3(.16,-.44,0)]),.026,false,7);ball("Gold trim",Vector3(0,.46,0),Vector3.ONE*.09,7)
		"duck":
			ball("Duck",Vector3(.08,-.18,0),Vector3(.76,.48,.52),14);ball("Duck",Vector3(-.16,.17,.02),Vector3(.50,.48,.46),14);petal("Duck",X(Vector3(.36,-.14,0),Vector3(0,0,-38)),.22,.30,.1,.5)
			for s in [-1.,1.]:petal("Duck",X(Vector3(.04,-.08,s*.25),Vector3(0,0,-108)),.24,.36,.1)
			look(Vector3(-.18,.21,.225),.10,.060,false);ball("Beak",Vector3(-.18,.13,.27),Vector3(.18,.09,.16),8)
		"heart":
			pad("Heart","heart",X(Vector3.ZERO),Vector2(1.,.96),.26,44,true);_cheeks(.04,.262,.13,.075);ball("Glow shine",Vector3(-.26,.26,.15),Vector3(.13,.08,.05),6,Vector3(0,0,30))
		"kite":
			for i in 4:
				var c:=[Vector3(0,.50,0),Vector3(.32,.12,0),Vector3(0,-.42,0),Vector3(-.32,.12,0)]
				sheet(["Red arc","Yellow arc","Green arc","Blue arc"][i],[PackedVector3Array([Vector3(0,.12,.10),Vector3(0,.12,.10)]),PackedVector3Array([c[i],c[(i+1)%4]])],false)
			cord("Gold trim",[Vector3(0,.50,0),Vector3(.32,.12,0),Vector3(0,-.42,0),Vector3(-.32,.12,0)],.018,true,6)
			cord("Stick",smooth([Vector3(0,-.42,0),Vector3(.10,-.54,0),Vector3(-.02,-.66,0),Vector3(.10,-.78,0)]),.012,false,5);for i in 2:bow("Satin bow",X(Vector3([.09,.0][i],[-.54,-.68][i],.02)),.24,"",0.)
			look(Vector3(0,.12,.10),.08,.055)
		"balloons":
			for q in [[-.22,.18,"Red arc"],[.22,.22,"Blue arc"],[0.,.36,"Yellow arc"]]:
				ball(q[2],Vector3(q[0],q[1],.05*signf(q[0])),Vector3(.38,.44,.36),12);cord("Stick",[Vector3(q[0],q[1]-.21,0),Vector3(q[0]*.3,-.20,0),Vector3(0,-.46,0)],.010,false,5);ball("Glow shine",Vector3(q[0]-.09,q[1]+.10,.15),Vector3(.05,.08,.03),5)
			bow("Satin bow",X(Vector3(0,-.44,.03)),.32)
		"lemon":
			pad("Lemon rind","circle",X(Vector3.ZERO),Vector2(.96,.96),.10,48,true);pad("Cream","circle",X(Vector3(0,0,.05)),Vector2(.84,.84),.065,40)
			for i in 8:petal("Lemon",X(Vector3(0,0,.105),Vector3(0,0,45.*i))*X(Vector3(0,.05,0)),.25,.32,-.03)
			_cheeks(.02,.13,.09,.050)
		"melon":
			sheet("Melon flesh",[-.07,.07].map(func(z):return PackedVector3Array(range(20).map(func(i):return Vector3(cos(-PI*i/19.)*.46,sin(-PI*i/19.)*.46+.20,z)))),true)
			for z in [-.07,.07]:sheet("Melon flesh",[PackedVector3Array(range(20).map(func(i):return Vector3(cos(-PI*i/19.)*.46,sin(-PI*i/19.)*.46+.20,z))),PackedVector3Array(range(20).map(func(_i):return Vector3(0,.10,z*1.25)))])
			cord("Cream",range(20).map(func(i):return Vector3(cos(-PI*i/19.)*.45,sin(-PI*i/19.)*.45+.20,0)),.090,false,8);cord("Melon rind",range(20).map(func(i):return Vector3(cos(-PI*i/19.)*.50,sin(-PI*i/19.)*.50+.20,0)),.085,false,8)
			for i in 5:ball("Melon seeds",Vector3((i-2)*.15,-.02-.13*(i%2)*.5+.03*absf(i-2.),.095),Vector3(.05,.085,.03),6);_cheeks(.08,.085,.10,.045)
		"cherries":
			for s in [-1.,1.]:ball("Cherry",Vector3(s*.22,-.22,0),Vector3.ONE*.44,14);cord("Stem",smooth([Vector3(s*.21,-.02,0),Vector3(s*.14,.22,0),Vector3(.03,.42,0)]),.024,false,6);ball("Glow shine",Vector3(s*.22-.08,-.12,.17),Vector3(.09,.07,.04),6)
			leaf("Leaves",X(Vector3(.03,.40,0),Vector3(10,0,-70)),.44);look(Vector3(.22,-.24,.215),.075,.045)
		"jamtoast":
			sheet("Crust",[-.09,.09].map(func(z):return PackedVector3Array(range(40).map(func(i):
				var p=outline("square",40)[i]
				return Vector3(p.x*(.86+.10*maxf(0.,p.y)),p.y*.84+.05*absf(sin(p.x*6.))*float(p.y>.3),z)))))
			pad("Bread","square",X(Vector3(0,0,.07)),Vector2(.80,.76),.05,40);pad("Bread","square",X(Vector3(0,0,-.07),Vector3(0,180,0)),Vector2(.80,.76),.05,40)
			pad("Jam","cloud",X(Vector3(0,.02,.10)),Vector2(.60,.54),.045,40);_cheeks(.02,.145,.10,.055)
