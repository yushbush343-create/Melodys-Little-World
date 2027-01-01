extends RefCounted
## Emotes, idles and moods for the standing Collector rig, worked out per frame
## instead of baked: paws and feet are aimed at targets, so contact holds on all
## sixty bodies, and no model waits for clips to be built.
##
## Pose fields. Paw targets L, R: metres from the hips, x pointing away from
## her middle. fL, fR: foot moved from its planted spot. s: hips shifted.
## b, h, e, eL, eR, w: degrees for body, head, both ears, one ear, back piece;
## ear z opens outward. air: whole body off the floor. eyes: 1 shut, below 0
## wide. kL, kR: one eye shut. m: smile size, below 0 turned into a frown.
const Props := preload("res://scene/atelier_props.gd")
const Poses := preload("res://scene/atelier_poses.gd")
const UP := Vector3(.32,.27,.07)
const OUT := Vector3(.35,.13,.06)
const FWD := Vector3(.13,.12,.21)
const CHEEK := Vector3(.18,.18,.21)
const MOUTH := Vector3(.05,.16,.21)
const HEART := Vector3(.045,.11,.19)
const BELLY := Vector3(.07,.03,.18)
const HIP := Vector3(.215,.01,.06)
const EYE := Vector3(.265,.25,.16)
const CHIN := Vector3(.07,.13,.215)
const TWO := Vector3(.08,.07,.20)
const BEHIND := Vector3(.10,.02,-.15)
const HOLD := Vector3(.25,.06,.17)
const HANDS2 := Vector3(.08,.07,.20)
const FACE := "Single_U_embroidered_smile"

