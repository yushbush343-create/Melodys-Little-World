extends RefCounted
## The craft table's pages: what to make, the shelf, my prints, the secret pot
## and the market stall.
const Craft := preload("res://play/craft_data.gd")
const Secret := preload("res://play/secret_data.gd")
const Crafts := preload("res://play/crafts.gd")
const Stall := preload("res://play/stall.gd")
const ShopView := preload("res://ui/play/shop_view.gd")
const PartNames := ["Main","Second","Accent"]
const TINT := """shader_type canvas_item;
uniform vec3 a:source_color;uniform vec3 b:source_color;uniform vec3 c:source_color;
vec3 hsv(vec3 q){vec4 p=mix(vec4(q.bg,-1.,2./3.),vec4(q.gb,0.,-1./3.),step(q.b,q.g));vec4 r=mix(vec4(p.xyw,q.r),vec4(q.r,p.yzx),step(p.x,q.r));float d=r.x-min(r.w,r.y);return vec3(abs(r.z+(r.w-r.y)/(6.*d+1e-5)),d/(r.x+1e-5),r.x);}
void fragment(){vec4 t=texture(TEXTURE,UV);vec3 h=hsv(t.rgb);
float pink=step(.18,h.y)*(1.-smoothstep(.030,.055,abs(fract(h.x-.955+.5)-.5)));
float mint=step(.14,h.y)*(1.-smoothstep(.04,.08,abs(h.x-.434)));
float cream=(1.-pink)*(1.-mint)*step(.70,h.z)*smoothstep(.02,.05,h.y)*(1.-smoothstep(.14,.22,h.y))*(1.-smoothstep(.05,.09,abs(h.x-.10)));
t.rgb=mix(t.rgb,a*h.z*1.05,pink);t.rgb=mix(t.rgb,c*h.z*1.2,mint);t.rgb=mix(t.rgb,b*h.z,cream);COLOR=t;}"""
static var _shader:Shader
static var _cols:=["#F28BA6","#FFF1DF","#8CCBB1"] # the last colours, for the next piece
static var _part:=0
static var pot:=[]
var s # the sheet

func _init(sheet)->void:s=sheet
func show(page:String,arg:String)->void:call({"prints":"cloths","print":"cloth"}.get(page,page),arg) # GDScript keeps those names
func shop():return s.play.shop
func data()->Dictionary:return s.play.store.data

## A tile whose picture wears the colours of the piece.
static func card(sheet,m:Dictionary,go:Callable)->Button:
	var t:Button=sheet.tile(sheet.art("toy_made_"+m.k),Craft.title(m.k),go,"%d star%s"%[Craft.stars(m),"" if Craft.stars(m)==1 else "s"])
	if _shader==null:
		_shader=Shader.new()
		_shader.code=TINT
	var look:=ShaderMaterial.new()
	look.shader=_shader
	for k in 3:look.set_shader_parameter("abc"[k],Color(m.c.get_slice(",",k)))
	t.get_child(0).get_child(0).material=look
	return t

# --- making --------------------------------------------------------------------
func craft(arg:String)->void:
	if not Craft.GROUPS.has(arg):arg="wear"
	var tabs:=[]
	for g in Craft.GROUPS:tabs.append(s.btn(Craft.GROUPS[g],s._show_page.bind("craft:"+g),g==arg,130))
	tabs.append(s.btn("My shelf (%d)"%data().made.size(),s.open.bind("shelf"),false,120))
	var cards:=[]
	for id in Craft.CRAFTS:
		if Craft.CRAFTS[id][1]!=arg:continue
		var seen:=range(5).filter(func(n):return data().crafted.has("%s_%d"%[id,n])).size()
		cards.append(s.tile(s.art("toy_made_%s_%d"%[id,s.play._today()%5]),Craft.CRAFTS[id][0],s.open.bind("make:%s_0"%id),"%d of 5 made"%seen if seen else "new",false,Vector2(132,124)))
	var r:int=shop().rank()
	var next:="" if r==Craft.RANKS.size()-1 else ", %d more to: %s"%[Craft.NEED[r+1]-shop().total(),Craft.RANKS[r+1]]
	s._fill("Craft table",Craft.RANKS[r]+next,s.column([s.line(tabs),s.grid(cards)]))

