extends RefCounted
## The photo studio's sets, looks, frames and stickers.
# id: [name, sky top, sky low, floor, rug, [[piece, x, z, size, turn, height]...], what drifts by]
# x and z are in Melody heights: she stands at 0,0 and the camera looks from +z.
const SETS := {
	"cherry":["Cherry blossom hill","#8FD0F2","#FFE6EE","#CDE9B5","#FFD3DF",[["spot_fair_blossom",-1.05,-1.0,2.1,20],["spot_fair_blossom",1.35,-1.5,1.8,-30],["spot_meadow_picnic",.95,-.15,.9,-20],["thing_blossoms",-.95,.1,.5,0],["thing_cloud",.3,-3.2,1.3,0,2.2],["thing_lantern",-.5,-.9,.3,0,1.5]],["star","#FFC2D2"]],
	"carousel":["Carousel park","#7FC8F0","#FFE3EC","#F7D9E4","#FFF2C9",[["spot_park_carousel",0,-1.9,2.5,0],["spot_park_wheel",-1.9,-2.3,2.3,20],["spot_park_balloons",1.35,-.8,1.4,0],["spot_fair_icecream",-.95,-.15,.6,15],["thing_bunting",0,-1.0,2.6,0,1.9]],["confetti",""]],
	"moon":["On the moon","#201E4F","#7F6BC4","#C9BEEA","#EDE6FF",[["dream_moonlet",-1.15,-1.1,1.5,15,.5],["nook_starforge_rocket",1.2,-.9,1.7,-15],["dream_crater",-.8,.25,.55,0],["dream_planet_0",.9,-2.6,1.0,0,2.0],["dream_planet_1",-1.9,-2.7,.9,0,2.3],["dream_star",.15,-2.2,.5,0,2.0]],["star","#FFF3B8"]],
	"undersea":["Mermaid cove","#2F8FC4","#A9E8EE","#F6E3BC","#BFEAF0",[["nook_undersea_clam",0,-.95,1.9,0],["dream_coral",-1.2,-.5,.9,20],["dream_weed",1.25,-.6,1.2,0],["dream_jelly_0",-1.0,-1.3,.7,0,1.5],["dream_jelly_1",1.15,-1.5,.6,0,1.9],["dream_whale",.1,-2.9,1.5,-20,2.0],["pet_turtle",.8,.15,.4,-30]],["ball","#D8F6FF"]],
	"candy":["Candy kingdom","#FFC4DC","#FFF1D8","#FFD9E6","#FFFFFF",[["nook_gingerhearth_pudding",-1.15,-.9,1.3,15],["dream_donut",1.2,-1.1,1.3,-20,.1],["dream_macpad_0",.85,-.05,.5,0],["dream_macpad_1",.87,-.05,.42,40,.16],["dream_macpad_2",.85,-.05,.35,10,.30],["dream_straw",-.72,-.4,1.1,0],["thing_cloud",0,-2.8,1.8,0,2.0],["dream_marsh",-.75,.2,.4,20]],["heart","#FF9FBD"]],
	"library":["Book nook","#7B5B8E","#F3D6C0","#C99A78","#F5C6CF",[["spot_library_stack",-1.05,-.5,1.5,15],["spot_fair_books",1.05,-.6,1.1,-20],["spot_library_owl",-.55,-1.4,1.2,0],["spot_library_globe",1.5,-1.5,1.3,0],["dream_lantern",.8,.2,.5,0],["thing_bunting",0,-1.6,2.6,0,2.0]],["star","#FFE08A"]],
	"winter":["Snow day","#8FBDE6","#F2F8FF","#F4F8FF","#DCEBFA",[["spot_snow_snowman",-1.0,-.5,1.3,20],["spot_fair_cosy",1.2,-1.1,1.9,0],["spot_snow_kettle",.9,.0,.6,-25],["dream_mint",-1.9,-1.9,1.7,0],["dream_mint",2.1,-2.3,1.5,0],["dream_flake",-.2,-2.2,.7,0,2.0]],["star","#FFFFFF"]],
	"birthday":["Birthday party","#FFB9D0","#FFF3DC","#FFE2C4","#FFFFFF",[["spot_toyshop_jack",-1.1,-.6,1.1,20],["spot_post_parcels",1.05,-.5,1.0,-20],["thing_bunting",0,-1.1,2.8,0,1.85],["spot_park_balloons",-1.7,-1.6,1.7,0],["spot_park_balloons",1.8,-1.7,1.6,40],["thing_melon",.75,.3,.4,0]],["confetti",""]],
	"cafe":["Teacup cafe","#F6B5C4","#FFF0E0","#F0CDB4","#FFF8EC",[["spot_cafe_table",1.0,-.55,1.5,-15],["spot_cafe_machine",-1.05,-.55,1.1,20],["spot_cafe_dome",-.45,-1.35,1.0,0],["spot_station_booth",.2,-2.2,2.0,0],["spot_cafe_cup",-.85,.25,.42,20]],["heart","#FF9FBD"]],
	"rainbow":["Rainbow's end","#6FC3F0","#FFF2F6","#C7EBC0","#FFFFFF",[["thing_rainbow",0,-1.9,3.4,0],["nook_sleepygarden_nimbus",-1.1,-.5,1.0,20],["dream_bush",1.15,-.5,1.0,-10],["thing_pinwheel",.75,.1,.5,0],["thing_cloud",-1.6,-2.9,1.2,0,2.1],["thing_chick",-.6,.35,.25,30]],["star","#FFD45E"]],
	"beach":["Seaside","#58BCE8","#FFF0CF","#F8E2AE","#BFEAF0",[["spot_beach_hammock",0,-1.5,2.5,0],["spot_beach_castle",-1.05,-.2,.85,20],["spot_beach_duck",1.1,-.2,.8,-25],["spot_fair_splash",1.9,-1.7,1.4,0],["dream_parasol",-1.7,-1.4,1.6,0],["thing_cloud",.9,-3.3,1.2,0,2.3]],["ball","#E8FAFF"]],
	"harvest":["Pumpkin patch","#F2A56B","#FFEBC4","#DDB77E","#FBE3B6",[["spot_fair_harvest",-1.1,-.45,1.1,20],["spot_farm_tractor",1.2,-1.0,1.4,-25],["spot_farm_crow",-.55,-1.5,1.6,10],["dream_haybale",1.0,.05,.55,20],["thing_leaves",-.6,.3,.45,0],["dream_pumpkin",1.9,-1.9,1.3,0,.7]],["star","#F2A45E"]],
	"spooky":["Friendly fright","#2B2150","#9A78C9","#8A76AE","#C9B4F0",[["spot_fair_boo",-1.05,-.5,1.4,15],["dream_shynight",1.1,-.7,1.2,-15,.1],["nook_hollow_toads",.9,.2,.6,0],["dream_moonlet",.4,-2.7,1.2,0,1.8],["dream_bigtree",-1.9,-1.9,2.1,0],["spot_fair_mushroom",1.9,-1.8,1.2,0]],["star","#D9B8FF"]],
	"stage":["Concert stage","#40285E","#F58FB4","#8C5A9E","#FFD6E6",[["dream_gramophone",-1.1,-.6,1.2,25],["dream_quaver",1.15,-1.0,1.2,-10,.2],["spot_festival_drum",.95,-.1,.8,-25],["spot_toyshop_chimes",-.95,.15,.7,20],["thing_bunting",0,-1.4,3.0,0,2.0],["dream_keypad_0",-.4,-1.7,1.0,10],["dream_keypad_1",.5,-1.8,1.0,-10]],["star","#FFD45E"]],
	"garden":["Flower garden","#86CDEE","#FFF6DC","#BFE3A8","#FFE9F0",[["spot_flowers_cart",-1.2,-.9,1.6,20],["spot_flowers_tulip",1.1,-.5,1.1,-20],["thing_blossoms",-.75,.25,.55,0],["thing_blossoms",.8,.3,.5,90],["nook_sleepygarden_sunny",.3,-1.7,1.7,0],["dream_bush",2.0,-1.8,1.4,0]],["star","#FF9FBB"]],
	"zen":["Bamboo garden","#A9D8C4","#FFF3DE","#D5DDB4","#F7EFD6",[["spot_bamboo_gong",0,-1.5,1.9,0],["spot_bamboo_panda",-1.0,-.4,.95,25],["spot_bamboo_tipper",1.1,-.5,1.0,-15],["spot_bamboo_mat",.95,.3,.6,-10],["thing_lantern",-1.0,-1.5,.4,0,1.7],["thing_lantern",1.1,-1.5,.4,0,1.8]],["star","#B9E2A0"]],
	"sky":["Above the clouds","#66B7F0","#FFE9F2","#FFFFFF","#EAF6FF",[["nook_cloudcastle_sheep",-1.05,-.4,.9,15],["nook_cloudcastle_slide",1.25,-1.0,1.8,-20],["thing_cloud",-.2,-1.9,1.9,0,.2],["dream_fishcloud",-.9,-2.0,.9,0,1.9],["thing_cloud",.85,.15,.6,0]],["ball","#FFFFFF"]],
	"bakery":["Warm bakery","#F4B98A","#FFF1DA","#E3B98C","#FFF6E6",[["spot_bakery_oven",-1.15,-.8,1.5,20],["spot_bakery_sack",1.0,-.3,.8,-20],["spot_bakery_pin",.9,-1.2,1.4,-10],["dream_pancake",-.8,.2,.5,0],["thing_bunting",0,-1.3,2.6,0,1.95]],["ball","#FFF3E0"]],
	"train":["Toy station","#7EC6E6","#FFEFD6","#D9CBE8","#FFD9E0",[["spot_station_engine",1.1,-.9,1.6,-30],["spot_station_trolley",-1.0,-.35,1.0,20],["spot_station_bell",-.5,-1.4,1.5,0],["spot_fair_train",.9,.25,.5,-20],["spot_station_booth",-1.8,-1.8,1.8,15]],["ball","#FFFFFF"]],
	"lake":["Swan lake","#9CCBEF","#F6E6FA","#A9DCE0","#D6F0F0",[["spot_lake_swan",-1.1,-.5,1.1,20],["spot_lake_choir",1.1,-.4,1.1,-10],["nook_raindrop_lily",.4,-1.5,1.3,0],["dream_vine",-1.7,-1.5,1.6,0],["dream_vine",1.8,-1.6,1.7,0],["thing_cloud",0,-3.0,1.3,0,2.2]],["ball","#E8FAFF"]],
	"dolls":["Dollhouse parlor","#F5A7C0","#FFEAF0","#F3C7D2","#FFFFFF",[["nook_dollhouse_teddy",-1.05,-.5,1.2,20],["spot_boutique_mirror",1.1,-.8,1.6,-15],["spot_boutique_form",.3,-1.6,1.5,0],["spot_boutique_pouf",.9,.15,.5,0],["nook_dollhouse_key",-1.6,-1.6,1.3,0],["spot_boutique_scent",-.75,.3,.4,0]],["heart","#FF8FAB"]],
	"magicwood":["Mushroom wood","#4F8F8B","#D9F0C8","#9CC987","#E7F5CF",[["nook_sleepygarden_ding",0,-1.5,1.7,0],["nook_sleepygarden_crumb",-1.1,-.5,1.0,15],["spot_forest_cap",1.1,-.4,.9,0],["nook_hollow_toads",-.75,.3,.5,0],["dream_bigtree",1.9,-1.9,2.3,0],["spot_forest_door",-1.9,-1.8,2.1,20],["dream_firefly",.75,-.7,.3,0,1.4]],["star","#FFF0A0"]],
	"pirate":["Little voyage","#55A9D8","#FFE8C8","#8FD0E0","#F2D7A6",[["spot_lighthouse_boat",1.05,-.6,1.3,-20],["spot_lighthouse_helm",-1.0,-.45,1.2,20],["nook_popup_boat",.1,-2.0,1.5,15],["nook_letterattic_trunk",-.85,.25,.6,25],["spot_lighthouse_scope",1.6,-1.6,1.5,-30]],["ball","#E8FAFF"]],
	"picnic":["Meadow picnic","#7CC9F2","#FFF8DC","#B9E09C","#FFC4D0",[["spot_meadow_picnic",-1.0,-.1,1.1,15],["spot_meadow_sheep",1.1,-.5,1.0,-25],["spot_meadow_kite",.5,-1.6,1.6,0,.3],["spot_meadow_puff",-1.4,-1.3,1.2,0],["dream_hedgesheep",1.9,-1.9,1.2,-20]],["star","#FFFFFF"]],
	"musicbox":["Music box","#C7A9EC","#FFE9F3","#F2D4E6","#FFF6E0",[["nook_musicbox_dancer",1.05,-.6,1.2,-10],["nook_musicbox_comb",-1.05,-.5,1.1,20],["dream_quaver",-.5,-1.7,1.1,0,.9],["dream_gramophone",.5,-1.7,1.4,0],["dream_keypad_0",.85,.3,.5,-15]],["heart","#C5A6F2"]],
	"fireflies":["Firefly night","#1E2C55","#5E7FA8","#5F8E74","#9FC79A",[["nook_sleepygarden_glimmy",-1.05,-.6,1.6,10],["dream_lantern",1.0,-.3,.8,0],["dream_firefly",-.5,-.8,.3,20,1.4],["dream_firefly",.75,-1.0,.35,-20,1.6],["dream_bigtree",1.8,-1.9,2.3,0],["dream_moonlet",-.3,-2.8,.9,0,2.1]],["star","#FFF6A0"]],
	"toyshop":["Toy shop","#8ECDF2","#FFF0D0","#FBD9A0","#FFFFFF",[["spot_toyshop_horse",-1.1,-.5,1.2,25],["spot_fair_toys",1.1,-.6,1.4,-15],["nook_buttonbox_spools",.5,-1.6,1.7,0],["spot_toyshop_jack",-.5,-1.6,1.4,0],["nook_buttonbox_bounce",.9,.3,.55,0]],["confetti",""]],
	"wedding":["Garden wedding","#F8C7D8","#FFFDF8","#E5F0D6","#FFFFFF",[["dream_gate",0,-1.3,2.5,0],["spot_fair_flower",-1.15,-.5,1.0,15],["spot_fair_flower",1.15,-.5,1.0,-15],["spot_cafe_dome",1.6,-1.4,1.2,0],["thing_blossoms",-.75,.3,.45,0],["thing_blossoms",.75,.3,.45,60]],["heart","#FFC2D2"]],
	"lab":["Potion lab","#4B3B78","#CDB4F0","#A991CC","#E6DAFB",[["nook_hollow_acorn",-1.1,-.6,1.4,15],["spot_aquarium_bubbler",1.05,-.5,1.1,-15],["spot_farm_jam",.85,.25,.55,0],["spot_library_stack",.4,-1.6,1.5,0],["spot_boutique_scent",-.8,.3,.5,0]],["ball","#C9F0D8"]],
	"hotspring":["Hot spring","#F3B6A0","#FFF2E2","#D9C7B8","#F7E6D8",[["spot_spring_bath",0,-1.3,2.1,0],["spot_spring_bucket",-1.1,-.4,1.2,10],["spot_spring_milk",1.15,-.5,1.4,-15],["spot_spring_paw",.85,.3,.5,0],["spot_fair_blossom",-1.9,-1.9,1.9,0]],["ball","#FFFFFF"]],
	"aquarium":["Aquarium tunnel","#1F5FA8","#7FD0EA","#8FC6DC","#CDEEF6",[["spot_aquarium_jelly",-1.05,-.6,1.5,0],["spot_aquarium_seal",1.0,-.4,1.1,-20],["spot_aquarium_sub",.3,-1.7,1.4,20,.3],["dream_fishcloud",-.6,-2.0,.7,0,1.7],["dream_coral",1.8,-1.6,1.2,0],["dream_bubble",-.75,.2,.3,0,.5]],["ball","#D8F6FF"]],
	"sunflowers":["Sunflower lane","#63BDF0","#FFF3C0","#CFE08F","#FFE89A",[["nook_sleepygarden_sunny",-1.1,-.6,1.6,10],["nook_sleepygarden_sunny",1.1,-.7,1.7,-10],["nook_sleepygarden_sunny",-.35,-1.7,1.9,0],["nook_sleepygarden_sunny",1.0,-2.1,2.0,0],["dream_hat",.8,.25,.4,0],["thing_chick",-.7,.3,.28,20]],["star","#FFE08A"]],
	"lanterns":["Lantern festival","#2C2A5E","#F3A07E","#A8705E","#F9D9A8",[["spot_fair_lantern",-1.1,-.6,1.5,15],["spot_festival_candy",1.15,-.8,1.7,-15],["spot_festival_fish",.9,.2,.6,0],["thing_lantern",-.4,-1.2,.4,0,1.7],["thing_lantern",.5,-1.5,.45,0,1.9],["spot_fair_star",-1.8,-1.8,1.9,0]],["star","#FFCF7A"]],
	"frogs":["Frog pond choir","#8ED0C4","#F0F8D0","#A8D88C","#CDEBDA",[["nook_sleepygarden_bloop",-1.05,-.5,1.1,15],["nook_raindrop_choir",1.1,-.4,1.1,-15],["dream_teacup",.1,-1.6,1.4,20],["nook_sleepygarden_tuggle",1.8,-1.7,1.3,-20],["spot_lake_pad",-.8,.3,.5,0]],["ball","#E8FFF0"]],
	"dragon":["Storybook page","#A8B4F0","#FFF4D8","#FFF8E8","#FFD9A8",[["nook_popup_dragon",1.0,-.95,1.3,-50],["nook_popup_boat",-1.1,-.6,1.2,20],["dream_papertree",-.4,-1.6,1.8,0],["dream_papertree",1.9,-1.9,1.9,0],["dream_paperplane",.5,-1.8,.6,-20,1.9],["nook_craneroom_crane",-.85,.25,.4,30]],["star","#FFD45E"]],
	"train_night":["Night train","#191B45","#6A5CB0","#4E4A86","#B7A8EC",[["nook_nighttrain_bunk",-1.1,-.8,1.7,15],["nook_nighttrain_whistle",1.05,-.5,1.3,-10],["dream_shynight",.5,-2.4,1.2,0,1.4],["nook_moonroom_mobile",.2,-1.5,1.9,0],["dream_pillow",.85,.25,.5,15]],["star","#FFF3B8"]],
	"honey":["Honey hall","#FFC65C","#FFF6D0","#F7C95E","#FFF0B0",[["nook_honeyhall_fountain",-1.1,-.6,1.5,0],["nook_honeyhall_carousel",1.1,-.7,1.1,-20,.9],["nook_honeyhall_carousel",-.3,-1.9,.8,30,1.8],["dream_syrup",1.05,-.3,.9,-10],["dream_pancake",.8,.35,.45,0]],["star","#FFB84A"]],
	"christmas":["Cozy holiday","#7A3550","#FFD9C0","#B5705E","#FFF2E2",[["spot_fair_cosy",1.1,-.8,2.0,0],["spot_post_parcels",-1.0,-.35,.95,20],["nook_gingerhearth_drums",.95,.25,.6,-10],["spot_fair_toys",-1.2,-1.5,1.4,15],["thing_bunting",-.2,-1.5,2.6,0,2.0]],["star","#FFE9A8"]],
	"hearts":["Valentine dream","#FF9DB8","#FFEAF0","#FFC9D8","#FFFFFF",[["spot_fair_hearts",-1.05,-.5,1.1,15],["nook_out",1.15,-.9,1.7,-15],["dream_letter",-.5,-1.5,.8,10,1.6],["dream_letter",.55,-1.8,.6,-15,2.0],["nook_jamcellar_bath",.9,.25,.6,0]],["heart","#F2557F"]],
	"paper":["Simple pink paper","#FFC6D4","#FFE9EE","#FFDCE4","#FFF6F2",[],["heart","#FF9FBD"]],
}

