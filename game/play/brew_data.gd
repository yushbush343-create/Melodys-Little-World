extends RefCounted
## Everything that is mixed by hand: the little bar (no alcohol, ever), the
## cafe counter, the potion corner and the herb clinic. Three things from the
## shelf make one drink, and every drink does something nobody else's does.

# id: [name, what it says, colour of the sign, icon, what the result is called, how many]
const STATIONS := {
	"bar":["Little bar","No alcohol, all sparkle. Shake it like a maraca.","#E0577C","icon_bar","Bar"],
	"cafe":["Cafe counter","Coffee, milk tea and foam art before noon.","#A9714B","icon_cafe","Cafe"],
	"potion":["Potion corner","Side effects are the whole point.","#8A6BD0","icon_potion","Potions"],
	"remedy":["Herb clinic","Look, listen, and pick three good leaves.","#5FA37C","icon_clinic","Remedies"]}

# station: {id: [name, colour, charm on the jar, for herbs: what it does, its own little effect]}
const SHELF := {
	"bar":{"cherry":["Cherry syrup","#DB3F5C","cherries"],"lemon":["Lemon juice","#F8DB55","lemon"],"peach":["Peach nectar","#FFB088","peach"],"melon":["Melon syrup","#93D684","melon"],
		"berry":["Berry cordial","#9257C4","strawberry"],"mint":["Mint leaves","#7FDCBC","sprout"],"rose":["Rose water","#F58DAA","rose"],"honey":["Wild honey","#F3B136","honeypot"],
		"cream":["Coconut cream","#FFF7EA","cloud"],"pine":["Pineapple","#FFD23E","crown"],"cola":["Cola","#74412F","boba"],"blue":["Blue sky syrup","#4FB6F0","drop"],
		"violet":["Violet syrup","#A585EA","lavender"],"ginger":["Ginger fire","#E9A650","dragon"],"fizz":["Fizzy water","#D5F2FA","crystal"],"apple":["Spiced apple","#C9D552","acorn"]},
	"cafe":{"espresso":["Espresso","#5E3827","coffee"],"milk":["Warm milk","#FFF7EC","milk"],"black":["Black tea","#AE5730","teacup"],"matcha":["Matcha","#8BB95C","matcha"],
		"taro":["Taro","#B695E0","dreampillow"],"choco":["Chocolate","#7D4A33","cookie"],"caramel":["Caramel","#DE9039","candy"],"vanilla":["Vanilla","#FFE7A8","daisy"],
		"boba":["Boba pearls","#4A2D28","boba"],"strawberry":["Strawberry","#F0657F","strawberry"],"foam":["Cloud foam","#FFFDF8","cloud"],"ice":["Ice","#C6E9F7","snowflake"],
		"spice":["Pumpkin spice","#E5843A","pumpkin"],"nut":["Hazelnut","#BC8654","acorn"],"jasmine":["Jasmine","#F3F0BE","blossom"]},
	"potion":{"star":["Stardust","#FFE06A","star"],"moon":["Moon water","#B7C2F7","crescent"],"dragon":["Dragon sneeze","#F36D45","dragon"],"feather":["Sky feather","#86C6F4","bird"],
		"frog":["Frog giggle","#8BD163","frog"],"rainbow":["Bottled rainbow","#F99BC8","rainbow"],"ghost":["Ghost breath","#E4E8FB","ghost"],"crystal":["Crystal crumbs","#84E2DC","crystal"],
		"cap":["Toadstool cap","#E3544C","toadstool"],"song":["Lullaby in a jar","#C794EE","note"],"wing":["Butterfly dust","#FFB054","butterfly"],"sea":["Sea whisper","#50C2CB","shell"],
		"hug":["Warm hug","#F57399","heart"],"nap":["Nap crumbs","#6C75C8","nightcap"]},
	"remedy":{"chamomile":["Chamomile","#FFDF84","daisy","calming","sway halo"],"mint":["Cool mint","#86DDB6","sprout","cooling","shiver breath"],"ginger":["Ginger root","#E3A657","acorn","warming","pulse fountain"],
		"lavender":["Lavender","#B397EA","lavender","sleepy","sway rain"],"rosehip":["Rosehip","#EA5F7C","rose","strengthening","big bloom"],"honey":["Honeycomb","#F3AE34","honeypot","softening","jelly belt"],
		"balm":["Lemon balm","#F4E15F","lemon","cheering","bounce fountain"],"bell":["Bellflower","#8FA5F0","bellflower","quieting","peek crown"],"moonpetal":["Moonpetal","#C5CCFA","crescent","dreamy","float orbit"],
		"moss":["Cloud moss","#E6EEF7","cloud","lifting","float trail"],"anise":["Star anise","#C98A4B","star","focusing","spin halo"],"lotus":["Lotus heart","#F7A3C4","lotus","balancing","flip bloom"],
		"peachleaf":["Peach leaf","#FFB690","peach","comforting","pulse orbit"],"berryleaf":["Berry leaf","#D94F6B","strawberry","brightening","dance belt"],"thyme":["Snow thyme","#CFEFF5","snowflake","drying","shiver rain"],
		"dew":["Morning dew","#8FD3F2","drop","watering","stretch fountain"],"sage":["Butterfly sage","#FFBE6B","butterfly","loosening","zoom wings"],"cap":["Kind toadstool","#DE6A5B","toadstool","grounding","pancake bloom"]}}

const TOOLS := ["brewjar_bar","brewjar_cafe","brewjar_potion","brewjar_remedy","brewpot_bar","brewpot_cafe","brewpot_potion","brewpot_remedy","brewlid","brewpestle","brewwhisk","brewsign","brewstool"]
const TECHNIQUES := {"shake":"Shake","stir":"Stir","froth":"Froth","boil":"Simmer","grind":"Grind"}

# What a sip does to whoever drinks it, in words.
const MOVES := {"float":"floats off the floor","bounce":"bounces like a ball","spin":"spins like a top","jelly":"wobbles like jelly","tiny":"shrinks to a crumb","big":"grows big and proud",
	"stretch":"stretches like taffy","pancake":"goes flat as a pancake","hiccup":"hiccups and hops","dance":"cannot stop dancing","sway":"sways like seaweed","shiver":"shivers to the ears",
	"pulse":"beats like a heart","flip":"does slow somersaults","peek":"sinks and pops up again","zoom":"rattles like a tiny engine"}
const PATTERNS := {"orbit":"circling around","rain":"raining down","fountain":"fountaining up","crown":"set as a crown","spiral":"spiralling up","wings":"flapping as wings",
	"halo":"turning in a halo","trail":"drifting off in a trail","bloom":"popping up at the feet","belt":"bobbing in a belt","comet":"chasing like comets","breath":"puffing out with every breath"}
const COATS := {"rainbow":0,"gold":1,"glow":2,"dotty":3}

