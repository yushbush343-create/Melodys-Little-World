extends RefCounted
## Everything Melody can cook, grow, catch and do. Pure data: the 3D pieces are
## sewn by scripts/make_play_things.gd, the rules live in play/playground.gd.
const DIR := "res://assets/play/"

# id: [name, kind, line, steps, garden or pond ingredients]
const DISHES := {
	"strawberry_milk":["Strawberry milk","drink","Pink, sweet and a little frothy.",["chop","pour","mix"],["strawberry"]],
	"hot_cocoa":["Marshmallow cocoa","drink","Three marshmallows. Always three.",["pour","heat","top"],[]],
	"rose_tea":["Rose tea","drink","Smells like the garden after rain.",["heat","pour"],["rose"]],
	"honey_lemonade":["Honey lemonade","drink","Sunny enough to wear a hat for.",["chop","pour","mix"],["lemon"]],
	"berry_smoothie":["Berry smoothie","drink","Two kinds of berry, one big straw.",["chop","mix","top"],["strawberry","blueberry"]],
	"matcha_latte":["Matcha latte","drink","Whisked until it turns into a cloud.",["mix","pour"],[]],
	"boba_tea":["Boba milk tea","drink","Chewy pearls at the bottom.",["heat","pour","mix"],[]],
	"melon_soda":["Melon cream soda","drink","Fizzy green with an ice cream hat.",["pour","top"],["melon"]],
	"orange_juice":["Sunrise juice","drink","Good morning in a glass.",["chop","pour"],["carrot"]],
	"peach_tea":["Peach iced tea","drink","Clinks when you carry it.",["heat","pour"],[]],
	"blueberry_float":["Blueberry float","drink","A purple pond with a cream island.",["pour","top"],["blueberry"]],
	"moon_milk":["Moon milk","drink","For sleepy bunnies only.",["heat","mix"],["lavender"]],
	"shortcake":["Strawberry shortcake","bake","Fluffy layers, one berry on top.",["mix","heat","top"],["strawberry"]],
	"cupcake":["Ribbon cupcake","bake","Frosting taller than the cake.",["mix","heat","top"],[]],
	"macarons":["Macaron tower","bake","Three colours, crisp then soft.",["mix","pour","heat"],[]],
	"heart_cookies":["Heart cookies","bake","Cut out with extra care.",["mix","roll","heat"],[]],
	"cream_puff":["Bunny cream puff","bake","It has ears. It is a choice.",["mix","heat","top"],[]],
	"berry_tart":["Blueberry tart","bake","Shiny berries in a crinkly crust.",["roll","top","heat"],["blueberry"]],
	"pancakes":["Pancake stack","bake","Butter slides, syrup follows.",["mix","pour","heat"],[]],
	"waffle":["Garden waffle","bake","Every square holds syrup.",["mix","heat","top"],["strawberry"]],
	"croissant":["Butter croissant","bake","Rolled up like a sleeping cat.",["roll","roll","heat"],[]],
	"melon_bread":["Melon bread","bake","Turtle shell outside, cloud inside.",["mix","roll","heat"],["melon"]],
	"donut":["Sprinkle donut","bake","The hole is for looking through.",["mix","heat","top"],[]],
	"swiss_roll":["Cloud swiss roll","bake","A blanket made of cake.",["mix","heat","roll"],[]],
	"carrot_cake":["Carrot cake","bake","Vegetables, technically.",["chop","mix","heat"],["carrot"]],
	"apple_pie":["Lattice apple pie","bake","Leave it on the windowsill.",["chop","roll","heat"],[]],
	"pumpkin_pie":["Pumpkin pie","bake","Tastes like orange leaves.",["chop","mix","heat"],["pumpkin"]],
	"onigiri":["Smiley onigiri","meal","Someone is wearing a seaweed coat.",["heat","roll"],["rice"]],
	"omurice":["Heart omurice","meal","A letter written in ketchup.",["chop","heat","top"],["tomato","rice"]],
	"ramen":["Cozy ramen","meal","Steam that fogs up your glasses.",["chop","heat","top"],["carrot"]],
	"bear_curry":["Bunny curry","meal","Rice bunny in a warm bath.",["chop","heat","top"],["potato","carrot","rice"]],
	"tomato_soup":["Tomato soup","meal","Red blanket weather.",["chop","heat","mix"],["tomato"]],
	"sandwich":["Picnic sandwich","meal","Four corners, all of them good.",["chop","top"],["tomato"]],
	"pizza":["Star pizza","meal","Cheese strings count as jump rope.",["roll","top","heat"],["tomato"]],
	"sushi":["Pond sushi","meal","Fresh from today's fishing.",["heat","roll","chop"],["fish","rice"]],
	"bento":["Sakura bento","meal","A tiny garden with a lid.",["chop","heat","top"],["carrot","rice"]],
	"dumplings":["Steamed dumplings","meal","Little purses full of soup.",["chop","roll","heat"],[]],
	"fish_pie":["Golden fish pie","meal","The crust has scales.",["chop","roll","heat"],["fish","potato"]],
	"salad":["Flower salad","meal","Prettier than some bouquets.",["chop","mix","top"],["tomato","carrot"]],
	"parfait":["Rainbow parfait","sweet","Dig down, find a new colour.",["chop","pour","top"],["strawberry","blueberry"]],
	"ice_cream":["Double ice cream","sweet","Eat fast, but not that fast.",["mix","top"],["strawberry"]],
	"pudding":["Wobbly pudding","sweet","Tap the plate. Go on.",["mix","heat","pour"],[]],
	"mochi":["Bunny mochi","sweet","Too round to be sad.",["mix","roll"],["rice"]],
	"jelly":["Flower jelly","sweet","A blossom caught in a wobble.",["heat","pour","top"],["rose"]],
	"dango":["Three-colour dango","sweet","Pink first. Those are the rules.",["mix","roll","heat"],["rice"]],
	"cloud_latte":["Cloud latte","drink","The foam hums if you hold it close.",["pour","heat","mix"],[]],
	"butterfly_pea":["Butterfly pea fizz","drink","Blue, then shy, then violet.",["chop","pour","mix"],["lemon"]],
	"watermelon_punch":["Watermelon punch","drink","The bowl is also the snack.",["chop","mix","pour"],["melon"]],
	"galaxy_soda":["Galaxy soda","drink","Comes with its own small planet.",["pour","mix","top"],["blueberry"]],
	"pretzel_heart":["Heart pretzel","bake","It is hugging itself.",["mix","roll","heat"],[]],
	"bee_cake":["Busy bee cake","bake","Striped, sweet and slightly buzzing.",["mix","heat","top"],["sunflower"]],
	"snail_roll":["Snail roll","bake","Never in a hurry. Always on time.",["roll","heat","top"],[]],
	"mushroom_puffs":["Mushroom puffs","meal","Three tiny houses for your tummy.",["chop","mix","heat"],["potato"]],
	"stargazy_tart":["Stargazer tart","bake","Make a wish on every slice.",["roll","mix","heat"],["blueberry"]],
	"rainbow_crepe":["Rainbow crepe cake","bake","Eight layers. Nobody eats just one.",["mix","heat","top"],["strawberry"]],
	"panda_buns":["Panda buns","meal","They look up at you. Be strong.",["mix","roll","heat"],["rice"]],
	"lantern_soup":["Lantern soup","meal","Glows a little on its own.",["chop","heat","top"],["tomato","carrot"]],
	"seashell_pasta":["Seashell pasta","meal","You can hear the sea in it.",["heat","mix","top"],["tomato"]],
	"cloud_stew":["Cloud dumpling stew","meal","The dumplings drift. Let them.",["chop","mix","heat"],["carrot","potato"]],
	"taco_garden":["Garden taco","meal","Somebody planted flowers in lunch.",["chop","heat","top"],["tomato"]],
	"hedgehog_rice":["Hedgehog rice","meal","Friendly prickles made of almonds.",["heat","mix","top"],["rice"]],
	"unicorn_sundae":["Unicorn sundae","sweet","The horn is the best bite.",["mix","top"],["strawberry"]],
	"peach_bun":["Peach pillow bun","sweet","Soft enough to nap on.",["mix","roll","heat"],[]],
	"jewel_jelly":["Jewel jelly","sweet","Every side is another colour.",["mix","pour","top"],["lemon","blueberry"]],
	"moon_cake":["Moon rabbit cake","sweet","The pattern is a map of the way home.",["roll","heat"],["pumpkin"]]
}
const DISH_KINDS := {"drink":"Drinks","bake":"Baking","meal":"Meals","sweet":"Sweets"}

