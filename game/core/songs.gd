extends RefCounted
## Songs recorded by scripts/make-songs.py from scripts/songs.txt, all original.
## name, what it is, when it fits, its picture.
const MELODY := {
	"hood_hop":["Hop, little hood","Skippy la la with ukulele",["day"],"tool_earbunny"],
	"strawberry_waltz":["Strawberry waltz","A spinning song with flute",["day","garden"],"toy_plush_strawberry"],
	"almond_cake":["Almond cake afternoon","Warm from the oven",["tea","day"],"petwear_cake_hat"],
	"forest_mail":["Forest mail day","Tiptoe to the letter box",["garden","day"],"tool_mailbag"],
	"hush_little_hood":["Hush, little hood","A lullaby with harp",["night"],"toy_lamp_moon"],
	"mouse_hello":["Little mouse, big hello","A giggly polka",["day","tea"],"toy_hug_macaronmouse"],
	"flower_ear_march":["Flower ear parade","March with your ears up",["garden","day"],"spot_festival_drum"],
	"ribbon_disco":["Ribbon disco","Sparkly shoes, soft paws",["day"],"petwear_ribbon_bow"],
	"umbrella_for_two":["Umbrella for two","Puddles and humming",["rain"],"tool_charm_umbrella"],
	"best_friend_samba":["Best friend samba","For dancing in pairs",["day","garden"],"toy_hug_mochibunny"],
}
const BAND := {
	"teacup_tango":["Teacup tango","Accordion with a raised eyebrow",["tea"],"toy_tune_teacup"],
	"bubble_bossa":["Bubble bath bossa","Flute, vibes and foam",["rain","day"],"toy_pop_bubbles"],
	"marshmallow_clouds":["Marshmallow clouds","Floating bells and harp",["night","rain"],"toy_lamp_cloud"],
	"clockwork_kittens":["Clockwork kittens","Plucked strings that prowl",["rain","day"],"pet_kitten"],
	"snow_globe_skate":["Snow globe skate","Bells on fresh ice",["rain"],"toy_globe_penguin"],
	"pudding_parade":["Pudding parade","Wobbly marimba and tuba",["tea","day"],"toy_plush_pudding"],
	"firefly_swing":["Firefly swing","Jazz for very small lamps",["night"],"dream_firefly"],
	"seashell_ukulele":["Seashell ukulele","Whistling by the water",["garden","day"],"trail_shell"],
	"pancake_shuffle":["Pancake shuffle","A strut with syrup",["day","tea"],"toy_hug_pancakepup"],
	"moon_bunny":["Moon bunny","A music box for bedtime",["night"],"toy_tune_bunny"],
	"marshmallow_train":["Marshmallow train","Choo choo, clickety clack",["day"],"spot_fair_train"],
	"paper_lanterns":["Paper lanterns","Koto under warm lights",["night","rain"],"toy_lamp_lantern"],
	"pixel_berries":["Pixel berries","Collect them all",["day"],"tool_charm_strawberry"],
	"petal_breeze":["Petal breeze","Harp and falling blossoms",["garden"],"toy_pop_petals"],
	"cookie_polka":["Cookie kitchen polka","Flour everywhere",["tea","day"],"trail_cookie"],
}
static func row(id:String)->Array:return MELODY.get(id,BAND.get(id,[]))
static func all()->Array:return MELODY.keys()+BAND.keys()