func make(kind:String)->void:
	if not Craft.known(kind):return craft("")
	var id:=kind.get_slice("_",0)
	var c:Array=Craft.CRAFTS[id]
	var view:=ShopView.new("made:%s:%s"%[kind,",".join(_cols)],s,232.)
	var designs:=[]
	for n in 5:
		var one:="%s_%d"%[id,n]
		var t:Button=s.tile(s.art("toy_made_"+one),"",s._show_page.bind("make:"+one),"",false,Vector2(54,54))
		t.accessibility_name=c[7][n]
		if one==kind:t.add_theme_stylebox_override("normal",s._style(s.BLOOM,s.BERRY,3,16))
		designs.append(t)
	var parts:=[]
	for k in 3:
		var b:Button=s.btn(PartNames[k],func():
			_part=k
			s._show_page("make:"+kind),k==_part,84)
		parts.append(b)
	parts.append(s.btn("Surprise",func():
		for k in 3:_cols[k]=Craft.PALETTE.pick_random()
		s._show_page("make:"+kind),false,92))
	var colours:=GridContainer.new()
	colours.columns=12
	colours.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	for hex in Craft.PALETTE:
		colours.add_child(s.swatch(Color(hex),func():
			_cols[_part]=hex
			Craft.dress(view._who,_cols),28))
	var start:Button=s.btn("Make it",func():
		if shop().full():s.toast("The shelf is full. Place, give or sell something first")
		else:s.open("craftwork:"+kind),true,130)
	s._fill(c[7][int(kind.get_slice("_",1))],c[2],_beside(view,s.column([s.line(designs),s.line(parts),colours,s.line([start])],8)))

func _beside(view:Control,side:Control)->HBoxContainer:
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",12)
	view.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	h.add_child(view)
	side.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	h.add_child(side)
	return h

func craftwork(kind:String)->void:
	if not Craft.known(kind):return craft("")
	var cols:=_cols.duplicate()
	s._stage(Crafts.make(kind,cols),Craft.title(kind),func(got:int,_points:int):
		var paid:Array=shop().finish(kind,cols,got)
		s._leave()
		s.page="make:"+kind # Back leads to the design, not to a finished piece
		s.ring("pet")
		_made(data().made.size()-1,[s.stars(got,34),s.text(["","It has so much character","Lovely work!","A masterpiece!"][got],19,s.BERRY,s.TITLE),s.text("%d hearts%s"%[paid[0],". New rank: "+paid[1] if paid[1]!="" else ""],15)]))

## One thing from the shelf, and everything it can become.
func _made(i:int,words:Array)->void:
	var m:Dictionary=data().made[i]
	var craft_:String=m.k.get_slice("_",0)
	var go:=[s.btn("Put in the room",func():
		if s.play.town.on():s.toast("Things made by hand go in your room at home")
		elif shop().place(i,s):s.close(),true,140)]
	if Craft.wear(craft_)!="":go.append(s.btn("Wear it",func():
		if shop().wear(i):s.close(),true,96))
	var more:=[s.btn("Give it",func():
		if s.play.town.on():s.open("place:"+s.play.town.here)
		else:
			s.toast("Visit an island, then tap a neighbor")
			s.open("town"),false,96),s.btn("Sell it",s.open.bind("stall"),false,96),s.btn("Make another",s.open.bind("make:"+m.k),false,124)]
	s._fill(Craft.title(m.k),Craft.CRAFTS[craft_][2],_beside(ShopView.new("made:%s:%s"%[m.k,m.c.left(23)],s,232.),s.column(words+[s.line(go),s.line(more)],10)))

func handmade(arg:String)->void:
	var i:=int(arg)
	if i<0 or i>=data().made.size():return shelf("")
	var m:Dictionary=data().made[i]
	_made(i,[s.stars(Craft.stars(m),28),s.text("Worth %d hearts at your stall"%Craft.price(m),15)])