# id: [name, colour, seconds from watered to the next stage, harvest]
const CROPS := {
	"strawberry":["Strawberry","#EE5B73",40,3],"blueberry":["Blueberry","#6E7FCB",45,4],"carrot":["Carrot","#F2944D",35,2],
	"tomato":["Tomato","#E9584C",45,3],"potato":["Potato","#D3A86F",50,3],"pumpkin":["Pumpkin","#EE9A45",90,1],
	"melon":["Melon","#A6D58B",90,1],"lemon":["Lemon","#F6D75B",60,3],"rice":["Rice","#E8D08A",50,4],
	"rose":["Rose","#E57A95",55,2],"lavender":["Lavender","#A48AD0",45,3],"sunflower":["Sunflower","#F4C03F",60,1],
	"tulip":["Tulip","#F291A8",40,2],"starflower":["Starflower","#8FB8F0",120,1]
}

# id: [name, body, main colour, second colour, how rare 1-4, line]
const FISH := {
	"peach_guppy":["Peach guppy","round","#F9B08F","#FFE6D2",1,"Blushes when caught."],
	"mint_minnow":["Mint minnow","long","#8FD6BC","#E8FFF4",1,"Smells faintly of toothpaste."],
	"button_carp":["Button carp","round","#E9A15B","#FFF1D8",1,"Four holes, very neat."],
	"ribbon_eel":["Ribbon eel","long","#F391B4","#FFE1EC",2,"Already tied in a bow."],
	"cloud_puffer":["Cloud puffer","puff","#DCE8F8","#FFFFFF",2,"Drifts when nobody looks."],
	"berry_betta":["Berry betta","fancy","#C85A86","#F7B4CC",2,"Wears a gown to breakfast."],
	"honey_koi":["Honey koi","long","#F4B63F","#FFF6E2",2,"Moves slowly, like syrup."],
	"lemon_disc":["Lemon disc","tall","#F6DC5C","#FFF9CF",1,"Sour before noon."],
	"violet_tang":["Violet tang","tall","#9A86D8","#E2D9FF",2,"Reads poetry to the weeds."],
	"patch_goby":["Patchwork goby","round","#89B4DE","#F6C6D6",2,"Mended twice, still swims."],
	"jelly_drop":["Jelly drop","jelly","#F5B6D6","#FFE9F5",3,"Says bloop, means hello."],
	"tea_turtle":["Teacup turtle","turtle","#86BF8D","#FFEBC4",3,"Carries its own saucer."],
	"star_ray":["Starlight ray","ray","#5D6FB7","#FFE79A",3,"Holds six wishes."],
	"bubble_crab":["Bubble crab","crab","#F0806F","#FFD8C6",3,"Pinches only socks."],
	"moon_koi":["Moon koi","fancy","#F4F1FF","#B9B4F0",4,"Only surfaces for good singing."],
	"rainbow_trout":["Rainbow queen","fancy","#FF9CB8","#9AE0E8",4,"Every scale is a different day."]
}

