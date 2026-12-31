extends SceneTree
## Independent QA1 -> QA1.1 geometry gate. Baseline signatures measured from
## archived QA1 Godot catalog before any QA1.1 agent edits.
const Catalog=preload("res://scene/catalog.gd")
const BASELINE_JSON='''{"bentwood_chair":{"bad_normals":0,"blocks_walk":true,"degenerate":32,"height":0.83,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"4999e820da7d26459a62833361653c0e8543c9020b56e04c1424a7279abdc15f","size":[0.579999983310699,0.610000014305115],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1312,"vertex_signature":"4f1e8a06e6756589c759a7c9b4683a21588701699a99678190377b73f68e8f09","vertices":995},"berry_cushion":{"bad_normals":0,"blocks_walk":true,"degenerate":224,"height":0.29,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"2e9e23599ce985b5f5bc94b5f557128e6dbc37fa6a1b49c8b34b54bcfbc8ecea","size":[0.620000004768372,0.479999989271164],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2016,"vertex_signature":"5ea876c64a26c3112d36f870864ec1de471c546bc0f5bfdde2ca3917677f3841","vertices":1190},"blush_bookcase":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":1.05,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"398fea6502a6cbeefc3082e29acb59096da6557d63a27886365caaa1d6192612","size":[0.730000019073486,0.430000007152557],"surface_height":1.05,"surface_offset":[0.0,0.0],"surface_size":[0.610000014305115,0.310000002384186],"triangles":3648,"vertex_signature":"e42b729a288affca2516845e8c36262b00d5217d13894494b35b7d10c4ddfd38","vertices":2898},"botanical_frame":{"bad_normals":0,"blocks_walk":true,"degenerate":128,"height":0.55,"interactive":"none","invalid":0,"mount":"wall","reversed":0,"signature":"09da0ddc7bb0192b16ccd28804391d1027a27d71d06551fdc4c07750cc4d6482","size":[0.419999986886978,0.119999997317791],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1632,"vertex_signature":"da495b037a0369d4aee20b72b80538bbff2477a78e528fc060d8394397ddfa69","vertices":1067},"buttercup_lamp":{"bad_normals":0,"blocks_walk":true,"degenerate":32,"height":0.56,"interactive":"lamp","invalid":0,"mount":"table","reversed":0,"signature":"cc14f1e8042c9db3e11dc637a07a31698b51801d14152c15ab2aab664275067c","size":[0.360000014305115,0.360000014305115],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":832,"vertex_signature":"fd96ef27f2512dededabeb7a184cfa5d827ed72492cd140347cd76abaf0416ba","vertices":584},"cake_stand":{"bad_normals":0,"blocks_walk":true,"degenerate":160,"height":0.35,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"57b10c4eb4ce2bb75bd9c9d2967fdbe518510da4fe6ed06ed4674c77f6113481","size":[0.349999994039536,0.349999994039536],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1920,"vertex_signature":"421adbfff2bf2289b26b40e2ba9f97ec2fded4e34cd1fd1921224c4a203a9f48","vertices":1285},"daisy_pot":{"bad_normals":0,"blocks_walk":true,"degenerate":576,"height":0.47,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"49151bcecac9455bf3220f6375d60ba8c55b20bc04c1ee7cb2ef801281fccb2a","size":[0.310000002384186,0.310000002384186],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":5664,"vertex_signature":"dbb36e8b7d64e34e19eb5b94e87852d58be2e26cc5ec420aa0a6539fb1930506","vertices":3495},"embroidery_hoop":{"bad_normals":0,"blocks_walk":true,"degenerate":192,"height":0.48,"interactive":"none","invalid":0,"mount":"wall","reversed":0,"signature":"2d7cff2e86a5c9047a181fcd0a8188fe43e5ef3fd8d3f31287b87aa997195f08","size":[0.449999988079071,0.119999997317791],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2208,"vertex_signature":"02a05b304a566ecceb838a13bc7110cd056a8ab00061ace3f9a9929410643a3c","vertices":1431},"fern_pot":{"bad_normals":0,"blocks_walk":true,"degenerate":672,"height":0.71,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"958f40e55847bf7bd57362e04057adfd0737610619b7af01d5101019d275a171","size":[0.550000011920929,0.550000011920929],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":6912,"vertex_signature":"dcfdeb2a936b0009f716d44cec6b1d05de282b5ca8c1c2be6a9779f17cd2783c","vertices":4353},"folded_quilt":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":0.13,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"212abd63ff7b5df4a92bcd51dd783d8245eb93a6bb3e7d9c8c03023474d355ad","size":[0.400000005960464,0.319999992847443],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1152,"vertex_signature":"a9680b823192b05555f4ad95d36cf452816a59bfe3f727667b4f2cdd1991a4ef","vertices":900},"hatbox":{"bad_normals":0,"blocks_walk":true,"degenerate":96,"height":0.31,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"07612935088514a4421f50e52a49b2ce729841a42e1fc6df9649b9ada06c375a","size":[0.349999994039536,0.370000004768372],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1248,"vertex_signature":"5a31f54291dd11fc576d487ba0284b7f94b4ff35cd8e0b4234d0b60342201501","vertices":834},"heart_clock":{"bad_normals":0,"blocks_walk":true,"degenerate":64,"height":0.48,"interactive":"none","invalid":0,"mount":"wall","reversed":0,"signature":"e7b42709412f7ed567fd64320afd282f63d01411c905c4f01bf918cc1ba4d64e","size":[0.46000000834465,0.119999997317791],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1056,"vertex_signature":"af896c1c1866a952024c8e987b34467b780119e49cd3634b84daacb1dfe2b03b","vertices":751},"honey_basket":{"bad_normals":0,"blocks_walk":true,"degenerate":160,"height":0.36,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"b9e8376b5a781aa5977bb2f4f99f7db2fc9cdff820eb6b0eb6132e9b22d372f3","size":[0.560000002384186,0.5],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1824,"vertex_signature":"c85a33f1b4ad6c7262618519e3f1e723ff9cbe5f510b2f3dfd3cad1eb80f64a6","vertices":1198},"jewelry_box":{"bad_normals":0,"blocks_walk":true,"degenerate":128,"height":0.25,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"1790bd78291d81c58a4aff042243a06f9f9a4ab7a0167036ffbb8bb481ca5129","size":[0.319999992847443,0.280000001192093],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1536,"vertex_signature":"73464cbfc833731e202971f49398c0259bf2227c51558a5d7ce27179ef8ce584","vertices":980},"letter_rack":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":0.37,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"a23295dc0bce9c980ecbae4ded03819b3376b259770558fd2189c4535fa6e382","size":[0.370000004768372,0.219999998807907],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":960,"vertex_signature":"e9836a9c05d9d65e4ab2451752851fee271e081c73bb00a57b74a056bf43a0ad","vertices":750},"milk_bottle":{"bad_normals":0,"blocks_walk":true,"degenerate":224,"height":0.32,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"b4c6f8b5c01ad83b76992c6a6adf78119cfb450c22e053d1a9982298c63f2ba1","size":[0.209999993443489,0.209999993443489],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2208,"vertex_signature":"f305a7dbe37d2228bbb0a38756dfcbe395440a6d5676c53bc88cf7d1acdd657d","vertices":1364},"mushroom_lamp":{"bad_normals":0,"blocks_walk":true,"degenerate":224,"height":0.42,"interactive":"lamp","invalid":0,"mount":"table","reversed":0,"signature":"5c933aca818d9b353d598160e339b993bc4890f90abc2057fb02aafe85820bef","size":[0.409999996423721,0.409999996423721],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2208,"vertex_signature":"378b5f29e346c61289c5da06667404c53ab9806097aef8d35a40f4708b39ee78","vertices":1364},"notebook":{"bad_normals":0,"blocks_walk":true,"degenerate":32,"height":0.08,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"9c6ea646971009ff49652ab4ccf5962d3cb4b8f071d31a24c1812a064d95377a","size":[0.300000011920929,0.230000004172325],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1056,"vertex_signature":"b7f5766f2df8546d9f0258099a8c774cde7d6b8f3a0e7417e26f3641a455f69c","vertices":770},"patchwork_rug":{"bad_normals":0,"blocks_walk":false,"degenerate":0,"height":0.035,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"27aeee7a067d3de340f38bcd512bb0b5346cb8dcebd2cc27f826749c7b8009d9","size":[1.29999995231628,1.03999996185303],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":4032,"vertex_signature":"10a3e2b115885dd00c2108f787bbaa859a53e85694ff04d31d1c5787bd0e07ba","vertices":3150},"peg_rail":{"bad_normals":0,"blocks_walk":true,"degenerate":288,"height":0.2,"interactive":"none","invalid":0,"mount":"wall","reversed":0,"signature":"f41551dfcc1c5f71565b49fd9e4d67a4fcc8646335026de75118b146107512a1","size":[0.620000004768372,0.150000005960464],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":3360,"vertex_signature":"e939d26482dd9b4ed7407af2fa76ea7a06a1b3b282fb3793c4bf8503985161a4","vertices":2130},"perfume_bottle":{"bad_normals":0,"blocks_walk":true,"degenerate":224,"height":0.3,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"5f4831d09f8214addf03b2840621764b921bcc7c7f5fac51d50e657300dde013","size":[0.200000002980232,0.189999997615814],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2496,"vertex_signature":"10decf83e4ca6a7214dea92c29e25919d39356692e07c24f00f5925cef0044b4","vertices":1577},"petal_bed":{"bad_normals":0,"blocks_walk":true,"degenerate":160,"height":0.88,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"82e27ae371941d95087a03387ea12bbf69e4f7e42e7b96e6bfe811d910e47f10","size":[1.20000004768372,1.67999994754791],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":4704,"vertex_signature":"82a6dcaa3e453148d3c09554fde25f2acb385ccea9813e40d2f670537cebcb83","vertices":3448},"postcard_garland":{"bad_normals":0,"blocks_walk":true,"degenerate":128,"height":0.32,"interactive":"none","invalid":0,"mount":"wall","reversed":0,"signature":"c6d85a7dc003c256d82cc603d1250c580f45029bcbb7f34593df7e5081fe328d","size":[0.839999973773956,0.0900000035762787],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2016,"vertex_signature":"2d0340363e072aeb844020cc06809088c2167d88d6c72861615ba28d9604141f","vertices":1367},"reading_floor_lamp":{"bad_normals":0,"blocks_walk":true,"degenerate":32,"height":1.18,"interactive":"lamp","invalid":0,"mount":"floor","reversed":0,"signature":"904298c2483e336427e93f472183d4097897d608db1642ae0b332c764107bc3c","size":[0.469999998807907,0.469999998807907],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":832,"vertex_signature":"e937e814581b5b9ba3308a6cdc6dc216bb04162780712a5548816c65a908f82f","vertices":584},"ribbon_stool":{"bad_normals":0,"blocks_walk":true,"degenerate":160,"height":0.53,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"d63702020eff078fa95b74ec3094b92e8812fa6af09a19477e864b096ee0bed5","size":[0.519999980926514,0.419999986886978],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1824,"vertex_signature":"75d00936d828442867f32af64c49eab69ff581c0a43fb0ef1d9173b230040223","vertices":1198},"ribbon_trunk":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":0.48,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"f32509fd27776a9fac646100c06225eb9c193ac22df2490bce89ce6a198c7c12","size":[0.75,0.490000009536743],"surface_height":0.48,"surface_offset":[0.0,0.0],"surface_size":[0.620000004768372,0.319999992847443],"triangles":1216,"vertex_signature":"c779497245c1db6a88c0ed64a08a96e16b7cc0a7a940609816f7c6d350d263ad","vertices":903},"scallop_dresser":{"bad_normals":0,"blocks_walk":true,"degenerate":224,"height":0.78,"interactive":"drawer","invalid":0,"mount":"floor","reversed":0,"signature":"bd985a7bfd45f04bf2049c97d7e515f331f711b8d0c5c263992b756b180dbc4a","size":[0.839999973773956,0.980000019073486],"surface_height":0.78,"surface_offset":[0.0,-0.104999996721745],"surface_size":[0.720000028610229,0.469999998807907],"triangles":4128,"vertex_signature":"0bbbc290b626ee61ce63ebff58a4111b302b449a908004b75f35cf09b1f6b656","vertices":2888},"scallop_shelf":{"bad_normals":0,"blocks_walk":true,"degenerate":160,"height":0.26,"interactive":"none","invalid":0,"mount":"wall","reversed":0,"signature":"ae1af7ba0bd18da563316f15172b97656652112b777a260a784356f5354f098e","size":[0.800000011920929,0.28999999165535],"surface_height":0.26,"surface_offset":[0.0,0.0],"surface_size":[0.709999978542328,0.230000004172325],"triangles":2016,"vertex_signature":"0d6357d5d8b481dfa7968fc1ea04590d278cb493d96dc7cb820097a42d69f763","vertices":1300},"sewing_caddy":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":0.34,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"bfa24c868f0365a46bd6f17beae9752e8234b9be91ffed72476883a4b44b9a66","size":[0.409999996423721,0.310000002384186],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":960,"vertex_signature":"ce3dfc881c7fc1aab2075e8bc1b44767a56786ad0065e6ab36b50054dd78e414","vertices":822},"sewing_desk":{"bad_normals":0,"blocks_walk":true,"degenerate":32,"height":0.78,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"ecda2e7c1fd32ed4cc03ee97c829cb5c5026c7122558acc85a2f21fef7411d84","size":[0.980000019073486,0.579999983310699],"surface_height":0.78,"surface_offset":[0.0,0.0],"surface_size":[0.839999973773956,0.449999988079071],"triangles":1248,"vertex_signature":"f99f050ce6e3696e1d2d5b43e773498423453bd2c7f89d93e81ac187e3ba70f7","vertices":968},"spool_tray":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":0.18,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"522efe5aa05734a98523b2a7455f1c2366ee01faf64495a508eb4742e3a215bd","size":[0.400000005960464,0.209999993443489],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1056,"vertex_signature":"6c4093a99e4e2963bf756bada9e6025c6f6fc7149422914ab82a4da32b9cb312","vertices":933},"star_pillow":{"bad_normals":0,"blocks_walk":true,"degenerate":224,"height":0.24,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"977a141316a50fd45f7c3d605115497824858fb966ef282de83c6eb46e645df8","size":[0.529999971389771,0.529999971389771],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2016,"vertex_signature":"7c6da1a9a43d6a9caa6042e0162e3fa8976bbbb66b27d680a8fda24fe4da03a5","vertices":1190},"strawberry_clock":{"bad_normals":0,"blocks_walk":true,"degenerate":160,"height":0.37,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"1344078b7d182d0718b58cf210b3130b75792165650eb9335e823766a8c9a721","size":[0.330000013113022,0.219999998807907],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1728,"vertex_signature":"f8d52f37d4c04bcd03d74277d11a5c4f1f9f7b34b85d869e7dd0fdf315ab3188","vertices":1111},"succulent_bowl":{"bad_normals":0,"blocks_walk":true,"degenerate":288,"height":0.23,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"b33c8e147c2fe05a0141ad884e37f85767f1cd3f265e63d2bc31ef425fa17fed","size":[0.340000003576279,0.340000003576279],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2688,"vertex_signature":"d9348506eeb99cab385f48fcf95cce6ce008563e52b9011d611489d533bb2d29","vertices":1617},"tea_cup":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":0.2,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"babb28a4a7cd6a445755e61dd4c8edd9f5822313e5b7a1dbcf926eada8980abd","size":[0.280000001192093,0.219999998807907],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":800,"vertex_signature":"c20b77387799c589d6473155ac1e9037dcd3556ac4ada721617fa7b0e78cd97d","vertices":567},"tea_table":{"bad_normals":0,"blocks_walk":true,"degenerate":32,"height":0.57,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"0161130dffa9cdf21e2e9deb2b542290451758550c08b39dbebd04f26f70511d","size":[0.769999980926514,0.660000026226044],"surface_height":0.57,"surface_offset":[0.0,0.0],"surface_size":[0.479999989271164,0.389999985694885],"triangles":672,"vertex_signature":"9946717624d41c21cfc5e5b839b90ba2ff60ffb30bbbadbe526a12601bea92e2","vertices":518},"teapot":{"bad_normals":0,"blocks_walk":true,"degenerate":64,"height":0.36,"interactive":"none","invalid":0,"mount":"table","reversed":0,"signature":"a63f04f9416fe4524ca7eae93e19502fdb8d99ca2bc1bf0a962d81beb61282dc","size":[0.469999998807907,0.300000011920929],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":1024,"vertex_signature":"24b179ae96a81fb680ed4630826e1d1f65ee8b7c0c9cf39c05616ef5cb07c1ca","vertices":667},"tulip_planter":{"bad_normals":0,"blocks_walk":true,"degenerate":192,"height":0.58,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"392ab073a80bba31d402af97e5ea0871fae2157f41bf0ef3b4fe13aae3cb971e","size":[0.560000002384186,0.319999992847443],"surface_height":0.0,"surface_offset":[0.0,0.0],"surface_size":[0.0,0.0],"triangles":2400,"vertex_signature":"281e38231f91a8d672f06570f95027d5c3e277155d93d8226baed38f98cf3ef1","vertices":1581},"tulip_stand":{"bad_normals":0,"blocks_walk":true,"degenerate":160,"height":0.71,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"246b3a9d48f283a495e01dec9f53f708ef2f50e7c3dcba482197786abf7e81d3","size":[0.560000002384186,0.560000002384186],"surface_height":0.71,"surface_offset":[0.0,0.0],"surface_size":[0.360000014305115,0.360000014305115],"triangles":1728,"vertex_signature":"7d287d9366dd44feb709c7b89541b8197132ad33149bc3ea600303d678b5139b","vertices":1111},"window_bench":{"bad_normals":0,"blocks_walk":true,"degenerate":0,"height":0.64,"interactive":"none","invalid":0,"mount":"floor","reversed":0,"signature":"dc40f2e3ad57b2b6e73e76f188afbaf5e1e9e15bfbce04a6c4db0421e62255ca","size":[0.980000019073486,0.479999989271164],"surface_height":0.454,"surface_offset":[0.0,0.0450000017881393],"surface_size":[0.839999973773956,0.25],"triangles":1728,"vertex_signature":"c4fe6247b69b0733eca47393dac780435376c634633694aec486514f6ea6bfcd","vertices":1398}}'''
const RAW_HERO_SHA="e10aedf575db12a1ff6b420532fd8ce97846dc2e524f9cd50cc40057983dbb0a"
var checks:=0
var failed:=0
var baseline:Dictionary
var final_stats:Dictionary={}
var changed:=0
var tri_sum:=0
var vert_sum:=0
var degenerate_sum:=0
var bad_normals:=0
var reversed_sum:=0
var invalid_sum:=0
var max_tris:=0
func _initialize()->void: _run.call_deferred()
func ck(ok:bool,title:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("QA11 CATALOG FAIL: ",title)

func geom(node:Node3D,def:Dictionary,support:=false)->Dictionary:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256)
	var vertex_hash:=HashingContext.new();vertex_hash.start(HashingContext.HASH_SHA256)
	var verts:=0;var tris:=0;var degenerates:=0;var invalid:=0;var normals_bad:=0;var reversed:=0
	var expected:=AABB(Vector3(-def.size.x/2,0,-def.size.y/2),Vector3(def.size.x,def.height,def.size.y)).grow(.0025)
	var outside:=0
	var good_indices:=true
	var bottom:=INF
	var color_sig:=HashingContext.new();color_sig.start(HashingContext.HASH_SHA256)
	var faces:Array=[]
	var meshes:=node.find_children("*","MeshInstance3D",true,false)
	for mesh_node in meshes:
		var m:Mesh=mesh_node.mesh
		if m==null:
			invalid+=1
			continue
		hash.update(str(mesh_node.name).to_utf8_buffer())
		vertex_hash.update(str(mesh_node.name).to_utf8_buffer())
		var transform:Transform3D=node.global_transform.affine_inverse()*mesh_node.global_transform
		for surface in m.get_surface_count():
			var a:=m.surface_get_arrays(surface)
			var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var normal:PackedVector3Array=a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL]!=null else PackedVector3Array()
			var color:PackedColorArray=a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR]!=null else PackedColorArray()
			var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX]!=null else PackedInt32Array(range(v.size()))
			if v.size()!=normal.size() or v.size()!=color.size() or ix.size()%3!=0:
				invalid+=1
				continue
			hash.update(v.to_byte_array());hash.update(ix.to_byte_array())
			vertex_hash.update(v.to_byte_array())
			color_sig.update(color.to_byte_array())
			verts+=v.size();tris+=int(ix.size()/3)
			for i in v.size():
				var c:=color[i]
				if not v[i].is_finite() or not normal[i].is_finite() or not Vector4(c.r,c.g,c.b,c.a).is_finite() or c.a<0 or c.a>1:
					invalid+=1
				if absf(normal[i].length()-1.0)>.015:
					normals_bad+=1
				var p:Vector3=transform*v[i]
				bottom=minf(bottom,p.y)
				if not expected.has_point(p): outside+=1
			for i in ix:
				if i<0 or i>=v.size():
					good_indices=false
			if not good_indices: continue
			for i in range(0,ix.size(),3):
				var a0:=v[ix[i]];var b0:=v[ix[i+1]];var c0:=v[ix[i+2]]
				var cross:Vector3=(b0-a0).cross(c0-a0)
				if cross.length_squared()<1e-18:
					degenerates+=1
				else:
					var n:Vector3=(normal[ix[i]]+normal[ix[i+1]]+normal[ix[i+2]]).normalized()
					if cross.normalized().dot(n)>.15:reversed+=1 # Godot mesh winding clockwise
				if support and def.surface_size.x>0 and def.surface_size.y>0:
					faces.append([transform*a0,transform*b0,transform*c0])
	var support_error:=0.0
	var missing_support:=0
	if not faces.is_empty():
		for z in [-.35,0.0,.35]:
			for x in [-.35,0.0,.35]:
				var p:Vector2=def.surface_offset+Vector2(x,z)*def.surface_size
				var origin:=Vector3(p.x,def.height+.10,p.y)
				var best:float=-1.0
				for face in faces:
					var point:Variant=Geometry3D.ray_intersects_triangle(origin,Vector3.DOWN,face[0],face[1],face[2])
					if point is Vector3 and point.y>best:best=point.y
				if best<0:missing_support+=1
				else:support_error=maxf(support_error,absf(best-def.surface_height))
	return {"signature":hash.finish().hex_encode(),"vertex_signature":vertex_hash.finish().hex_encode(),"color_sig":color_sig.finish().hex_encode(),"triangles":tris,"vertices":verts,
		"degenerate":degenerates,"invalid":invalid,"normals":normals_bad,"reversed":reversed,"outside":outside,
		"indices":good_indices,"bottom":bottom,"meshes":meshes.size(),"support_error":support_error,"support_missing":missing_support}