# name | line | three from the shelf | by hand | glass, charm on top, charm beside | what it does
const BAR := """Cherry Kiss|Leaves a little heart on the glass.|cherry rose cream|shake|coupe cherries heart|pulse orbit
Lemon Giggle|Sour first, silly after.|lemon honey fizz|shake|highball lemon bee|jelly fountain
Peachy Keen|The fuzzy feeling is included.|peach honey cream|shake|hurricane peach blossom|sway belt
Melon Moonwalk|You will slide backwards. Politely.|melon mint fizz|stir|highball melon crescent|float trail
Berry Bewitched|Stirred by a very small witch.|berry violet fizz|stir|martini bat cat|spin spiral
Minty Mermaid|Sing one note before drinking.|mint blue cream|shake|fishbowl shell starfish|sway wings
Rose Parade|A marching band in a flute.|rose fizz lemon|stir|flute rose note|dance bloom
Honey Bee Sting|No bees were bothered.|honey ginger lemon|shake|copper bee honeypot|zoom orbit
Coconut Cloud Nine|One below ten, and much softer.|cream pine fizz|shake|tiki cloud bird|float halo
Pineapple Pyjamas|Served in bed, if you ask.|pine cream violet|shake|hurricane nightcap crown|sway rain
Cola Comet|Keep your hat on.|cola cherry fizz|stir|highball rocket star|zoom comet
Blue Lagoon Bubble|A whole holiday, ankle deep.|blue lemon fizz|stir|fishbowl whale drop|float fountain
Violet Velvet|Smooth enough to nap on.|violet cream honey|shake|coupe lavender dreampillow|stretch halo
Dragon's Birthday|Blow out the drink. Make a wish.|ginger cherry pine|shake|tiki dragon candy|big breath
Snow Globe Spritz|Shake gently. It is snowing in there.|fizz mint cream|shake|fishbowl snowflake penguin|shiver rain
Apple Orchard Hug|Tastes like a borrowed sweater.|apple honey ginger|stir|copper acorn mitten|pulse belt
Sunset Ferris Wheel|The top is the best bit.|peach cherry lemon|stir|highball hotair balloons|flip halo
Mint Condition|Like new, but fancier.|mint lemon fizz|shake|martini sprout button|stretch spiral
Strawberry Traffic Light|Red means sip.|berry lemon melon|stir|hurricane lollipop gummy|hiccup crown
Blushing Flamingo|Stand on one leg for the full taste.|rose peach pine|shake|coupe bird blossom|sway wings
Midnight Carousel|The horses wait until you are done.|cola violet cream|stir|martini pony crescent|spin halo
Bubblegum Bow Tie|Formal, but chewy.|rose berry fizz|shake|flute button candy|dance crown
Honeydew Hammock|Feet up. That is the recipe.|melon honey cream|stir|tiki sprout butterfly|sway trail
Pirate's Nap|Yo ho ho and a glass of apple.|apple cola lemon|stir|copper key shell|peek orbit
Galaxy on Ice|Careful, that one is Saturn.|blue violet fizz|shake|highball planet star|float orbit rainbow
Ginger Cat Collins|It will sit on your lap.|ginger lemon cola|stir|highball cat fishbone|stretch trail
Peach Firework|Ooooh. Aaaah. Sip.|peach ginger fizz|shake|flute star lantern|bounce fountain
Lucky Clover Cooler|Good for exactly one wish.|melon mint lemon|stir|copper sprout key|hiccup bloom
Queen of Hearts|She insists.|cherry rose fizz|stir|coupe crown heart|big crown gold
Frosty Teddy|He gives cold hugs, warmly.|cream cola honey|shake|fishbowl bear mitten|jelly rain
Lavender Limousine|Arrive slowly.|violet lemon honey|stir|flute lavender butterfly|stretch belt
Tutti Frutti Tornado|Hold your socks.|pine cherry blue|shake|hurricane cherries pinwheel|spin fountain
Little Umbrella|The umbrella has a smaller umbrella.|pine peach mint|stir|tiki umbrella drop|float rain
Rosy Cheeks|Compliments are on the house.|rose honey lemon|shake|martini rose heart|pulse bloom
Apple Bobbing|Dry ears not guaranteed.|apple mint fizz|stir|fishbowl duck drop|bounce belt
Blueberry Encore|Clap and it refills. Nearly.|berry blue cream|shake|coupe note bell|dance halo
Melon Ball Gown|It twirls when you put it down.|melon rose cream|shake|martini melon butterfly|spin bloom
Cherry Cola Cassette|Side B is fizzier.|cola cherry cream|stir|hurricane note button|dance orbit
Pink Flamingo Float|Honk.|rose cherry pine|shake|fishbowl balloons bird|bounce trail
Sir Lemon the Third|Bow before you sip.|lemon violet fizz|stir|flute crown lemon|stretch crown
Ginger Snap Dragon|Snaps, then says sorry.|ginger apple cream|shake|copper dragon cookie|hiccup breath
Ocean Lullaby|Put it to your ear first.|blue cream violet|stir|coupe whale shell|sway fountain
Honeycomb Disco|Six sides of fun.|honey pine fizz|shake|highball honeypot bee|dance comet gold
Peach Parasol|For sunny days and sunny people.|peach lemon mint|stir|hurricane umbrella peach|spin wings
Wizard's Lunch Break|Poof. Back at one.|violet ginger blue|stir|martini spellbook potion|peek spiral
Snowberry Sled|Downhill all the way.|berry cream mint|shake|coupe snowflake strawberry|zoom trail
Cinnamon Campfire|Comes with one ghost story.|apple cola ginger|stir|copper ghost acorn|shiver breath
Rainbow Ladder|Seven rungs, one straw.|cherry lemon blue|stir|flute rainbow cloud|stretch fountain rainbow
Bunny Hop Highball|Hop one: the glass.|mint apple cream|shake|highball bunny sprout|bounce bloom
Golden Goose|Honks at midnight. Lays nothing.|honey lemon pine|stir|coupe bird locket|sway bloom gold
Jellyfish Jive|All legs, no bones.|blue rose fizz|shake|fishbowl starfish goldfish|jelly rain
Cactus Cuddle|It only looks prickly.|melon lemon ginger|shake|tiki lotus heart|shiver bloom
Velvet Villain|Evil laugh in three, two, one.|cola berry violet|stir|martini bat key|big wings
Banjo Peach|Slaps the knee for you.|peach apple ginger|stir|copper note peach|bounce comet
Fairy Ring Fizz|Do not step inside. Or do.|mint violet fizz|stir|coupe toadstool butterfly|tiny halo
Cherry Blossom Express|Departs every spring.|cherry cream mint|shake|flute blossom bell|zoom belt
Pineapple Piano|Eighty-eight bubbles.|pine lemon fizz|stir|hurricane note crown|dance fountain
Lost Balloon|It found you instead.|rose blue cream|shake|highball balloons cloud|float comet
Duck Pond Daiquiri|Quack responsibly.|melon blue fizz|shake|fishbowl duck lotus|peek belt
Toffee Apple Tango|It takes two straws.|apple honey cherry|shake|martini candy rose|dance spiral
Sleepy Saxophone|Plays only low notes.|cola honey violet|stir|coupe nightcap note|sway breath
Comet Tail Cooler|Wish quickly.|blue ginger fizz|stir|flute rocket planet|spin comet glow
Butterfly Effect|One sip, and somewhere a petal falls.|violet peach fizz|shake|hurricane butterfly daisy|flip wings
Panda Punch|Soft left, softer right.|cream cola mint|shake|tiki bear sprout|jelly orbit dotty
Sugar Rush Hour|All the little cars say toot.|berry pine honey|shake|highball candy pinwheel|zoom fountain
Lemon Lighthouse|Keep it in the window.|lemon cream blue|stir|flute lantern whale|stretch orbit glow
Tiny Dancer|Bows after every sip.|rose violet lemon|stir|coupe crown butterfly|tiny spiral
Gingerbread Getaway|The suitcase is edible.|ginger cream honey|stir|copper cookie mitten|zoom bloom
Peach Snow Day|School is closed. Sorry, school.|peach cream fizz|shake|fishbowl penguin snowflake|pancake rain
Apple of My Eye|It winks back.|apple rose fizz|stir|martini heart acorn|pulse crown
Popping Candy Opera|The high note tickles.|cherry violet fizz|shake|flute gummy bell|hiccup fountain
Watermelon Wink|Seeds spit for distance.|melon cherry lemon|shake|tiki melon starfish|bounce spiral
Moth to a Lamp|Leave it lit.|cola ginger cream|stir|highball lantern butterfly|float crown glow
Berry Best Friend|Two straws, always.|berry honey lemon|stir|fishbowl strawberry heart|pulse wings
Teacup Typhoon|A small storm, well behaved.|blue mint ginger|shake|hurricane pinwheel umbrella|spin rain
Honey I Shrunk the Straw|Now everything is a big gulp.|honey mint apple|stir|copper bee pencil|tiny orbit
Daisy Chain Spritz|Loves you, loves you, loves you.|honey lemon mint|stir|coupe daisy bee|dance belt
Rubber Ducky Royale|Bath towel not included.|pine blue fizz|shake|martini duck crown|bounce crown
Love Letter Libation|Sealed with a cherry.|cherry honey rose|stir|flute letter heart|float bloom
Cloud Piano Colada|The cloud is load-bearing.|pine cream mint|shake|tiki cloud note|pancake halo
Mischief Managed|Who moved the spoons?|berry ginger cola|shake|martini cat spellbook|peek wings
Sunday Hat|Too nice for Monday.|peach violet cream|stir|hurricane button rose|sway crown
Hopscotch|Jump the third square.|apple pine lemon|shake|highball button frog|hiccup belt
Last Dance|One more song. Then one more.|rose cola cream|stir|coupe crescent rose|dance trail glow
Disco Snail|Slow hips, fast lights.|mint pine honey|shake|fishbowl snail star|sway orbit rainbow"""

