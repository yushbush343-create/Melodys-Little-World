extends RefCounted
## Ready-made houses. Rooms come furnished; every one can be changed later.
const House := preload("res://core/cottage.gd")
# A furnished Bedroom keeps its left wall for the bed: give it no left neighbour.
# id: [name, words, style, picture, rooms: [kind, x, z, back, left, floor, window, roof]]
const PLANS := {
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
		h.rooms.append(made)
	return h