# id: [name, description, seconds, [[time, pose]...], options]
# options: osc {field: [amount, whole swings per clip]}, prop, hand (R, L, or
# 2 for both paws), tilt {time: degrees} for the prop, fx [shape, colour, style].
const EMOTES := {
	"say_cheese":["Say cheese","Fluffs up, holds the biggest smile, and blinks at the flash.",3.0,[[.45,{"s":Vector3(0,-.05,0),"L":CHEEK,"R":CHEEK,"h":Vector3(8,0,-6),"eyes":.5}],[.9,{"s":Vector3(0,.03,0),"L":CHIN,"R":CHIN,"h":Vector3(-6,0,10),"e":Vector3(0,0,14),"m":1.4}],[1.6,{"s":Vector3(0,.03,0),"L":CHIN,"R":CHIN,"h":Vector3(-6,0,12),"e":Vector3(0,0,10),"m":1.4}],[1.85,{"s":Vector3(0,-.04,0),"L":EYE,"R":EYE,"h":Vector3(6,0,0),"eyes":1.,"m":-.2,"e":Vector3(-10,0,-10)}],[2.3,{"L":CHEEK,"R":HIP,"h":Vector3(-4,0,-9),"kL":1.,"m":1.2}]],{"fx":["a","#FFF3B8","pop"]}],
	"snap_friend":["Hold still","Ducks behind a toy camera, lines you up, and snaps.",3.4,[[.5,{"L":TWO,"R":TWO,"h":Vector3(6,0,7),"kL":1.,"b":Vector3(6,0,0)}],[1.1,{"s":Vector3(.02,-.06,0),"L":TWO,"R":TWO,"h":Vector3(3,0,-8),"kL":1.,"b":Vector3(4,10,5)}],[1.7,{"s":Vector3(-.02,-.07,0),"L":TWO,"R":TWO,"h":Vector3(3,0,8),"kL":1.,"b":Vector3(4,-10,-5)}],[2.1,{"s":Vector3(0,.03,0),"L":TWO,"R":TWO,"h":Vector3(-5,0,0),"e":Vector3(0,0,15),"kL":1.,"m":1.2}],[2.6,{"air":.05,"L":TWO,"R":UP,"h":Vector3(-7,0,6),"m":1.4}]],{"prop":"camera","hand":"2","fx":["a","#FFFFFF","pop"]}],
	"quick_poses":["Four quick photos","Peace, grr, blep and a kiss, one flash each.",4.2,[[.35,{"R":EYE,"L":HIP,"h":Vector3(-3,0,13),"kL":1.,"m":1.3}],[.9,{"R":EYE,"L":HIP,"h":Vector3(-3,0,13),"kL":1.,"m":1.3}],[1.25,{"L":UP,"R":UP,"h":Vector3(-4,0,-8),"b":Vector3(6,0,0),"m":1.2,"eyes":-.4}],[1.9,{"L":UP,"R":UP,"h":Vector3(-4,0,-8),"b":Vector3(6,0,0),"m":1.2,"eyes":-.4}],[2.25,{"L":CHEEK,"R":CHEEK,"h":Vector3(5,0,10),"kR":1.,"m":1.4,"e":Vector3(0,0,-14)}],[2.9,{"L":CHEEK,"R":CHEEK,"h":Vector3(5,0,10),"kR":1.,"m":1.4,"e":Vector3(0,0,-14)}],[3.25,{"R":MOUTH,"L":HIP,"h":Vector3(-5,-8,-9),"eyes":1.,"m":.6}],[3.8,{"R":FWD,"L":HIP,"h":Vector3(-6,0,5),"eyes":1.,"m":1.}]],{"fx":["a","#FFF3B8","pop"]}],
	"model_walk":["Little model","Struts on the spot, hip left, hip right, and a look over the shoulder.",3.8,[[.4,{"L":HIP,"R":HIP,"b":Vector3(0,14,7),"h":Vector3(-7,-10,-6),"fL":Vector3(0,.05,.06),"m":.5}],[.8,{"L":HIP,"R":HIP,"b":Vector3(0,-14,-7),"h":Vector3(-7,10,6),"fR":Vector3(0,.05,.06),"m":.5}],[1.2,{"L":HIP,"R":HIP,"b":Vector3(0,14,7),"h":Vector3(-7,-10,-6),"fL":Vector3(0,.05,.06),"m":.6}],[1.6,{"L":HIP,"R":HIP,"b":Vector3(0,-14,-7),"h":Vector3(-7,10,6),"fR":Vector3(0,.05,.06),"m":.6}],[2.3,{"L":HIP,"R":CHIN,"b":Vector3(0,-62,3),"h":Vector3(-5,48,7),"kR":1.,"m":1.1,"e":Vector3(0,0,10)}],[3.0,{"L":HIP,"R":CHIN,"b":Vector3(0,-62,3),"h":Vector3(-5,48,-4),"kR":1.,"m":1.1}]],{}],
	"superstar":["Superstar","Throws both paws up, turns once around, and bows to everyone.",3.6,[[.35,{"s":Vector3(0,-.07,0),"L":HEART,"R":HEART,"h":Vector3(10,0,0),"eyes":.8}],[.8,{"air":.12,"L":UP,"R":UP,"h":Vector3(-12,0,6),"b":Vector3(0,120,0),"m":1.4,"e":Vector3(0,0,16)}],[1.25,{"air":.05,"L":UP,"R":UP,"h":Vector3(-10,0,-6),"b":Vector3(0,360,0),"m":1.4}],[1.9,{"L":HIP,"R":UP,"h":Vector3(-8,0,9),"b":Vector3(0,360,-5),"kL":1.,"m":1.3}],[2.6,{"L":BEHIND,"R":BELLY,"h":Vector3(15,0,0),"b":Vector3(24,360,0),"eyes":1.,"m":1.}],[3.1,{"L":OUT,"R":OUT,"h":Vector3(-4,0,0),"b":Vector3(0,360,0),"m":1.3}]],{"fx":["a","#F6CF6B","rise"]}],
	"photo_proud":["Look at this one","Hugs the picture, peeks at it, and sighs.",3.2,[[.5,{"L":TWO,"R":TWO,"h":Vector3(13,0,4),"m":.8}],[1.2,{"L":TWO,"R":TWO,"h":Vector3(13,8,-6),"e":Vector3(0,0,10),"m":1.2}],[1.8,{"s":Vector3(0,.02,0),"L":HEART,"R":HEART,"h":Vector3(-6,0,10),"eyes":1.,"m":1.2}],[2.5,{"L":HEART,"R":HEART,"h":Vector3(-3,0,-10),"b":Vector3(0,0,-5),"eyes":1.,"m":1.}]],{"prop":"snapshot","hand":"2","fx":["h","#EF8FA8","rise"]}],
	"selfie":["Selfie time","Stretches one paw out, tries three faces, and keeps the silliest.",3.6,[[.5,{"R":UP+Vector3(0,.02,.10),"L":HIP,"h":Vector3(-9,-9,8),"m":1.}],[1.1,{"R":UP+Vector3(0,.02,.10),"L":CHEEK,"h":Vector3(-9,-9,-10),"kL":1.,"m":1.3}],[1.7,{"R":UP+Vector3(0,.02,.10),"L":CHIN,"h":Vector3(-7,-9,10),"eyes":1.,"m":.3,"e":Vector3(0,0,14)}],[2.3,{"R":UP+Vector3(0,.02,.10),"L":UP,"h":Vector3(-10,-9,-4),"eyes":-.6,"m":1.4,"e":Vector3(-10,0,-16),"air":.03}],[2.9,{"R":TWO,"L":MOUTH,"h":Vector3(9,-5,5),"eyes":1.,"m":1.}]],{"prop":"camera","hand":"R","fx":["a","#FFFFFF","pop"]}],
	"finger_frame":["Just right","Makes a little frame with her paws and looks for the best bit.",3.2,[[.5,{"L":EYE,"R":EYE,"h":Vector3(0,-14,5),"kL":1.,"m":.6}],[1.1,{"s":Vector3(.03,-.03,0),"L":EYE,"R":EYE,"h":Vector3(-4,14,-5),"kL":1.,"b":Vector3(0,10,0),"m":.6}],[1.7,{"s":Vector3(-.03,.01,.03),"L":EYE,"R":EYE,"h":Vector3(5,-6,7),"kL":1.,"b":Vector3(7,0,0),"m":.8}],[2.3,{"air":.05,"L":UP,"R":UP,"h":Vector3(-9,0,0),"m":1.4,"e":Vector3(0,0,15)}]],{"fx":["s","#FFE08A","pop"]}],
	"ear_flip":["Ear flip","Tosses her ears like in a shampoo song.",3.0,[[.4,{"s":Vector3(0,-.04,0),"h":Vector3(15,-22,-9),"e":Vector3(16,0,-16),"R":EYE,"L":HIP,"eyes":.8}],[.85,{"s":Vector3(0,.02,0),"h":Vector3(-14,26,13),"e":Vector3(-28,0,24),"R":OUT,"L":HIP,"b":Vector3(-5,12,4),"eyes":1.,"m":1.}],[1.4,{"h":Vector3(-9,18,8),"e":Vector3(-10,0,8),"R":HIP,"L":HIP,"b":Vector3(-3,9,3),"eyes":1.,"m":.9}],[2.0,{"h":Vector3(-4,-14,-10),"e":Vector3(4,0,-8),"R":CHIN,"L":HIP,"kR":1.,"m":1.2}]],{"fx":["a","#F9D9E4","pop"]}],
	"photo_bomb":["Photobomb","Creeps in low, then pops up with the silliest face she has.",3.0,[[.5,{"s":Vector3(-.05,-.10,0),"L":BELLY,"R":BELLY,"h":Vector3(6,20,0),"e":Vector3(14,0,20),"eyes":.3}],[1.0,{"s":Vector3(.03,-.11,0),"L":MOUTH,"R":BELLY,"h":Vector3(4,-12,6),"e":Vector3(12,0,20),"m":.8}],[1.4,{"air":.13,"L":UP,"R":UP,"h":Vector3(-13,0,10),"eyes":-1.,"m":1.5,"e":Vector3(-8,0,18)}],[1.9,{"L":UP,"R":OUT,"h":Vector3(-6,0,-13),"kL":1.,"m":1.5,"b":Vector3(0,0,8)}],[2.4,{"L":BELLY,"R":MOUTH,"h":Vector3(9,0,5),"b":Vector3(6,0,0),"eyes":1.,"m":1.1}]],{"fx":["a","#F6CF6B","pop"]}],
	"wand_swish":["Swish and flick","Winds up, swishes, and peeks to see if it worked.",2.5,[[.4,{"R":UP+Vector3(.02,.04,-.06),"L":HIP,"b":Vector3(-4,-9,0),"h":Vector3(-7,8,-5),"eyes":-.5,"m":.8}],[.85,{"s":Vector3(0,-.03,.02),"R":FWD+Vector3(.05,.10,.05),"L":OUT,"b":Vector3(9,12,0),"h":Vector3(5,-4,4),"m":1.2}],[1.2,{"air":.05,"R":FWD+Vector3(-.03,.16,.06),"L":OUT+Vector3(0,.06,0),"h":Vector3(-7,0,7),"eyes":-.8,"m":1.3}],[1.75,{"R":HOLD,"L":MOUTH,"h":Vector3(-3,0,9),"eyes":1.,"m":1.2}]],{"osc":{"e":[Vector3(4,0,6),4]},"fx":["s","#FFE08A","pop"]}],
	"wand_twirl":["Magic me","Spins on her toes with both paws up.",2.8,[[.35,{"s":Vector3(0,-.05,0),"L":HEART,"R":HEART,"h":Vector3(9,0,0),"eyes":1.}],[.8,{"air":.10,"L":UP,"R":UP,"b":Vector3(-5,120,0),"h":Vector3(-9,0,0),"m":1.3}],[1.3,{"air":.06,"L":UP,"R":UP,"b":Vector3(-4,250,0),"h":Vector3(-8,0,5),"eyes":1.,"m":1.3}],[1.8,{"s":Vector3(0,-.04,0),"L":OUT,"R":OUT,"b":Vector3(2,360,0),"h":Vector3(4,0,-7),"m":1.2}],[2.3,{"L":CHEEK,"R":CHEEK,"b":Vector3(0,360,0),"h":Vector3(-5,0,8),"kL":1.,"m":1.2}]],{"osc":{"e":[Vector3(5,0,7),5]},"fx":["s","#F9A9BC","rise"]}],
	"big_magic":["Very big magic","Gathers it, shakes, and lets it all go at once.",3.6,[[.5,{"s":Vector3(0,-.07,0),"L":BELLY,"R":BELLY,"h":Vector3(13,0,0),"eyes":1.,"m":-.3}],[1.2,{"s":Vector3(0,-.08,0),"L":BELLY,"R":BELLY,"h":Vector3(15,0,4),"eyes":1.,"m":-.5}],[1.72,{"air":.17,"L":UP,"R":UP,"fL":Vector3(.05,.03,0),"fR":Vector3(.05,.03,0),"h":Vector3(-13,0,0),"eyes":-1.,"m":1.3}],[2.2,{"s":Vector3(0,-.05,0),"L":OUT,"R":OUT,"h":Vector3(5,0,0),"m":1.3}],[2.9,{"L":HIP,"R":HIP,"h":Vector3(-7,0,7),"eyes":1.,"m":1.3}]],{"osc":{"w":[Vector3(0,8,0),8]},"fx":["s","#C9A2E8","late"]}],
	"abracadabra":["Abracadabra","Wiggles every toe of her paws over an empty hat.",3.2,[[.4,{"L":FWD,"R":FWD,"h":Vector3(9,0,5),"eyes":-.4}],[.9,{"L":FWD+Vector3(.05,.06,0),"R":FWD+Vector3(.05,-.05,0),"b":Vector3(5,5,0),"h":Vector3(9,7,5),"m":.8}],[1.4,{"L":FWD+Vector3(.05,-.05,0),"R":FWD+Vector3(.05,.06,0),"b":Vector3(5,-5,0),"h":Vector3(9,-7,-5),"m":.8}],[1.9,{"L":FWD+Vector3(.05,.06,0),"R":FWD+Vector3(.05,-.05,0),"b":Vector3(5,5,0),"h":Vector3(9,7,5),"m":1.}],[2.4,{"air":.07,"L":UP,"R":OUT,"h":Vector3(-9,0,-8),"eyes":-.9,"m":1.3}]],{"osc":{"eL":[Vector3(0,0,8),7]},"fx":["s","#8FC0F5","pop"]}],
	"tiptoe_sneak":["Tiptoe","Three very quiet steps and one very loud giggle.",3.6,[[.5,{"L":HOLD,"R":MOUTH,"fL":Vector3(0,.07,.05),"b":Vector3(8,-7,4),"h":Vector3(3,12,0),"eyes":-.5}],[1.1,{"L":MOUTH,"R":HOLD,"fR":Vector3(0,.07,.05),"b":Vector3(8,7,-4),"h":Vector3(3,-12,0),"eyes":-.5}],[1.7,{"L":HOLD,"R":MOUTH,"fL":Vector3(0,.07,.05),"b":Vector3(8,-7,4),"h":Vector3(3,12,0),"eyes":-.7}],[2.3,{"s":Vector3(0,-.05,0),"L":MOUTH,"R":MOUTH,"h":Vector3(8,0,0),"eyes":1.,"m":1.}],[2.9,{"air":.04,"L":MOUTH,"R":BELLY,"h":Vector3(-7,0,8),"eyes":1.,"m":1.3}]],{"osc":{"w":[Vector3(0,6,0),6]}}],
	"peek_door":["Anybody in?","Bends right down, peeks with one eye, and waves.",3.0,[[.5,{"s":Vector3(0,-.10,0),"b":Vector3(17,0,0),"h":Vector3(9,0,0),"L":HIP,"R":HIP,"eyes":-.4}],[1.1,{"s":Vector3(0,-.11,.02),"b":Vector3(19,0,7),"h":Vector3(7,0,15),"L":HIP,"R":CHEEK,"kL":1.,"m":.6}],[1.7,{"s":Vector3(0,-.10,0),"b":Vector3(17,0,-5),"h":Vector3(5,0,-10),"L":HIP,"R":OUT,"eyes":-.7,"m":1.}],[2.3,{"b":Vector3(5,0,0),"h":Vector3(-4,0,9),"L":HIP,"R":UP,"m":1.2}]],{"osc":{"R":[Vector3(.03,0,0),5]}}],
	"shrink_giggle":["So small","Curls up as tiny as a button and peeks out.",3.2,[[.5,{"s":Vector3(0,-.10,0),"L":HEART,"R":HEART,"h":Vector3(16,0,0),"eyes":1.}],[1.2,{"s":Vector3(0,-.13,0),"b":Vector3(9,0,0),"L":CHEEK,"R":CHEEK,"h":Vector3(17,0,6),"eyes":1.,"m":.6}],[1.8,{"s":Vector3(0,-.12,0),"b":Vector3(7,0,0),"L":CHEEK,"R":CHEEK,"h":Vector3(-3,0,-9),"eyes":-.7,"m":1.}],[2.5,{"air":.08,"L":UP,"R":UP,"h":Vector3(-9,0,0),"m":1.3}]],{"osc":{"e":[Vector3(6,0,5),6]},"fx":["h","#F9A9BC","late"]}],
	"catch_glimmer":["Caught a glimmer","Jumps, claps it shut, and looks inside her paws.",2.6,[[.25,{"s":Vector3(0,-.07,0),"L":OUT,"R":OUT,"h":Vector3(-9,0,0),"eyes":-.7}],[.6,{"air":.17,"L":UP+Vector3(-.22,.04,.06),"R":UP+Vector3(-.22,.04,.06),"h":Vector3(-13,0,0),"m":1.2}],[1.0,{"s":Vector3(0,-.05,0),"L":HANDS2,"R":HANDS2,"h":Vector3(12,0,0),"eyes":-.3}],[1.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(12,0,8),"kR":1.,"m":1.}],[2.1,{"L":HEART,"R":HEART,"h":Vector3(-5,0,6),"eyes":1.,"m":1.3}]],{"osc":{"e":[Vector3(4,0,6),5]},"fx":["s","#FFE08A","pop"]}],
	"dizzy_stars":["Too much magic","The room goes round. She does too, a little.",3.6,[[.5,{"L":OUT,"R":OUT,"b":Vector3(0,0,8),"h":Vector3(5,0,13),"eyes":.5,"m":.3}],[1.1,{"L":OUT+Vector3(0,.06,0),"R":OUT,"b":Vector3(6,0,-3),"h":Vector3(10,0,-10),"eyes":.6}],[1.7,{"L":OUT,"R":OUT+Vector3(0,.06,0),"b":Vector3(-3,0,-8),"h":Vector3(-6,0,-13),"eyes":.5}],[2.4,{"L":CHEEK,"R":CHEEK,"h":Vector3(4,0,5),"eyes":1.,"m":.4}],[3.0,{"L":CHEEK,"R":HIP,"h":Vector3(-5,0,7),"eyes":-.3,"m":1.2}]],{"osc":{"e":[Vector3(5,0,8),4]},"fx":["s","#FFD45E","rise"]}],
	"spell_oops":["Oops, wrong spell","Looks at the wand, looks at you, hides the wand.",3.4,[[.5,{"R":FWD,"L":HIP,"h":Vector3(10,-7,0),"eyes":-.6}],[1.0,{"R":FWD+Vector3(0,.07,0),"L":HIP,"h":Vector3(9,-9,8),"eyes":-.9,"m":-.5}],[1.5,{"R":FWD,"L":HIP,"h":Vector3(-4,5,0),"eyes":-.8,"m":-.3}],[2.0,{"R":BEHIND,"L":BEHIND,"h":Vector3(-4,0,9),"eyes":.2,"m":.9}],[2.8,{"R":BEHIND,"L":BEHIND,"b":Vector3(0,0,4),"h":Vector3(-7,0,-9),"eyes":1.,"m":1.3}]],{"osc":{"w":[Vector3(0,7,0),7]}}],
	"thread_needle":["Thread the needle","Tongue out, one eye shut. It goes in on the third try.",3.6,[[.3,{"L":HEART,"R":OUT,"h":Vector3(-4,0,6)}],[.8,{"L":HEART,"R":FWD,"h":Vector3(8,8,4),"kL":1.}],[1.15,{"L":HEART,"R":OUT,"h":Vector3(-3,-6,-4),"eyes":-.6}],[1.6,{"L":HEART,"R":FWD,"h":Vector3(9,-8,-4),"kR":1.}],[1.95,{"L":HEART,"R":OUT,"h":Vector3(-3,6,4),"eyes":.4,"m":-.5}],[2.45,{"L":HEART,"R":HEART,"h":Vector3(11,0,0),"eyes":.5}],[2.9,{"air":.08,"L":UP,"R":UP,"h":Vector3(-10,0,0),"m":1.2}],[3.25,{"s":Vector3(0,-.03,0),"L":CHEEK,"R":CHEEK,"eyes":1.,"m":1.}]],{"fx":["s","#F6CF6B","late"]}],
	"clay_hands":["Muddy paws","Shapes a pot out of the air and gets some on her nose.",3.8,[[.35,{"b":Vector3(7,0,0),"L":FWD,"R":FWD,"h":Vector3(8,0,0)}],[1.0,{"b":Vector3(6,8,0),"L":FWD+Vector3(.06,-.05,0),"R":FWD+Vector3(.06,-.05,0),"h":Vector3(6,8,4),"m":.8}],[1.7,{"b":Vector3(4,-8,0),"L":FWD+Vector3(-.03,.08,0),"R":FWD+Vector3(-.03,.08,0),"h":Vector3(-4,-8,-4),"m":1.}],[2.2,{"L":BELLY,"R":MOUTH,"h":Vector3(3,0,7),"eyes":-.8}],[2.75,{"L":CHEEK,"R":CHEEK,"h":Vector3(-7,0,-7),"eyes":1.,"m":1.2}],[3.3,{"L":OUT,"R":OUT,"h":Vector3(-6,0,6),"m":1.}]],{"osc":{"s":[Vector3(.010,0,0),8],"e":[Vector3(4,0,4),8]},"fx":["b","#D9A184","pop"]}],
	"yarn_tangle":["Tangled up","Winds yarn faster and faster until it winds her.",4.0,[[.3,{"L":HANDS2,"R":HANDS2,"h":Vector3(6,0,0),"m":.8}],[1.2,{"L":HANDS2+Vector3(0,.05,0),"R":HANDS2+Vector3(0,-.04,0),"h":Vector3(5,10,5),"m":1.}],[2.0,{"L":HANDS2+Vector3(0,-.04,0),"R":HANDS2+Vector3(0,.05,0),"h":Vector3(5,-10,-5),"b":Vector3(0,20,0),"eyes":-.6}],[2.5,{"L":HEART,"R":HEART,"b":Vector3(0,-24,8),"fL":Vector3(0,.04,0),"eyes":-1.}],[2.95,{"L":HEART,"R":HEART,"b":Vector3(0,16,-8),"fR":Vector3(0,.04,0),"eyes":-1.}],[3.5,{"s":Vector3(0,-.03,0),"L":BELLY,"R":CHEEK,"h":Vector3(-8,0,8),"eyes":1.,"m":1.2}]],{"osc":{"L":[Vector3(0,.030,.020),11],"R":[Vector3(0,-.030,-.020),11]},"fx":["h","#F28BA6","pop"]}],
	"paint_dab":["Dab, dab, dab","Paints the air, leans back, and tilts her head at it.",3.8,[[.3,{"R":UP,"L":HIP,"h":Vector3(-7,0,0)}],[.6,{"R":UP+Vector3(-.10,-.02,.10),"L":HIP,"h":Vector3(-5,6,0),"m":.6}],[.9,{"R":UP,"L":HIP,"h":Vector3(-7,0,0)}],[1.2,{"R":OUT+Vector3(-.10,0,.12),"L":HIP,"h":Vector3(2,-6,0),"m":.6}],[1.5,{"R":OUT,"L":HIP}],[1.9,{"R":FWD,"L":HIP,"b":Vector3(6,14,0),"h":Vector3(6,8,0),"m":.8}],[2.5,{"R":CHEEK,"L":BELLY,"b":Vector3(-6,0,0),"h":Vector3(-3,0,15),"eyes":.4}],[3.2,{"R":CHEEK,"L":CHEEK,"b":Vector3(-3,0,0),"h":Vector3(-6,0,-12),"eyes":1.,"m":1.2}]],{"osc":{"e":[Vector3(4,0,4),7]},"fx":["b","#A9C8F5","rise"]}],
	"button_sort":["Button hunt","Digs, digs, digs, and holds up the best one.",3.4,[[.3,{"b":Vector3(12,0,0),"s":Vector3(0,-.03,0),"L":FWD,"R":FWD,"h":Vector3(9,0,0)}],[1.5,{"b":Vector3(12,8,0),"s":Vector3(0,-.03,0),"L":FWD,"R":FWD,"h":Vector3(9,10,0),"m":.7}],[1.85,{"b":Vector3(6,0,0),"L":HANDS2,"R":HANDS2,"eyes":-1.}],[2.3,{"air":.07,"L":HIP,"R":UP,"h":Vector3(-11,0,6),"m":1.2}],[2.9,{"L":HIP,"R":UP,"h":Vector3(-9,0,-6),"kL":1.,"m":1.2}]],{"osc":{"b":[Vector3(0,0,3),8],"w":[Vector3(0,6,0),8]},"fx":["s","#F6C445","late"]}],
	"market_call":["Come and see!","Paws around her mouth, then a big wave to everybody.",3.6,[[.35,{"b":Vector3(-4,0,0),"L":BELLY,"R":BELLY,"h":Vector3(6,0,0)}],[.75,{"b":Vector3(5,-14,0),"L":CHEEK,"R":CHEEK,"h":Vector3(-11,-8,0),"m":1.2}],[1.35,{"b":Vector3(5,14,0),"L":CHEEK,"R":CHEEK,"h":Vector3(-11,8,0),"m":1.2}],[1.8,{"L":HIP,"R":UP,"h":Vector3(-7,0,8),"m":1.}],[2.15,{"L":HIP,"R":OUT+Vector3(0,.06,0),"h":Vector3(-7,0,-4),"m":1.}],[2.5,{"L":HIP,"R":UP,"h":Vector3(-7,0,8),"m":1.}],[3.0,{"L":FWD,"R":FWD,"b":Vector3(8,0,0),"h":Vector3(4,0,0),"eyes":1.,"m":1.}]],{"osc":{"s":[Vector3(0,-.010,0),9]},"fx":["h","#EF8FA8","rise"]}],
	"guess_what":["Guess what I made","Hides it, wiggles, and shows it off with a hop.",3.0,[[.4,{"L":BEHIND,"R":BEHIND,"h":Vector3(-3,0,9),"eyes":.5,"m":.8}],[.95,{"L":BEHIND,"R":BEHIND,"h":Vector3(-3,0,-9),"kR":1.,"m":1.}],[1.25,{"s":Vector3(0,-.055,0),"L":BEHIND,"R":BEHIND,"h":Vector3(9,0,0)}],[1.6,{"air":.13,"L":UP,"R":UP,"fL":Vector3(.04,.03,0),"fR":Vector3(.04,.03,0),"h":Vector3(-11,0,0),"m":1.3}],[2.0,{"s":Vector3(0,-.04,0),"L":OUT+Vector3(0,.05,.06),"R":OUT+Vector3(0,.05,.06),"m":1.3}],[2.6,{"L":OUT+Vector3(0,.08,.06),"R":OUT+Vector3(0,.08,.06),"h":Vector3(-7,0,7),"eyes":1.,"m":1.3}]],{"osc":{"w":[Vector3(0,7,0),6]},"fx":["s","#F6CF6B","late"]}],
	"glue_paws":["Sticky paws","Her paws are glued together. Pull! Pull! Pop!",3.6,[[.3,{"L":HANDS2,"R":HANDS2,"h":Vector3(7,0,0),"eyes":-.7}],[.75,{"L":HANDS2+Vector3(-.02,.04,0),"R":HANDS2+Vector3(-.02,.04,0),"b":Vector3(0,16,6),"h":Vector3(3,10,6),"m":-.6}],[1.2,{"L":HANDS2+Vector3(-.02,-.03,0),"R":HANDS2+Vector3(-.02,-.03,0),"b":Vector3(0,-16,-6),"h":Vector3(3,-10,-6),"m":-.8}],[1.75,{"L":HANDS2,"R":HANDS2,"s":Vector3(0,-.05,0),"b":Vector3(9,0,0),"h":Vector3(9,0,0),"eyes":1.}],[2.1,{"air":.10,"L":OUT+Vector3(.03,.05,0),"R":OUT+Vector3(.03,.05,0),"b":Vector3(-7,0,0),"h":Vector3(-9,0,0),"eyes":-1.}],[2.7,{"L":FWD,"R":FWD,"h":Vector3(6,0,5)}],[3.15,{"L":CHEEK,"R":CHEEK,"h":Vector3(-6,0,-6),"eyes":1.,"m":1.2}]],{"fx":["b","#CDEBFA","late"]}],
	"scissor_dance":["Snip snip dance","Snips the air left, snips the air right, all in time.",3.2,[[.3,{"L":UP,"R":HIP,"b":Vector3(0,14,6),"h":Vector3(-7,8,6),"m":1.}],[.7,{"L":FWD,"R":HIP,"b":Vector3(5,-6,0),"h":Vector3(3,0,-6),"m":1.}],[1.1,{"R":UP,"L":HIP,"b":Vector3(0,-14,-6),"h":Vector3(-7,-8,-6),"m":1.}],[1.5,{"R":FWD,"L":HIP,"b":Vector3(5,6,0),"h":Vector3(3,0,6),"m":1.}],[1.9,{"L":UP,"R":UP,"h":Vector3(-9,0,0),"m":1.,"kL":1.}],[2.3,{"s":Vector3(0,-.04,0),"L":HANDS2,"R":HANDS2,"b":Vector3(6,0,0),"m":1.}],[2.75,{"air":.08,"L":UP,"R":UP,"h":Vector3(-10,0,6),"eyes":1.,"m":1.2}]],{"osc":{"fL":[Vector3(0,.022,0),8],"fR":[Vector3(0,-.022,0),8]},"fx":["s","#B79BD9","pop"]}],
	"proud_maker":["I made this","Hugs the thing she made and rocks it like a baby.",3.8,[[.4,{"L":HOLD,"R":HOLD,"h":Vector3(5,0,0),"eyes":-.5,"m":1.}],[.95,{"L":HEART,"R":HEART,"b":Vector3(3,0,6),"h":Vector3(8,0,8),"eyes":1.,"m":1.}],[1.6,{"L":HEART,"R":HEART,"b":Vector3(3,0,-6),"h":Vector3(8,0,-8),"eyes":1.,"m":1.}],[2.25,{"L":HEART,"R":HEART,"b":Vector3(3,0,6),"h":Vector3(8,0,8),"eyes":1.,"m":1.}],[2.8,{"air":.05,"L":HOLD+Vector3(-.06,.12,.02),"R":HOLD+Vector3(-.06,.12,.02),"h":Vector3(-9,0,0),"m":1.3}],[3.3,{"L":HEART,"R":CHEEK,"h":Vector3(-4,0,7),"kL":1.,"m":1.2}]],{"osc":{"e":[Vector3(3,0,4),6]},"fx":["h","#EF8FA8","rise"]}],
	"jumping_jacks":["Star jumps","Four big star jumps, paws and feet wide.",3.2,[[.3,{"s":Vector3(0,-.04,0),"L":HIP,"R":HIP}],[.65,{"air":.10,"L":UP,"R":UP,"fL":Vector3(.05,.02,0),"fR":Vector3(.05,.02,0),"h":Vector3(-8,0,0),"m":1.}],[1.0,{"s":Vector3(0,-.04,0),"L":HIP,"R":HIP,"m":1.}],[1.35,{"air":.10,"L":UP,"R":UP,"fL":Vector3(.05,.02,0),"fR":Vector3(.05,.02,0),"h":Vector3(-8,0,0),"m":1.}],[1.7,{"s":Vector3(0,-.04,0),"L":HIP,"R":HIP,"m":1.}],[2.05,{"air":.12,"L":UP,"R":UP,"fL":Vector3(.05,.02,0),"fR":Vector3(.05,.02,0),"h":Vector3(-10,0,0),"m":1.}],[2.4,{"s":Vector3(0,-.045,0),"L":HIP,"R":HIP,"m":1.}],[2.8,{"L":OUT,"R":OUT,"m":1.}]],{"fx":["a","#F6CF6B","pop"]}],
	"happy_feet":["Happy feet","Tippy-taps so fast her ears flap.",2.8,[[.3,{"s":Vector3(0,-.02,0),"L":BELLY,"R":BELLY,"m":1.}],[1.3,{"s":Vector3(0,-.02,0),"L":CHEEK,"R":CHEEK,"h":Vector3(-6,0,8),"m":1.,"eyes":1.}],[2.3,{"s":Vector3(0,-.02,0),"L":CHEEK,"R":CHEEK,"h":Vector3(-6,0,-8),"m":1.,"eyes":1.}]],{"osc":{"fL":[Vector3(0,.032,0),14],"fR":[Vector3(0,-.032,0),14],"b":[Vector3(0,0,3.5),14]},"fx":["h","#EF8FA8","pop"]}],
	"wiggle":["Bottom wiggle","A silly wiggle from hips to ears.",2.6,[[.3,{"s":Vector3(0,-.035,0),"b":Vector3(9,0,0),"L":HIP,"R":HIP,"m":1.}],[1.2,{"s":Vector3(0,-.035,0),"b":Vector3(9,0,0),"L":HIP,"R":HIP,"h":Vector3(-9,14,0),"m":1.,"kL":1.}],[2.1,{"s":Vector3(0,-.02,0),"b":Vector3(5,0,0),"L":HIP,"R":HIP,"h":Vector3(-9,-14,0),"m":1.,"kR":1.}]],{"osc":{"b":[Vector3(0,7,6),7],"s":[Vector3(.014,0,0),7]}}],
	"spin_jump":["Spin jump","Winds up, spins in the air and sticks the landing.",2.4,[[.45,{"s":Vector3(0,-.05,0),"b":Vector3(4,-30,0),"L":HIP,"R":HIP,"eyes":.5}],[.95,{"air":.17,"b":Vector3(0,190,0),"L":UP,"R":UP,"h":Vector3(-8,0,0),"m":1.}],[1.35,{"s":Vector3(0,-.05,0),"b":Vector3(5,360,0),"L":OUT,"R":OUT,"m":1.}],[1.8,{"b":Vector3(0,360,0),"L":UP,"R":UP,"h":Vector3(-9,0,0),"m":1.}]],{"fx":["a","#F6CF6B","late"]}],
	"disco":["Disco point","Points to the ceiling, points to the floor.",3.6,[[.35,{"R":UP,"L":HIP,"b":Vector3(0,-12,5),"h":Vector3(-9,-10,0),"m":1.}],[.8,{"R":Vector3(.02,-.02,.20),"L":HIP,"b":Vector3(5,16,-5),"h":Vector3(9,10,0),"m":1.}],[1.25,{"R":UP,"L":HIP,"b":Vector3(0,-12,5),"h":Vector3(-9,-10,0),"m":1.}],[1.7,{"L":UP,"R":HIP,"b":Vector3(0,12,-5),"h":Vector3(-9,10,0),"m":1.}],[2.15,{"L":Vector3(.02,-.02,.20),"R":HIP,"b":Vector3(5,-16,5),"h":Vector3(9,-10,0),"m":1.}],[2.6,{"L":UP,"R":HIP,"b":Vector3(0,12,-5),"h":Vector3(-9,10,0),"m":1.}],[3.1,{"L":UP,"R":UP,"m":1.,"kL":1.}]],{"osc":{"s":[Vector3(0,-.012,0),8]},"fx":["s","#B79BD9","rise"]}],
	"swim":["Air swim","Paddles through the room like it is a pond.",3.0,[[.3,{"b":Vector3(8,0,0),"L":HEART,"R":HEART}],[.7,{"b":Vector3(8,0,0),"L":OUT,"R":OUT,"h":Vector3(-9,0,0),"m":.8}],[1.1,{"b":Vector3(8,0,0),"L":FWD,"R":FWD,"eyes":1.}],[1.5,{"b":Vector3(8,0,0),"L":OUT,"R":OUT,"h":Vector3(-9,0,0),"m":.8}],[1.9,{"b":Vector3(8,0,0),"L":FWD,"R":FWD,"eyes":1.}],[2.4,{"L":OUT,"R":OUT,"h":Vector3(-9,0,5),"m":1.}]],{"osc":{"b":[Vector3(0,0,4),5]},"fx":["b","#CDEBFA","rise"]}],
	"sneeze":["Tiny sneeze","Ah... ah... tchoo! It surprises her every time.",2.8,[[.5,{"h":Vector3(-9,0,3),"eyes":.6,"R":MOUTH}],[.9,{"h":Vector3(-14,0,3),"eyes":.8,"R":MOUTH,"s":Vector3(0,.0,-.006)}],[1.20,{"h":Vector3(18,0,0),"b":Vector3(9,0,0),"s":Vector3(0,-.035,0),"eyes":1.,"L":MOUTH,"R":MOUTH,"e":Vector3(-14,0,-10)}],[1.6,{"eyes":-1.,"L":BELLY,"R":BELLY,"h":Vector3(-3,0,0)}],[2.2,{"h":Vector3(3,0,8),"R":CHEEK,"m":.7}]],{}],
	"zoomies":["Got the wiggles","So much energy that she runs on the spot.",3.0,[[.25,{"b":Vector3(9,0,0),"s":Vector3(0,-.02,0),"L":FWD,"R":FWD,"m":1.}],[2.3,{"b":Vector3(11,0,0),"s":Vector3(0,-.02,0),"L":FWD,"R":FWD,"h":Vector3(-9,0,0),"m":1.}],[2.6,{"b":Vector3(-4,0,0),"L":OUT,"R":OUT,"m":1.}]],{"osc":{"fL":[Vector3(0,.05,-.03),13],"fR":[Vector3(0,-.05,.03),13],"L":[Vector3(0,.04,.03),13],"R":[Vector3(0,-.04,-.03),13]},"fx":["s","#FFFFFF","fall"]}],
	"belly_laugh":["Belly laugh","Laughs so hard she has to hold her tummy.",3.4,[[.35,{"L":BELLY,"R":BELLY,"h":Vector3(-14,0,0),"b":Vector3(-4,0,0),"eyes":1.,"m":1.2}],[1.4,{"L":BELLY,"R":BELLY,"h":Vector3(12,0,6),"b":Vector3(8,0,0),"s":Vector3(0,-.02,0),"eyes":1.,"m":1.2}],[2.4,{"L":BELLY,"R":CHEEK,"h":Vector3(-10,0,-6),"eyes":1.,"m":1.2}],[2.9,{"L":BELLY,"R":CHEEK,"h":Vector3(2,0,4),"m":.8}]],{"osc":{"s":[Vector3(0,-.010,0),12],"e":[Vector3(5,0,5),12]}}],
	"victory":["Victory hop","Punches the air, hops, punches it again.",2.6,[[.3,{"s":Vector3(0,-.045,0),"L":HIP,"R":HIP,"h":Vector3(8,0,0)}],[.65,{"air":.13,"R":UP,"L":HIP,"fL":Vector3(0,.03,-.03),"h":Vector3(-10,0,6),"m":1.}],[1.0,{"s":Vector3(0,-.04,0),"R":HIP,"L":HIP,"m":1.}],[1.35,{"air":.13,"L":UP,"R":HIP,"fR":Vector3(0,.03,-.03),"h":Vector3(-10,0,-6),"m":1.}],[1.7,{"s":Vector3(0,-.04,0),"L":HIP,"R":HIP,"m":1.}],[2.1,{"L":UP,"R":UP,"h":Vector3(-8,0,0),"m":1.}]],{"fx":["a","#F6CF6B","pop"]}],
	"robot":["Robot Melody","Beep. Boop. Every joint clicks.",3.4,[[.3,{"L":FWD,"R":HIP,"h":Vector3(0,-20,0)}],[.8,{"L":HIP,"R":FWD,"h":Vector3(0,20,0),"b":Vector3(0,10,0)}],[1.3,{"L":OUT,"R":FWD,"h":Vector3(0,0,14),"b":Vector3(0,-10,0)}],[1.8,{"L":FWD,"R":OUT,"h":Vector3(0,0,-14),"kL":1.}],[2.3,{"L":UP,"R":HIP,"h":Vector3(12,0,0)}],[2.8,{"L":HIP,"R":UP,"h":Vector3(-8,0,0),"m":1.}]],{}],
	"group_hug":["Come here, you","Bounces with open arms until she gets a hug.",3.0,[[.3,{"L":OUT,"R":OUT,"s":Vector3(0,-.02,0),"m":1.}],[1.2,{"L":OUT+Vector3(0,.05,.05),"R":OUT+Vector3(0,.05,.05),"h":Vector3(-7,0,8),"m":1.}],[1.7,{"L":HEART,"R":HEART,"b":Vector3(5,0,0),"h":Vector3(8,0,-6),"eyes":1.,"m":1.}],[2.5,{"L":HEART,"R":HEART,"b":Vector3(3,0,0),"h":Vector3(8,0,6),"eyes":1.,"m":1.}]],{"osc":{"s":[Vector3(0,-.012,0),7]},"fx":["h","#EF8FA8","late"]}],
	"cheer":["Little hooray","Two joyful bounces with both paws up.",2.6,[[.35,{"s":Vector3(0,-.03,0),"L":HIP,"R":HIP}],[.7,{"air":.09,"L":UP,"R":UP,"h":Vector3(-9,0,0),"e":Vector3(0,0,10),"m":1.}],[1.05,{"s":Vector3(0,-.03,0),"L":UP,"R":UP,"m":1.}],[1.4,{"air":.09,"L":UP,"R":UP,"h":Vector3(-9,0,0),"e":Vector3(0,0,10),"m":1.}],[1.75,{"s":Vector3(0,-.025,0),"L":UP,"R":UP,"m":1.}],[2.1,{"L":UP,"R":UP,"m":1.}]],{"fx":["a","#F6CF6B","pop"]}],
	"twirl":["Happy twirl","Turns once on her toes with her paws out.",2.6,[[.35,{"s":Vector3(0,-.02,0),"b":Vector3(0,-22,0),"L":OUT,"R":OUT}],[2.0,{"s":Vector3(0,-.012,0),"b":Vector3(0,372,0),"L":OUT,"R":OUT,"h":Vector3(-5,0,4),"e":Vector3(-6,0,14),"m":.8}],[2.25,{"b":Vector3(0,360,0),"m":.8}]],{}],
	"giggle":["Giggle","A little shoulder laugh behind one paw.",2.5,[[.3,{"R":MOUTH,"L":BELLY,"h":Vector3(9,0,5),"eyes":1.,"m":.8}],[2.1,{"R":MOUTH,"L":BELLY,"h":Vector3(9,0,-5),"eyes":1.,"m":.8}]],{"osc":{"s":[Vector3(0,-.009,0),7],"h":[Vector3(3,0,0),7]}}],
	"curtsy":["Little curtsy","Holds her skirt, dips and tucks one foot behind.",2.8,[[.6,{"L":Vector3(.27,0,.08),"R":Vector3(.27,0,.08)}],[1.3,{"L":Vector3(.30,.04,.06),"R":Vector3(.30,.04,.06),"s":Vector3(0,-.045,0),"b":Vector3(6,0,0),"h":Vector3(12,0,6),"fR":Vector3(-.03,.02,-.06),"eyes":.9,"m":.5}],[1.8,{"L":Vector3(.30,.04,.06),"R":Vector3(.30,.04,.06),"s":Vector3(0,-.045,0),"b":Vector3(6,0,0),"h":Vector3(12,0,6),"fR":Vector3(-.03,.02,-.06),"eyes":.9,"m":.5}],[2.4,{"m":.5}]],{}],
	"heart_hands":["Heart paws","Brings both paws together and sends little hearts.",3.0,[[.5,{"L":HEART,"R":HEART,"h":Vector3(3,0,8),"m":.9}],[1.4,{"L":HEART,"R":HEART,"h":Vector3(3,0,-8),"eyes":.9,"m":.9}],[2.4,{"L":HEART+Vector3(0,.02,.02),"R":HEART+Vector3(0,.02,.02),"h":Vector3(0,0,7),"m":.9}]],{"fx":["h","#EF8FA8","rise"]}],
	"shy_blush":["Hide a blush","Covers her cheeks, then peeps out.",3.2,[[.5,{"L":CHEEK,"R":CHEEK,"h":Vector3(13,-12,0),"eyes":1.,"e":Vector3(8,0,-6)}],[1.6,{"L":CHEEK,"R":CHEEK,"h":Vector3(13,12,0),"eyes":1.,"e":Vector3(8,0,-6)}],[2.1,{"L":CHEEK,"R":CHEEK,"h":Vector3(6,-8,6),"kL":1.,"e":Vector3(4,0,0),"m":.4}],[2.7,{"L":CHEEK,"R":CHEEK,"h":Vector3(6,-8,6),"kL":1.,"m":.4}]],{"osc":{"b":[Vector3(0,5,0),3]}}],
	"surprised":["Oh!","Jumps back with wide eyes and tall ears.",1.9,[[.12,{"s":Vector3(0,-.02,0)}],[.32,{"air":.05,"L":OUT+Vector3(0,.06,0),"R":OUT+Vector3(0,.06,0),"h":Vector3(-12,0,0),"e":Vector3(-9,0,-8),"eyes":-1.,"m":-.3}],[.55,{"L":CHEEK,"R":CHEEK,"h":Vector3(-6,0,0),"e":Vector3(-9,0,-8),"eyes":-1.,"m":-.3}],[1.5,{"L":CHEEK,"R":CHEEK,"h":Vector3(-3,0,0),"e":Vector3(-7,0,-6),"eyes":-1.}]],{}],
	"pout":["Pout","Paws on hips, turns away with a stomp.",2.9,[[.4,{"L":HIP,"R":HIP,"h":Vector3(5,24,-5),"eyes":.45,"m":-1.,"e":Vector3(10,0,6)}],[1.0,{"L":HIP,"R":HIP,"h":Vector3(5,24,-5),"eyes":.45,"m":-1.,"e":Vector3(10,0,6),"fR":Vector3(0,.045,.01)}],[1.18,{"L":HIP,"R":HIP,"s":Vector3(0,-.012,0),"h":Vector3(9,24,-5),"eyes":.9,"m":-1.,"e":Vector3(12,0,6)}],[2.4,{"L":HIP,"R":HIP,"h":Vector3(5,26,-5),"eyes":.45,"m":-1.,"e":Vector3(10,0,6)}]],{}],
	"sniffle":["Sniffle","Rubs one eye with a soft paw.",3.0,[[.6,{"R":CHEEK,"h":Vector3(15,0,5),"eyes":.9,"m":-1.,"e":Vector3(14,0,14)}],[2.5,{"R":CHEEK,"h":Vector3(15,0,5),"eyes":.9,"m":-1.,"e":Vector3(14,0,14)}]],{"osc":{"R":[Vector3(.018,.01,0),4],"s":[Vector3(0,-.006,0),4]}}],
	"sleepy_yawn":["Big yawn","A long stretch, then a paw to her mouth.",3.6,[[.8,{"L":UP,"R":UP,"h":Vector3(-13,0,0),"eyes":1.,"e":Vector3(8,0,8)}],[1.5,{"L":UP,"R":UP,"h":Vector3(-14,0,3),"eyes":1.,"e":Vector3(10,0,10)}],[2.2,{"R":MOUTH,"h":Vector3(9,0,6),"eyes":1.,"e":Vector3(12,0,12)}],[3.0,{"R":MOUTH,"s":Vector3(0,-.012,0),"h":Vector3(14,0,8),"eyes":.8,"e":Vector3(12,0,12)}]],{}],
	"ear_shake":["Ear fluff","A quick head shake that fluffs both ears.",2.0,[[.3,{"s":Vector3(0,-.015,0),"h":Vector3(9,0,0),"eyes":1.,"L":HIP,"R":HIP}],[1.4,{"s":Vector3(0,-.015,0),"h":Vector3(6,0,0),"eyes":1.,"L":HIP,"R":HIP}],[1.7,{"h":Vector3(-4,0,0),"m":.6}]],{"osc":{"h":[Vector3(0,13,7),5],"eL":[Vector3(12,0,15),5],"eR":[Vector3(-12,0,15),5]}}],
	"curious":["What's that?","Leans in and looks to one side, one ear up.",2.8,[[.5,{"b":Vector3(7,0,0),"h":Vector3(2,24,10),"eL":Vector3(-8,0,-8),"eR":Vector3(10,0,10),"R":CHEEK,"eyes":-.6}],[1.3,{"b":Vector3(7,0,0),"h":Vector3(2,24,10),"eL":Vector3(-8,0,-8),"eR":Vector3(10,0,10),"R":CHEEK,"eyes":-.6}],[1.9,{"b":Vector3(7,0,0),"h":Vector3(2,-22,-10),"eL":Vector3(10,0,10),"eR":Vector3(-8,0,-8),"R":CHEEK,"eyes":-.6}],[2.4,{"b":Vector3(5,0,0),"h":Vector3(2,-22,-10),"eR":Vector3(-8,0,-8)}]],{}],
	"stretch":["Morning stretch","Reaches up, then leans to each side.",3.5,[[.7,{"L":UP,"R":UP,"h":Vector3(-9,0,0),"eyes":1.}],[1.4,{"L":UP,"R":UP,"b":Vector3(0,0,9),"h":Vector3(-3,0,6),"eyes":1.}],[2.2,{"L":UP,"R":UP,"b":Vector3(0,0,-9),"h":Vector3(-3,0,-6),"eyes":1.}],[2.9,{"L":OUT,"R":OUT,"m":.6}]],{}],
	"hop":["Bunny hop","Crouches with paws tucked and springs up.",1.8,[[.4,{"s":Vector3(0,-.055,0),"L":FWD,"R":FWD,"h":Vector3(6,0,0),"e":Vector3(8,0,0)}],[.8,{"air":.15,"L":FWD,"R":FWD,"h":Vector3(-7,0,0),"e":Vector3(16,0,8),"fL":Vector3(0,.03,-.02),"fR":Vector3(0,.03,-.02),"m":.7}],[1.15,{"s":Vector3(0,-.05,0),"L":FWD,"R":FWD,"h":Vector3(7,0,0),"e":Vector3(-9,0,0),"m":.7}],[1.5,{"m":.5}]],{}],
	"dance":["Gentle dance","Steps side to side with swinging paws.",4.0,[[.5,{"s":Vector3(.03,-.012,0),"b":Vector3(0,8,-4),"h":Vector3(0,0,7),"L":HIP,"R":UP,"fL":Vector3(0,.03,0),"m":.8}],[1.0,{"s":Vector3(-.03,-.012,0),"b":Vector3(0,-8,4),"h":Vector3(0,0,-7),"L":UP,"R":HIP,"fR":Vector3(0,.03,0),"m":.8}],[1.5,{"s":Vector3(.03,-.012,0),"b":Vector3(0,8,-4),"h":Vector3(0,0,7),"L":HIP,"R":UP,"fL":Vector3(0,.03,0),"m":.8}],[2.0,{"s":Vector3(-.03,-.012,0),"b":Vector3(0,-8,4),"h":Vector3(0,0,-7),"L":UP,"R":HIP,"fR":Vector3(0,.03,0),"m":.8}],[2.5,{"s":Vector3(0,-.03,0),"L":HEART,"R":HEART,"eyes":1.,"m":.8}],[3.0,{"air":.04,"L":UP,"R":UP,"h":Vector3(-7,0,0),"m":1.}],[3.5,{"L":OUT,"R":OUT,"h":Vector3(0,0,6),"m":1.}]],{"fx":["s","#B79BD9","rise"]}],
	"clap":["Tiny applause","Taps her paws together, delighted.",2.5,[[.3,{"L":HEART+Vector3(.035,0,0),"R":HEART+Vector3(.035,0,0),"h":Vector3(-3,0,0),"m":.9}],[2.1,{"L":HEART+Vector3(.035,0,0),"R":HEART+Vector3(.035,0,0),"h":Vector3(-3,0,0),"m":.9}]],{"osc":{"L":[Vector3(.035,0,0),6],"R":[Vector3(.035,0,0),6],"h":[Vector3(0,0,5),2],"s":[Vector3(0,-.006,0),6]}}],
	"sip_tea":["Sip of tea","Lifts a warm cup for two sips.",4.3,[[.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(4,0,0)}],[1.2,{"L":MOUTH,"R":MOUTH,"h":Vector3(12,0,0),"eyes":1.}],[1.9,{"L":HANDS2,"R":HANDS2,"m":.6}],[2.6,{"L":MOUTH,"R":MOUTH,"h":Vector3(12,0,0),"eyes":1.}],[3.4,{"L":HANDS2,"R":HANDS2,"h":Vector3(-3,0,6),"eyes":.8,"m":.9}]],{"prop":"tea","hand":"2"}],
	"berry_bite":["Cookie nibble","Three happy little bites.",3.6,[[.5,{"R":FWD}],[1.0,{"R":MOUTH,"h":Vector3(12,0,0),"eyes":.8}],[2.6,{"R":MOUTH,"h":Vector3(12,0,0),"eyes":.8,"m":.5}],[3.0,{"R":FWD,"h":Vector3(-3,0,7),"m":1.}]],{"prop":"cookie","hand":"R","osc":{"h":[Vector3(4,0,0),6]}}],
	"hug_teddy":["Hug a teddy","Squeezes a little bear and sways.",4.0,[[.6,{"L":HANDS2,"R":HANDS2,"m":.6}],[1.2,{"L":HEART,"R":HEART,"h":Vector3(13,0,8),"eyes":1.,"m":.8}],[2.2,{"L":HEART,"R":HEART,"b":Vector3(0,0,5),"h":Vector3(13,0,8),"eyes":1.,"m":.8}],[3.2,{"L":HEART,"R":HEART,"b":Vector3(0,0,-5),"h":Vector3(13,0,-8),"eyes":1.,"m":.8}]],{"prop":"teddy","hand":"2"}],
	"read_letter":["Read a letter","Reads line by line, then holds it close.",4.4,[[.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(14,-9,0)}],[1.4,{"L":HANDS2,"R":HANDS2,"h":Vector3(14,9,0)}],[1.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(17,-9,0)}],[2.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(17,9,0),"m":.6}],[3.2,{"L":HEART,"R":HEART,"h":Vector3(-6,0,8),"eyes":1.,"m":1.}],[3.9,{"L":HEART,"R":HEART,"h":Vector3(-6,0,-6),"eyes":1.,"m":1.}]],{"prop":"letter","hand":"2","tilt":-30.}],
	"blow_kiss":["Send a kiss","Paw to her mouth, then sends the kiss out.",2.8,[[.6,{"R":MOUTH,"h":Vector3(8,0,0),"eyes":1.}],[1.1,{"R":MOUTH,"h":Vector3(9,0,0),"eyes":1.}],[1.5,{"R":Vector3(.20,.15,.20),"h":Vector3(-6,0,8),"kL":1.,"m":1.}],[2.3,{"R":OUT,"h":Vector3(-4,0,8),"m":1.}]],{"fx":["h","#E27D95","away"]}],
	"play_ball":["Play with ball","Tosses a soft ball and catches it.",3.6,[[.5,{"L":HANDS2,"R":HANDS2}],[.9,{"L":BELLY,"R":BELLY,"s":Vector3(0,-.025,0)}],[1.15,{"L":FWD,"R":FWD,"h":Vector3(-14,0,0),"eyes":-.5}],[1.75,{"L":HANDS2,"R":HANDS2,"s":Vector3(0,-.015,0),"h":Vector3(6,0,0),"m":.8}],[2.05,{"L":BELLY,"R":BELLY,"s":Vector3(0,-.025,0)}],[2.3,{"L":FWD,"R":FWD,"h":Vector3(-14,0,0),"eyes":-.5}],[2.9,{"L":HANDS2,"R":HANDS2,"h":Vector3(4,0,6),"m":1.}]],{"prop":"ball","hand":"2","toss":[[1.05,1.75],[2.2,2.9]]}],
	"hands_on_hips":["Proud pose","Paws on hips, chin up, one foot forward.",2.8,[[.5,{"L":HIP,"R":HIP,"h":Vector3(-10,0,6),"fR":Vector3(.02,0,.05),"s":Vector3(-.01,-.008,0),"m":.9}],[1.5,{"L":HIP,"R":HIP,"h":Vector3(-10,14,6),"fR":Vector3(.02,0,.05),"s":Vector3(-.01,-.008,0),"eyes":.9,"m":.9}],[2.3,{"L":HIP,"R":HIP,"h":Vector3(-10,-10,-4),"fR":Vector3(.02,0,.05),"s":Vector3(-.01,-.008,0),"m":.9}]],{}],
	"blow_bubbles":["Blow bubbles","Puffs a stream of little bubbles.",3.8,[[.6,{"R":MOUTH+Vector3(.02,0,.01),"h":Vector3(-4,0,0)}],[1.2,{"R":MOUTH+Vector3(.02,0,.01),"h":Vector3(8,0,0),"eyes":.8}],[2.2,{"R":MOUTH+Vector3(.02,0,.01),"h":Vector3(8,0,0),"eyes":.8}],[3.1,{"R":Vector3(.24,.08,.17),"h":Vector3(-13,0,7),"eyes":-.5,"m":1.}]],{"prop":"bubble_wand","hand":"R","fx":["s","#BFE3F2","rise"]}],
	"smell_flower":["Smell a flower","Leans over a daisy and breathes in.",3.6,[[.6,{"L":HANDS2,"R":HANDS2,"m":.4}],[1.3,{"L":HEART,"R":HEART,"b":Vector3(6,0,0),"h":Vector3(15,0,0),"eyes":1.}],[2.2,{"L":HEART,"R":HEART,"b":Vector3(3,0,0),"h":Vector3(6,0,0),"eyes":1.,"m":.6}],[3.0,{"L":HANDS2,"R":HANDS2,"h":Vector3(-7,0,8),"eyes":.9,"m":1.}]],{"prop":"flower","hand":"2"}],
	"give_gift":["Give a gift","Takes a present from behind and holds it out.",3.4,[[.5,{"L":BEHIND,"R":BEHIND,"h":Vector3(3,0,8),"m":.5}],[1.0,{"L":BEHIND,"R":BEHIND,"h":Vector3(3,0,-8),"m":.5}],[1.7,{"L":FWD,"R":FWD,"b":Vector3(7,0,0),"h":Vector3(0,0,6),"m":1.}],[2.8,{"L":FWD,"R":FWD,"b":Vector3(7,0,0),"h":Vector3(-4,0,-6),"eyes":.8,"m":1.}]],{"prop":"gift","hand":"2","show":1.1}],
	"stir_bowl":["Stir the batter","Mixes a bowl, then checks it.",4.0,[[.5,{"L":HANDS2,"R":HANDS2+Vector3(0,.05,0),"h":Vector3(12,0,0)}],[2.9,{"L":HANDS2,"R":HANDS2+Vector3(0,.05,0),"h":Vector3(12,0,0),"m":.4}],[3.4,{"L":HANDS2,"R":HANDS2,"h":Vector3(-5,0,8),"m":1.}]],{"prop":"bowl","hand":"L","osc":{"R":[Vector3(.03,.012,0),6],"h":[Vector3(0,0,4),3]}}],
	"wink":["Sparkling wink","One bright wink and a head tilt.",1.9,[[.35,{"h":Vector3(0,-8,-8),"R":HIP}],[.7,{"h":Vector3(0,-10,12),"kR":1.,"R":CHEEK+Vector3(.05,0,0),"m":1.,"eL":Vector3(0,0,-8)}],[1.4,{"h":Vector3(0,-10,12),"kR":1.,"R":CHEEK+Vector3(.05,0,0),"m":1.,"eL":Vector3(0,0,-8)}]],{"fx":["a","#F6CF6B","away"]}],
	"nose_boop":["Nose boop","Reaches out and boops the air.",2.3,[[.5,{"R":HIP,"h":Vector3(4,0,-7)}],[.9,{"R":FWD+Vector3(-.05,.04,0),"b":Vector3(8,0,0),"h":Vector3(-3,0,5),"m":.8}],[1.05,{"R":FWD+Vector3(-.05,.02,-.05),"b":Vector3(4,0,0),"h":Vector3(-3,0,5),"m":.8}],[1.2,{"R":FWD+Vector3(-.05,.04,0),"b":Vector3(8,0,0),"h":Vector3(-3,0,5),"eyes":1.,"m":1.}],[1.8,{"R":MOUTH,"h":Vector3(6,0,6),"eyes":1.,"m":1.}]],{}],
	"peekaboo":["Peekaboo","Hides behind her paws and pops out.",3.0,[[.45,{"L":MOUTH+Vector3(.05,.02,0),"R":MOUTH+Vector3(.05,.02,0),"s":Vector3(0,-.035,0),"h":Vector3(20,0,0),"eyes":1.,"e":Vector3(14,0,0)}],[1.3,{"L":MOUTH+Vector3(.05,.02,0),"R":MOUTH+Vector3(.05,.02,0),"s":Vector3(0,-.04,0),"h":Vector3(20,0,0),"eyes":1.,"e":Vector3(14,0,0)}],[1.55,{"L":OUT+Vector3(0,.07,0),"R":OUT+Vector3(0,.07,0),"air":.03,"h":Vector3(-9,0,0),"eyes":-1.,"m":1.,"e":Vector3(-8,0,6)}],[2.4,{"L":OUT+Vector3(0,.07,0),"R":OUT+Vector3(0,.07,0),"h":Vector3(-6,0,7),"m":1.}]],{}],
	"salute":["Playful salute","Stands tall with a paw by her brow.",2.2,[[.4,{"R":Vector3(.33,.25,.12),"h":Vector3(-7,0,0),"e":Vector3(-6,0,-6)}],[1.4,{"R":Vector3(.33,.25,.12),"h":Vector3(-7,0,0),"e":Vector3(-6,0,-6),"m":.5}],[1.65,{"R":OUT+Vector3(0,.05,.08),"h":Vector3(-3,0,5),"kL":1.,"m":1.}]],{}],
	"ta_da":["Ta-da!","A big reveal with one foot out.",2.6,[[.45,{"L":HEART,"R":HEART,"s":Vector3(0,-.035,0),"h":Vector3(12,0,0),"eyes":1.}],[.8,{"L":UP,"R":UP,"h":Vector3(-11,0,0),"fR":Vector3(.045,0,.03),"m":1.,"e":Vector3(-5,0,9)}],[2.0,{"L":UP,"R":UP,"h":Vector3(-9,0,7),"fR":Vector3(.045,0,.03),"m":1.,"e":Vector3(-5,0,9)}]],{"fx":["a","#F6CF6B","pop"]}],
	"oops":["Oops","Paw to her mouth and a guilty look away.",2.4,[[.3,{"R":MOUTH,"h":Vector3(3,0,0),"eyes":-1.}],[.9,{"R":MOUTH,"h":Vector3(9,-20,6),"eyes":-.6,"e":Vector3(10,0,10)}],[1.9,{"R":MOUTH,"L":BEHIND,"h":Vector3(11,16,-5),"eyes":.3,"m":-.4,"e":Vector3(12,0,12)}]],{}],
	"think":["Hmm...","Taps her chin and gets an idea.",3.4,[[.5,{"R":CHEEK+Vector3(-.09,-.03,0),"L":BELLY,"h":Vector3(-7,14,8),"eyes":.3}],[2.3,{"R":CHEEK+Vector3(-.09,-.03,0),"L":BELLY,"h":Vector3(-7,-12,8),"eyes":.3}],[2.6,{"R":UP,"h":Vector3(-7,0,0),"eyes":-1.,"m":1.,"e":Vector3(-8,0,-6)}],[3.0,{"R":UP,"h":Vector3(-7,0,0),"eyes":-.5,"m":1.,"e":Vector3(-8,0,-6)}]],{"osc":{"R":[Vector3(0,.012,0),8]}}],
	"offer_flower":["Offer a flower","Bows a little and holds out a daisy.",3.0,[[.5,{"R":BEHIND,"L":HIP,"h":Vector3(4,0,-8),"m":.5}],[1.2,{"R":FWD,"L":BEHIND,"b":Vector3(10,0,0),"h":Vector3(-6,0,6),"m":.8}],[2.4,{"R":FWD+Vector3(0,.02,0),"L":BEHIND,"b":Vector3(10,0,0),"h":Vector3(-4,0,-5),"eyes":.9,"m":.8}]],{"prop":"flower","hand":"R","show":.7}],
	"paper_plane":["Paper plane","Aims, throws and watches it fly.",3.2,[[.6,{"R":Vector3(.30,.22,.12),"L":HIP,"h":Vector3(-3,0,0)}],[1.0,{"R":Vector3(.27,.22,-.08),"L":HIP,"b":Vector3(-4,14,0),"h":Vector3(-3,-10,0)}],[1.35,{"R":FWD+Vector3(.05,.05,0),"L":HIP,"b":Vector3(6,-10,0),"h":Vector3(-6,8,0),"m":.8}],[2.7,{"R":OUT,"h":Vector3(-13,0,5),"eyes":-.5,"m":1.}]],{"prop":"plane","hand":"R","fly":1.35}],
	"open_gift":["Unwrap a gift","Shakes the box, opens it and gasps.",3.8,[[.5,{"L":HANDS2,"R":HANDS2,"h":Vector3(8,0,0)}],[1.5,{"L":HANDS2,"R":HANDS2,"h":Vector3(8,0,8)}],[2.0,{"L":HANDS2,"R":HANDS2+Vector3(0,.05,0),"h":Vector3(13,0,0)}],[2.4,{"L":HANDS2,"R":OUT+Vector3(0,.05,0),"h":Vector3(6,0,0),"eyes":-1.,"m":1.,"e":Vector3(-8,0,0)}],[3.3,{"L":HANDS2,"R":CHEEK,"h":Vector3(-5,0,8),"eyes":1.,"m":1.}]],{"prop":"gift","hand":"L","fx":["a","#F6CF6B","late"]}],
	"umbrella_pop":["Umbrella pop","Opens an umbrella and peeks up.",3.2,[[.5,{"R":BELLY,"h":Vector3(9,0,0)}],[.95,{"R":Vector3(.26,.12,.16),"s":Vector3(0,-.02,0),"h":Vector3(0,0,-6),"eyes":1.}],[1.4,{"R":Vector3(.26,.12,.16),"L":OUT,"h":Vector3(-12,-14,5),"m":.9}],[2.7,{"R":Vector3(.26,.12,.16),"L":OUT,"h":Vector3(-12,10,-5),"m":.9}]],{"prop":"umbrella","hand":"R","show":.75,"tilt":4.,"lean":-30.}],
	"drumroll":["Toy drumroll","Fast little taps on a toy drum.",3.2,[[.5,{"L":HANDS2+Vector3(.02,.02,-.01),"R":HANDS2+Vector3(.02,.02,-.01),"h":Vector3(9,0,0)}],[2.4,{"L":HANDS2+Vector3(.02,.02,-.01),"R":HANDS2+Vector3(.02,.02,-.01),"h":Vector3(6,0,0),"m":.6}],[2.8,{"L":UP,"R":UP,"h":Vector3(-9,0,0),"m":1.}]],{"prop":"drum","hand":"B","osc":{"L":[Vector3(0,.018,0),12],"R":[Vector3(0,-.018,0),12],"h":[Vector3(0,0,4),4]}}],
	"magic_wand":["Magic wand","Draws a circle and casts a sparkle.",3.2,[[.5,{"R":HOLD,"L":HIP}],[.9,{"R":Vector3(.31,.23,.12),"L":HIP,"h":Vector3(-6,14,0)}],[1.2,{"R":Vector3(.20,.15,.20),"L":HIP,"h":Vector3(0,0,0)}],[1.5,{"R":Vector3(.30,.06,.14),"L":HIP,"h":Vector3(5,12,0)}],[1.9,{"R":FWD+Vector3(.02,.05,0),"L":OUT,"b":Vector3(5,0,0),"h":Vector3(-4,0,5),"eyes":-.5,"m":1.}],[2.7,{"R":FWD+Vector3(.02,.05,0),"L":OUT,"h":Vector3(-4,0,5),"m":1.}]],{"prop":"wand","hand":"R","fx":["a","#F6CF6B","late"]}],
	"confetti_pop":["Confetti pop","Pulls a party popper, then cheers.",3.0,[[.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(5,0,0),"eyes":.9}],[1.0,{"L":HANDS2,"R":HANDS2+Vector3(0,-.04,0),"s":Vector3(0,-.02,0),"eyes":1.}],[1.3,{"L":HANDS2+Vector3(0,.05,0),"R":OUT,"air":.03,"h":Vector3(-11,0,0),"m":1.,"e":Vector3(-6,0,6)}],[2.4,{"L":HANDS2+Vector3(0,.05,0),"R":UP,"h":Vector3(-9,0,6),"m":1.}]],{"prop":"popper","hand":"L","fx":["b","","late"]}],
	"catch_snow":["Catch a snowflake","Holds out her paws and looks up.",3.8,[[.7,{"L":FWD,"R":FWD,"h":Vector3(-15,0,0),"eyes":-.4}],[2.0,{"L":FWD,"R":FWD,"h":Vector3(-15,10,0),"m":.6}],[2.5,{"L":HANDS2,"R":HANDS2,"h":Vector3(14,0,0)}],[3.2,{"L":HANDS2,"R":HANDS2,"h":Vector3(10,0,7),"eyes":.8,"m":1.}]],{"fx":["a","#EAF6FF","fall"]}],
	"take_photo":["Say cheese","Lifts a toy camera and snaps.",3.0,[[.6,{"L":HANDS2+Vector3(0,.02,0),"R":HANDS2+Vector3(0,.02,0)}],[1.1,{"L":MOUTH+Vector3(.04,0,0),"R":MOUTH+Vector3(.04,0,0),"h":Vector3(6,0,5),"kL":1.}],[1.7,{"L":MOUTH+Vector3(.04,0,0),"R":MOUTH+Vector3(.04,-.01,0),"h":Vector3(6,0,5),"kL":1.}],[2.4,{"L":HANDS2,"R":HANDS2,"h":Vector3(-4,0,-6),"m":1.}]],{"prop":"camera","hand":"2"}],
	"nod_yes":["Yes, yes!","Three eager nods.",2.0,[[.3,{"L":HANDS2,"R":HANDS2,"m":.8}],[1.6,{"L":HANDS2,"R":HANDS2,"m":.8}]],{"osc":{"h":[Vector3(13,0,0),3],"e":[Vector3(-9,0,0),3]}}],
	"shake_no":["No, no","Shakes her head and waves it off.",2.2,[[.3,{"L":FWD,"R":FWD,"eyes":.8}],[1.8,{"L":FWD,"R":FWD,"eyes":.8}]],{"osc":{"h":[Vector3(0,19,0),3],"L":[Vector3(.05,0,0),3],"R":[Vector3(-.05,0,0),3],"e":[Vector3(0,0,7),6]}}],
}
# Looped; the first pose returns after the last. "upright" is each model's own clip.
const IDLES := {
	"sleepy":["Drowsy","Nods off, then lifts her head again.",7.0,[[0.,{"eyes":.55,"h":Vector3(5,0,0),"e":Vector3(8,0,8)}],[3.2,{"eyes":1.,"s":Vector3(0,-.012,0),"h":Vector3(21,0,7),"e":Vector3(15,0,14)}],[4.2,{"eyes":1.,"s":Vector3(0,-.012,0),"h":Vector3(22,0,7),"e":Vector3(15,0,14)}],[4.7,{"eyes":0.,"h":Vector3(-3,0,0),"e":Vector3(2,0,2)}]],{}],
	"ear_twitch":["Listening ears","Flicks one ear, then the other.",4.6,[[0.,{}],[.8,{"eL":Vector3(12,0,12),"h":Vector3(0,0,4)}],[1.0,{"eL":Vector3(-5,0,-4),"h":Vector3(0,0,4)}],[1.2,{"eL":Vector3(12,0,12)}],[1.6,{}],[2.9,{"eR":Vector3(12,0,12),"h":Vector3(0,0,-4)}],[3.1,{"eR":Vector3(-5,0,-4),"h":Vector3(0,0,-4)}],[3.3,{"eR":Vector3(12,0,12)}],[3.7,{}]],{}],
	"look_around":["Look around","Looks left, up, then right.",6.4,[[0.,{}],[1.0,{"h":Vector3(0,-30,0),"b":Vector3(0,-6,0)}],[1.9,{"h":Vector3(0,-30,0),"b":Vector3(0,-6,0)}],[2.8,{"h":Vector3(-16,0,0),"e":Vector3(6,0,0)}],[3.6,{"h":Vector3(-16,0,0),"e":Vector3(6,0,0)}],[4.5,{"h":Vector3(0,30,0),"b":Vector3(0,6,0)}],[5.4,{"h":Vector3(0,30,0),"b":Vector3(0,6,0)}]],{}],
	"paw_groom":["Paw grooming","Tidies one paw, then the other.",5.2,[[0.,{}],[.7,{"R":MOUTH,"h":Vector3(12,8,5),"eyes":.7}],[2.0,{"R":MOUTH,"h":Vector3(12,8,5),"eyes":.7}],[2.6,{}],[3.3,{"L":MOUTH,"h":Vector3(12,-8,-5),"eyes":.7}],[4.6,{"L":MOUTH,"h":Vector3(12,-8,-5),"eyes":.7}]],{"osc":{"h":[Vector3(3,0,0),8]}}],
	"shy":["Shy stand","Paws together, toes in, glancing away.",5.6,[[0.,{"L":BELLY,"R":BELLY,"h":Vector3(9,16,4),"e":Vector3(7,0,7)}],[2.0,{"L":BELLY,"R":BELLY,"h":Vector3(9,16,4),"s":Vector3(.012,0,0),"e":Vector3(7,0,7)}],[2.8,{"L":BELLY,"R":BELLY,"h":Vector3(3,-4,-3),"m":.4}],[3.8,{"L":BELLY,"R":BELLY,"h":Vector3(10,-14,-4),"s":Vector3(-.012,0,0),"e":Vector3(7,0,7),"eyes":.6}]],{}],
	"daydream":["Daydream","Looks up at a cloud only she can see.",7.2,[[0.,{"L":HEART,"R":HEART,"h":Vector3(-13,10,7),"eyes":.25,"m":.6}],[3.6,{"L":HEART,"R":HEART,"h":Vector3(-13,-10,-7),"eyes":.25,"m":.6}]],{"osc":{"e":[Vector3(3,0,3),2]}}],
	"toe_tap":["Toe tapping","Taps one foot, waiting patiently.",3.6,[[0.,{"L":HIP,"R":HIP,"s":Vector3(-.012,-.006,0)}],[1.8,{"L":HIP,"R":HIP,"s":Vector3(-.012,-.006,0),"h":Vector3(0,14,6)}]],{"osc":{"fR":[Vector3(0,.018,0),6]}}],
	"tummy_breathe":["Soft tummy breaths","Long slow breaths, paws on her tummy.",5.8,[[0.,{"L":BELLY,"R":BELLY,"h":Vector3(5,0,0),"eyes":.7,"m":.3}],[2.6,{"L":BELLY+Vector3(.012,.012,.012),"R":BELLY+Vector3(.012,.012,.012),"h":Vector3(-4,0,0),"eyes":1.,"e":Vector3(5,0,4),"m":.3}]],{}],
	"cuddle":["Self hug","Wraps herself up and rocks.",5.1,[[0.,{"L":HEART+Vector3(-.03,0,-.01),"R":HEART+Vector3(-.03,-.02,0),"b":Vector3(0,0,4),"h":Vector3(9,0,7),"eyes":1.,"m":.7}],[2.55,{"L":HEART+Vector3(-.03,0,-.01),"R":HEART+Vector3(-.03,-.02,0),"b":Vector3(0,0,-4),"h":Vector3(9,0,-7),"eyes":1.,"m":.7}]],{}],
	"listening":["Attentive","Tilts her head with a paw by one ear.",5.0,[[0.,{"R":Vector3(.33,.25,.10),"h":Vector3(0,-9,12),"eR":Vector3(-7,0,-6)}],[2.0,{"R":Vector3(.33,.25,.10),"h":Vector3(3,-12,14),"eR":Vector3(-9,0,-8),"eyes":.5}],[3.6,{"R":Vector3(.33,.25,.10),"h":Vector3(-4,-6,9),"eyes":-.4,"eL":Vector3(-7,0,-6)}]],{}],
	"gentle_sway":["Gentle sway","Sways as if to a slow song.",4.8,[[0.,{"s":Vector3(.02,-.004,0),"b":Vector3(0,4,-3),"h":Vector3(0,0,-5),"m":.4}],[2.4,{"s":Vector3(-.02,-.004,0),"b":Vector3(0,-4,3),"h":Vector3(0,0,5),"m":.4}]],{"osc":{"L":[Vector3.ZERO,1]}}],
	"weight_shift":["Relaxed weight shift","Leans on one leg, then the other.",6.6,[[0.,{"s":Vector3(.028,-.010,0),"fL":Vector3(.01,.008,.02),"h":Vector3(0,8,3)}],[2.4,{"s":Vector3(.028,-.010,0),"fL":Vector3(.01,.008,.02),"h":Vector3(3,-4,3)}],[3.3,{"s":Vector3(-.028,-.010,0),"fR":Vector3(.01,.008,.02),"h":Vector3(0,-8,-3)}],[5.7,{"s":Vector3(-.028,-.010,0),"fR":Vector3(.01,.008,.02),"h":Vector3(3,4,-3)}]],{}],
	"hands_behind":["Paws behind her back","Rocks with her paws tucked behind.",5.0,[[0.,{"L":BEHIND,"R":BEHIND,"b":Vector3(0,9,0),"h":Vector3(-3,-6,5),"m":.5}],[2.5,{"L":BEHIND,"R":BEHIND,"b":Vector3(0,-9,0),"h":Vector3(-3,6,-5),"m":.5}]],{}],
	"shoulder_roll":["Shoulder roll","Rolls both shoulders loose.",4.4,[[0.,{}],[.8,{"L":Vector3(.27,.09,.10),"R":Vector3(.27,.09,.10),"h":Vector3(5,0,0)}],[1.6,{"L":Vector3(.30,.12,-.05),"R":Vector3(.30,.12,-.05),"h":Vector3(-6,0,0),"eyes":1.}],[2.4,{"L":Vector3(.26,.02,-.08),"R":Vector3(.26,.02,-.08),"h":Vector3(-3,0,6),"eyes":1.}],[3.4,{"h":Vector3(0,0,-4),"m":.5}]],{}],
	"heel_rock":["Heel rocking","Rocks forward and back on her feet.",4.0,[[0.,{"L":HIP,"R":HIP,"b":Vector3(5,0,0),"s":Vector3(0,-.004,.018),"h":Vector3(-4,0,0)}],[2.0,{"L":HIP,"R":HIP,"b":Vector3(-4,0,0),"s":Vector3(0,-.004,-.016),"h":Vector3(5,0,0),"m":.5}]],{}],
	"wing_flutter":["Wing flutter","Her back piece flutters and settles.",4.8,[[0.,{}],[.6,{"h":Vector3(-5,0,0),"L":OUT+Vector3(-.03,-.05,0),"R":OUT+Vector3(-.03,-.05,0)}],[2.0,{"h":Vector3(-5,0,0),"L":OUT+Vector3(-.03,-.05,0),"R":OUT+Vector3(-.03,-.05,0),"m":.6}],[2.8,{}]],{"osc":{"w":[Vector3(9,0,5),16]}}],
	"crafting":["Knitting","Clicks her needles over a little scarf.",5.0,[[0.,{"L":HANDS2,"R":HANDS2,"h":Vector3(14,-4,0)}],[2.5,{"L":HANDS2,"R":HANDS2,"h":Vector3(14,5,3),"m":.4}]],{"prop":"yarn","hand":"2","osc":{"L":[Vector3(.008,.010,0),10],"R":[Vector3(.008,-.010,0),10]}}],
	"frosting":["Decorating a cake","Adds icing in small careful dots.",5.4,[[0.,{"L":HANDS2,"R":HANDS2+Vector3(0,.06,0),"h":Vector3(14,0,0)}],[1.8,{"L":HANDS2,"R":HANDS2+Vector3(-.03,.06,0),"h":Vector3(15,-6,4)}],[3.6,{"L":HANDS2,"R":HANDS2+Vector3(.03,.07,0),"h":Vector3(12,6,-4),"m":.6}]],{"prop":"cake","hand":"L","osc":{"R":[Vector3(0,.012,0),8]}}],
	"watering":["Watering plants","Tips a little can over the flowers.",5.6,[[0.,{"R":FWD,"L":HIP,"h":Vector3(9,8,0)}],[1.4,{"R":FWD+Vector3(0,.03,0),"L":HIP,"b":Vector3(6,0,0),"h":Vector3(13,10,0)}],[3.4,{"R":FWD+Vector3(-.05,.03,0),"L":HIP,"b":Vector3(6,0,0),"h":Vector3(13,-4,0),"m":.6}],[4.4,{"R":FWD,"L":HIP,"h":Vector3(0,0,6),"m":.6}]],{"prop":"watering_can","hand":"R","tilt":24.,"fx":["s","#9CC7DD","pour"]}],
	"folding":["Folding paper","Folds a paper bird, one crease at a time.",5.2,[[0.,{"L":HANDS2,"R":HANDS2,"h":Vector3(15,0,0)}],[1.3,{"L":HANDS2,"R":HANDS2+Vector3(-.04,.02,0),"h":Vector3(16,5,0)}],[2.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(15,0,4)}],[3.9,{"L":HANDS2+Vector3(-.04,.02,0),"R":HANDS2,"h":Vector3(16,-5,0),"m":.5}]],{"prop":"paper","hand":"2"}],
	"reading":["Reading","Follows the story from page to page.",6.4,[[0.,{"L":HANDS2,"R":HANDS2,"h":Vector3(15,-9,0)}],[2.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(16,9,0)}],[3.2,{"L":HANDS2,"R":HANDS2,"h":Vector3(17,-9,0),"m":.6}],[5.6,{"L":HANDS2,"R":HANDS2,"h":Vector3(18,9,3),"m":.6}]],{"prop":"book","hand":"2","tilt":-28.}],
	"hood_adjust":["Hood adjusting","Pats her hood neat on both sides.",4.8,[[0.,{}],[.9,{"L":Vector3(.32,.26,.10),"R":Vector3(.32,.26,.10),"h":Vector3(8,0,0),"eyes":.6}],[1.9,{"L":Vector3(.32,.26,.10),"R":Vector3(.32,.26,.10),"h":Vector3(6,0,8),"eyes":.6}],[2.9,{"L":Vector3(.32,.26,.10),"R":Vector3(.32,.26,.10),"h":Vector3(6,0,-8),"eyes":.6}],[3.8,{"m":.8}]],{"osc":{"L":[Vector3(.012,0,0),8],"R":[Vector3(.012,0,0),8]}}],
	"humming":["Humming a tune","Bobs along, notes drifting up.",4.8,[[0.,{"h":Vector3(0,0,8),"s":Vector3(.01,0,0),"eyes":1.,"m":.7}],[2.4,{"h":Vector3(0,0,-8),"s":Vector3(-.01,0,0),"eyes":1.,"m":.7}]],{"osc":{"s":[Vector3(0,-.008,0),8],"e":[Vector3(4,0,0),4]},"fx":["s","#B79BD9","rise"]}],
	"tiptoe_peek":["Peeking","Leans out to one side for a better look.",5.6,[[0.,{}],[1.1,{"s":Vector3(.03,-.012,0),"b":Vector3(5,0,-9),"h":Vector3(-4,16,-7),"R":CHEEK,"eyes":-.6}],[2.4,{"s":Vector3(.03,-.012,0),"b":Vector3(5,0,-9),"h":Vector3(-4,22,-7),"R":CHEEK,"eyes":-.6}],[3.3,{}],[4.4,{"h":Vector3(0,0,6),"m":.6}]],{}],
	"stretching":["Slow stretch","Reaches up, holds it and lets go.",6.0,[[0.,{}],[1.4,{"L":UP,"R":UP,"h":Vector3(-9,0,0),"eyes":1.}],[2.8,{"L":UP,"R":UP,"b":Vector3(0,0,5),"h":Vector3(-10,0,4),"eyes":1.}],[4.0,{"L":OUT,"R":OUT,"h":Vector3(3,0,0)}],[5.0,{"m":.6}]],{}],
}
# Laid over whatever she is doing. Paws only move while she stands idle.
const MOODS := {
	"happy":{"m":1.,"h":Vector3(-3,0,0),"e":Vector3(-4,0,-3),"osc":{"h":[Vector3(0,0,3),.45],"e":[Vector3(2,0,3),.9]}},
	"sad":{"m":-1.,"eyes":.4,"h":Vector3(13,0,4),"e":Vector3(16,0,18),"osc":{"h":[Vector3(1.5,0,0),.2]}},
	"excited":{"m":1.2,"eyes":-1.,"h":Vector3(-5,0,0),"e":Vector3(-8,0,-7),"L":HEART+Vector3(.03,0,0),"R":HEART+Vector3(.03,0,0),"osc":{"h":[Vector3(2,0,2),1.8],"e":[Vector3(3,0,6),3.6]}},
	"curious":{"eyes":-.6,"h":Vector3(0,7,10),"eL":Vector3(-7,0,-7),"eR":Vector3(9,0,10),"osc":{"h":[Vector3(0,5,0),.25]}},
	"shy":{"m":.3,"eyes":.3,"h":Vector3(9,15,4),"e":Vector3(8,0,9),"L":BELLY,"R":BELLY,"osc":{"h":[Vector3(0,3,0),.3]}},
	"sleepy":{"eyes":.68,"h":Vector3(10,0,6),"e":Vector3(13,0,14),"osc":{"h":[Vector3(5,0,0),.18]}},
	"grumpy":{"m":-1.,"eyes":.5,"h":Vector3(7,-13,0),"e":Vector3(12,0,5),"L":HIP,"R":HIP,"osc":{"e":[Vector3(3,0,0),.5]}},
	"calm":{"m":.4,"eyes":.5,"h":Vector3(3,0,0),"e":Vector3(6,0,6),"osc":{"h":[Vector3(1.5,0,1.5),.15]}},
}