const CAFE := """First Alarm Espresso|The snooze button fears it.|espresso caramel foam|stir|espresso bell coffee|zoom breath
Cloudy Cappuccino|Foam first. Questions later.|espresso milk foam|froth|cup cloud coffee|float crown
Classic Boba Bear|He holds the straw for you.|black milk boba|shake|iced bear boba|bounce rain
Matcha Meadow|Somebody left a picnic in here.|matcha milk foam|froth|latte daisy sprout|sway bloom
Taro Pillow Tea|Do not nap on it. You will want to.|taro milk boba|shake|iced dreampillow lavender|pancake belt
Caramel Kitten Latte|Purrs on the lower notes.|espresso milk caramel|froth|latte cat candy|stretch belt
Strawberry Foam Tea|Wear the moustache proudly.|black strawberry foam|shake|iced strawberry cloud|jelly crown
Hazelnut Squirrel|Half of it is buried for later.|espresso nut milk|froth|cup acorn cookie|zoom orbit
Jasmine Morning|Opens one petal per sip.|jasmine vanilla ice|stir|iced blossom bird|sway fountain
Pumpkin Scarf Latte|Autumn, but drinkable.|espresso spice milk|froth|latte pumpkin mitten|pulse spiral
Choco Puddle Mocha|Jump in with both boots.|espresso choco milk|froth|cup cookie drop|bounce bloom
Vanilla Sky Latte|Look up after the second sip.|espresso vanilla milk|froth|latte hotair cloud|float spiral
Iced Otter Coffee|Floats on its back.|espresso ice milk|shake|iced shell fishbone|sway belt
Matcha Dragon Frappe|Breathes cold instead.|matcha ice foam|shake|iced dragon matcha|shiver breath
Brown Sugar Tiger|Stripes all the way down.|milk caramel boba|stir|iced cat boba|stretch spiral dotty
Midnight Mocha|For writing one more page.|espresso choco foam|froth|cup crescent pencil|peek halo
Lavender Taro Dream|Counts the sheep for you.|taro jasmine milk|froth|latte dreamsheep lavender|sway trail
Strawberry Matcha Duet|They argued. Now they harmonise.|matcha strawberry milk|stir|iced strawberry note|dance wings
Cinnamon Bunny Tea|Twitch your nose to stir.|black spice milk|froth|cup bunny bun|hiccup trail
Snowy Affogato|A tiny avalanche, on purpose.|espresso vanilla ice|stir|espresso snowflake coffee|shiver fountain
Honeyless Bee Latte|She brought her own.|espresso caramel vanilla|froth|cup bee daisy|zoom halo
Cocoa Campfire|Marshmallow goes on the left.|choco milk spice|froth|latte lantern ghost|pulse breath
Panda Milk Tea|Mostly naps. Some tea.|black milk ice|shake|iced bear button|jelly bloom
Hazel Wood Mocha|Follow the acorns home.|choco nut espresso|stir|cup acorn toadstool|tiny trail
Jasmine Pearl Diver|Hold your breath and chew.|jasmine boba ice|shake|iced shell drop|peek fountain
Peppercorn Pony|Gallops down easily.|black spice vanilla|stir|cup pony candy|zoom comet
Caramel Cloudburst|Umbrella optional, spoon required.|caramel foam ice|shake|iced umbrella candy|spin fountain
Taro Ghost Latte|Boo, but make it cosy.|taro espresso foam|froth|latte ghost dreampillow|peek breath
Rose Window Macchiato|Three layers of Sunday light.|espresso strawberry foam|stir|cup rose locket|spin crown
Royal Milk Tea|Pinkie up. Crown optional.|black milk vanilla|froth|cup crown teacup|big halo gold
Matcha Frog Choir|Ribbit in four parts.|matcha vanilla milk|froth|latte frog note|hiccup crown
Cookie Crumble Frappe|The crumbs are the good part.|choco ice milk|shake|iced cookie croissant|jelly fountain
Sakura Steamer|Spring, warmed through.|milk strawberry jasmine|froth|latte blossom butterfly|dance rain
Nutty Professor|Explains everything twice.|nut black milk|stir|cup pencil acorn|spin halo
Breakfast in Paris|Say it with a croissant.|espresso vanilla foam|froth|cup croissant letter|dance crown
Choco Mint Train|All aboard the sugar line.|choco matcha milk|froth|latte rocket cookie|zoom trail
Pearl Necklace Tea|Too pretty to chew. Chew anyway.|taro vanilla boba|shake|iced locket boba|spin belt
Foam Whale|He surfaces when you smile.|foam jasmine milk|froth|cup whale cloud|flip fountain
Sunday Slow Drip|One drop. Wait. One drop.|espresso nut ice|stir|espresso drop coffee|stretch rain
Birthday Cake Latte|Blow on it and wish.|strawberry vanilla foam|froth|latte balloons candy|big fountain rainbow
Scholar's Oolong|Good for one whole chapter.|black jasmine caramel|stir|cup spellbook teacup|flip halo
Cosmic Cold Brew|Brewed on the quiet side of the moon.|espresso taro ice|shake|iced planet rocket|flip orbit glow"""

