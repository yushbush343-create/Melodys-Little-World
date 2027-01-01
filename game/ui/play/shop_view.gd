extends "res://ui/play/stage_view.gd"
## Shows one thing from the shop alive: a keepsake turning, a pet trying
## clothes on, a trail in motion, Melody wearing a dream piece, or a gift.
signal opened # the lid is off
const Shop := preload("res://play/shop_data.gd")
const Things := preload("res://play/things.gd")
const Pets := preload("res://play/pets_data.gd")
const Pet := preload("res://play/pet.gd")
const Trail := preload("res://play/trail.gd")
const Atelier := preload("res://scene/atelier_actor.gd")
var id:=""
var calm:=false
var _who:Node3D
var _trail:Trail
var _clock:=0.
var _tap:=9. # seconds since the last tap
var _gift:=false
var _knocks:=0
var _frame:=[] # middle height, how much fits
var _open:=-1. # how long the lid has been off

func _init(id_:String,sheet,side:=214.)->void:
	super(side)
	id=id_
	calm=sheet.still()
	var pets:Node3D=sheet.play.pets
	var high:=.13
	var wide:=.42
	match id.get_slice(":",0):
		"box":
			_gift=true
			_who=sheet.play.piece("shop_box")
			wide=.48
		"wand":
			_who=sheet.play.piece("wand_"+id.get_slice(":",1))
			high=.14
			wide=.36
			sheet.play.shop.Craft.dress(_who,Array(id.get_slice(":",2).split(",")))
		"made":
			_who=sheet.play.piece("toy_made_"+id.get_slice(":",1))
			high=.085
			wide=.29
			sheet.play.shop.Craft.dress(_who,Array(id.get_slice(":",2).split(",")))
		"keep":_who=sheet.play.piece("toy_"+id.get_slice(":",1))
		"pet","trail":
			_who=Pet.new(pets.pet.id if pets.pet else "kitten")
			_who.calm=calm
			if id.begins_with("pet:"):
				var what:=id.get_slice(":",1)
				if pets.pet:_who.dye(pets.mine().dyes)
				_who.ready.connect(func():_who.wear({Pets.WEAR[what][1]:what}))
			else:
				wide=1.05
				_trail=Trail.new(id.get_slice(":",1),calm)
				_stage.add_child(_trail)
		"wear":
			_who=Atelier.new()
			var hers:Atelier=sheet.play.main.room.get_atelier()
			var model:String=hers.entry.id if hers else Atelier.INDEX.data[31].id
			_who.setup(model)
			var spot:=id.get_slice(":",2)
			_who.apply({"model":model,"shared":{"hold_right" if spot=="held" else spot:id.get_slice(":",1)}})
			high=.66
			wide=1.62
	_stage.add_child(_who)
	if id.begins_with("wear:"):
		for c in _stage.get_children():
			if c is MeshInstance3D:c.scale=Vector3.ONE*2.
	_frame=[high,wide]

func _ready()->void:
	if id.begins_with("pet:"):_frame=[_who.height()*.56,_who.height()*1.45]
	_cam.look_at_from_position(Vector3(0,_frame[0]+_frame[1]*.40,_frame[1]*1.95),Vector3(0,_frame[0],0))
	_cam.make_current()

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseMotion and event.button_mask&1:
		_who.rotation.y+=event.relative.x*.012
		_dragged+=absf(event.relative.x)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:_dragged=0.
		elif _dragged<8.:tap()

func tap()->void:
	_tap=0.
	if _who is Pet:
		_who.squish(1.2)
		_who.joy()
	if _gift and _open<0.:
		_knocks+=1
		if _knocks>=3:
			_open=0.
			opened.emit()

func _process(dt:float)->void:
	if _who==null:return
	_clock+=dt
	_tap+=dt
	if _trail:
		# Round and round, so the trail can be seen.
		var a:=_clock*1.15
		_who.position=Vector3(sin(a)*.30,0,cos(a)*.30)
		_who.rotation.y=a+PI*.5
		_who.pace=.35
		_trail.step(dt,_who.global_position,1.)
		return
	if _who is Atelier:
		_who.animate("twirl" if _tap<2. else "idle",dt,0.,0.,minf(_tap,2.) if _tap<2. else 0.,"",calm)
		if _tap>=2. and not calm:_who.rotation.y=lerpf(_who.rotation.y,.35*sin(_clock*.6),minf(1.,dt*2.))
		return
	if not _who is Pet:
		var bounce:=exp(-5.*_tap)*sin(_tap*18.)*(.05 if calm else .18+.06*_knocks)
		_who.scale=Vector3(1.-bounce*.5,1.+bounce,1.-bounce*.5)
		if _gift:
			_who.rotation.z=bounce*.7
			var lid:Node3D=_who.find_child("Lid",true,false)
			if _open>=0.:
				_open+=dt
				var k:=minf(1.,_open*2.4)
				lid.rotation.x=-2.1*(1.-pow(1.-k,3.))-.18*sin(_open*16.)*exp(-4.*_open)
		elif not calm:_who.rotation.y+=dt*.55
