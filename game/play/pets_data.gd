extends RefCounted
## Every pet: how it looks, moves, sounds and what it loves. The shapes are in
## scripts/pet_tailor.gd, the behaviour in play/pet.gd.
const SHADER := preload("res://play/pet_fur.gdshader")
const CLEAR_SHADER := preload("res://play/pet_jelly.gdshader")
const CLEAR := ["slime","ghost"]
const GLOWS := ["star_fox","moon_cat","ghost"]

## colours: fur, belly, markings. gait: trot, hop, waddle, float, bounce.
## voice: start and end pitch in Hz, seconds, wobble, buzz, repeats.
const LIST := {
	"kitten":{"name":"Kitten","call":"Mochi","kind":"Fluffy","colours":["#F9C79A","#FFF6EA","#E89A62"],"gait":"trot","mood":"Playful and a little proud","fav":"fish_biscuit","move":"pounce","move_name":"Sneaky pounce","voice":[760,980,.34,.10,.25,1]},
	"puppy":{"name":"Puppy","call":"Biscuit","kind":"Fluffy","colours":["#F6DCB6","#FFFAF2","#B97F56"],"gait":"trot","mood":"Happy about everything","fav":"bone_cookie","move":"zoom","move_name":"Zoomies","voice":[520,360,.13,.0,.55,2]},
	"hamster":{"name":"Hamster","call":"Peanut","kind":"Fluffy","colours":["#F3BE86","#FFF8EE","#C98552"],"gait":"trot","mood":"Busy and always snacking","fav":"seed_mix","move":"stuff","move_name":"Cheeks full","voice":[1500,1900,.09,.0,.1,3]},
	"lamb":{"name":"Lamb","call":"Marshmallow","kind":"Fluffy","colours":["#FFF9F0","#F4D3BE","#C99C8C"],"gait":"bounce","mood":"Soft and dreamy","fav":"clover_cake","move":"spring","move_name":"Meadow springs","voice":[430,400,.55,.55,.35,1]},
	"bunny":{"name":"Bunny","call":"Clover","kind":"Fluffy","colours":["#DDB9A2","#FFF9F2","#C9A590"],"gait":"hop","mood":"Shy, then very silly","fav":"carrot_cupcake","move":"binky","move_name":"Happy twist jump","voice":[1100,1350,.12,.0,.15,2]},
	"fox":{"name":"Fox","call":"Maple","kind":"Fluffy","colours":["#F2935A","#FFF6EA","#5D3B3A"],"gait":"trot","mood":"Clever and curious","fav":"berry_tart","move":"dive","move_name":"Snow dive","voice":[820,560,.20,.12,.4,2]},
	"red_panda":{"name":"Red panda","call":"Cinnamon","kind":"Fluffy","colours":["#D9774A","#FFF3E4","#5B3530"],"gait":"trot","mood":"Thinks it looks scary","fav":"bamboo_roll","move":"arms_up","move_name":"Big scary arms","voice":[900,1200,.16,.25,.2,2]},
	"hedgehog":{"name":"Hedgehog","call":"Truffle","kind":"Fluffy","colours":["#D9B48E","#FBE9D4","#8A6450"],"gait":"trot","mood":"Shy with a big heart","fav":"apple_slice","move":"roll","move_name":"Prickle ball","voice":[640,700,.08,.0,.7,4]},
	"squirrel":{"name":"Squirrel","call":"Acorn","kind":"Fluffy","colours":["#C9825A","#FFF1DE","#8A5238"],"gait":"hop","mood":"Always has a secret stash","fav":"acorn_muffin","move":"bury","move_name":"Secret stash","voice":[1300,900,.07,.0,.4,4]},
	"otter":{"name":"Otter","call":"Pebble","kind":"Fluffy","colours":["#A9795C","#F6E3CC","#7A5442"],"gait":"trot","mood":"Loves to float and cuddle","fav":"clam_bun","move":"juggle","move_name":"Pebble juggle","voice":[1250,1600,.22,.18,.1,2]},
	"duckling":{"name":"Duckling","call":"Butter","kind":"Farm and water","colours":["#FFE07A","#FFF3BE","#F2B84C"],"gait":"waddle","mood":"Follows you everywhere","fav":"pea_soup","move":"splash","move_name":"Puddle splash","voice":[620,480,.12,.0,.8,3]},
	"chick":{"name":"Chick","call":"Sunny","kind":"Farm and water","colours":["#FFE48C","#FFF6D2","#FF9E80"],"gait":"hop","mood":"Tiny and very brave","fav":"corn_pop","move":"flutter","move_name":"Almost flying","voice":[2100,2500,.07,.0,.1,3]},
	"owl":{"name":"Owl","call":"Luna","kind":"Farm and water","colours":["#C9A58A","#FFF1DC","#8F6A56"],"gait":"hop","mood":"Wise and sleepy","fav":"moon_cookie","move":"head_spin","move_name":"Head spin","voice":[430,390,.34,.10,.1,2]},
	"penguin":{"name":"Penguin","call":"Waddles","kind":"Farm and water","colours":["#6E8FC4","#FFFDF8","#F9CE72"],"gait":"waddle","mood":"Polite until it can slide","fav":"ice_pop","move":"slide","move_name":"Belly slide","voice":[700,520,.18,.20,.6,2]},
	"parrot":{"name":"Parrot","call":"Mango","kind":"Farm and water","colours":["#7ED0A0","#FFE27A","#F47F92"],"gait":"hop","mood":"The life of the party","fav":"mango_cube","move":"sing","move_name":"Little concert","voice":[1200,1750,.16,.30,.45,2]},
	"piglet":{"name":"Piglet","call":"Truffles","kind":"Farm and water","colours":["#FBC4C8","#FFE4E2","#EE9FAA"],"gait":"trot","mood":"Loves snacks and mud","fav":"pumpkin_pie","move":"mud","move_name":"Happy wallow","voice":[340,420,.10,.0,.85,3]},
	"calf":{"name":"Calf","call":"Daisy","kind":"Farm and water","colours":["#FFF9F1","#F9C9C0","#8E6456"],"gait":"trot","mood":"Gentle with big eyes","fav":"daisy_salad","move":"lick","move_name":"Big kiss","voice":[230,190,.70,.08,.45,1]},
	"pony":{"name":"Pony","call":"Caramel","kind":"Farm and water","colours":["#D9A06E","#FFF1DE","#8B5542"],"hoof":"#6E4A44","gait":"trot","mood":"Proud and very fast","fav":"sugar_apple","move":"rear","move_name":"Proud rear","voice":[900,520,.55,.45,.4,1]},
	"frog":{"name":"Frog","call":"Lily","kind":"Farm and water","colours":["#9AD48A","#F6FBD6","#68B06E"],"gait":"hop","mood":"Calm with sudden jumps","fav":"lily_jelly","move":"big_hop","move_name":"Mega leap","voice":[210,320,.14,.0,.9,2]},
	"turtle":{"name":"Turtle","call":"Pistachio","kind":"Farm and water","colours":["#A8D8A0","#FBEFC6","#C98E66"],"gait":"trot","mood":"Never in a hurry","fav":"lettuce_wrap","move":"hide","move_name":"Peekaboo shell","voice":[360,440,.24,.06,.1,1]},
	"dragon":{"name":"Baby dragon","call":"Ember","kind":"Magic","colours":["#8ED8C4","#FFF0CF","#F79AA8"],"gait":"trot","mood":"Tiny, thinks it is huge","fav":"pepper_puff","move":"sparkle_breath","move_name":"Sparkle breath","voice":[380,620,.30,.20,.7,1]},
	"unicorn":{"name":"Unicorn","call":"Aurora","kind":"Magic","colours":["#FFF7FB","#BFE4F7","#F7B3D2"],"gait":"trot","mood":"Kind and full of wishes","fav":"rainbow_donut","move":"rainbow","move_name":"Rainbow wish","voice":[1050,1400,.45,.35,.05,1]},
	"cloud_bunny":{"name":"Cloud bunny","call":"Nimbus","kind":"Magic","colours":["#B7D6F8","#FFFFFF","#F9C6DA"],"gait":"float","mood":"Light as a daydream","fav":"cotton_candy","move":"rain","move_name":"Tiny rain cloud","voice":[1400,1150,.30,.25,.0,1]},
	"star_fox":{"name":"Star fox","call":"Comet","kind":"Magic","colours":["#7A6CC4","#E9DEFF","#FFE58A"],"gait":"trot","mood":"Quiet, then dazzling","fav":"star_candy","move":"star_dash","move_name":"Shooting star","voice":[980,1500,.28,.15,.1,2]},
	"moon_cat":{"name":"Moon cat","call":"Selene","kind":"Magic","colours":["#5F6FA8","#DCE4FF","#FFE9A6"],"gait":"trot","mood":"Awake when you are sleepy","fav":"moon_milk","move":"moonlight","move_name":"Moon float","voice":[600,820,.50,.20,.1,1]},
	"slime":{"name":"Jelly slime","call":"Jellybean","kind":"Magic","colours":["#F99BB8","#FFD3E0","#F2668F"],"gait":"bounce","mood":"Giggles when it wobbles","fav":"gummy_ring","move":"split","move_name":"Super squish","voice":[300,900,.16,.0,.2,2]},
	"mushroom":{"name":"Mushroom sprite","call":"Button","kind":"Magic","colours":["#EE7C78","#FFF1E0","#FFFDF8"],"gait":"waddle","mood":"Loves rain and secrets","fav":"dew_drop","move":"spores","move_name":"Glow spores","voice":[720,560,.13,.0,.1,3]},
	"fairy":{"name":"Flower fairy","call":"Petal","kind":"Magic","colours":["#F9A3BE","#FFE9DA","#FFD36B"],"gait":"float","mood":"Bright and chatty","fav":"nectar_cup","move":"bloom","move_name":"Flower shower","voice":[1700,2300,.24,.30,.0,2]},
	"candy_bear":{"name":"Candy bear","call":"Lolly","kind":"Magic","colours":["#A8E0D2","#FFF1E6","#F28BA6"],"gait":"waddle","mood":"Sweet, sticky and huggy","fav":"honey_pot","move":"candy","move_name":"Candy rain","voice":[400,480,.32,.12,.3,1]},
	"ghost":{"name":"Tiny ghost","call":"Boo","kind":"Magic","colours":["#F6F3FF","#D3C6F7","#C9BDF2"],"gait":"float","mood":"Too cute to scare anyone","fav":"night_macaron","move":"peek","move_name":"Now you see me","voice":[520,760,.60,.40,.0,1]},
}

