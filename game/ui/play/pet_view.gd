extends "res://ui/play/stage_view.gd"
## A live little stage: the pet turns, blinks and reacts while it is dressed.
const Pet := preload("res://play/pet.gd")
var pet:Pet

func _init(id:String,calm:bool,side:=232.)->void:
	super(side)
	pet=Pet.new(id)
	pet.calm=calm
	_stage.add_child(pet)
	pet.rotation.y=-.35

func _ready()->void:
	var tall:=pet.height()
	_cam.look_at_from_position(Vector3(0,tall*.62+.10,1.28),Vector3(0,tall*.50+.02,0))
	_cam.make_current()

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseMotion and event.button_mask&1 or event is InputEventScreenDrag:
		pet.rotation.y+=event.relative.x*.012
		_dragged+=absf(event.relative.x)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:_dragged=0.
		elif _dragged<8.:
			pet.squish(1.2)
			pet.joy()