# How she rests on furniture. Not in any menu: the furniture asks for them.
const SEATS := {
	"seat_sit":["Sitting","",6.0,[[0.,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"m":.4}],[3.,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"b":Vector3(2,0,2),"h":Vector3(-3,6,5),"m":.7}]],{}],
	"seat_kick":["Kicking her feet","",2.4,[[0.,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"h":Vector3(-4,0,6),"m":1.}],[1.2,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"h":Vector3(-4,0,-6),"m":1.}]],{"osc":{"fL":[Vector3(0,.05,.02),2],"fR":[Vector3(0,-.05,-.02),2]}}],
	"seat_sit_floor":["Sitting on the floor","",6.0,[[0.,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":HIP,"R":HIP}],[3.,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":HIP,"R":HIP,"h":Vector3(-5,-10,4),"m":.6}]],{}],
	"seat_tea":["Tea on the quilt","",4.4,[[0.,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":HANDS2,"R":HANDS2,"m":.7}],[1.0,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":MOUTH,"R":MOUTH,"h":Vector3(12,0,0),"eyes":1.}],[1.9,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":HANDS2,"R":HANDS2,"h":Vector3(-3,0,6),"eyes":.8,"m":1.}],[2.9,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":MOUTH,"R":MOUTH,"h":Vector3(12,0,0),"eyes":1.}],[3.8,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":HANDS2,"R":HANDS2,"h":Vector3(-4,8,-5),"e":Vector3(0,0,8),"m":1.}]],{"prop":"tea","hand":"2"}],
	"seat_chat":["Telling a story","",2.9,[[0.,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":HIP,"R":UP,"h":Vector3(-4,-8,6),"m":1.}],[.7,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":OUT,"R":OUT,"h":Vector3(3,8,-6),"e":Vector3(0,0,12),"m":.7}],[1.5,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":UP,"R":HIP,"h":Vector3(-5,6,-7),"m":1.}],[2.2,{"fL":Vector3(.04,.11,.15),"fR":Vector3(.04,.11,.15),"L":CHEEK,"R":CHEEK,"h":Vector3(5,0,5),"eyes":1.,"e":Vector3(0,0,14),"m":1.}]],{}],
	"seat_lie":["Napping","",5.0,[[0.,{"eyes":1.,"L":BELLY,"R":BELLY,"h":Vector3(6,0,5),"e":Vector3(0,0,10)}],[2.5,{"eyes":1.,"L":BELLY,"R":BELLY,"h":Vector3(8,0,7),"e":Vector3(0,0,14),"m":.4}]],{}],
	"seat_bounce":["Bouncing","",.9,[[0.,{"s":Vector3(0,-.035,0),"L":HIP,"R":HIP}],[.45,{"air":.20,"L":UP,"R":UP,"h":Vector3(-8,0,0),"e":Vector3(0,0,16),"m":1.}]],{}],
	"seat_bath":["Bubble bath","",4.0,[[0.,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"L":FWD,"R":OUT,"m":.8}],[1.3,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"L":CHEEK,"R":FWD,"eyes":1.,"h":Vector3(4,0,6),"m":1.}],[2.6,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"L":OUT,"R":CHEEK,"h":Vector3(-4,0,-6),"m":1.}]],{"fx":["b","#EAF6FF","rise"]}],
	"seat_bath_balls":["In the ball pit","",2.6,[[0.,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"L":UP,"R":OUT,"h":Vector3(-5,0,8),"m":1.}],[1.3,{"fL":Vector3(.01,.12,.15),"fR":Vector3(.01,.12,.15),"L":OUT,"R":UP,"h":Vector3(-5,0,-8),"m":1.}]],{"osc":{"e":[Vector3(0,0,8),2]}}],
	"seat_shower":["Showering","",4.2,[[0.,{"L":CHEEK,"R":BELLY,"h":Vector3(-7,0,7),"eyes":1.,"m":.9,"b":Vector3(0,-8,3)}],[1.,{"L":UP,"R":CHEEK,"h":Vector3(4,8,-6),"eyes":1.,"m":1.,"b":Vector3(0,8,-3)}],[2.1,{"L":CHEEK,"R":UP,"h":Vector3(-10,0,0),"eyes":1.,"m":1.,"b":Vector3(0,8,3)}],[3.2,{"L":BELLY,"R":CHEEK,"h":Vector3(5,-8,6),"eyes":1.,"m":.8,"b":Vector3(0,-8,-3)}]],{"osc":{"L":[Vector3(.015,.02,0),9],"R":[Vector3(.015,-.02,0),9],"s":[Vector3(.008,0,0),4]},"fx":["b","#F4FBFF","rise"]}],
	"seat_climb":["Climbing","",.62,[[0.,{"fL":Vector3(0,.09,.08),"L":UP,"R":FWD,"h":Vector3(-8,0,5)}],[.31,{"fR":Vector3(0,.09,.08),"L":FWD,"R":UP,"h":Vector3(-8,0,-5)}]],{}],
	"seat_boing":["Big bounce","",1.05,[[0.,{"s":Vector3(0,-.05,0),"L":HIP,"R":HIP,"h":Vector3(5,0,0)}],[.52,{"air":.55,"L":UP,"R":UP,"fL":Vector3(.07,.04,.02),"fR":Vector3(.07,.04,.02),"h":Vector3(-10,0,0),"e":Vector3(0,0,24),"m":1.2}]],{}],
	"seat_ride":["Riding","",1.5,[[0.,{"fL":Vector3(.05,.08,.06),"fR":Vector3(.05,.08,.06),"L":FWD,"R":FWD,"h":Vector3(-5,0,4),"m":1.}],[.75,{"fL":Vector3(.05,.10,.03),"fR":Vector3(.05,.10,.03),"L":FWD,"R":UP,"h":Vector3(5,0,-4),"e":Vector3(0,0,12),"m":1.}]],{}],
	"seat_hammock":["Swaying","",5.0,[[0.,{"eyes":.8,"L":CHEEK,"R":CHEEK,"h":Vector3(6,0,5),"m":.8}],[2.5,{"eyes":1.,"L":CHEEK,"R":CHEEK,"h":Vector3(9,0,-5),"e":Vector3(0,0,12),"m":.8}]],{}],
	"seat_work":["Busy paws","",2.2,[[0.,{"L":FWD,"R":FWD,"h":Vector3(9,6,4),"m":.8,"b":Vector3(5,0,2)}],[1.1,{"L":FWD+Vector3(.02,.03,0),"R":FWD+Vector3(.02,-.02,0),"h":Vector3(9,-6,-4),"m":1.,"b":Vector3(5,0,-2)}]],{"osc":{"e":[Vector3(2,0,5),2]}}],
	"seat_swing":["Swinging","",3.3,[[0.,{"fL":Vector3(.01,.09,.10),"fR":Vector3(.01,.09,.10),"m":.8}],[1.65,{"fL":Vector3(.01,.16,.17),"fR":Vector3(.01,.16,.17),"h":Vector3(-7,0,0),"e":Vector3(6,0,8),"m":1.}]],{}]
}