func near(a:float,b:float)->bool:return absf(a-b)<.000001

func same_contract(def:Dictionary,old:Dictionary)->bool:
	return near(def.size.x,old.size[0]) and near(def.size.y,old.size[1]) and near(def.height,old.height) and def.mount==old.mount and def.interactive==old.interactive and def.blocks_walk==old.blocks_walk and near(def.surface_height,old.surface_height) and near(def.surface_size.x,old.surface_size[0]) and near(def.surface_size.y,old.surface_size[1]) and near(def.surface_offset.x,old.surface_offset[0]) and near(def.surface_offset.y,old.surface_offset[1])

func _run()->void:
	baseline=JSON.parse_string(BASELINE_JSON)
	var defs:=Catalog.get_defs().filter(func(d):return not d.id.begins_with("home_"))
	ck(defs.size()==40 and baseline.size()==40,"all original 40 SKUs retained")
	var distinct:Dictionary={}
	var start:=Time.get_ticks_msec()
	for def in defs:
		if not baseline.has(def.id):
			ck(false,"unknown catalog identity "+def.id)
			continue
		var old:Dictionary=baseline[def.id]
		ck(same_contract(def,old),"exact QA1 save/placement metadata "+def.id)
		var node:=Catalog.create(def.id)
		ck(node!=null,"real model exists "+def.id)
		if not node:continue
		root.add_child(node)
		var g:=geom(node,def,true)
		final_stats[def.id]=g
		ck(g.invalid==0 and g.indices and g.normals==0 and g.reversed==0,"valid triangles/normals/winding "+def.id+" metrics="+str(g))
		ck(g.outside==0 and absf(g.bottom)<.0026,"every vertex inside unchanged bounds, bottom grounded "+def.id+" metrics="+str(g))
		ck(g.triangles>0 and g.triangles<12000 and g.meshes<=2,"bounded source mesh/draw budget "+def.id)
		ck(not distinct.has(g.signature),"distinct silhouette/geometry signature "+def.id)
		distinct[g.signature]=true
		ck(g.vertex_signature!=old.vertex_signature,"authored vertex geometry changed, not color/index filtering alone "+def.id)
		if g.vertex_signature!=old.vertex_signature:changed+=1
		# An improved design may still contain a few shared-primitive pole triangles;
		# total quality is strictly improved against QA1.
		ck(g.degenerate<=g.triangles*.112,"degenerate rate within prior worst-case "+def.id)
		if def.surface_size.x>0:
			var tolerance:=.016 if def.id=="window_bench" else .005
			ck(g.support_missing==0 and g.support_error<=tolerance,
				"usable support height "+def.id+" worst gap/protrusion "+str(g.support_error))
		tri_sum+=g.triangles;vert_sum+=g.vertices;degenerate_sum+=g.degenerate
		invalid_sum+=g.invalid;reversed_sum+=g.reversed;bad_normals+=g.normals;max_tris=maxi(max_tris,g.triangles)
		for variant in range(4):
			for style in ["plush","clay"]:
				ck(Catalog.apply_variant(node,def.id,variant,style),"variant style apply "+def.id)
				var variation:=geom(node,def)
				ck(variation.signature==g.signature,"unchanged placement geometry across palette/material "+def.id)
				ck(variation.outside==0 and variation.invalid==0 and variation.normals==0 and variation.indices and variation.reversed==0,
					"all 4x2 variations safe "+def.id)
		if def.interactive!="none":
			ck(Catalog.apply_state(node,def.id,true),"interaction on "+def.id)
			var on:=geom(node,def)
			ck(on.outside==0,"interaction-open vertices stay within collision contract "+def.id)
			ck(Catalog.apply_variant(node,def.id,3,"plush") and node.get_meta("state"),"style keeps state "+def.id)
			if def.interactive=="drawer":
				ck(node.get_node("Drawer").position.z>.1,"drawer movement true")
			else:
				var bulb:MeshInstance3D=node.get_node("Bulb")
				ck(node.get_node("LampLight").visible and bulb.material_override.emission_enabled,"true lamp emission")
			ck(Catalog.apply_state(node,def.id,false) and not node.get_meta("state"),"interaction off "+def.id)
		node.free()
	print("QA11_CATALOG_METRICS changed=%d tris=%d verts=%d max_item_tris=%d degenerate=%d bad_normals=%d reversed=%d invalid=%d cold_audit_ms=%d" %
		[changed,tri_sum,vert_sum,max_tris,degenerate_sum,bad_normals,reversed_sum,invalid_sum,Time.get_ticks_msec()-start])
	ck(changed==40,"all original models changed geometry")
	ck(float(degenerate_sum)/maxf(1,tri_sum)<5472.0/84064.0,"global degenerate triangle ratio improves on actual QA1")
	var raw:="res://assets/local/my_melody.glb"
	if FileAccess.file_exists(raw):
		ck(FileAccess.get_sha256(raw)==RAW_HERO_SHA,"exact original character GLB bytes unchanged")
	else:
		print("QA11 source GLB byte check not available in packed remap; actual hero mesh regression remains separate")
	_cache_bench(defs)
	print("QA11_CATALOG_RESULT checks=%d failed=%d" % [checks,failed])
	quit(0 if failed==0 else 1)

func _cache_bench(defs:Array)->void:
	var parent:=Node3D.new()
	root.add_child(parent)
	var reference:Dictionary={}
	var instances:=0
	var mesh_draws:=0
	var start:=Time.get_ticks_msec()
	for i in 100:
		var def:Dictionary=defs[i%defs.size()]
		var n:=Catalog.create(def.id,0,"plush")
		if n==null:continue
		parent.add_child(n)
		instances+=1
		for part in n.find_children("*","MeshInstance3D",true,false):
			mesh_draws+=1
			var key: String=def.id+"/"+str(part.name)
			if reference.has(key):
				ck(reference[key]==part.mesh,"immutable mesh shared across instances "+key)
			else:
				reference[key]=part.mesh
	ck(instances==100 and mesh_draws<=200,"100 concurrent nodes, at most 2 draws/item")
	print("QA11_CACHE_BENCH instances=%d mesh_instances=%d unique_mesh_resources=%d warm_host_creation_ms=%d" %
		[instances,mesh_draws,reference.size(),Time.get_ticks_msec()-start])
	parent.free()