const POTION := """Feather Fall|Jump off something small.|feather moon ghost|stir|vial bird cloud|float wings
Dragon Burp|Excuse you.|dragon cap star|boil|round dragon lantern|big breath glow
Frog Prince|One kiss, and nothing happens. Twice.|frog hug star|stir|heart frog crown|stretch crown
Giggle Juice|Starts at the knees.|frog song rainbow|boil|round balloons note|jelly spiral
Moonlight Nap|Snores in moon language.|moon nap song|stir|moon nightcap crescent|sway halo glow
Ghost Friend|He only wants a seat.|ghost hug nap|stir|vial ghost teacup|peek trail
Crystal Skin|Ring yourself like a bell.|crystal moon star|boil|star crystal bell|shiver halo
Toadstool Tower|Bigger on one side.|cap frog dragon|boil|round toadstool snail|big bloom dotty
Pocket Size|Mind the carpet, it is a jungle now.|cap ghost wing|stir|vial button toadstool|tiny rain
Lullaby Lotion|The stars hum along.|song moon hug|stir|moon note dreamsheep|sway orbit
Butterfly Parade|They know the way.|wing song star|stir|heart butterfly blossom|float comet
Mermaid Voice|The bath will request an encore.|sea song moon|boil|star shell note|sway fountain
Warm Hug in a Bottle|Squeeze from both sides.|hug star wing|stir|heart heart mitten|pulse halo
Rainbow Sneeze|Bless you. Bless everything.|rainbow dragon feather|boil|round rainbow cloud|hiccup breath rainbow
Golden Goodness|Everything you sit on gleams.|star hug crystal|stir|star crown locket|pulse orbit gold
Invisible Hat|You are wearing it now.|ghost star nap|stir|vial nightcap key|peek crown
Jelly Legs|Stairs are a suggestion.|sea frog cap|boil|round starfish gummy|jelly belt
Wind in a Jar|Open it facing the kite.|feather ghost sea|stir|vial kite pinwheel|spin trail
Starfall|Catch one. It is allowed.|star moon feather|boil|star star planet|dance rain glow
Bat Ballet|Upside down, toes pointed.|ghost moon wing|stir|moon bat rose|flip wings
Honest Mirror|It says you look lovely.|crystal hug ghost|stir|heart locket crystal|spin crown
Tickle Tonic|Armpits beware.|frog feather hug|boil|round bird gummy|jelly belt
Sea Legs|Walk like a wave.|sea crystal feather|stir|vial whale shell|sway comet
Puddle Jumper|Splash without the wet.|sea rainbow frog|boil|round duck drop|bounce bloom
Campfire Ghost Story|Who goes woo?|dragon ghost song|boil|moon lantern ghost|shiver orbit
Cat Nap Elixir|Nine naps in one.|nap hug feather|stir|heart cat dreampillow|pancake trail
Time for Tea|It is always four o'clock.|song crystal wing|stir|star teacup bell|flip halo
Giant's Breakfast|Porridge for forty.|dragon hug crystal|boil|round bun honeypot|big belt
Snowfall Secret|Shh. It is listening.|moon crystal ghost|stir|moon snowflake penguin|shiver trail
Love Potion No. Nap|You fall in love with your pillow.|hug nap moon|stir|heart dreampillow heart|pancake orbit
Rocket Fuel|Chin up, toes in.|dragon star rainbow|boil|vial rocket star|zoom fountain
Mushroom Village|Knock before you sip.|cap moon frog|boil|round toadstool acorn|tiny bloom
Painter's Cloud|Every sneeze is art.|rainbow wing feather|stir|star palette paintpot|dance spiral rainbow
Snail Mail|Arrives. Eventually.|cap nap sea|stir|vial snail letter|stretch trail
Unicorn Hiccup|Glitter gets everywhere. Sorry.|rainbow hug crystal|boil|heart pony candy|hiccup fountain rainbow
Spellbook Soup|Chapter three is salty.|star song ghost|boil|moon spellbook pencil|spin orbit
Dream Ticket|Admits one sleeper.|nap star wing|stir|star hotair dreamsheep|float belt
Firefly Lamp|Please shake to dim.|dragon wing moon|stir|vial lantern bee|zoom orbit glow
Garden Whisper|The tulips have gossip.|frog wing cap|boil|heart bellflower butterfly|sway bloom
Deep Sea Disco|Crabs on the dance floor.|sea star dragon|boil|round goldfish starfish|dance comet
Crystal Ball Bounce|Your future is springy.|crystal feather rainbow|stir|star planet crystal|bounce halo
Midnight Snack|Smells like a fridge at one in the morning.|nap dragon frog|boil|moon fishbone cookie|peek rain"""

