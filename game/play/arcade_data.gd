extends RefCounted
## The little fair: 3D games with 20 levels each, three difficulties, tickets
## and the prize shelf.
const LEVELS := 20
const HARD := [["Easy","Bigger targets, more help",1.],["Normal","Just right",1.5],["Hard","Small targets, no help",2.]]
const GROUPS := {"sport":"Sport","arcade":"Arcade","race":"Races","party":"Party"}
const FILES := {"sport":"sport","arcade":"booth","race":"race","party":"party"}
## id: [name, what it is, how to play, picture, group, two players, has a clock]
const GAMES := {
	"golf":["Teacup golf","A strawberry, a candy green and a teacup to land in.","Pull back from the berry, then let go","tool_golfcup","sport",true,false],
	"bowling":["Penguin bowling","The penguins love falling over. They practise.","Swipe up the ice to roll the snowball","tool_penguin","sport",true,false],
	"basket":["Frog hoops","Feed peaches to a very hungry frog.","Pull back to throw, let go","tool_frog","sport",true,true],
	"rings":["Bunny ear rings","A ring on each pair of ears.","Pull back further to throw further","tool_earbunny","sport",true,false],
	"archery":["Moon archery","Soft arrows and sleepy moons.","Hold to aim, let go to shoot","tool_moontarget","sport",true,false],
	"soccer":["Cat in goal","The keeper is round, quick and proud.","Draw the path the ball should fly","tool_keeper","sport",true,false],
	"pingpong":["Pancake ping pong","Melody has the other pan.","Slide your pan under the ball","tool_paddle_0","sport",true,false],
	"hockey":["Macaron hockey","A macaron on ice, a cupcake each.","Slide your cupcake to hit the macaron","tool_puck","sport",true,true],
	"claw":["Cloud claw","A kind little cloud picks up toys.","Slide to steer, let go to grab","tool_clawcloud","arcade",true,false],
	"balloons":["Balloon zoo","Pop three of the same friend for a combo.","Tap balloons. Let the sleepy bee sleep","tool_zoo_0","arcade",false,true],
	"marble":["Marble brook","Every marble has a basket of its own colour.","Tap the leaves to turn them, then tap the hopper","tool_hopper","arcade",false,false],
	"pinball":["Moon pinball","Toadstools, stars and two quick ladles.","Tap left or right to flip","tool_shroom","arcade",true,false],
	"coins":["Coin waterfall","Coins hop down the daisies to a hungry piglet.","Slide the cloud, let go to drop","tool_piggy","arcade",true,false],
	"ducks":["Duck pond","Every duck hides stars on its tummy.","Slide the ring over a duck, let go to dip","tool_pondduck_0","arcade",true,true],
	"stack":["Sleepy cat stack","How many naps fit on one cushion?","Tap to drop the next sleepy cat","tool_napcat_0","arcade",true,false],
	"kart":["Macaron karts","Four wheels, one plush driver, no brakes to speak of.","Hold to go, let go before the bends","tool_kart_0","race",true,false],
	"sled":["Pine tree sleds","Down the hill, through the gates, round the snowmen.","Slide to steer through the flags","tool_sled","race",true,false],
	"boats":["Teacup boats","Your breath is the wind.","Swipe over the water to blow the boat","tool_teaboat_0","race",true,false],
	"petrace":["Pet derby","Your own pet against three quick ones.","Tap when a treat or a hedge reaches its paws","tool_hurdle","race",true,false],
	"dashrun":["Picnic dash","Someone left the whole picnic on the path.","Swipe sideways, up to jump, down to duck","tool_jamjar","race",true,false],
	"dance":["Flower stage","You play the tune, the plushies dance.","Tap a flower when a petal lands on it","tool_dancepad_0","party",true,false],
	"snowfight":["Snowball tea","They throw, they giggle, they melt a little.","Tap a friend to throw. Hold your wall to hide","tool_snowman","party",true,false],
	"angling":["Fishing contest","Melody says she never loses. She does.","Slide the float to a shadow, let go, then draw circles to reel","tool_bobber","party",true,true],
	"chairs":["Musical chairs","One chair too few, as always.","When the music stops, tap a chair","tool_tinychair_0","party",true,false],
	"digging":["Treasure beach","The sand remembers who hid what.","Tap to dig. Warm colours mean close","tool_digshovel","party",true,false]
}
## Prizes. hug_ is bought with tickets; cup_ is won with 30 stars in a game.
const HUGS := {
	"strawberrycow":["Strawberry cow","#FFF1EC",30],"toastcat":["Toast cat","#E9B878",30],"avobear":["Avocado bear","#8FBF6F",35],"sushiseal":["Sushi seal","#EEF3F7",40],
	"moonbear":["Moon bear","#6C74B8",45],"cactushog":["Cactus hedgehog","#7DBE8A",35],"donutdino":["Donut dino","#9BD9C0",50],"lemonlion":["Lemon lion","#FFE27A",45],
	"peachpig":["Peach pig","#FFC2A8",30],"cloudsheep":["Cloud sheep","#FFFFFF",40],"mushfrog":["Toadstool frog","#9CCB7A",40],"cinnasnail":["Cinnamon snail","#E3B07A",35],
	"matchaturtle":["Matcha turtle","#A9CF8E",45],"bobabear":["Boba bear","#D9A679",45],"eggchick":["Sunny egg chick","#FFE07A",25],"pancakepup":["Pancake pup","#EFC07E",45],
	"melonwhale":["Melon whale","#86CDA0",50],"tulipbee":["Tulip bee","#FFD766",40],"puddingcat":["Pudding cat","#FFE3A0",35],"cherrytwins":["Cherry twins","#EE5F6E",35],
	"axolotl":["Rainbow axolotl","#FFC4D6",60],"starfishy":["Starfish pal","#FFB56B",25],"jellyocto":["Jelly octopus","#C9A9F2",50],"popduck":["Popcorn duck","#FFE07A",40],
	"carrotbun":["Carrot bunny","#FFB06B",35],"cocoaowl":["Cocoa owl","#A9775A",45],"wafflefox":["Waffle fox","#F2A25C",50],"conepenguin":["Ice cream penguin","#8FC7E8",45],
	"cornhamster":["Corn hamster","#FFE59A",35],"grapedragon":["Grape dragon","#B79AE8",70],"pumpkitty":["Pumpkin kitty","#FFA24D",40],"pearkoala":["Pear koala","#CFE08A",40],
	"planetpanda":["Planet panda","#F7F7FB",60],"cakecorn":["Cupcake unicorn","#FFF7FB",80],"cocoabison":["Marshmallow yak","#B98A6A",65],
	"mochibunny":["Mochi bunny","#FFFFFF",40],"ramencat":["Ramen cat","#F6D3A8",55],"honeybear":["Honey pot bear","#E3A65C",45],"macaronmouse":["Macaron mouse","#E6DDEB",45],
	"kiwibird":["Kiwi kiwi","#A9805A",40],"blueberrybat":["Blueberry bat","#8596E2",50],"softllama":["Soft serve llama","#FFFDF8",55],"croissantcrab":["Croissant crab","#F08A76",50],
	"pinegator":["Pineapple gator","#8CCB82",55],"teaphant":["Teapot elephant","#B9CBEA",60],"snowmoth":["Snow moth","#FFFBF2",60],"acornsquirrel":["Acorn squirrel","#D98F5A",45],
	"candyseahorse":["Candy seahorse","#8FD8D2",55],"flosspoodle":["Cotton candy poodle","#FFE3EC",60],"mallowghost":["Marshmallow ghost","#FFFDFB",40]
}
const FURNITURE := {"home_claw_cabinet":80,"home_pinball_table":80,"home_hockey_table":75,"home_dance_stage":90,"home_macaron_kart":60,"home_popcorn_cart":65,"home_prize_cabinet":55} # each in four shapes
const CUP_STARS := 30

## What a prize costs in tickets, 0 for a cup.
static func price(id:String)->int:return HUGS[id.substr(4)][2] if id.begins_with("hug_") else FURNITURE.get(id.left(-2),0)
static func locked(id:String,owned:Array)->bool:return FURNITURE.has(id.left(-2)) and "keep:"+id not in owned
static func prize(id:String)->bool:return id.right(1) in "0123" and id.right(2).left(1)=="_" if FURNITURE.has(id.left(-2)) else HUGS.has(id.trim_prefix("hug_")) if id.begins_with("hug_") else id.begins_with("cup_") and GAMES.has(id.trim_prefix("cup_"))
static func pay(stars:int,hard:int,level:int,duo:bool)->int:return 5 if duo else roundi((2+stars*3+level/5)*HARD[hard][2])
