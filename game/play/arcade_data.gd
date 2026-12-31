extends RefCounted
## The little fair: 3D games with 20 levels each, three difficulties, tickets
## and the prize shelf.
const LEVELS := 20
const HARD := [["Easy","Bigger targets, more help",1.],["Normal","Just right",1.5],["Hard","Small targets, no help",2.]]
const GROUPS := {"sport":"Sport","arcade":"Arcade"}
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
	"stack":["Sleepy cat stack","How many naps fit on one cushion?","Tap to drop the next sleepy cat","tool_napcat_0","arcade",true,false]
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
	"planetpanda":["Planet panda","#F7F7FB",60],"cakecorn":["Cupcake unicorn","#FFF7FB",80],"cocoabison":["Marshmallow yak","#B98A6A",65]
}
const CUP_STARS := 30

static func prize(id:String)->bool:return HUGS.has(id.trim_prefix("hug_")) if id.begins_with("hug_") else id.begins_with("cup_") and GAMES.has(id.trim_prefix("cup_"))
static func pay(stars:int,hard:int,level:int,duo:bool)->int:return 5 if duo else roundi((2+stars*3+level/5)*HARD[hard][2])