# who is unwell with what | the cure | what they say | three herbs | by hand | cup, top, beside | how it looks | what the cure does
const REMEDY := """The Hiccup Hops|Steady Honey Tea|Hic! I keep leaving the, hic, floor!|honey bell cap|boil|teapot honeypot bee|hiccup breath drop|sway crown
Jelly Knees|Lotus Leg Cordial|My knees went on holiday without me.|lotus rosehip cap|grind|bowl lotus mitten|jelly belt pudding|bounce halo
Rainbow Sneezes|Clear Nose Dew|Ah. Ah. Ah-rainbow!|thyme mint chamomile|boil|cup drop cloud|hiccup fountain rainbow|stretch spiral
Cloud in the Head|Cloud Lifter|I put the milk in the wardrobe again.|anise mint balm|grind|jar pinwheel cloud|sway crown cloud|spin fountain
Cold Toe Blues|Toe Toaster|My toes are four tiny penguins.|ginger honey peachleaf|boil|teapot mitten penguin|shiver bloom snowflake|pulse fountain glow
The Monday Droops|Tuesday Tonic|It is Wednesday, and still Monday.|balm berryleaf rosehip|boil|cup daisy balloons|pancake rain drop|bounce rain
Grumbly Tummy|Tummy Treaty|It said a rude word during tea.|chamomile honey mint|grind|bowl bun teacup|jelly breath frog|sway bloom
Lost Giggle|Giggle Finder|I had it this morning. Under a cushion, maybe.|balm sage peachleaf|boil|jar gummy key|stretch trail ghost|jelly fountain
Wandering Hat Head|Hat Anchor|Every hat I own floats away.|cap lotus bell|grind|pouch button kite|float crown umbrella|pancake crown
Dizzy Teacups|Level Spoon Syrup|Did the room always go round?|lotus anise chamomile|boil|cup teacup pinwheel|spin halo teacup|sway belt
Whispery Voice|Big Voice Balm|psst. i am shouting.|honey rosehip sage|boil|teapot bell note|tiny breath note|big breath
Loud Ears|Quiet Ear Drops|The butterflies are STOMPING.|bell lavender moss|grind|jar bellflower bunny|shiver halo bell|peek halo
Sleepless Sheep|Sheep Settler|They keep jumping back over.|lavender moonpetal chamomile|boil|teapot dreamsheep crescent|bounce orbit dreamsheep|sway rain glow
Too Much Nap|Wide Awake Drops|I slept so hard I got sleepier.|balm mint ginger|grind|cup coffee bird|pancake breath nightcap|zoom fountain
Butterflies in the Tummy|Butterfly Landing|They are practising formation flying.|chamomile peachleaf cap|boil|bowl butterfly lotus|shiver fountain butterfly|float bloom
Static Fur|Smooth Brush Oil|I stuck to the curtain. And the cat.|dew honey thyme|grind|jar bobbin cat|zoom halo star|stretch belt
Prickly Mood|Petal Padding|Do not touch me. Please hug me.|honey peachleaf lotus|grind|pouch rose heart|shiver belt acorn|pancake bloom
Forgotten Birthday Brain|Remember Root|Was it mine? Was there cake?|anise balm berryleaf|boil|jar balloons candy|spin crown candy|dance crown
Floaty Feet|Gravity Gravy|I have been on the ceiling since lunch.|cap rosehip ginger|boil|bowl toadstool balloons|float bloom balloons|pancake bloom
Green Around the Ears|Blush Back Broth|I look like a salad.|berryleaf ginger balm|boil|cup strawberry frog|sway orbit frog|dance bloom
Glitter Cough|Sparkle Settler|Cough. Sorry about your carpet.|thyme honey bell|grind|teapot star crystal|hiccup breath star|float halo
Backwards Day|Forwards Fizz|Goodbye! I mean hello. I mean goodbye.|lotus sage anise|boil|vial key pinwheel|flip trail key|spin comet
Itchy Paws|Cool Mitten Cream|They want to knit. I cannot knit.|mint dew chamomile|grind|pouch mitten sprout|zoom belt mitten|sway fountain
Soggy Spirits|Dry Sock Draught|I got rained on from the inside.|thyme ginger balm|boil|cup umbrella drop|sway rain drop|bounce crown
Sticky Fingers|Unstick Mix|I am also holding your door.|dew mint sage|grind|jar honeypot key|stretch orbit honeypot|zoom wings
Echo Echo|Single Voice Sip|Hello hello. Help help.|bell anise cap|boil|cup note shell|peek breath bell|stretch crown
Heavy Eyebrows|Brow Booster|They are resting on my eyes.|moss balm mint|grind|pouch bird cloud|pancake crown pencil|float fountain
Moon Sickness|Home Star Tea|I miss a moon I have never met.|moonpetal peachleaf honey|boil|teapot crescent letter|float orbit crescent|sway halo glow
Chattering Teeth|Warm Jaw Jam|T-t-t-tap dancing t-t-teeth.|ginger bell honey|boil|jar jamtoast note|shiver breath button|pulse breath
Shrinking Feeling|Grow Again Gruel|Yesterday I could reach the biscuits.|rosehip dew ginger|boil|bowl sprout cookie|tiny belt cookie|big fountain
Big Head Morning|Just Right Juice|My hat asked for a divorce.|lotus chamomile thyme|grind|cup crown button|big crown balloons|peek crown
Wobbly Whiskers|Whisker Wax|I keep falling off the sofa.|lotus honey anise|grind|pouch cat fishbone|sway belt fishbone|stretch halo
Lonely Left Sock|Pair Bond Paste|My right foot does not understand me.|peachleaf sage berryleaf|grind|pouch heart bobbin|sway trail mitten|dance orbit
Overfull Heart|Heart Saucer|I saw a duckling and now I am leaking.|lavender lotus dew|boil|cup heart duck|pulse fountain heart|pulse belt
Upside Down Smile|Right Way Round|It fell over this morning.|balm peachleaf moss|boil|jar daisy rainbow|flip crown drop|flip fountain
Rusty Joints|Squeak Away|Squeak. That was my elbow.|sage honey dew|grind|pouch bobbin key|zoom breath key|dance spiral
Ghostly Pale|Rosy Return|People keep walking through me.|berryleaf rosehip cap|boil|teapot rose ghost|peek halo ghost|pulse crown
Popcorn Pulse|Slow Kettle|Pop! Pop pop! My poor heart.|chamomile cap moss|boil|bowl popcorn cloud|hiccup fountain popcorn|sway orbit
Spelling Trouble|Letter Lozenge|I cna't tpye lkie tihs.|anise chamomile dew|grind|jar letter pencil|jelly orbit letter|spin belt
Worry Knots|Knot Loosener|I tied myself in a bow. By accident.|sage chamomile lavender|boil|teapot butterfly bobbin|stretch belt bobbin|float trail
Sunburnt Nose|After Sun Snow|It glows. I can read by it.|mint dew moss|grind|jar snowflake lemon|pulse crown lemon|sway comet
Sugar Zoomies|Slow Spoon Syrup|CanIhaveanothercookieplease|lavender honey cap|boil|cup candy snail|zoom orbit candy|sway trail
Borrowed Dreams|Return to Dreamer|I dreamed someone else's exam.|moonpetal anise thyme|boil|vial dreampillow letter|sway halo dreampillow|float spiral
Shy Shadow|Shadow Coaxer|It will not come out of the corner.|rosehip balm peachleaf|grind|pouch lantern cat|peek trail bat|big halo glow
Bubble Trouble|Pop Stopper|Every word is, blub, a bubble.|thyme cap sage|grind|cup whale drop|float breath drop|hiccup belt
Crumbly Confidence|Brave Biscuit Brew|What if my hello is wrong?|rosehip peachleaf anise|boil|teapot cookie crown|shiver rain cookie|big crown
Frosted Feelings|Thaw Tea|I am fine. Brr. Fine.|ginger peachleaf berryleaf|boil|teapot snowflake heart|shiver orbit snowflake|pulse spiral
Tangled Tail|Comb Through Tonic|I sat on it, and it took revenge.|sage dew lotus|grind|pouch pony bobbin|spin belt bobbin|sway wings
Sour Puss|Sweetener of Puss|Everything tastes like Tuesday.|honey balm berryleaf|boil|cup lemon honeypot|pancake orbit lemon|jelly halo
Runaway Nose|Nose Lasso|It is running. I am not fast.|thyme ginger honey|boil|teapot drop mitten|zoom rain drop|pancake halo
Night Owl Eyes|Dusk Drops|They only open after ten.|lavender bell moonpetal|grind|jar bird crescent|stretch halo crescent|peek rain
Tick Tock Tummy|Late Lunch Lotion|It chimes at every meal. There are nine.|chamomile bell honey|boil|bowl bell croissant|pulse belt bell|stretch bloom
Petal Shedding|Petal Glue|I leave a trail wherever I go.|dew rosehip berryleaf|grind|jar blossom rose|sway trail blossom|spin bloom
Hollow Leg|Fill Up Porridge|Where do all the dumplings go?|cap honey rosehip|boil|bowl dango bun|stretch rain bun|big belt
Stage Fright|Spotlight Syrup|My bow bowed without me.|chamomile rosehip moss|boil|vial crown rose|shiver crown rose|dance halo gold
Foggy Glasses Face|Clear View Vapour|Is that you, or a lamp?|mint thyme anise|boil|cup lantern cloud|sway breath cloud|peek spiral
Mixed Up Left and Right|Compass Cordial|I have been turning right for an hour.|anise lotus cap|grind|pouch star key|spin trail star|flip belt
Ticklish Everything|Calm Feather Cream|Even the air. Hee. Stop it.|bell chamomile dew|grind|jar bird button|jelly fountain bird|sway spiral
Lost in Thought|Thought Rope|I took a wrong turn at cheese.|anise cap peachleaf|boil|vial spellbook key|float halo spellbook|bounce spiral
The Long Yawn|Yawn Cork|It started on Friday.|mint balm rosehip|boil|cup nightcap coffee|stretch breath nightcap|zoom crown
Accidental Magic|Wand Wax|I said please, and the chair danced.|thyme bell lotus|grind|vial crystal potion|dance fountain star|spin spiral gold
Seasick on Land|Shore Leave Sip|The carpet has waves.|lotus mint ginger|boil|teapot whale shell|sway fountain shell|pancake fountain
Broken Lullaby|Lullaby Mender|I only remember the first line.|moonpetal lavender honey|boil|moon note bell|sway rain note|sway bloom glow
Goodbye Ache|See You Soon Soup|They only left for lunch.|peachleaf honey lavender|boil|bowl letter heart|pulse rain letter|pulse trail
Homesick Snail|Shell Sweet Shell|I brought it with me, and still.|peachleaf cap moonpetal|grind|pouch snail acorn|tiny trail snail|tiny halo"""