const BIG := {"h":1.3,"s":1.25,"air":1.55}

var nodes:Dictionary={}
var rest:Dictionary={}

static func row(clip:String)->Array:return EMOTES[clip] if EMOTES.has(clip) else IDLES.get(clip.trim_prefix("idle_"),SEATS.get(clip.trim_prefix("idle_"),Poses.ROWS.get(clip.trim_prefix("idle_"),[]))) if clip.begins_with("idle_") else []

func setup(body:Node3D)->void:
	nodes["Body"]=body
	for label in ["Head","Back","Hat"]:nodes[label]=body.find_child(label,true,false)
	for s in ["L","R"]:
		for label in ["Arm_","Forearm_","Grip_","Ear_","Eye_","Leg_","Shin_","Foot_"]:nodes[label+s]=body.find_child(label+s,true,false)
	nodes["Smile"]=nodes.Head.get_node(FACE)
	for label in nodes:rest[label]=nodes[label].transform

static func pose(clip:String,time:float)->Dictionary:
	var move:=row(clip)
	var length:float=move[2]
	var loops:=clip.begins_with("idle_")
	time=fposmod(time,length) if loops else clampf(time,0.,length)
	var keys:Array=move[3]
	var a:=[0.,{}]
	var b:=[length,keys[0][1] if loops else {}]
	for key in keys:
		if key[0]<=time:a=key
		elif key[0]<b[0]:b=key
	if not loops and b[0]==length and a[1].has("b"):
		# A finished full turn settles forward instead of unwinding.
		a=[a[0],a[1].duplicate()]
		a[1].b.y=wrapf(a[1].b.y,-180.,180.)
	var spin:bool=absf(a[1].get("b",Vector3.ZERO).y-b[1].get("b",Vector3.ZERO).y)>60.
	var out:=blend(a[1],b[1],smoothstep(a[0],b[0],time) if loops or spin else spring(a[0],b[0],time))
	if not loops:
		# Authored gently; played big enough to read from across the room.
		for field in BIG:
			if out.has(field):out[field]*=BIG[field]
		if out.has("b"):out.b*=Vector3(1.35,1.,1.45)
	out["air"]=maxf(0.,out.get("air",0.))
	for foot in ["fL","fR"]:
		if out.has(foot):out[foot].y=maxf(0.,out[foot].y)
	var fade:=1. if loops else smoothstep(0.,.25,time)*smoothstep(0.,.3,length-time)
	var osc:Dictionary=move[4].get("osc",{})
	for field in osc:
		if field in ["L","R"] and not out.has(field):continue
		out[field]=out.get(field,Vector3.ZERO)+osc[field][0]*sin(TAU*osc[field][1]*time/length)*fade
		if field in ["fL","fR"]:out[field].y=maxf(0.,out[field].y)
	return out

