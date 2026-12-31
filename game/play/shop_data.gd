extends RefCounted
## The heart shop: 150 things. What a player had before the shop stays free.
const Things := preload("res://play/things.gd")
const Pets := preload("res://play/pets_data.gd")
const Designs := preload("res://scene/atelier_designs.gd")
const Arcade := preload("res://play/arcade_data.gd")
## Wardrobe sets that only the shop has.
const SETS := {"carousel":26,"clouddragon":26}
const GROUPS := {"keep":["Keepsakes","Put it in the room, then tap it"],"pet":["Pet clothes","For any of your pets"],"trail":["Pet trails","Little things that follow its paws"],"wear":["Dream sets","For Melody, all 60 models"]}
const KINDS := {"globe":["Snow globes","Tap to shake up the snow",24],"lamp":["Night lights","Tap to switch it on or off",20],"tune":["Music boxes","Tap to hear its song",28],"plush":["Squeakers","Tap for a squeak",14],"wind":["Wind-up friends","Tap to wind it up",22],"pop":["Party makers","Tap for a surprise",26]}
## id: [name, how it moves]. The mesh is assets/play/trail_<id>.scn.
const TRAILS := {
	"strawberry":["Strawberry trail","hop"],"blossom":["Blossom trail","fall"],"daisy":["Daisy trail","grow"],"star":["Star trail","float"],"heart":["Heart trail","float"],"snowflake":["Snowflake trail","fall"],
	"note":["Music trail","float"],"butterfly":["Butterfly trail","flutter"],"bee":["Busy bee trail","flutter"],"candy":["Candy trail","hop"],"cookie":["Cookie trail","hop"],"lotus":["Lotus trail","grow"],
	"drop":["Splash trail","hop"],"crescent":["Moonlight trail","float"],"shell":["Seashell trail","grow"],"planet":["Tiny planet trail","float"],"crystal":["Crystal trail","grow"],"bat":["Baby bat trail","flutter"],
	"letter":["Love letter trail","fall"],"cherries":["Cherry trail","hop"],"goldfish":["Goldfish trail","flutter"],"lavender":["Lavender trail","grow"],"rainbow":["Rainbow trail","float"],"toadstool":["Toadstool trail","grow"]
}
const OLD_WEAR := 40 # the first pet clothes are free
const BOX := 18
const DAILY := 10
const RESTOCK := 3
const SPOT_PRICE := {"shared_dress":40,"shared_over":32,"shared_back":32,"shared_aura":36,"shared_skin":36,"shared_halo":28,"shared_hat":26,"shared_cape":28,"shared_ears":28,"shared_tail":24,"shared_friend":30,"shared_eyes":26}
static var _all := {}

## id: {"name","group","price","art","kind"}. art is a picture in assets/play.
static func all()->Dictionary:
	if not _all.is_empty():return _all
	for id in Things.TOYS:
		var kind:String=id.get_slice("_",0)
		if KINDS.has(kind) and "_" in id and not "_fair_" in id:_all["keep:"+id]={"name":Things.TOYS[id][0],"group":"keep","price":KINDS[kind][2],"art":"toy_"+id,"note":KINDS[kind][1]}
	for id in Pets.WEAR.keys().slice(OLD_WEAR):_all["pet:"+id]={"name":Pets.WEAR[id][0],"group":"pet","price":16,"art":"petwear_"+id,"note":"Dress up, "+Pets.SLOTS[Pets.WEAR[id][1]][0].to_lower()}
	for id in TRAILS:_all["trail:"+id]={"name":TRAILS[id][0],"group":"trail","price":22,"art":"trail_"+id,"note":"Shows when your pet walks"}
	for spot in Designs.SETS.data:
		for id in SETS:
			if Designs.SETS.data[spot].has(id):_all["wear:%s:%s"%[id,spot]]={"name":Designs.SETS.data[spot][id][0],"group":"wear","price":SPOT_PRICE.get(spot,20),"art":"wear_%s_%s"%[id,spot],"note":"Wear it from the wardrobe"}
	return _all

## Something to own: from the shop, or a festival globe that is never for sale.
static func known(id:Variant)->bool:return all().has(id) or id is String and id.begins_with("keep:globe_fair_") and Things.TOYS.has(id.trim_prefix("keep:")) or id is String and id.begins_with("keep:") and Arcade.prize(id.trim_prefix("keep:"))

## The shop id a wardrobe piece needs, or nothing when it is free.
static func wear_id(spot:String,choice:String)->String:
	if not SETS.has(choice):return ""
	var from:String="held" if spot.begins_with("hold_") else Designs.LAYERS.get(spot,spot)
	return "wear:%s:%s"%[choice,from]