# name | kind | line | steps | from the garden or the pond | shape, two colours, charm on top, charm beside
const DISHES := """Cheese Cloud Souffle|bake|Walk softly. It can hear you.|mix pour heat|potato|cup #FFD87A #FFF6DE cloud duck
Strawberry Castle Cake|bake|The jam moat is real.|mix heat top|strawberry|cake #F58BA4 #FFF3E6 crown key
Hedgehog Chocolate Buns|bake|Every spike is a chocolate chip.|mix roll heat|rice|bun #9C6344 #5E3A2B acorn toadstool
Lemon Lantern Tart|bake|Lights the way to seconds.|roll chop heat|lemon|tart #F8DA55 #F2A33C lantern bee
Blueberry Whale Roll|bake|Spouts cream if you squeeze.|mix roll top|blueberry|roll #6F8FE0 #E8EEFF whale shell
Peekaboo Bread|bake|Somebody is asleep inside.|mix roll heat||toast #E0A763 #FFE0A6 dreamsheep nightcap
Garden Gate Quiche|bake|Push gently, it opens.|roll chop heat|tomato carrot|tart #F2C65A #E8604F sprout key
Pumpkin Carriage Cake|bake|Back by midnight, please.|mix heat top|pumpkin|cake #EE9A45 #FFE4BE pumpkin pony
Lavender Cloud Scones|bake|Best eaten in a hat.|mix roll heat|lavender|bun #F0D9B8 #B79BE6 lavender teacup
Button Cookies|bake|Four holes each. We counted.|roll heat top||stack #F2C48C #F28BA6 button bobbin
Cherry Bell Madeleines|bake|Ding. One more. Ding.|mix pour heat|strawberry|dome #FFD9A0 #E9506B bell cherries
Sunflower Seed Loaf|bake|Turns to the window by itself.|mix roll heat|sunflower|toast #D99A4E #F6C63F daisy bird
Rocket Eclair|bake|Countdown from three bites.|roll heat top|blueberry|roll #7E6BD6 #FFE07A rocket star
Carrot Patch Muffins|bake|Pull the green bit. Pop!|chop mix heat|carrot|cup #E2934A #7DBB6A bunny sprout
Tulip Petal Pavlova|bake|Cracks like thin ice, tastes like spring.|mix heat top|tulip|cake #FFF6F0 #F291A8 blossom butterfly
Pirate Ship Calzone|bake|The treasure is tomato.|roll chop heat|tomato|toast #E5AA5C #D8503F key shell
Star Baker Pretzels|bake|Twisted with love, then salted.|roll roll heat|starflower|ring #C98345 #FFF0CE star pencil
Rose Window Galette|bake|Hold a slice up to the light.|roll chop heat|rose|tart #E9788F #FFE2BE rose locket
Snowman Meringues|bake|They melt only for you.|mix heat top||bun #FFFFFF #CDE9F7 snowflake mitten
Patchwork Pie|bake|Grandmother's quilt, with gravy.|chop roll heat|potato carrot|tart #E6B163 #EF8F62 button bobbin
Bear Hug Burger|meal|Hugs the sauce in.|chop heat top|tomato potato|stack #D9974F #8CC46F bear sprout
Whale Watch Chowder|meal|He comes up for croutons.|chop pour heat|fish potato|pot #6FB6DA #FFF3DC whale shell
Sleeping Bear Rice|meal|Tucked under an egg blanket.|heat roll top|rice|bowl #FFD65E #B9825A bear dreampillow
Treasure Chest Lasagna|meal|Seven layers down. X marks it.|roll pour heat|tomato|bento #D9503F #FFD87A key crown
Rainbow Veggie Skewers|meal|Every colour gets a turn.|chop heat top|tomato carrot|skewer #E8604F #8CC46F rainbow sprout
Cat Nap Udon|meal|The noodles are a yarn ball.|roll heat top|rice|bowl #FFF0D0 #F2A05A cat bobbin
Goldfish Pond Curry|meal|Nobody in the pond was harmed.|chop mix heat|rice carrot|bowl #F0A23C #6EC3E0 goldfish lotus
Sunny Side Forest|meal|The broccoli waves back.|chop heat top|potato|bento #8CC46F #FFD65E duck toadstool
Dragon Fire Noodles|meal|Keep milk nearby.|chop heat mix|tomato rice|pot #E4503C #FFC23E dragon lantern
Picnic Blanket Wrap|meal|Ants ask nicely.|chop roll top|tomato|toast #F4DDB0 #E8604F bee daisy
Moonlit Mushroom Risotto|meal|Stir until the moon shows.|heat mix top|rice|bowl #EADFC6 #8B93DA crescent toadstool
Little Boat Sushi|meal|Sails across the table.|heat roll top|fish rice|bento #FF9C7A #FFFFFF shell umbrella
Hot Spring Dumpling Pot|meal|They are all having a bath.|roll pour heat|rice|pot #F4C7A6 #FFF7EA bun duck
Ghost Pepper Ghosts|meal|Boo. Then ow. Then more, please.|chop heat top|tomato|dome #F7F4FF #EE6A4C ghost pumpkin
Star Festival Somen|meal|Catch them as they float by.|heat pour top|rice starflower|bowl #CDE8F8 #FFF0A6 star lantern
Panda Picnic Rolls|meal|Too cute. Close your eyes.|heat roll chop|rice|skewer #FFFFFF #4B3B44 bear sprout
Harvest Moon Gratin|meal|Golden on top, gossip below.|chop pour heat|potato pumpkin|pot #F0A84A #FFF0CE crescent acorn
Frog Prince Pesto|meal|Kiss the spoon.|chop mix heat||bowl #8FBF5A #FFF2C4 frog crown
Campfire Chili|meal|Comes with a song in G.|chop mix heat|tomato|pot #B5452F #F0B03F lantern note
Snail Shell Pasta|meal|Slow food, literally.|roll heat top|tomato|dome #F3CF8C #E4604A snail sprout
Cotton Candy Cloud|sweet|Gone when you blink. Again!|mix top|strawberry|cone #FFB6D2 #BFE2FA cloud rainbow
Jelly Aquarium|sweet|Tap the glass. They wiggle.|pour pour top|blueberry|dome #63BEE6 #FF9C7A goldfish starfish
Lollipop Garden|sweet|Water weekly with compliments.|heat pour top|tulip|parfait #F58BA4 #A6DD9A lollipop daisy
Bubble Waffle Cone|sweet|Pop each bubble first.|pour heat top|strawberry|cone #F4C26A #F58BA4 gummy star
Honey Bear Panna Cotta|sweet|Wobbles when complimented.|pour heat top|lemon|dome #FFE9BE #F0AA34 bear honeypot
Cherry Blossom Mochi|sweet|Spring, folded in half.|heat roll top|rice|bun #FFD0DD #F291A8 blossom bird
Starry Night Fudge|sweet|Cut along the constellations.|heat pour chop|starflower|stack #4A4E96 #FFE07A star planet
Lemon Drop Sorbet|sweet|Your eyebrows will dance.|chop mix top|lemon|cone #FBE67A #FFFFFF lemon drop
Marshmallow Campfire|sweet|Toast them on the tiny flames.|roll heat top||skewer #FFFFFF #F0A04A ghost lantern
Balloon Ride Sundae|sweet|Hold on to the spoon.|pour mix top|strawberry|parfait #F7A9C4 #8FC7F0 hotair balloons
Melon Turtle Ice|sweet|He won the race. He tells everyone.|chop mix top|melon|dome #8FCB7A #D7F0B8 melon snail
Music Box Truffles|sweet|Each one hums a little.|mix roll top|lavender|bento #7B4B3A #C9B0EE note bell
Caramel Kitten Flan|sweet|Purrs if you wobble it.|pour heat top|pumpkin|dome #E8A94A #7B4B33 cat candy
Fairy Bread Tower|sweet|Crunch, crunch, wings.|chop top top||stack #FFF2D8 #F28BA6 butterfly candy
Frozen Rose Pops|sweet|Kiss the frost off.|pour top top|rose|skewer #F7A3B8 #FFE3EA rose snowflake
Peppermint Snow Globe|sweet|Shake the plate. Gently.|mix pour top|lemon|dome #DFF5F2 #E9506B snowflake penguin
Sunrise Smoothie Bowl|drink|Breakfast that waves good morning.|chop mix top|strawberry melon|bowl #FF9E7A #FFE07A hotair bird
Cookie Monster Shake|drink|No cookies survived.|mix pour top|blueberry|parfait #7FA8E8 #FFF3E0 cookie croissant
Garden Hose Lemonade|drink|Tastes like running barefoot.|chop pour mix|lemon|glass #F9E066 #8FD36A wateringcan sprout
Cozy Cat Cocoa|drink|The cat is marshmallow. Mostly.|pour heat top||mug #7D4A36 #FFF1E2 cat mitten
Tomato Sunrise|drink|Wake up, it says, in red.|chop mix pour|tomato|glass #E8604F #FFD36A lemon sprout
Pumpkin Patch Shake|drink|Carve a smile in the foam.|chop mix top|pumpkin|parfait #EE9A45 #FFF0D6 pumpkin ghost
Sleepy Sheep Milk|drink|Count them as you sip.|pour heat top|lavender|mug #EDE6FA #BFA8EE dreamsheep crescent
Berry Blizzard|drink|Brain freeze comes with a badge.|chop mix top|blueberry|float #7F86E0 #E6F4FF snowflake strawberry"""