# Toys to throw about: [name, main colour, solid shape, radius in metres, bounce, kilos, gravity].
const TOYS := {
	"ball":["Beach ball","#F28BA6","ball",.13,.82,.30,.75],"star":["Star cushion","#F6CF6B","box",.12,.35,.40,1.],"duck":["Rubber duck","#FFD75E","ball",.10,.55,.35,1.],
	"jelly":["Wobbly jelly","#F79AA8","ball",.10,.90,.50,1.],"balloon":["Balloon","#F28BA6","ball",.14,.50,.06,-.035],"marshmallow":["Marshmallow","#FFFDF8","box",.09,.65,.25,1.],
	"block":["Toy block","#9BD9C0","box",.075,.25,.50,1.],"bear":["Tiny teddy","#C99A6E","ball",.11,.30,.45,1.],"donut":["Donut cushion","#F28BA6","box",.10,.40,.40,1.],
	"cloud":["Little cloud","#DCEBFA","ball",.10,.45,.10,.16],"mushroom":["Mushroom","#EE5F6E","ball",.10,.60,.40,1.],"drop":["Water drop","#8CCBEF","ball",.095,.88,.40,1.],
	# From the heart shop; the word before the _ is what a tap does (play/toys.gd).
	"globe_whale":["Whale song globe","#7FB2E5","ball",.165,.20,.60,1.],"globe_bunny":["Bunny meadow globe","#9ED6A8","ball",.165,.20,.60,1.],"globe_rocket":["Little rocket globe","#7F83CF","ball",.165,.20,.60,1.],"globe_penguin":["Penguin snow globe","#9CCBEA","ball",.165,.20,.60,1.],"globe_frog":["Lily pond globe","#7FC6A4","ball",.165,.20,.60,1.],"globe_cat":["Sleepy cat globe","#F2A7B5","ball",.165,.20,.60,1.],"globe_rainbow":["Rainbow globe","#F7C873","ball",.165,.20,.60,1.],"globe_honey":["Honey bear globe","#E9B15C","ball",.165,.20,.60,1.],
	"lamp_moon":["Sleepy moon light","#FFE08A","ball",.150,.30,.45,1.],"lamp_jar":["Jar of stars","#8FC7F2","ball",.150,.30,.45,1.],"lamp_toadstool":["Toadstool light","#EF7285","ball",.150,.30,.45,1.],"lamp_jelly":["Jellyfish light","#C9A9F2","ball",.150,.30,.45,1.],"lamp_tulip":["Tulip light","#F79BB6","ball",.150,.30,.45,1.],"lamp_ghost":["Shy ghost light","#F3EEFF","ball",.150,.30,.45,1.],"lamp_lantern":["Festival lantern","#FF9C7A","ball",.150,.30,.45,1.],"lamp_cloud":["Rainy cloud light","#CFE4FA","ball",.150,.30,.45,1.],
	"tune_pony":["Carousel music box","#F7A9B8","box",.143,.15,.70,1.],"tune_bunny":["Dancing bunny box","#C7B2EE","box",.143,.15,.70,1.],"tune_bird":["Songbird box","#9BD9C0","box",.143,.15,.70,1.],"tune_teacup":["Teacup waltz box","#F6CF8B","box",.143,.15,.70,1.],"tune_duck":["Duck pond box","#8CC8EC","box",.143,.15,.70,1.],"tune_star":["Shooting star box","#8186CE","box",.143,.15,.70,1.],"tune_rose":["Rose garden box","#F2869F","box",.143,.15,.70,1.],"tune_planet":["Planet lullaby box","#F7B08A","box",.143,.15,.70,1.],
	"plush_strawberry":["Strawberry squeaker","#F0566F","ball",.165,.62,.25,1.],"plush_boba":["Boba squeaker","#D9A679","ball",.165,.62,.25,1.],"plush_croissant":["Croissant squeaker","#E3A45C","ball",.165,.62,.25,1.],"plush_dango":["Dango squeaker","#FFB9CC","ball",.165,.62,.25,1.],"plush_pudding":["Pudding squeaker","#FFDF8E","ball",.165,.62,.25,1.],"plush_peach":["Peach squeaker","#FFB59A","ball",.165,.62,.25,1.],"plush_pumpkin":["Pumpkin squeaker","#FF9A4D","ball",.165,.62,.25,1.],"plush_frog":["Frog squeaker","#8FD088","ball",.165,.62,.25,1.],
	"wind_duck":["Wind-up duck","#F28BA6","box",.128,.20,.45,1.],"wind_snail":["Wind-up snail","#9BD9C0","box",.128,.20,.45,1.],"wind_penguin":["Wind-up penguin","#F6CF6B","box",.128,.20,.45,1.],"wind_whale":["Wind-up whale","#C9B0EE","box",.128,.20,.45,1.],"wind_rocket":["Wind-up rocket","#EE5F6E","box",.128,.20,.45,1.],"wind_goldfish":["Wind-up goldfish","#8CC8EC","box",.128,.20,.45,1.],"wind_bee":["Wind-up bee","#A5DD9A","box",.128,.20,.45,1.],"wind_acorn":["Wind-up acorn","#F9B27A","box",.128,.20,.45,1.],
	"pop_bubbles":["Bubble whale","#8CC8EC","box",.150,.20,.60,1.],"pop_confetti":["Confetti cracker","#F28BA6","box",.150,.20,.60,1.],"pop_petals":["Petal basket","#D9A468","box",.150,.20,.60,1.],"pop_hearts":["Heart fountain","#F9C4CF","box",.150,.20,.60,1.],"pop_snow":["Snow cloud maker","#BFDDF5","box",.150,.20,.60,1.],"pop_stars":["Star wand stand","#C9B0EE","box",.150,.20,.60,1.],"pop_leaves":["Autumn acorn horn","#E59A5B","box",.150,.20,.60,1.],"pop_notes":["Singing gramophone","#F6CF6B","box",.150,.20,.60,1.],
	"globe_fair_newyear":["First Light globe","#F6CF6B","ball",.165,.20,.60,1.],
	"globe_fair_mitten":["Lost Mitten globe","#E9586B","ball",.165,.20,.60,1.],
	"globe_fair_hearts":["Heart Post globe","#F0566F","ball",.165,.20,.60,1.],
	"globe_fair_books":["Open Book globe","#8E7BE0","ball",.165,.20,.60,1.],
	"globe_fair_blossom":["Blossom Picnic globe","#FFC2D6","ball",.165,.20,.60,1.],
	"globe_fair_egg":["Hide and Egg globe","#FFD35C","ball",.165,.20,.60,1.],
	"globe_fair_rain":["Puddle Parade globe","#7FC6E8","ball",.165,.20,.60,1.],
	"globe_fair_tea":["Grand Tea globe","#F7B8C8","ball",.165,.20,.60,1.],
	"globe_fair_bubbles":["Bubble Bath globe","#CDEBFA","ball",.165,.20,.60,1.],
	"globe_fair_star":["Wish Star globe","#5C61B8","ball",.165,.20,.60,1.],
	"globe_fair_icecream":["Melting globe","#FFB7C9","ball",.165,.20,.60,1.],
	"globe_fair_splash":["Splash and Bubbles globe","#7FB2E5","ball",.165,.20,.60,1.],
	"globe_fair_train":["Little Train globe","#E9586B","ball",.165,.20,.60,1.],
	"globe_fair_harvest":["Big Pumpkin Fair globe","#FF9A3D","ball",.165,.20,.60,1.],
	"globe_fair_mushroom":["Mushroom Ball globe","#E9394F","ball",.165,.20,.60,1.],
	"globe_fair_boo":["Gentle Ghost globe","#8E7BE0","ball",.165,.20,.60,1.],
	"globe_fair_lantern":["Bread Lantern globe","#F2C98A","ball",.165,.20,.60,1.],
	"globe_fair_toys":["Toy Parade globe","#F0566F","ball",.165,.20,.60,1.],
	"globe_fair_flower":["Winter Bloom globe","#F4F1FF","ball",.165,.20,.60,1.],
	"globe_fair_cosy":["Cosy Lights globe","#5F9A6A","ball",.165,.20,.60,1.],
	# From the prize shelf of the little fair (play/arcade_data.gd).
	"hug_strawberrycow":["Strawberry cow plush","#FFF1EC","ball",.165,.62,.25,1.],
	"hug_toastcat":["Toast cat plush","#E9B878","ball",.165,.62,.25,1.],
	"hug_avobear":["Avocado bear plush","#8FBF6F","ball",.165,.62,.25,1.],
	"hug_sushiseal":["Sushi seal plush","#EEF3F7","ball",.165,.62,.25,1.],
	"hug_moonbear":["Moon bear plush","#6C74B8","ball",.165,.62,.25,1.],
	"hug_cactushog":["Cactus hedgehog plush","#7DBE8A","ball",.165,.62,.25,1.],
	"hug_donutdino":["Donut dino plush","#9BD9C0","ball",.165,.62,.25,1.],
	"hug_lemonlion":["Lemon lion plush","#FFE27A","ball",.165,.62,.25,1.],
	"hug_peachpig":["Peach pig plush","#FFC2A8","ball",.165,.62,.25,1.],
	"hug_cloudsheep":["Cloud sheep plush","#FFFFFF","ball",.165,.62,.25,1.],
	"hug_mushfrog":["Toadstool frog plush","#9CCB7A","ball",.165,.62,.25,1.],
	"hug_cinnasnail":["Cinnamon snail plush","#E3B07A","ball",.165,.62,.25,1.],
	"hug_matchaturtle":["Matcha turtle plush","#A9CF8E","ball",.165,.62,.25,1.],
	"hug_bobabear":["Boba bear plush","#D9A679","ball",.165,.62,.25,1.],
	"hug_eggchick":["Sunny egg chick plush","#FFE07A","ball",.165,.62,.25,1.],
	"hug_pancakepup":["Pancake pup plush","#EFC07E","ball",.165,.62,.25,1.],
	"hug_melonwhale":["Melon whale plush","#86CDA0","ball",.165,.62,.25,1.],
	"hug_tulipbee":["Tulip bee plush","#FFD766","ball",.165,.62,.25,1.],
	"hug_puddingcat":["Pudding cat plush","#FFE3A0","ball",.165,.62,.25,1.],
	"hug_cherrytwins":["Cherry twins plush","#EE5F6E","ball",.165,.62,.25,1.],
	"hug_axolotl":["Rainbow axolotl plush","#FFC4D6","ball",.165,.62,.25,1.],
	"hug_starfishy":["Starfish pal plush","#FFB56B","ball",.165,.62,.25,1.],
	"hug_jellyocto":["Jelly octopus plush","#C9A9F2","ball",.165,.62,.25,1.],
	"hug_popduck":["Popcorn duck plush","#FFE07A","ball",.165,.62,.25,1.],
	"hug_carrotbun":["Carrot bunny plush","#FFB06B","ball",.165,.62,.25,1.],
	"hug_cocoaowl":["Cocoa owl plush","#A9775A","ball",.165,.62,.25,1.],
	"hug_wafflefox":["Waffle fox plush","#F2A25C","ball",.165,.62,.25,1.],
	"hug_conepenguin":["Ice cream penguin plush","#8FC7E8","ball",.165,.62,.25,1.],
	"hug_cornhamster":["Corn hamster plush","#FFE59A","ball",.165,.62,.25,1.],
	"hug_grapedragon":["Grape dragon plush","#B79AE8","ball",.165,.62,.25,1.],
	"hug_pumpkitty":["Pumpkin kitty plush","#FFA24D","ball",.165,.62,.25,1.],
	"hug_pearkoala":["Pear koala plush","#CFE08A","ball",.165,.62,.25,1.],
	"hug_planetpanda":["Planet panda plush","#F7F7FB","ball",.165,.62,.25,1.],
	"hug_cakecorn":["Cupcake unicorn plush","#FFF7FB","ball",.165,.62,.25,1.],
	"hug_cocoabison":["Marshmallow yak plush","#B98A6A","ball",.165,.62,.25,1.],
	"cup_golf":["Teacup golf cup","#F6CF6B","box",.150,.20,.60,1.],
	"cup_bowling":["Penguin bowling cup","#A9C8F5","box",.150,.20,.60,1.],
	"cup_basket":["Frog hoops cup","#9CCB7A","box",.150,.20,.60,1.],
	"cup_rings":["Bunny ear rings cup","#C7B2EE","box",.150,.20,.60,1.],
	"cup_archery":["Moon archery cup","#7F83CF","box",.150,.20,.60,1.],
	"cup_soccer":["Cat in goal cup","#FFB56B","box",.150,.20,.60,1.],
	"cup_pingpong":["Pancake ping pong cup","#EFC07E","box",.150,.20,.60,1.],
	"cup_hockey":["Macaron hockey cup","#F28BA6","box",.150,.20,.60,1.],
	"cup_claw":["Cloud claw cup","#BFDDF5","box",.150,.20,.60,1.],
	"cup_balloons":["Balloon zoo cup","#EE8FB0","box",.150,.20,.60,1.],
	"cup_marble":["Marble brook cup","#7FC6A4","box",.150,.20,.60,1.],
	"cup_pinball":["Moon pinball cup","#EE5F6E","box",.150,.20,.60,1.],
	"cup_coins":["Coin waterfall cup","#F6B26B","box",.150,.20,.60,1.],
	"cup_ducks":["Duck pond cup","#FFD75E","box",.150,.20,.60,1.],
	"cup_stack":["Sleepy cat stack cup","#C9A9F2","box",.150,.20,.60,1.]
}
const TOYS_MAX := 24
const TOOLS := ["golfgreen","golfcup","golfcane","golfjelly","golfmill","strawball","lane","penguin","snowball","frog","peach","earbunny","ring_0","ring_1","ring_2","ring_3","arrow","moontarget","sleepcloud","goal","keeper","hedgehog","melonball","pongtable","paddle_0","paddle_1","rink","mallet_0","mallet_1","puck","clawcloud","clawcase","zoo_0","zoo_1","zoo_2","zoo_3","zoo_4","zoo_5","beeballoon","marbleboard","leaframp","hopper","pail_0","pail_1","pail_2","pail_3","pinboard","shroom","ladle","starlamp","coinboard","faircoin","piggy","pondduck_0","pondduck_1","fairpond","hookring","napcat_0","napcat_1","napcat_2","napcat_3","napcushion","table","board","knife","bowl","spoon","jug","glass","pan","stove","pin","can","sponge","rod","bobber","tub","tray","petbath","petsponge","petshower","petbrush","petbubble","teacup","kettle","bun_0","bun_1","bun_2","basket","vase_0","vase_1","book_0","book_1","book_2","book_3","book_4","book_5","book_end","trolley","trunk_0","trunk_1","trunk_2","trunk_3","mailbag","envelope","burrow","lily","pen","snowhat","bathtub","rocket","wheel_foot","wheel_ring","cabin_0","cabin_1","cabin_2","beacon","jobsign","token_newyear","token_mitten","token_hearts","token_books","token_blossom","token_egg","token_rain","token_tea","token_bubbles","token_star","token_icecream","token_splash","token_train","token_harvest","token_mushroom","token_boo","token_lantern","token_toys","token_flower","token_cosy"]

