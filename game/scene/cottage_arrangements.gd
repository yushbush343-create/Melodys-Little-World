extends RefCounted
## Each vignette is a set of real, removable pieces. A negative support means
## floor. For a parent index, x and z are offsets from its usable surface.
const Catalog=preload("res://scene/catalog.gd")
var items=[]
var palette=0

func piece(family:String,x:float,z:float,yaw:=0.,size:=1.,support:=-1,shape:=-1):
	var i=items.size()
	var sku="home_%s_%d"%[family,(i+palette)%4 if shape<0 else shape]
	var y=.045
	var parent="floor"
	if support>=0:
		var base=items[support]
		var spec=Catalog.get_def(base.catalog)
		var off=Vector2(x,z)+spec.surface_offset*base.scale
		var center=Vector2(base.x,base.z)+off.rotated(-deg_to_rad(base.yaw))
		x=center.x
		z=center.y
		y+=spec.surface_height*base.scale
		parent=base.id
		yaw+=base.yaw
	items.append({"id":"starter_"+str(i),"catalog":sku,"x":x,"y":y,"z":z,"yaw":yaw,"scale":size,
		"variant":palette,"support":parent,"group":"","state":Catalog.get_def(sku).interactive=="lamp"})

func furnish(kind:String)->Array:
	match kind:
		"Bedroom":
			piece("sleigh_bed",-1.79,-.92)
			piece("wardrobe",2.51,-1.77)
			piece("nightstand",-2.94,-1.52)
			piece("dressing_table",2.42,1.19,-15)
			piece("ottoman",2.127,2.022,-15,.83)
			piece("round_carpet",-.63,.69,0,1.5)
			piece("bedside_lamp",0,0,0,1,2)
			piece("reading_chair",-2.58,1.48,29)
			piece("storybooks",-1.84,1.63,-17,1.14)
			piece("floor_pillow",-.85,1.36,18)
			piece("plush_cub",-1.34,.61,19,1.4)
			piece("flower_bed",1.22,-1.95,0,.76)
			piece("reading_lamp",-3.06,.66)
		"Kitchen":
			palette=3
			piece("farm_sink",-1.51,-1.86)
			piece("refrigerator",2.62,-1.62)
			piece("range_oven",1.42,-1.82)
			piece("island",-1.56,.48)
			piece("breakfast_stool",-1.96,1.38,13)
			piece("breakfast_stool",-1.16,1.34,-7)
			piece("dish_cupboard",-2.95,-1.43,90)
			piece("runner",-.17,-.71,0,1.05)
			piece("kettle",-.52,0,25,1,3)
			piece("berry_cake",.04,.06,0,1.3,3)
			piece("jam_preserve",.46,.11,0,1,3)
			piece("cookie_jar",.59,-.12,0,1,3)
			piece("serving_cart",2.61,1.48,-20)
			piece("bread_bin",0,0,0,.77,12)
			piece("cotton_basket",-2.48,-1.86)
		"Tea nook":
			piece("tea_table",-1.2,-.32,0,1.55)
			piece("china_hutch",2.36,-1.96)
			piece("bistro_chair",-2.4,-.32,84,1.16)
			piece("serving_cart",2.61,1.35,-22)
			piece("bistro_chair",-1.2,-1.54,0,1.16)
			piece("round_carpet",-1.2,-.32,0,1.87)
			piece("teapot",-.211,-.164,22,1,0)
			piece("cake_stand",.225,-.122,0,1,0)
			piece("teacup",-.206,.201,33,1.22,0)
			piece("teacup",.2,.208,-20,1.22,0)
			piece("bud_vase",-.196,0,0,1.34,3)
			piece("berry_cake",.107,0,0,1.1,3)
			piece("topiary",-2.94,-1.89)
			piece("flower_bed",1.16,-1.86,0,.74)
			piece("reading_lamp",-2.69,1.46)
			piece("floor_pillow",-1.06,1.11,-15)
		"Bathroom":
			palette=1
			piece("soaking_tub",-1.78,-1.32,0,1.23)
			piece("linen_cabinet",2.7,-1.82)
			piece("washstand",1.42,-1.87)
			piece("laundry_hamper",-2.84,1.22,22)
			piece("bath_mat",-1.55,-.33,0,1.33)
			piece("towel_ladder",-3.08,-1.04,90)
			piece("privacy_screen",2.91,1.31,-90,.82)
			piece("studio_bench",2.29,1.41,-90,.87)
			piece("soap_dish",-.32,0,0,1,7)
			piece("shampoo",.11,0,0,1.05,7)
			piece("perfume",.28,.04,0,.97,7)
			piece("round_carpet",-.03,1.22,0,.96)
			piece("flower_bed",-1.55,1.95)
		"Nursery":
			palette=2
			piece("cot",-1.88,-1.38,0,1.28)
			piece("changing_station",1.59,-1.86)
			piece("stacking_tower",-.73,.416,0,1.28)
			piece("toy_chest",-1.68,1.84)
			piece("nursery_rocker",2.57,1.29,-36)
			piece("round_carpet",-.51,.27,0,1.66)
			piece("teddy",-1.53,.435,29,1.49)
			piece("plush_cub",-1.084,.76,-18,1.14)
			piece("dollhouse",2.76,-1.83)
			piece("storybooks",-.294,0,-7,1,1)
			piece("bedside_lamp",.222,-.01,0,1,1)
			piece("pram",-2.81,1.42,34,.83)
			piece("cotton_basket",0,0,0,1,3)
		"Hobby room":
			palette=3
			piece("craft_desk",-1.63,-1.74,0,1.29)
			piece("easel",2.128,-1.37,-26,1.19)
			piece("art_trolley",2.96,-1.4)
			piece("studio_bench",-1.69,-.84,-4)
			piece("yarn_basket",-1.71,1.16,12,1.24)
			piece("desk_light",-.53,-.09,0,1,0)
			piece("sketchbook",-.02,.07,-8,1.21,0)
			piece("paint_pot",.347,-.104,0,1.32,0)
			piece("notebook",.53,.163,19,1,0)
			piece("thread_organizer",-.365,1.469)
			piece("quilt",-1.73,.91,0,1.29)
			piece("sewing_box",-2.45,.78,14,1)
			piece("privacy_screen",2.85,1.42,-87)
			piece("reading_lamp",-2.95,-1.91)
		"Porch":
			palette=1
			piece("swing_bench",-1.85,-1.46,0,1.11)
			piece("shoe_rack",2.36,-1.95)
			piece("welcome_mat",-.94,1.61,0,1.53)
			piece("porch_rocker",2.48,1.39,-33)
			piece("boot_basket",1.3,-1.86)
			piece("flower_hedge",-2.9,1.46,90)
			piece("welcome_sign",-2.14,1.77)
			piece("garden_lantern",-3.025,-1.63)
			piece("bud_vase",-.29,0,0,1.49,1)
			piece("carriage_light",.242,0,0,1,1)
			piece("bolster",-1.914,-.493,14)
			piece("round_carpet",.377,-.21,0,1.12)
		"Garden":
			palette=1
			piece("gazebo",-1.75,-1.28,0,.83)
			piece("bird_fountain",2.24,-1.503)
			piece("flower_bed",1.063,-2.018,0,.62)
			piece("garden_bridge",-1.841,1.33,0,.8)
			piece("topiary",2.872,1.725)
			piece("lily_pond",-1.82,1.332,0,1.24)
			piece("rose_arch",1.69,2.015,0,.94)
			piece("garden_lantern",-2.877,1.664)
			piece("flagstone_path",-.289,-1.228,90,.89)
			piece("flagstone_path",-.297,-.194,90,.89)
			piece("flagstone_path",-.31,.871,90,.89)
			piece("flower_hedge",3.055,-1.483,90,.9)
			piece("mailbox",2.27,1.022)
	return items