# id: [name, tint, how much, colour, light, warmth of the edges]
const LOOKS := {"plain":["As it is","#FFFFFF",0.,1.,1.,0.],"peach":["Peach","#FFB98C",.20,1.1,1.05,.1],"dream":["Dreamy","#DCB3FF",.22,.95,1.08,.25],"old":["Old photo","#CC9E61",.36,.45,.98,.45],"moon":["Moonlight","#6685F2",.30,.85,.92,.4],"milk":["Milky","#FFF4EA",.30,.85,1.08,0.],
	"candy":["Candy pop","#FF8FC0",.10,1.45,1.04,0.],"mint":["Mint","#A4F0CF",.20,1.,1.04,.1],"honey":["Honey","#FFCB52",.24,1.15,1.02,.2],"berry":["Berry","#C64B7B",.20,1.15,.98,.3],"grey":["Black and white","#FFFFFF",0.,0.,1.04,.3],"sunset":["Sunset","#FF7A4A",.26,1.2,1.,.3]}

const FRAMES := ["Plain white","Strawberry milk","Gingham picnic","Night sky","Lemon stripes","Cloud edge","Film strip","Love letter","Cookie wood","Mint lace","Grape soda","Postage stamp","Rainy day","Birthday","Kitten paws","Snow globe","Garden","Heart parade","Tea time","Sea breeze","Harvest","Little star","Bubble bath","Notebook page","Boba cafe","Spooky sweet","Royal","Cherry blossom","Space trip","Rainbow"]
const STICKERS := {
	"friends":["Friends",["bunny","bear","kitten","puppy","panda","fox","chick","frog","penguin","koala","pig","lamb","hamster","tiger","unicorn","seal","hedgehog","cow","fawn","duck","raccoon","lion","elephant","octopus","ghost"]],
	"dress":["Dress up",["d_hearts","d_round","d_shades","d_crown","d_tiara","d_party","d_flowers","d_bow","d_catears","d_bunnyears","d_halo","d_wings","d_tache","d_blush","d_phones"]],
	"treats":["Treats",["cupcake","donut","onigiri","strawberry","boba","toast","pudding","icecream","macaron","egg","milk","cookie","cherries","peach","avocado","pancakes","sushi","candy","lollipop","dango"]],
	"sky":["Sky and garden",["sun","moon","cloud","rainbow","star","heart","hearts","sparkles","daisy","tulip","clover","mushroom","planet","snowflake","butterfly","bee","ladybird","raindrop","comet","cactus","shell"]],
	"words":["Words",["w_cute","w_yay","w_hi","w_love","w_bff","w_yum","w_nap","w_wow","w_bday","w_thanks","w_good","w_night","w_home","w_oops","w_tiny","w_star","w_hug","w_party","w_dream","w_today"]]}