# What each kind of furniture lets her do: [id, button, what it is, argument].
# pose: she goes and does it until told to move. move: one emote, a burst and a
# line. open: a screen. toggle: the item's own moving part.
const USES := {
	"petbasket":[["nap","Pet nap","pet","bed"],["sit","Pet sits here","pet","perch"]],
	"pethouse":[["nap","Pet nap","pet","bed"],["sit","Pet sits here","pet","perch"]],
	"pettree":[["climb","Climb up","pet","perch"],["nap","Nap up high","pet","bed"]],
	"pettunnel":[["run","Run through","pet","tunnel"]],
	"petbowls":[["feed","Give a treat","pet","bowl"]],
	"petbath":[["wash","Bath time","pet","bath"]],
	"shower":[["shower","Take a shower","pose","shower"],["run","Water on or off","run",""],["scrub","Scrub the tiles","open","clean:tub"]],
	"toilet":[["sit","Sit down","pose","sit"],["flush","Flush","run",""],["scrub","Scrub it","open","clean:tub"]],
	"basin":[["run","Water on or off","run",""],["hands","Wash her paws","wash",""],["shine","Wipe it clean","open","clean:mirror"]],
	"washer":[["run","Start or stop","run",""],["fold","Fold the laundry","move",["folding","sparkle","Warm, and only one sock short."]],["ride","Sit on the spin","pose","kick"]],
	"bunk":[["nap","Nap on top","pose","lie"],["bounce","Bounce!","pose","bounce"],["story","Bedtime story","move",["reading","star","The moon came down to borrow a blanket."]]],
	"vending":[["treat","Get a treat","treat",""],["snack","See the food","open","pantry"],["toy","Get a toy","gift",""]],
	"hammock":[["swing","Lie and swing","pose","hammock"],["read","Read a book","move",["reading","petal","Page one. Zzz."]]],
	"sofa":[["sit","Sit down","pose","sit"],["toes","Kick her feet","pose","kick"],["nap","Nap on it","pose","lie"],["fight","Pillow fight","move",["play_ball","feather","Direct hit! Fluff everywhere."]]],
	"beanbag":[["sit","Flop down","pose","sit"],["bounce","Bounce!","pose","bounce"]],
	"tv":[["run","TV on or off","run",""],["dance","Dance along","move",["disco","note","This is her favourite show."]],["play","Play a game","open","arcade"]],
	"gramophone":[["run","Music on or off","run",""],["dance","Dance to it","move",["dance","note","One, two, three, one, two, three."]]],
	"fireplace":[["run","Light the fire","run",""],["warm","Warm her paws","move",["cuddle","heart","Toasty from ears to toes."]],["toast","Toast a marshmallow","open","cook:sweet"]],
	"aquarium":[["feed","Feed the fish","run",""],["look","Look closer","move",["tiptoe_peek","bubble","One of them blinked. Fish do not blink."]],["shine","Clean the glass","open","clean:mirror"]],
	"piano":[["play","Play the piano","open","piano"],["tune","Let her play","tune",""]],
	"arcade":[["play","Play a game","open","arcade"],["run","Screen on or off","run",""]],
	"slide":[["ride","Down the slide!","slide",""],["again","Three times!","slide","3"]],
	"trampoline":[["bounce","Bounce!","pose","bounce"],["drop","Drop a toy on it","gift",""]],
	"pony":[["ride","Ride the pony","pose","ride"],["pat","Pat its nose","move",["nose_boop","heart","The pony likes you."]]],
	"tent":[["hide","Sit inside","pose","sit_floor"],["story","Ghost story","move",["reading","star","And the ghost said: boo-hoo, I lost my tea."]],["peek","Peekaboo","move",["peekaboo","heart","Peek... a... boo!"]]],
	"ballpit":[["dive","Jump in","pose","bath_balls"],["throw","Throw the balls","gift",""]],
	"candy":[["turn","Turn the knob","treat",""],["guess","Play Shell shuffle","open","game:shells"]],
	"telescope":[["look","Look at the stars","stars",""],["point","Point at one","move",["salute","star","That one is hers. She named it Pudding."]]],
	"bed":[["nap","Take a nap","pose","lie"],["bounce","Bounce!","pose","bounce"],["story","Bedtime story","move",["reading","star","Once upon a time, a teapot learned to fly."]]],
	"crib":[["rock","Rock it gently","move",["gentle_sway","note","Hush now, little teddy."]],["tuck","Tuck teddy in","move",["hug_teddy","heart","Good night, teddy."]]],
	"wardrobe":[["dress","Change clothes","open","dress"],["toggle","Open or close","toggle",""],["hide","Hide inside","move",["peekaboo","star","Where did she go? There she is!"]]],
	"cupboard":[["pantry","See the food","open","pantry"],["toggle","Open or close","toggle",""],["tidy","Tidy the shelves","open","clean:shelf"]],
	"towels":[["fold","Fold the towels","move",["folding","sparkle","Corners to corners."]],["toggle","Open or close","toggle",""]],
	"chest":[["rummage","Rummage inside","find",""],["toggle","Open or close","toggle",""],["dust","Dust it","open","clean:shelf"]],
	"vanity":[["style","Change her look","open","dress"],["spritz","Spritz perfume","move",["smell_flower","petal","Rose, vanilla and a bit of cloud."]],["smile","Practise a smile","move",["wink","heart","Looking lovely!"]]],
	"seat":[["sit","Sit down","pose","sit"],["snack","Have a snack","open","pantry"],["toes","Kick her feet","pose","kick"]],
	"swing":[["swing","Swing","pose","swing"],["sit","Sit quietly","pose","sit"]],
	"fridge":[["snack","Pick a snack","open","pantry"],["drink","Make a drink","open","cook:drink"],["toggle","Open or close","toggle",""]],
	"oven":[["bake","Bake something","open","cook:bake"],["cook","Cook a meal","open","cook:meal"],["toggle","Open or close","toggle",""]],
	"sink":[["run","Water on or off","run",""],["wash","Wash the dishes","open","clean:dishes"],["splash","Splash about","move",["giggle","drop","Splish! Everyone is wet."]],["hands","Wash her paws","wash",""]],
	"table":[["eat","Set the table","open","pantry"],["write","Write in the notebook","open","notebook"],["play","Play a table game","open","arcade"]],
	"desk":[["draw","Paint a picture","open","paint"],["write","Write in the notebook","open","notebook"],["craft","Make something","move",["crafting","star","A paper crown. Fits perfectly."]]],
	"shelf":[["read","Read a book","move",["reading","star","Chapter one: the brave little button."]],["dust","Dust the shelf","open","clean:shelf"],["quiz","Play Sweet pairs","open","game:pairs"]],
	"cook":[["cook","Cook something","open","cook:meal"],["drink","Make a drink","open","cook:drink"],["stir","Give it a stir","move",["stir_bowl","steam","Smells ready. Nearly."]]],
	"cookie":[["cookie","Sneak a cookie","move",["berry_bite","crumb","Nobody saw that."]],["bake","Bake more","open","cook:bake"]],
	"fold":[["toggle","Fold or unfold","toggle",""],["cook","Cook here","open","cook:meal"]],
	"cup":[["sip","Take a sip","move",["sip_tea","steam","Just the right warm."]],["brew","Make a new drink","open","cook:drink"]],
	"plate":[["eat","Fill it up","open","pantry"],["spin","Spin the plate","move",["ta_da","star","Not one crumb dropped."]]],
	"cake":[["slice","Eat a slice","move",["berry_bite","crumb","Just a small slice. Another small slice."]],["bake","Bake a cake","open","cook:bake"],["tower","Play Cake tower","open","game:tower"]],
	"tub":[["bath","Bubble bath","pose","bath"],["run","Water on or off","run",""],["pop","Play Bubble pop","open","game:bubbles"],["scrub","Scrub the tub","open","clean:tub"]],
	"basket":[["rummage","Rummage inside","find",""],["toggle","Open or close","toggle",""],["laundry","Fold the laundry","move",["folding","sparkle","Warm from the sun."]]],
	"ladder":[["towel","Hug a warm towel","move",["cuddle","heart","Warm as toast."]],["climb","Peek from the top","move",["tiptoe_peek","star","The air is different up here."]]],
	"bottle":[["spritz","Spritz!","move",["smell_flower","petal","Tiny cloud of roses."]],["bubbles","Blow bubbles","move",["blow_bubbles","bubble","That one looks like a whale."]]],
	"rug":[["dance","Dance on it","move",["dance","note","One, two, twirl!"]],["sit","Sit on it","pose","sit_floor"],["beat","Shake out the dust","open","clean:rug"]],
	"path":[["hop","Play hopscotch","move",["hop","star","One foot, two feet, one foot!"]],["cloud","Play Cloud hop","open","game:hop"]],
	"bear":[["hug","Big hug","move",["hug_teddy","heart","Teddy hugs back. A bit."]],["seek","Hide and seek","seek",""],["whisper","Tell a secret","move",["giggle","heart","Teddy will never tell."]]],
	"tower":[["stack","Play Cake tower","open","game:tower"],["knock","Knock it over","move",["oops","star","It was like that already."]]],
	"dollhouse":[["peek","Peek inside","move",["tiptoe_peek","star","Someone tiny waved."]],["maze","Play Teapot maze","open","game:maze"]],
	"pram":[["push","Take teddy for a walk","move",["gentle_sway","heart","Round the room, twice."]],["tuck","Tuck the blanket","move",["folding","heart","Snug."]]],
	"easel":[["paint","Paint a picture","open","paint"],["gallery","See the gallery","open","gallery"],["puzzle","Play Picture puzzle","open","game:slide"]],
	"book":[["write","Write in it","open","notebook"],["read","Read a page","move",["read_letter","star","A pressed flower fell out."]]],
	"sign":[["note","Write a note","open","notebook"],["point","Point the way","move",["salute","star","This way to the biscuits."]]],
	"gazebo":[["dance","Dance inside","move",["twirl","petal","The petals dance too."]],["picnic","Have a picnic","open","pantry"],["sit","Sit in the shade","pose","sit_floor"]],
	"fountain":[["run","Water on or off","run",""],["wish","Make a wish","wish",""],["splash","Splash about","move",["giggle","drop","Cold! Good, but cold."]],["fish","Try fishing","open","fish"]],
	"bridge":[["fish","Fish from the bridge","open","fish"],["look","Look over the edge","move",["tiptoe_peek","drop","A fish looked back."]]],
	"arch":[["photo","Take a photo","photo",""],["smell","Smell the roses","move",["smell_flower","petal","Every rose is a bit different."]]],
	"fence":[["lean","Lean and watch","move",["daydream","petal","A butterfly went past."]],["paint","Fix the paint","open","clean:fence"]],
	"plant":[["garden","Plant and pick","open","garden"],["water","Water everything here","water",""],["smell","Smell it","move",["smell_flower","petal","Green and sweet."]]],
	"pond":[["fish","Go fishing","open","fish"],["feed","Feed the fish","move",["give_gift","drop","Ten little mouths. Gulp!"]],["skip","Skip a stone","move",["play_ball","drop","Four skips! A record."]]],
	"mail":[["post","Read the post","open","mail"],["send","Send a letter","move",["paper_plane","heart","Off it goes."]]],
	"hedge":[["hide","Hide behind it","move",["peekaboo","leaf","The hedge giggled."]],["trim","Trim the leaves","open","clean:hedge"],["garden","Plant beside it","open","garden"]],
	"frame":[["hang","Hang a painting","hang",""],["admire","Admire it","move",["think","star","It gets better the longer you look."]]],
	"clock":[["time","What time is it?","clock",""],["wind","Wind it up","move",["nod_yes","note","Tick. Tock. Tick."]]],
	"mirror":[["style","Change her look","open","dress"],["face","Make a silly face","move",["pout","star","The mirror did it first."]],["shine","Wipe it clean","open","clean:mirror"]],
	"rail":[["dress","Change clothes","open","dress"],["hat","Tidy the pegs","move",["hood_adjust","sparkle","Everything on its own peg."]]],
	"window":[["toggle","Open or close","toggle",""],["look","Look outside","move",["look_around","petal","Pink trees, all the way down."]],["shine","Clean the glass","open","clean:mirror"]],
	"lamp":[["toggle","Switch on or off","toggle",""],["shadow","Shadow puppets","move",["wave","star","A rabbit! No, a different rabbit."]],["dark","Dim the whole room","lights",""]],
	"pillow":[["hug","Hug it","move",["cuddle","heart","Squish."]],["sit","Sit on it","pose","sit_floor"],["fight","Pillow fight","move",["play_ball","feather","Feathers everywhere!"]]],
	"screen":[["peek","Peekaboo","move",["peekaboo","heart","Peek... a... boo!"]],["dress","Change clothes","open","dress"]],
	"cart":[["serve","Serve something","open","pantry"],["roll","Take it for a spin","move",["giggle","star","Tea is coming through!"]]],
	"jewels":[["dress","Try things on","open","dress"],["sort","Play Shell shuffle","open","game:shells"],["shine","Polish a ring","move",["paw_groom","sparkle","Shiny!"]]],
	"threads":[["craft","Sew a button","move",["crafting","star","Button number one hundred."]],["sort","Play Candy swap","open","game:swap"]]
}
# Catalog kinds and the first forty pieces, by the use above.
const KINDS := {"canopy":"bed","chair":"seat","round":"table","pot":"cook","jar":"cookie","circle":"rug","curtain":"window","blind":"window","lantern":"lamp","partition":"screen"}
const FIRST_FORTY := {
	"ribbon_stool":"seat","scallop_dresser":"wardrobe","petal_bed":"bed","sewing_desk":"desk","tea_table":"table","window_bench":"seat","bentwood_chair":"seat",
	"blush_bookcase":"shelf","tulip_stand":"table","berry_cushion":"pillow","star_pillow":"pillow","patchwork_rug":"rug","folded_quilt":"pillow","honey_basket":"basket",
	"ribbon_trunk":"chest","hatbox":"jewels","sewing_caddy":"threads","letter_rack":"mail","buttercup_lamp":"lamp","mushroom_lamp":"lamp","reading_floor_lamp":"lamp",
	"tea_cup":"cup","teapot":"cook","cake_stand":"cake","strawberry_clock":"clock","milk_bottle":"cup","notebook":"book","jewelry_box":"jewels","perfume_bottle":"bottle",
	"spool_tray":"threads","daisy_pot":"plant","tulip_planter":"plant","succulent_bowl":"plant","fern_pot":"plant","embroidery_hoop":"frame","heart_clock":"clock",
	"scallop_shelf":"shelf","botanical_frame":"frame","postcard_garland":"mail","peg_rail":"rail"
}