## Snacks from the pet jar. They never run out.
const TREATS := {"fish_biscuit":"Fish biscuit","bone_cookie":"Bone cookie","seed_mix":"Seed mix","clover_cake":"Clover cake","carrot_cupcake":"Carrot cupcake","berry_tart":"Berry tart","bamboo_roll":"Bamboo roll","apple_slice":"Apple slices","acorn_muffin":"Acorn muffin","clam_bun":"Clam bun","pea_soup":"Pea soup","corn_pop":"Popcorn cup","moon_cookie":"Moon cookie","ice_pop":"Ice pop","mango_cube":"Mango cubes","pumpkin_pie":"Pumpkin pie","daisy_salad":"Daisy salad","sugar_apple":"Sugar apple","lily_jelly":"Lily jelly","lettuce_wrap":"Lettuce wrap","pepper_puff":"Pepper puffs","rainbow_donut":"Rainbow donut","cotton_candy":"Cotton candy","star_candy":"Star candy","moon_milk":"Moon milk","gummy_ring":"Gummy rings","dew_drop":"Dew drops","nectar_cup":"Nectar cup","honey_pot":"Honey pot","night_macaron":"Night macarons"}

## name, where it goes, the colour that can be dyed.
const SLOTS := {"hat":["Hats","Hat"],"face":["Faces","Face"],"neck":["Necks","Neck"],"back":["Backs","Back"]}
const WEAR := {
	"ribbon_bow":["Ribbon bow","hat","#F28BA6"],"flower_crown":["Flower crown","hat","#F28BA6"],"party_hat":["Party hat","hat","#A9C8F5"],"strawberry_beret":["Strawberry beret","hat","#EE5F6E"],"tiny_crown":["Tiny crown","hat","#F6CF6B"],"wizard_hat":["Wizard hat","hat","#7A6CC4"],"sun_hat":["Sun hat","hat","#F2D79A"],"nightcap":["Nightcap","hat","#A9C8F5"],"halo":["Halo","hat","#FFE9A6"],"bee_antennae":["Bee antennae","hat","#FFD36B"],
	"round_glasses":["Round glasses","face","#E9A24C"],"heart_glasses":["Heart glasses","face","#EE5F6E"],"star_shades":["Star shades","face","#FFD36B"],"monocle":["Monocle","face","#E9A24C"],"cheek_flowers":["Cheek flowers","face","#F9A3BE"],"star_freckles":["Star freckles","face","#FFE58A"],"snorkel":["Snorkel","face","#6FC3D8"],"moustache":["Moustache","face","#8A5238"],"clown_nose":["Clown nose","face","#EE4F4F"],"lollipop":["Lollipop","face","#F28BA6"],
	"bell_collar":["Bell collar","neck","#EE5F6E"],"bow_tie":["Bow tie","neck","#A9C8F5"],"scarf":["Striped scarf","neck","#F28BA6"],"pearls":["Pearls","neck","#FFF6F0"],"flower_lei":["Flower garland","neck","#F9A3BE"],"bandana":["Bandana","neck","#EE5F6E"],"heart_locket":["Heart locket","neck","#F28BA6"],"ruffle":["Ruffle collar","neck","#F9C9D6"],"star_chain":["Star chain","neck","#C9B0EE"],"medal":["Best friend medal","neck","#7CB8E8"],
	"angel_wings":["Angel wings","back","#FFFDF8"],"butterfly_wings":["Butterfly wings","back","#C9B0EE"],"bee_wings":["Bee wings","back","#FFD36B"],"hero_cape":["Hero cape","back","#EE5F6E"],"backpack":["Little backpack","back","#7CC5B8"],"picnic_blanket":["Picnic blanket","back","#EE5F6E"],"rocket_pack":["Rocket pack","back","#EE5F6E"],"balloon":["Heart balloon","back","#F28BA6"],"lantern_staff":["Star lantern","back","#FFE58A"],"dragon_spikes":["Dragon spikes","back","#8ED8C4"],
	# From the heart shop.
	"teacup_hat":["Teacup hat","hat","#F9C9D6"],"cake_hat":["Birthday cake hat","hat","#FFF1DC"],"mushroom_cap":["Mushroom cap","hat","#EE5F6E"],"carousel_hat":["Carousel hat","hat","#F28BA6"],"nest_hat":["Bird nest hat","hat","#B98A5A"],"planet_hat":["Little planet hat","hat","#7A6CC4"],
	"flower_glasses":["Daisy glasses","face","#FFFDF8"],"cloud_shades":["Rain cloud shades","face","#CFE4FA"],"butterfly_mask":["Butterfly mask","face","#C9B0EE"],"rose_mouth":["Rose in its mouth","face","#EE4F68"],"letter_mouth":["Letter carrier","face","#FFF8EC"],"bubble_wand":["Bubble wand","face","#8CC8EC"],
	"berry_beads":["Strawberry beads","neck","#EE4F68"],"candy_necklace":["Candy necklace","neck","#F9A3BE"],"shell_necklace":["Mermaid shells","neck","#FFC7B8"],"lantern_collar":["Lantern collar","neck","#FF9C7A"],"snow_collar":["Snowflake collar","neck","#A9DDF5"],"cookie_bib":["Cookie bib","neck","#FFFDF8"],
	"snail_shell":["Snail shell","back","#D9A06B"],"parasol":["Tiny parasol","back","#F28BA6"],"crystal_wings":["Crystal wings","back","#A7E3F5"],"balloon_ride":["Hot-air balloon","back","#FF9FBE"],"cloud_pillow":["Cloud pillow","back","#FFFFFF"],"kite_tail":["Rainbow kite","back","#7CB8E8"],
}
const DYES := ["#FFFDF8","#F9D3DC","#F28BA6","#EE5F6E","#F9B27A","#FFD36B","#FBEFB0","#A5DD9A","#7CC5B8","#A9DDF5","#7CB8E8","#7A6CC4","#C9B0EE","#D9A468","#8A5238","#5A4A5E"]