## A tiny wind-up, a quick move, a little past the mark and back: never a slide.
static func spring(from:float,to:float,time:float)->float:
	var x:=clampf((time-from)/minf(to-from,.8),0.,1.)
	return smoothstep(0.,1.,x)+pow(sin(PI*x),2.)*(x-.35)*.95

# A paw named in only one of the two poses fades between its target and rest.
static func blend(a:Dictionary,b:Dictionary,k:float)->Dictionary:
	var out:={}
	for from in [a,b]:
		for field in from:
			if out.has(field) or field=="osc":continue
			if field in ["L","R","wL","wR"]:
				if a.has(field) and b.has(field):out[field]=a[field].lerp(b[field],k) if a[field] is Vector3 else lerpf(a[field],b[field],k)
				else:out[field]=from[field]
				if field in ["L","R"]:out["w"+field]=lerpf(a.get("w"+field,1.) if a.has(field) else 0.,b.get("w"+field,1.) if b.has(field) else 0.,clampf(k,0.,1.))
				continue
			var zero:Variant=Vector3.ZERO if from[field] is Vector3 else 0.
			out[field]=lerp(a.get(field,zero),b.get(field,zero),k)
	return out

func solve(p:Dictionary)->void:
	for label in nodes:nodes[label].transform=rest[label]
	var b:Vector3=p.get("b",Vector3.ZERO)
	var body:Transform3D=rest.Body
	body.basis=Basis.from_euler(b*PI/180.)
	body.origin+=p.get("s",Vector3.ZERO)+Vector3.UP*p.get("air",0.)
	nodes.Body.transform=body
	nodes.Back.basis=rest.Back.basis*Basis.from_euler(p.get("w",Vector3.ZERO)*PI/180.)
	var turn:=Basis(Vector3.UP,deg_to_rad(b.y))
	for s in ["L","R"]:
		var foot:Vector3=rest["Body"].origin+rest["Leg_"+s].origin+rest["Shin_"+s].origin+rest["Foot_"+s].origin
		var move:Vector3=p.get("f"+s,Vector3.ZERO)
		if s=="L":move.x*=-1.
		foot=turn*(foot+move)+Vector3.UP*p.get("air",0.)
		var hip:Vector3=body.affine_inverse()*foot-rest["Leg_"+s].origin
		var q:=_reach(rest["Shin_"+s].origin,rest["Foot_"+s].origin,hip,Vector3.BACK)
		nodes["Leg_"+s].quaternion=q[0]
		nodes["Shin_"+s].quaternion=q[1]
		nodes["Foot_"+s].quaternion=(body.basis.get_rotation_quaternion()*q[0]*q[1]).inverse()*turn.get_rotation_quaternion()*Quaternion(Vector3.RIGHT,move.y*4.)