# name | body | two colours | how rare 1-4 | line, one block for each water
const WATERS := {
	"pond":["Lily pond","Calm, green and full of gossip.","#3D99BD","#4f9c98",1],
	"sea":["Coral sea","Salt on your whiskers, shells in your socks.","#2FA6D0","#F2C9A0",1],
	"brook":["Mountain brook","Cold toes, quick fish.","#8FD8E6","#8C9AA6",1],
	"candy":["Candy brook","Do not drink it all. Some of them live there.","#F79BC0","#FFE0EC",2],
	"moon":["Moon lake","They only come up for a good lullaby.","#3A4A9A","#2C2F66",2],
	"sky":["Cloud edge","Cast down. Something up there bites.","#A9D6FA","#FFFFFF",3]}
const FISH := {
	"sea":"""Captain Sardine|long|#8FB3D9|#F4F7FF|1|Salutes, then salutes again.
Coral Blenny|round|#FF8A6E|#FFE3D2|1|Changes outfits hourly.
Striped Humbug|tall|#4C5C8C|#FFF6E4|1|Smells of peppermint. Bah.
Sand Dollar Sole|flat|#E9CFA0|#FFF5DE|1|Flat broke, very happy.
Ballerina Octopus|octopus|#E58AB8|#FFE1EE|2|Eight slippers, all lost.
Parasol Jelly|jelly|#8FD0F2|#FFFFFF|2|Opens when it rains.
Seahorse Duke|seahorse|#F2B04C|#FFF0C4|2|Refuses to be ridden.
Lighthouse Lantern|lantern|#4E5A94|#FFE37A|3|Leaves a light on for you.
Hugging Starfish|star|#F4795E|#FFD9A8|2|Five arms, one hug.
Baby Cloud Whale|whale|#7FB4E8|#F1F8FF|4|Sneezed you a rainbow.""",
	"brook":"""Pebble Trout|long|#A7A08F|#F3EBDA|1|Pretended to be a stone. Twice.
Fern Darter|long|#7FB068|#E6F4CE|1|Late for something.
Button Stickleback|round|#D98E5A|#FFE8CC|1|Sews its own nest.
Snowmelt Char|tall|#9CCBE8|#F6FCFF|1|Best served with a scarf.
Otter's Favourite|round|#C6865E|#FFE2BE|2|Please do not tell the otter.
Acorn Loach|long|#9B6A43|#EBCB9C|2|Hides snacks in the gravel.
Bellflower Salmon|fancy|#7C8FE6|#FFD5DD|2|Jumps for the view.
River Snail Sir|snail|#C7935A|#F2DDB0|2|Arrived last week, just now.
Waterfall Dragonet|fancy|#4FB59C|#FFE27A|4|Climbed up to become a dragon. Nearly.""",
	"candy":"""Gummy Guppy|round|#F46A8C|#FFD0DC|1|Bounces off the line.
Toffee Tetra|tall|#D9933F|#FFE3AC|1|Sticks to its friends.
Licorice Eel|long|#53405E|#F59AC0|1|Ties itself in bows for fun.
Jawbreaker Puff|puff|#9EDCF0|#FF9CBE|2|Rounder every time you look.
Lollipop Discus|tall|#FF8FB0|#FFF2A8|2|Spirals on both sides.
Marshmallow Ray|ray|#FFF1F4|#F9B7CC|2|Flaps very, very softly.
Cotton Candy Octopus|octopus|#BFA3F2|#FFC4DE|3|Melts when it is shy.
Sprinkle Starfish|star|#FFC24D|#FF7FA6|2|Birthday every day.
Golden Praline|fancy|#D8A13A|#7A4630|4|One per box. You found it.""",
	"moon":"""Silver Whisper|long|#C9D2F2|#FFFFFF|1|Says it quietly.
Nightcap Goby|round|#6672C4|#DADFFF|1|Already in pyjamas.
Crescent Angel|tall|#F0E6A8|#8F8AD8|2|Waxes and wanes.
Dream Jelly|jelly|#A58BEA|#F2E9FF|2|You have met before, asleep.
Ink Poet|octopus|#5B4A9C|#B9A7F4|2|Writes on the water. It rhymes.
Lullaby Lantern|lantern|#3E4588|#A7F0E0|3|Hums as it glows.
Stardust Seahorse|seahorse|#8D9CF2|#FFF0A0|3|Gallops across reflections.
Eclipse Koi|fancy|#2F2B52|#F7B65A|4|Blink and it is day.""",
	"sky":"""Puddle Jumper|round|#8FD1F4|#FFFFFF|1|Fell up, got lost.
Kite Tail|long|#F7785E|#FFE07A|1|Somebody let go of it.
Feather Carp|fancy|#F4F7FF|#9CC9F5|2|Sheds in spring.
Cumulus Puff|puff|#FFFFFF|#BFDDF7|2|Looks like a rabbit. Now a teapot.
Sunbeam Ray|ray|#FFD65C|#FFF6CE|2|Warm on your hands.
Thunder Snail|snail|#8088B8|#FFE25E|3|Rumbles. Then apologises.
Weather Whale|whale|#A9B9EE|#FFFFFF|4|Brings its own drizzle.
Comet Seahorse|seahorse|#FF9A5C|#FFF0B4|3|Seen once every lunch.
Aurora Queen|fancy|#7BE3C4|#C79BF5|4|The whole sky goes along with it."""}
# id: [name, line, hearts, charm]
const BAITS := {"bread":["Bread crumb","Everybody likes bread.",0,"bun"],"honey":["Honey drop","The rare ones have a sweet tooth.",2,"honeypot"],"disco":["Disco lure","Big ones think it is a party.",2,"star"],
	"magnet":["Lucky magnet","Finds lost treasure far more often.",3,"key"]}
