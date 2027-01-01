extends RefCounted
## The layer that makes every pose feel alive. Runs after any clip: ears trail
## behind the head on springs, the body squashes and stretches, hips sway over
## planted feet, and she blinks, flicks an ear and looks around on her own.
const EAR_PULL := 210. # degrees per second squared for each m/s2 at the ear tip
const EAR_STIFF := 125.
const EAR_DAMP := 8.5

var _ear:={"L":Vector2.ZERO,"R":Vector2.ZERO} # x back, y outward, degrees
var _ear_speed:={"L":Vector2.ZERO,"R":Vector2.ZERO}
var _tip:={}
var _tip_speed:={}
var _at:=Vector3.INF
var _speed:=Vector3.ZERO
var _tilt:=Vector3.ZERO
var _tilt_speed:=Vector3.ZERO
var _squash:=0.
var _squash_speed:=0.
var _look:=Vector3.ZERO
var _look_to:=Vector3.ZERO
var _look_in:=1.5
var _flick_in:=2.
var _blink_in:=1.
var _blink:=0.
var _clock:=0.
var _head_y:=0.
var _rng:=RandomNumberGenerator.new()

## The little crouch before a move, so it springs instead of sliding.
func pop(strength:float)->void:_squash_speed-=strength

func settle(model:Node3D,height:float)->void:
	model.scale=Vector3.ONE*height
	_at=Vector3.INF
	_squash=0.
	_squash_speed=0.

## How wide open the eyes stay this frame, 1 while a blink is shut.
func blink(dt:float)->float:
	_blink_in-=dt
	_blink=maxf(0.,_blink-dt)
	if _blink_in<=0.:
		_blink=.15
		_blink_in=.28 if _rng.randf()<.22 else _rng.randf_range(1.8,4.6)
	return sin(PI*_blink/.15)

## feel: calm stands free and may look around, busy keeps her aim, seat keeps her hips.
func step(model:Node3D,moves:RefCounted,dt:float,height:float,feel:String,stride:float,energy:float)->void:
	dt=minf(dt,.1)
	if dt<=0.:return
	_clock+=dt
	var body:Node3D=moves.nodes.Body
	var head:Node3D=moves.nodes.Head
	var home:Node3D=model.get_parent()
	var frame:=home.global_transform
	var size:=maxf(.1,frame.basis.get_scale().y)
	if _at==Vector3.INF or _at.distance_to(frame.origin)>.6*size:
		# She was put somewhere else: nothing to trail behind.
		_at=frame.origin
		_speed=Vector3.ZERO
		_tip={}
		_head_y=head.global_position.y
	var speed:=(frame.origin-_at)/dt/size
	var push:=frame.basis.orthonormalized().inverse()*((speed-_speed)/dt).limit_length(9.)
	_at=frame.origin
	_speed=_speed.lerp(speed,1.-exp(-dt*14.))
	# Leaning into a start, rocking back at a stop.
	var want:=Vector3(clampf(push.z*1.1,-8.,8.),0,clampf(-push.x*1.1,-7.,7.))
	var sway:=Vector3.ZERO
	var shift:=Vector3.ZERO
	var nod:=Vector3.ZERO
	if stride>=0.:
		var w:=TAU*stride
		sway=Vector3(2.,4.5*sin(w),3.6*sin(w))*energy
		shift=Vector3(-.006*sin(w),-.007*(1.+cos(2.*w)),0)*energy
		nod=Vector3(2.2*cos(2.*w),-2.*sin(w),-5.*sin(w))*energy
	elif feel!="seat":
		var slow:=1. if feel=="calm" else .35
		sway=Vector3(1.*sin(_clock*1.3),2.6*sin(_clock*.47),2.5*sin(_clock*.9))*slow*energy
		shift=Vector3(-.011*sin(_clock*.9),-.0035-.0035*sin(_clock*2.1),0)*slow*energy
	_tilt_speed+=((want-_tilt)*90.-_tilt_speed*11.)*dt
	_tilt+=_tilt_speed*dt
	if feel!="seat":moves.sway_body(sway+_tilt,shift)
	# Looking about, quick to turn and then still, the way small animals do.
	_look_in-=dt
	if _look_in<=0.:
		_look_in=_rng.randf_range(1.1,3.6)
		_look_to=Vector3.ZERO if _rng.randf()<.35 else Vector3(_rng.randf_range(-6,6),_rng.randf_range(-20,20),_rng.randf_range(-9,9))
	var share:=1. if feel=="calm" else (.45 if feel=="seat" else 0.)
	_look=_look.lerp(_look_to*share*energy,1.-exp(-dt*9.))
	moves.turn("Head",_look+nod+Vector3(-.45*_tilt.x,0,-.4*_tilt.z)+Vector3(.8*sin(_clock*2.1-.6),0,0))
	# Squash and stretch about the floor, keeping her volume.
	var y:=head.global_position.y
	var rise:=clampf((y-_head_y)/dt/size,-2.5,2.5)
	_head_y=y
	var to:=clampf(rise*.055,-.075,.085)*energy+.006*sin(_clock*2.1)
	var n:=maxi(1,ceili(dt/.02))
	for i in n:
		_squash_speed+=((to-_squash)*260.-_squash_speed*17.)*dt/n
		_squash+=_squash_speed*dt/n
	_squash=clampf(_squash,-.09,.10)
	model.scale=Vector3(1.-_squash*.55,1.+_squash,1.-_squash*.55)*height
	_flick_in-=dt
	if _flick_in<=0.:
		_flick_in=_rng.randf_range(2.2,5.5)
		_ear_speed["L" if _rng.randf()<.5 else "R"]+=Vector2(_rng.randf_range(-90,90),190.*energy)
	for s in ["L","R"]:
		var ear:Node3D=moves.nodes["Ear_"+s]
		var tip:=head.global_transform*(ear.position+Vector3(0,.30,0))
		var pull:=Vector3.ZERO
		if _tip.has(s):
			var v:Vector3=(tip-_tip[s])/dt/size
			pull=head.global_basis.orthonormalized().inverse()*((v-_tip_speed.get(s,v))/dt).limit_length(11.)
			_tip_speed[s]=v
		else:_tip_speed.erase(s)
		_tip[s]=tip
		var out:=1. if s=="L" else -1.
		var drive:=Vector2(pull.z,pull.x*out+pull.y*.55)*EAR_PULL*energy
		for i in n:
			_ear_speed[s]+=(drive-_ear[s]*EAR_STIFF-_ear_speed[s]*EAR_DAMP)*dt/n
			_ear[s]+=_ear_speed[s]*dt/n
		_ear[s]=_ear[s].clamp(Vector2(-17,-13),Vector2(24,30))
		moves.turn("Ear_"+s,Vector3(-_ear[s].x,0,_ear[s].y*out))