## Mixing two poses can swing a foot through the floor on the way.
func keep_off_floor(sole:float)->void:
	var low:=INF
	for s in ["L","R"]:low=minf(low,(nodes.Body.transform*nodes["Leg_"+s].transform*nodes["Shin_"+s].transform*nodes["Foot_"+s].transform).origin.y)
	nodes.Body.position.y+=maxf(0.,sole-low)

## Tips and shifts the hips on top of any clip while both feet stay where they are.
func sway_body(degrees:Vector3,shift:Vector3)->void:
	var body:Transform3D=nodes.Body.transform
	var feet:={}
	for s in ["L","R"]:feet[s]=body*nodes["Leg_"+s].transform*nodes["Shin_"+s].transform*nodes["Foot_"+s].transform
	body.basis=body.basis*Basis.from_euler(degrees*PI/180.)
	body.origin+=shift
	nodes.Body.transform=body
	for s in ["L","R"]:
		var hip:Vector3=body.affine_inverse()*feet[s].origin-rest["Leg_"+s].origin
		var q:=_reach(rest["Shin_"+s].origin,rest["Foot_"+s].origin,hip,Vector3.BACK)
		nodes["Leg_"+s].quaternion=q[0]
		nodes["Shin_"+s].quaternion=q[1]
		nodes["Foot_"+s].quaternion=(body.basis.get_rotation_quaternion()*q[0]*q[1]).inverse()*feet[s].basis.get_rotation_quaternion()