# What is on the hook when it is not a fish: [name, line, hearts, charm]
const TREASURES := {"bottle":["Message in a bottle","It says: hello, finder!",6,"letter"],"boot":["Left boot","Somebody hops home.",2,"mitten"],"locket":["Lost locket","A tiny picture of a duck.",10,"locket"],
	"crown":["Small wet crown","The crab king wants it back. Later.",14,"crown"],"teapot":["Sunken teacup","Still warm. How?",5,"teacup"],"key":["Key to somewhere","Fits nothing. Yet.",8,"key"]}

static func slug(name_:String)->String:
	var out:=""
	for c in name_.to_lower():
		if c==" ":out+="_"
		elif c>="a" and c<="z":out+=c
	return out

static func _rows(text:String)->Array:return Array(text.split("\n")).map(func(l):return Array(l.split("|")))

# id: {station, name, line, mix [3], way, look [cup, top, beside], fx [move, pattern, coat], and for remedies: ill, sick}
static var LIST := _list()
static func _list()->Dictionary:
	var out:={}
	for s in {"bar":BAR,"cafe":CAFE,"potion":POTION}:
		for r in _rows({"bar":BAR,"cafe":CAFE,"potion":POTION}[s]):
			out[slug(r[0])]={"station":s,"name":r[0],"line":r[1],"mix":Array(r[2].split(" ")),"way":r[3],"look":Array(r[4].split(" ")),"fx":effect(r[5],r[4].get_slice(" ",1))}
	for r in _rows(REMEDY):
		var sick:=Array(r[6].split(" "))
		out[slug(r[1])]={"station":"remedy","name":r[1],"line":"Cures %s."%r[0].to_lower().trim_prefix("the "),"ill":r[0],"says":r[2],"mix":Array(r[3].split(" ")),"way":r[4],"look":Array(r[5].split(" ")),
			"fx":effect(r[7],r[5].get_slice(" ",1)),"sick":{"move":sick[0],"way":sick[1],"charm":sick[2],"coat":-1}}
	return out

static func effect(words:String,charm:String)->Dictionary:
	var w:=words.split(" ")
	return {"move":w[0],"way":w[1],"charm":charm,"coat":COATS[w[2]] if w.size()>2 else -1}

static func of(station:String)->Array:return LIST.keys().filter(func(id):return LIST[id].station==station)

## What one sip does, said out loud.
static func says(fx:Dictionary)->String:
	return "She %s, with little %ss %s%s."%[MOVES[fx.move],{"cherries":"cherrie","balloons":"balloon","starfish":"starfishe","goldfish":"goldfishe","toadstool":"toadstool","boba":"boba pearl","crescent":"moon","hotair":"hot air balloon","matcha":"matcha bowl","lavender":"lavender sprig","candy":"sweet","gummy":"gummy bear","honeypot":"honey pot","butterfly":"butterflie","daisy":"daisie","pony":"ponie","jamtoast":"jam toast","coffee":"coffee cup","dreamsheep":"dream sheep","cookie":"cookie","bunny":"bunnie","peach":"peache","popcorn":"popcorn piece","strawberry":"strawberrie","dreampillow":"pillow","paintpot":"paint pot","wateringcan":"watering can","fishbone":"fish bone"}.get(fx.charm,fx.charm),PATTERNS[fx.way],"" if fx.coat<0 else ", and turns "+["rainbow","golden","all aglow","spotty"][fx.coat]]

static func tone(station:String,item:String)->Color:return Color(SHELF[station][item][1])
## Colours of the finished drink: a lively blend below, the third pour on top.
static func colours(id:String)->Array:
	var d:Dictionary=LIST[id]
	var c:Array=d.mix.map(func(i):return tone(d.station,i))
	var low:Color=c[0].lerp(c[1],.32)
	low.s=minf(1.,low.s*1.18)
	return ["#"+low.to_html(false),"#"+c[2].to_html(false)]

## The drink these three make here, or "" when nobody has written it down.
static func match_(station:String,mix:Array)->String:
	for id in LIST:
		var d:Dictionary=LIST[id]
		if d.station==station and d.mix.size()==mix.size() and d.mix.all(func(i):return i in mix):return id
	return ""
## Two out of three right: [drink, what is missing, what should go].
static func nearly(station:String,mix:Array)->Array:
	for id in LIST:
		var d:Dictionary=LIST[id]
		if d.station!=station:continue
		var lacks:Array=d.mix.filter(func(i):return i not in mix)
		if lacks.size()==1:
			var extra:Array=mix.filter(func(i):return i not in d.mix)
			return [id,lacks[0],extra[0] if extra else ""]
	return []

## Rows for the cookbook: things to cook, and every drink once it is made.
static func dishes()->Dictionary:
	var out:={}
	for r in _rows(DISHES):out[slug(r[0])]=[r[0],r[1],r[2],Array(r[3].split(" ")),Array(r[4].split(" ",false))]
	for id in LIST:out[id]=[LIST[id].name,LIST[id].station,LIST[id].line,[],[]]
	return out
## What the sewing kit needs for a dish: shape, two colours, top, beside.
static func look(id:String)->Array:
	if LIST.has(id):return [LIST[id].look[0]]+colours(id)+LIST[id].look.slice(1)
	for r in _rows(DISHES):
		if slug(r[0])==id:return Array(r[5].split(" "))
	return []
static func fish()->Dictionary:
	var out:={}
	for w in FISH:
		for r in _rows(FISH[w]):out[slug(r[0])]=[r[0],r[1],r[2],r[3],int(r[4]),r[5],w]
	return out
## Which charms fly about, so each can be sewn once.
static func charms()->Array:
	var out:={}
	for id in LIST:
		out[LIST[id].fx.charm]=1
		if LIST[id].has("sick"):out[LIST[id].sick.charm]=1
	for s in SHELF:for i in SHELF[s]:out[SHELF[s][i][2]]=1
	for b in BAITS:out[BAITS[b][3]]=1
	for t in TREASURES:out[TREASURES[t][3]]=1
	return out.keys()