const MOODS := [["neutral","Calm face"],["happy","Happy"],["excited","Excited"],["shy","Shy"],["curious","Curious"],["sleepy","Sleepy"],["sad","Sad"],["grumpy","Grumpy"]]
const MOST_STICKERS := 30
const MOST_SHOTS := 300

static func sticker(id:String)->bool:
	for group in STICKERS.values():
		if id in group[1]:return true
	return id.begins_with("say:") and id.length()>4 and id.length()<=28

## A saved photo, checked field by field: files can be old, edited or broken.
static func shot(raw:Variant)->Dictionary:
	if not raw is Dictionary or not raw.get("file") is String or (not raw.file.is_valid_filename() or not raw.file.ends_with(".jpg")):return {}
	var out:={"file":raw.file,"raw":"","frame":-1,"look":"plain","words":raw.words.left(40) if raw.get("words") is String else "","stickers":[]}
	# Each capture owns only its same-named master. A damaged entry must not
	# read or delete another photo's original.
	if raw.get("raw") is String and raw.raw==raw.file:out.raw=raw.raw
	var f:Variant=raw.get("frame")
	if (f is float or f is int) and f>=0 and f<FRAMES.size():out.frame=int(f)
	if raw.get("look") is String and LOOKS.has(raw.look):out.look=raw.look
	if raw.get("stickers") is Array:
		for s in raw.stickers.slice(0,MOST_STICKERS):
			if s is Array and s.size()==6 and s[0] is String and sticker(s[0]) and s.slice(1).all(func(v):return (v is float or v is int) and is_finite(v)):
				out.stickers.append([s[0],clampf(s[1],0.,1.),clampf(s[2],0.,1.),clampf(s[3],.06,.9),wrapf(s[4],-PI,PI),-1. if s[5]<0 else 1.])
	return out