static func use_of(def:Dictionary)->String:
	if FIRST_FORTY.has(def.id):return FIRST_FORTY[def.id]
	var kind:String=def.get("kind","")
	var id:=str(def.id)
	if kind=="cabinet":return {"Kitchen":"cupboard","Bathroom":"towels"}.get(def.category,"wardrobe")
	if kind=="shelf" and def.category=="Kitchen":return "cupboard"
	if "craft_desk" in id:return "desk"
	if "yarn" in id or "thread" in id or "sewing" in id:return "threads"
	if "cosmetic" in id or "ring_tray" in id:return "jewels"
	return KINDS.get(kind,kind)

## The buttons for one catalog piece. A part that cannot move offers no toggle.
static func uses(def:Dictionary)->Array:
	return USES.get(use_of(def),[]).filter(func(row):return row[2]!="toggle" or def.get("interactive","none")!="none")

# Little things that turn up in drawers and baskets.
const FINDS := ["a button shaped like a moon","a peppermint, still wrapped","one tiny mitten","a ticket to yesterday's circus","a smooth pink pebble","a ribbon that smells of vanilla","a key that fits nothing","a paper star with a wish inside","a very small spoon","a feather from a polite pigeon","half a map of the garden","a note that says: you are doing great"]
const LETTERS := [
	["Auntie Rose","The kettle misses you. Come for tea when the lamps are lit. I baked too much again, on purpose."],
	["The chick next door","PEEP. That is all. Also I found your left mitten. PEEP."],
	["Grandpa Bunny","I planted a button to see if a coat would grow. Nothing yet. I will water it again tomorrow."],
	["The moon","I saw your light on last night. It looked warm in there. Sleep well."],
	["Captain Duck","We sailed the big pond and back. There were waves! Two of them!"],
	["The baker's cat","The strawberry tart was like that when I got here. Please tell them."],
	["A quiet friend","I am not good at letters. I drew you a flower instead, and then I ate it. It was a cookie."],
	["Cousin Clover","Can you teach me the twirl? I keep ending up in the hedge."],
	["The postman","This one is from me. I just think you have a nice letterbox."],
	["Your future self","You were right about the wallpaper. Keep the big cushion."],
	["The garden","Thank you for the water. The carrots say hello. They are shy, so I am writing for them."],
	["Little Cloud","I rained on your washing. Sorry! I will come back with sun."]
]
# Small daily wishes: [what counts, how many, words].
const WISHES := [["cook",1,"Cook something tasty"],["eat",2,"Share two snacks with Melody"],["water",3,"Water three plants"],["harvest",2,"Pick two things from the garden"],["fish",2,"Catch two fish"],["clean",1,"Clean something until it sparkles"],["game",2,"Play two games"],["paint",1,"Paint a picture"],["write",1,"Write or draw in the notebook"],["use",5,"Try five pieces of furniture"],["dust",3,"Catch three dust bunnies"],["nap",1,"Tuck Melody in for a nap"],["party",1,"Have a tea party"],["season",2,"Play with the season in the garden"],["pet_feed",1,"Give your pet a treat"],["pet_wash",1,"Give your pet a bubble bath"],["pet_fetch",2,"Play fetch twice with your pet"],["pet_stroke",3,"Stroke your pet until it purrs"],["job",1,"Work a shift in town"],["favor",1,"Do a favor for a neighbor"]]
const LEVELS := ["New friend","Tea friend","Garden friend","Cookie friend","Rainy day friend","Secret keeper","Best friend","Best friend with cake","Forever friend"]