func shelf(_arg:String)->void:
	var cards:=[]
	for i in range(data().made.size()-1,-1,-1):cards.append(card(s,data().made[i],s.open.bind("handmade:%d"%i)))
	if cards.is_empty():return s._fill("Made by hand","The shelf is waiting",s._pair(s.art("toy_made_pottery_1"),s.column([s.text("Everything you make lands here first. Wear it, place it, give it or sell it.",16),s.line([s.btn("Make something",s.open.bind("craft"),true,150)])],12)))
	s._fill("Made by hand","%d on the shelf, room for %d"%[data().made.size(),maxi(0,Craft.MAX-data().made.size())],s.column([s.grid(cards),s.line([s.btn("Make more",s.open.bind("craft"),true,120),s.btn("Open my stall",s.open.bind("stall"),false,130)])]))

# --- my prints ---------------------------------------------------------------------
func cloths(_arg:String)->void:
	var cards:=[]
	for id in shop().slots():
		var picture:Texture2D=shop().Atelier.print_picture(id)
		cards.append(s.tile(picture if picture else s.art("icon_prints"),"Print "+id.trim_prefix("print_"),s.open.bind(("print:" if picture else "drawprint:")+id),"" if picture else "draw one",picture==null,Vector2(120,120)))
	s._fill("My prints","Draw your own cloth and Melody wears it",s.grid(cards))

func cloth(id:String)->void:
	var picture:Texture2D=shop().Atelier.print_picture(id) if id in shop().slots() else null
	if picture==null:return cloths("")
	var go:=[s.btn("Wear it",func():
		if shop().wear_print(id):s.close(),true,110),s.btn("Draw a new one",s.open.bind("drawprint:"+id),false,140),s.btn("Throw away",func():s.ask("Throw this print away? A dress that wears it goes back to its own cloth.","Throw away",func():
			s.play.store.drop_print(id)
			s._show_page("prints")),false,120)]
	s._fill("Print "+id.trim_prefix("print_"),"Make it bigger, smaller or tinted in the wardrobe",s._pair(picture,s.column([s.text("It goes on the biggest piece she wears.",16),s.line(go)],12)))

func drawprint(id:String)->void:
	if id not in shop().slots():return cloths("")
	var p=s.Painter.new()
	p.sheet=s
	p.store=s.play.store
	p.print_id=id
	s._fill("Draw your cloth","The bright square in the middle becomes the cloth",p)

# --- the secret pot -----------------------------------------------------------------
func mixing(_arg:String)->void:
	pot=pot.filter(func(f):return shop().count(f)>0)
	var foods:Array=shop().foods()
	var known:int=data().secrets.size()
	# The empty/single-food fallback does not own the normal grid or toolbar.
	# Choose it before constructing any controls, rather than strand them.
	if foods.size()<2:return s._fill("Secret pot","%d of 100 secret dishes"%known,s._pair(s.art("icon_secret"),s.column([s.text("The pot needs two different foods. Cook or pick some first.",16),s.line([s.btn("Cook",s.open.bind("cook:bake"),true),s.btn("Garden",s.open.bind("garden"))])],12)))
	var cards:=[]
	for f in foods:
		cards.append(s.tile(s.art(shop().food_art(f)),shop().food_name(f),func():
			if f in pot:pot.erase(f)
			else:
				if pot.size()==2:pot.pop_front()
				pot.append(f)
			s._show_page("mixing"),"in the pot" if f in pot else "x %d"%shop().count(f)))
		if f in pot:cards[-1].add_theme_stylebox_override("normal",s._style(s.BLOOM,s.BERRY,3,16))
	var words:String=" and ".join(pot.map(func(f):return shop().food_name(f))) if not pot.is_empty() else "Pick two foods"
	var top:=[s.text(words,17,s.BERRY,s.TITLE)]
	top[0].custom_minimum_size.x=350
	if pot.size()==2:top.append(s.btn("Mix them",s.open.bind("mixwork"),true,110))
	top.append(s.btn("Riddles",s.open.bind("cook:secret"),false,90))
	s._fill("Secret pot","%d of 100 secret dishes. If two foods make nothing, you keep them"%known,s.column([s.line(top),s.grid(cards)]))