## Adds head, ears, eyes and mouth on top of the pose the nodes already hold.
func face(p:Dictionary)->void:
	turn("Head",p.get("h",Vector3.ZERO))
	for s in ["L","R"]:
		var ear:Vector3=p.get("e",Vector3.ZERO)+p.get("e"+s,Vector3.ZERO)
		if s=="R":ear.z*=-1.
		turn("Ear_"+s,ear*Vector3(-1,1,1))
		var shut:float=maxf(p.get("eyes",0.),p.get("k"+s,0.))
		nodes["Eye_"+s].scale.y*=1.-.91*shut if shut>=0. else 1.-.16*shut
	nodes.Smile.transform=rest.Smile
	var m:float=p.get("m",0.)
	if m!=0.:
		var mesh:MeshInstance3D=nodes.Smile
		var middle:=mesh.get_aabb().get_center()
		var grow:=Vector3(1.+.25*absf(m),1.+(.9 if m>0. else .3)*absf(m),1.)
		var shape:=Basis(Vector3.BACK,PI if m<-.5 else 0.)*Basis.from_scale(grow)
		mesh.transform=mesh.transform*Transform3D(shape,middle-shape*middle)

func turn(label:String,degrees:Vector3)->void:
	nodes[label].quaternion*=Quaternion.from_euler(degrees*PI/180.)

