extends Node3D
## What the shop's keepsakes do when they are tapped: snow swirls, lamps glow,
## music boxes play, squeakers squash, wind-ups drive and party makers pop.
const SONGS := {
	"pony":[0,4,7,12,7,4,5,9,12,9,7,4,2,0],"bunny":[7,7,9,7,12,11,7,7,9,7,14,12],"bird":[12,14,12,9,12,14,16,14,12,9,7,9],"teacup":[4,5,7,7,9,7,5,4,2,4,5,4,2,0],
	"duck":[0,2,4,5,7,7,9,9,7,5,5,4,4,2,0],"star":[0,7,9,7,5,4,2,0,7,5,4,2,0],"rose":[9,12,16,14,12,11,9,8,9,12,9],"planet":[0,7,14,12,7,16,14,7,12,19,12]}
const PARTY := {"bubbles":["bubble","bubble"],"confetti":["confetti","mint","sky","star"],"petals":["petal","leaf"],"hearts":["heart","petal"],"snow":["snow","sky"],"stars":["star","sparkle"],"leaves":["leaves","leaf"],"notes":["note","sparkle"]}
const LAMPS := 4 # more real lights than this in one room cost too much
var play
var acts:={} # body -> {"kind","t","n"}

static func pitch(n:int)->float:return pow(2.,n/12.)

func tap(b:RigidBody3D)->void:
	var id:String=b.get_meta("toy")[0]
	var kind:=id.get_slice("_",0)
	# A hop that lands it on its feet again.
	b.linear_velocity=Vector3(0,1.5,0)
	b.angular_velocity=Vector3.ZERO
	b.rotation=Vector3(0,b.rotation.y,0)
	play.main.sound.feedback("pet",true,1.3)
	if kind=="hug":kind="plush"
	if kind=="made":
		var craft:=id.get_slice("_",1)
		play.burst(b.global_position+Vector3(0,.12,0),play.shop.Craft.CRAFTS[craft][6],12)
		kind={"candle":"lamp","lantern":"lamp","globe":"globe"}.get(craft,"plush" if craft=="plush" else "made")
	match kind:
		"cup":
			play.main.sound.feedback("pet",true,1.8)
			play.burst(b.global_position+Vector3(0,.18,0),"confetti",18)
		"globe":play.burst(b.global_position+Vector3(0,.06,0),"snow",18)
		"lamp":
			_light(b,not b.has_meta("lit"))
			return
		"plush":
			play.main.sound.feedback("pet",true,2.2)
			play.burst(b.global_position+Vector3(0,.10,0),"heart",6)
			if play.hero().global_position.distance_to(b.global_position)<1.3*play.tall() and play.main.room.perched().is_empty():
				play.main.room.play_emote("hug_teddy")
	acts[b]={"kind":kind,"t":0.,"n":0,"what":id.get_slice("_",1)}

func _light(b:RigidBody3D,on:bool)->void:
	var look:Node3D=b.get_meta("look")
	for m:MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
		for i in m.mesh.get_surface_count():
			var own:=m.mesh.surface_get_material(i)
			if own is StandardMaterial3D and own.emission_enabled:
				var mat:StandardMaterial3D=(m.get_surface_override_material(i) if m.get_surface_override_material(i) else own).duplicate()
				mat.emission_energy_multiplier=own.emission_energy_multiplier*(2.6 if on else 1.)
				m.set_surface_override_material(i,mat if on or not b.get_meta("toy")[1].is_empty() else null)
	if on:
		b.set_meta("lit",true)
		play.burst(b.global_position+Vector3(0,.12,0),"sparkle",8)
		if play.toys.bodies.filter(func(o):return o.has_node("Lamp")).size()<LAMPS:
			var lamp:=OmniLight3D.new()
			lamp.name="Lamp"
			lamp.light_color=Color(b.get_meta("toy")[1].get_slice(",",0) if not b.get_meta("toy")[1].is_empty() else play.toys.Things.TOYS[b.get_meta("toy")[0]][1]).lerp(Color("#FFE2B0"),.6)
			lamp.light_energy=.45
			lamp.omni_range=1.9
			lamp.position.y=.2
			b.add_child(lamp)
	else:
		b.remove_meta("lit")
		if b.has_node("Lamp"):b.get_node("Lamp").queue_free()

func _process(dt:float)->void:
	for b in acts.keys():
		if not is_instance_valid(b) or b.is_queued_for_deletion() or b==play.toys.held:
			acts.erase(b)
			continue
		var a:Dictionary=acts[b]
		var look:Node3D=b.get_meta("look")
		a.t+=dt
		var t:float=a.t
		var life:=1.3
		var fade:=exp(-3.2*t)
		match a.kind:
			"globe":
				life=2.6
				if not play.still():look.rotation.z=.16*sin(t*17.)*fade
				if t>a.n*.24 and a.n<8:
					if a.n%2==0:play.burst(b.global_position+Vector3(0,.08,0),"snow",6)
					play.main.sound.note(pitch([12,16,19,24,19,16,24,28][a.n]))
					a.n+=1
			"tune":
				var song:Array=SONGS[a.what]
				life=song.size()*.36+.5
				var spin:=look.find_child("Spin",true,false)
				if spin:spin.rotation.y+=dt*(1.8 if not play.still() else .6)
				_wind(look,-dt*2.)
				if a.n<song.size() and t>a.n*.36:
					play.main.sound.note(pitch(song[a.n]+12))
					if a.n%3==0:play.burst(b.global_position+Vector3(0,.22,0),"note",1)
					a.n+=1
			"plush":
				var q:=.34*sin(t*15.+1.57)*exp(-4.2*t)*(.4 if play.still() else 1.)
				look.scale=Vector3(1.+q*.6,1.-q,1.+q*.6)
			"wind":
				life=5.2
				_wind(look,-dt*9.)
				var push:=smoothstep(0.,.4,t)*smoothstep(life,life-1.2,t)
				if play.toys.on():
					b.sleeping=false
					b.rotation=Vector3(0,b.rotation.y,0)
					b.angular_velocity=Vector3(0,1.5*sin(t*1.7+b.get_instance_id()%5),0)
					var ahead:Vector3=b.global_basis.z*.75*push
					# It bumped into something: turn round and carry on.
					if t>.7 and Vector2(b.linear_velocity.x,b.linear_velocity.z).length()<.18*push:b.rotation.y+=2.4
					b.linear_velocity=Vector3(ahead.x,b.linear_velocity.y,ahead.z)
				look.rotation.z=.07*sin(t*21.)*push if not play.still() else 0.
				if t>a.n*.2:
					a.n+=1
					play.main.sound.note(pitch(24+(a.n%2)*3))
			"pop":
				life=2.6
				if not play.still():look.scale=Vector3.ONE*(1.+.12*sin(t*19.)*fade)
				if a.n<6 and t>a.n*.4:
					var kinds:Array=PARTY[a.what]
					play.burst(b.global_position+Vector3(0,.24,0),kinds[a.n%kinds.size()],12)
					play.main.sound.note(pitch([0,4,7,12,16,19][a.n]+7))
					a.n+=1
		if t>=life:
			look.scale=Vector3.ONE
			look.rotation.z=0.
			acts.erase(b)

func _wind(look:Node3D,by:float)->void:
	var key:=look.find_child("Key",true,false)
	if key:key.rotation.z+=by