func mixwork(_arg:String)->void:
	if pot.size()<2 or pot.any(func(f):return shop().count(f)<1):return mixing("")
	var two:=pot.duplicate()
	var b:Control=Crafts.make("mix",[])
	b.foods=two
	b.secret=Secret.mix(two[0],two[1])
	s._stage(b,"Secret pot",func(_got:int,_points:int):
		var out:Array=shop().mix(two[0],two[1])
		s._leave()
		s.page="mixing"
		if out[0]=="":
			s._fill("No secret in there","Both foods are back in the pantry",s._pair(s.art("icon_secret"),s.column([s.text(shop().nudge(two[0],two[1]),18,s.BERRY,s.TITLE),s.line([s.btn("Try again",s._show_page.bind("mixing"),true),s.btn("Riddles",s.open.bind("cook:secret"))])],12)))
			return
		s.ring("pet")
		var dish:Array=shop().Things.DISHES[out[0]]
		s._fill(dish[0],"A new secret dish! You can cook it any time now" if out[1] else "In the pantry",s._pair(s.art("dish_"+out[0]),s.column([s.text(dish[2],18,s.BERRY,s.TITLE),s.text("%d heart%s"%[out[2],"" if out[2]==1 else "s"],15),s.line([s.btn("Eat it now",s._eat.bind(out[0]),true),s.btn("Mix more",s._show_page.bind("mixing"))])],12))))

# --- the stall -----------------------------------------------------------------------
func stall(_arg:String)->void:
	var r:int=shop().stall_rank()
	var n:int=data().made.size()
	var next:="The highest rank there is" if r==Craft.STALL.size()-1 else "%d more to sell to become: %s"%[Craft.SOLD[r+1]-data().sold,Craft.STALL[r+1]]
	var go:=[s.btn("Open the stall",s.open.bind("stallwork"),true,150)] if n>=3 else [s.btn("Make something",s.open.bind("craft"),true,150)]
	go.append(s.btn("My shelf",s.open.bind("shelf"),false,100))
	s._fill("Market stall",Craft.STALL[r],s._pair(s.art("tool_craftstall"),s.column([s.text("Three neighbors come by. Each one is looking for something.",18,s.BERRY,s.TITLE),s.text(next,15),s.text("%d sold so far"%data().sold if n>=3 else "You need three things on the shelf. You have %d"%n,15),s.line(go)],12)))

func stallwork(_arg:String)->void:
	if data().made.size()<3:return stall("")
	if not s.play.town.on() and not s.play.town.visit("flowers"):
		s.toast("Finish decorating first")
		return stall("")
	var b:Control=Stall.new()
	b.rank=shop().stall_rank()
	b.goods=data().made.duplicate()
	b.goods.shuffle()
	b.goods=b.goods.slice(0,6)
	s._stage(b,"Market stall",func(got:int,_points:int):
		var paid:Array=shop().sell(b.sold,b.line.map(func(f):return f.id))
		var happy:int=b.sold.filter(func(x):return x[1]).size()
		s._leave()
		s.page="stall"
		s.ring("pet")
		var parts:=[s.stars(got,36),s.text("%d of 3 got just what they dreamed of"%happy,18,s.BERRY,s.TITLE),s.text("%d hearts"%paid[0],16)]
		if paid[1]!="":parts.append(s.text("Your stall is now: "+paid[1],16,s.BERRY))
		parts.append(s.line([s.btn("Sell more" if data().made.size()>=3 else "Make more",s.open.bind("stallwork" if data().made.size()>=3 else "craft"),true,120),s.btn("Look around",s.close,false,120)]))
		s._fill("Market stall","Sold out for today",s._pair(s.art("tool_craftstall"),s.column(parts,10))))