## Moves one paw toward a spot, blending from the arm's current pose.
func aim_paw(s:String,target:Vector3,weight:float)->void:
	if weight<=0.:return
	if s=="L":target.x*=-1.
	var out:=-1. if s=="L" else 1.
	var arm:Node3D=nodes["Arm_"+s]
	var fore:Node3D=nodes["Forearm_"+s]
	var q:=_reach(rest["Forearm_"+s].origin,rest["Grip_"+s].origin,target-rest["Arm_"+s].origin,Vector3(out*.6,-.8,-.35))
	arm.quaternion=arm.quaternion.slerp(q[0],weight)
	fore.quaternion=fore.quaternion.slerp(q[1],weight)

# Two-bone reach: turns for the upper and lower limb so its end meets the target.
static func _reach(upper:Vector3,lower:Vector3,to:Vector3,pole:Vector3)->Array[Quaternion]:
	var a:=upper.length()
	var b:=lower.length()
	var d:=clampf(to.length(),absf(a-b)+.002,a+b-.0002)
	var dir:=to.normalized()
	var side:=(pole-dir*pole.dot(dir)).normalized()
	var along:=clampf((a*a+d*d-b*b)/(2.*a*d),-1.,1.)
	var joint:=dir*a*along+side*a*sqrt(1.-along*along)
	var first:=Quaternion(upper.normalized(),joint.normalized())
	return [first,Quaternion(lower.normalized(),(first.inverse()*(dir*d-joint)).normalized())]

func paw(s:String)->Vector3:
	return nodes["Arm_"+s].transform*(nodes["Forearm_"+s].transform*nodes["Grip_"+s].position)

## Things stay upright in the paw however the arm turns.
func held(s:String,spot:Array)->Transform3D:
	var tilt:Vector3=spot[1]*PI/180.
	if s=="L":tilt.z*=-1.
	return Transform3D(Basis.from_euler(tilt),paw(s)+spot[0])

func place(prop:Node3D,options:Dictionary,time:float,length:float,loops:bool)->void:
	var hand:String=options.hand
	var at:Vector3
	if hand=="2":at=(paw("L")+paw("R"))*.5+Vector3(0,.02,.02)
	elif hand=="B":at=Vector3(0,.045,.215)
	else:at=held(hand,Props.PLACE.get(options.prop,[Vector3(0,.02,.03),Vector3.ZERO])).origin
	fly(prop,at,options,time,length,loops)

func fly(prop:Node3D,at:Vector3,options:Dictionary,time:float,length:float,loops:bool)->void:
	var turn:=Vector3(options.get("tilt",0.),0,options.get("lean",0.))
	for span in options.get("toss",[]):
		var k:=inverse_lerp(span[0],span[1],time)
		if k>0. and k<1.:at.y+=1.0*k*(1.-k)
	if options.has("fly") and time>options.fly:
		var k:float=time-options.fly
		at+=Vector3(k*.25,.12*k+.05*sin(k*5.),k*.9)
	prop.transform=Transform3D(Basis.from_euler(turn*PI/180.),at)
	# Grows out of nothing and tucks away again instead of popping.
	var size:=1. if loops else smoothstep(options.get("show",.15),options.get("show",.15)+.2,time)*(1.-smoothstep(length-.3,length-.08,time))
	prop.visible=size>.01
	prop.scale=Vector3.ONE*maxf(size,.01)

func spark(node:Node3D,i:int,style:String,time:float,length:float,loops:bool)->void:
	var side:=(i-3)/3.
	var wave:=sin(i*2.4)
	var start:float=length*{"rise":.2,"pop":.25,"away":.45,"late":.42,"fall":.02,"pour":0.}[style]
	var life:=1.1
	var k:float=(time-start-(0. if style in ["pop","late"] else i*.24))/life
	if loops:k=fposmod(time/length*3.+i/7.,1.)
	var at:=Vector3.ZERO
	match style:
		"rise":at=Vector3(side*.30,.72+k*.55,.30+wave*.05)
		"pop","late":at=Vector3(side*(.25+k*.35),.75+k*.75-k*k*.55+absf(wave)*.12,.34+wave*.06)
		"away":at=Vector3(.16+k*.22+wave*.03,.55+k*.35,.34+k*.45)
		"fall":at=Vector3(side*.36+.03*sin(k*6.+i),1.35-k*.85,.36+wave*.05)
		"pour":at=Vector3(.15+wave*.025,.42-k*.38,.42+k*.05)
	node.position=at
	node.scale=Vector3.ONE*maxf(.01,sin(PI*clampf(k,0.,1.)))
