extends RefCounted
## Ready-made houses. Rooms come furnished; every one can be changed later.
const House := preload("res://core/cottage.gd")
# A furnished Bedroom keeps its left wall for the bed: give it no left neighbour.
# id: [name, words, style, picture, rooms: [kind, x, z, back, left, floor, window, roof]]
# An optional last entry sets out the room itself: [family, x, z, yaw, size].
const PLANS := {
	"splash":["Splash and play","Slides, a ball pit, a real shower and a fire to dry by.","toy","toy_duck",[
		["Bathroom",0,0,20,10,5,2,3,[["shower",-2.55,-1.62],["toilet",-1.45,-1.75],["petal_basin",1.25,-1.92],["washing_machine",2.55,-1.80],["laundry_hamper",2.75,1.85,-20],["soaking_tub",-1.95,1.55,0,1.1],["bath_mat",-2.5,-.75,0,.9],["round_carpet",1.45,-1.05,0,.7],["towel_ladder",3.08,1.02,-90]]],
		["Nursery",1,0,22,2,4,2,3,[["slide",2.55,-1.05],["ball_pit",-1.98,-1.42,0,.95],["trampoline",-2.45,1.40],["arcade_machine",1.25,-1.72],["candy_machine",-.90,-1.92],["rocking_pony",2.55,1.20,-40],["round_carpet",-.25,.75,0,1.2]]],
		["Tea nook",0,1,19,9,3,2,3,[["fireplace",1.75,-1.95],["sofa",2.30,1.78,180],["television",-1.75,-1.95],["bean_bag",-1.25,-.55,170],["gramophone",2.90,-1.05,-90],["aquarium",-2.85,1.45,90],["piano",-1.40,1.85,180],["round_carpet",1.75,-.35,0,1.2]]],
		["Garden",1,1,4,4,10,2,3,[["hammock",-1.85,-1.45],["play_tent",1.75,-1.40],["telescope",2.70,1.45,-30],["bird_fountain",-2.45,1.45],["flower_bed",1.55,1.98],["garden_lantern",-.95,1.90],["flagstone_path",-.30,-.20,90,.9],["treat_machine",3.0,-.10,-90]]],
		["Bedroom",0,2,13,3,6,2,3,[["bunk_bed",-2.40,-1.05],["wardrobe",2.51,-1.77],["dressing_table",2.42,1.19,-15],["bean_bag",-1.90,1.50,30],["round_carpet",-.30,.70,0,1.4],["candy_machine",1.25,-1.90],["plush_cub",-1.05,1.75,20,1.3]]]]],
	"strawberry":["Strawberry studio","Three small rooms, all of them pink.","plush","dish_shortcake",[["Bedroom",0,0,0,10,0,1,0],["Kitchen",1,0,10,0,4,1,0],["Bathroom",0,1,20,10,5,1,0]]],
	"bakery":["Little bakery","Two kitchens and a tea room for guests.","clay","dish_croissant",[["Kitchen",0,0,13,3,15,2,1],["Kitchen",1,0,3,13,15,2,1],["Tea nook",1,1,20,3,6,2,1],["Bedroom",0,1,3,13,6,2,1]]],
	"library":["Rainy day library","Hobby rooms, tea and long afternoons.","plush","icon_notebook",[["Hobby room",0,0,8,18,2,3,2],["Hobby room",1,0,18,8,2,3,2],["Tea nook",1,1,8,18,6,3,2],["Bedroom",0,1,18,8,2,3,2],["Porch",0,2,1,1,1,3,2]]],
	"tower":["Moonlight tower","Five rooms in one tall row.","anime","dish_moon_milk",[["Porch",0,0,6,6,1,4,3],["Kitchen",0,1,16,6,8,4,3],["Hobby room",0,2,6,16,8,4,3],["Bathroom",0,3,16,6,8,4,3],["Bedroom",0,4,6,16,8,4,3]]],
	"greenhouse":["Greenhouse villa","Three gardens around a sunny kitchen.","clay","crop_sunflower",[["Garden",0,0,4,4,10,5,4],["Kitchen",1,0,14,4,11,5,4],["Garden",2,0,4,4,10,5,4],["Bedroom",0,1,4,14,11,5,4],["Porch",1,1,14,14,11,5,4],["Garden",2,1,4,4,10,5,4]]],
	"seaside":["Seaside bungalow","Blue walls, a long porch and two bathrooms.","toy","fish_bubble_crab",[["Porch",0,0,5,5,12,6,5],["Tea nook",1,0,15,5,12,6,5],["Porch",2,0,5,5,12,6,5],["Bathroom",1,1,15,5,17,6,5],["Bedroom",0,1,5,15,12,6,5],["Bathroom",2,1,15,5,17,6,5]]],
	"nursery":["Teddy bear house","Two nurseries, toys on every shelf.","toy","thing_chick",[["Nursery",0,0,22,2,4,7,6],["Nursery",1,0,12,22,4,7,6],["Kitchen",1,1,2,12,4,7,6],["Bedroom",0,1,22,2,4,7,6],["Garden",2,0,4,4,10,7,6]]],
	"manor":["Ribbon manor","Twelve rooms. Bring slippers.","anime","icon_house",[["Tea nook",3,0,9,19,3,8,7],["Kitchen",1,0,19,9,3,8,7],["Bathroom",2,0,29,9,5,8,7],["Bedroom",0,0,9,29,3,8,7],["Hobby room",2,1,19,9,3,8,7],["Tea nook",1,1,9,19,3,8,7],["Bedroom",0,1,29,9,3,8,7],["Nursery",3,1,9,29,4,8,7],["Porch",0,2,1,1,1,8,7],["Garden",1,2,4,4,10,8,7],["Garden",2,2,4,4,10,8,7],["Porch",3,2,1,1,1,8,7]]]
}

static func plan(id:String)->Dictionary:
	var h:={"rooms":[],"active":0}
	for r in PLANS[id][4]:
		var made:Dictionary=House.furnished(r[0],r[1],r[2])
		for i in 5:made[["back","left","floor","window","roof"][i]]=int(r[3+i])
		if r.size()>8:
			var set_out:=House.Arrangements.new()
			for f in r[8]:set_out.piece(f[0],f[1],f[2],f[3] if f.size()>3 else 0.,f[4] if f.size()>4 else 1.)
			made.layout=set_out.items
		h.rooms.append(made)
	return h