## name, how the pet moves (play/pet.gd), seconds.
const TRICKS := {"sit":["Sit",2.6],"down":["Lie down",2.8],"paw":["Give paw",2.4],"wave":["Wave",2.2],"spin":["Spin",1.5],"roll":["Roll over",1.9],"boop":["Boop, asleep",3.4],"beg":["Say please",2.6],"dance":["Dance",4.2],"jump":["Star jump",1.3],"five":["High five",1.8],"bow":["Bow",2.2],"nod":["Say yes",1.5],"no":["Say no",1.6],"wiggle":["Wiggle",2.2],"flip":["Backflip",1.3],"glide":["Moonwalk",2.6],"chase":["Chase the tail",2.8],"stretch":["Big stretch",2.6],"yawn":["Sleepy yawn",2.4],"sing":["Sing",3.4],"tiptoe":["Tiptoe",3.0],"handstand":["Headstand",2.8],"peek":["Peekaboo",2.8],"hug":["Hug",2.8]}
const BONDS := ["New friend","Snack friend","Play friend","Cuddle friend","Garden friend","Trick partner","Secret keeper","Dream friend","Best friend","Best friend forever"]
static func bond(points:int)->int:return clampi(int(sqrt(points/6.)),0,BONDS.size()-1)
static func bond_need(level:int)->int:return level*level*6
