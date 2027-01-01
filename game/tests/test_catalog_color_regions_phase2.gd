extends SceneTree
## Phase 2 exact-region QA. Baseline hashes were generated independently from
## archived QA1.1 source, with the same pinned Godot 4.8 engine, by hashing
## each mesh's raw vertex/index/attribute bytes across all 40×4 variants.
## No baseline model or private asset needs to be duplicated in the APK.
const Catalog=preload("res://scene/catalog.gd")
const BASELINE_JSON='''{"bentwood_chair":["26fa67eb717e6cb7ac86b5db565ae55e8d27dacc6720c8068f4870fb4c44cc88","2e2ffaa13efebd244a4d6ccbfa4686fe013b811205e756856df75873f96d71c8","21b9b5b4a2187ae97c56fe820cecb167d6ff673037585b33b9682a56e7d7e7cb","40bf01f892ca9e9522aa8090b9758a702bb13971fda13388755ac5e5c67ba97e"],"berry_cushion":["4742a1dfcaab51ef63280e5a1139652ca9ad9e57350f68b4f5863721a411be8a","65a619022e2a3460ae8033421e77b3d15071b25d1f8b31975b28487d4f6e92c5","c0ddff6961a48a4dbdb31cd4b5ed3f2344f632f135ea7c3b5506bf415fc8d925","0898fc88f36bec19fbc7e9f684af3b339608ce030ef7ad7e4d1cbe4628b28653"],"blush_bookcase":["dfcc27a54c4149de2d18fcaa25900cfd7b392e67e029eaf6885f7c1c3f8328fb","18c74d76ca7f4c8a2b88ac6be5300fe5ee60c815ef0a518e7372b1ed07783d9e","91f475000ef11f2c42a75e1e686a3ea81320852e1a9f60828eab51f8418168a6","ddbb69122f27eb37bd40cddad7a7c591a0d60f4fd202ada65c5d03f980a2eba6"],"botanical_frame":["98a3ff138413fc6a503c09ab1fefa9c8fe734484c4e60cd8f1ee08dcfb089c27","0c995574ea726345e5cdfd7afcae4f4c8634053306a47e49f4927abb29e778fb","a54ef7ca1d2c587a7dd6af26c1cea383540cdded4f701c9976904517f9d31a32","78362b08666cf30b9d65ec9f49835f3620c65946201b3de78d9a405160cbe696"],"buttercup_lamp":["d2b3960356ad42792f192c454999917028cc23238f3f5be46e5f154149d07e13","c79f63fa60084f00ac02e754d8a285b87901549475d92ed0214f028df6aa5a9f","ed9fb1caa86cf100d4469c42c9193f18ba51eb855e4fe3f5c90b85636cde15b0","ce2367edd4ec251b009aa089c330a9b9cb61e711d7a4675ad195b2a10c9eece1"],"cake_stand":["dcab5cbd7e78f16dd31b9fcb261671735a0c45169bcdfb5603d630eba7577045","ebbad705aabcb1162ea77e969987688232a2f637d29bb165f07566b3d5aaeacd","bd3edb9763010c7699b7d968bf521858e4179b43dff8bb507b73ccdd6498c71a","96b9d173bac0a03d389961dbd0efe858dffd4ddac82c510a43055fc1a840c51e"],"daisy_pot":["3cdc1360880be0b2153f726e3f1d78d3df07319fa2ec60b3a310fdf96475b9e6","93a29df99c584b50fce76a9503dd88f9b5d6bb1bc471a4213837d4213dbe35d5","b221cc81db4cfff1df669172a83de714279769b8b7e54221b32c1f656f231af4","178a07cc986680d282adb22c19fa3cea2979207b9c092ccf6d6f296e79923610"],"embroidery_hoop":["8d3466d73abdf35b7a57a204fc91aafb45e03f3c624657b2b1e56a110897f3b0","a0893ea5a344f1fc3ff2131b3cd6664dd6293e94220310f1f95e6f9f7e3d95e0","1812c215391e85a6c5fa0ff57e7c12ac360a87b1d9db88ebdbd8d22adf8ff4f0","22e97405283b956d2877da3d0cbc35f104cab163a9bbed4ca66b0c46734e6277"],"fern_pot":["4d4f79f23ba1746ffdb52015622d3baaa68a983ea67a2fd40915dfd85f657a6a","d7e7fa908d7e3094f91a7ef10160c1e1336f5f3da9ebf8643501eb404ff7311b","9d0f57a43375f9bc8f5fc9d749348459d29793b9065a820faf186d8e044f5b4f","d2d894d18cb5ddad120ebed2680192e188b586d5abe2da433999a719fa5ffb92"],"folded_quilt":["6f5696df852d57a1a112243a288d9ccb801c30a8264a35d1b7f49c512e2f7bcb","de9350387a0f4dba0d1afc2408b76b32cf1c334033eb2b016f69fcb9c6fa742d","8c8eb6642f28781dd2be5ee236a9587858f8b2297e1c9d31237ddb7b1036cf7e","5bc0ca6172083e815815a4f799e7b7a1c0faac730d124bae05ee72d46d150a60"],"hatbox":["868d05b850b66e44e08f1ed19380c4f818f6480a5c5020d2d1f4a0c529a16af1","5e552b246f479e4615e1053ac4978788244d9655ac0dfd8db2ebe64d0d07920f","97f4203bb375e0b6285c4fbb2733b139ecf83496eaab10d2f6cdc653c77ad7e6","7f9351445f2b2664d222af222363cb166d6c81f53d514d25f2dc1e351db9cf04"],"heart_clock":["9ff57883fa794a431e0a19dea75dcf8681ee6fc9342471468b0fd14e9083360a","dd15807742840d502473a53216bcb2d775e532922e848b41b07fe7f9d34b98a6","60faefc73261f1ff1ba336ab2e061e6b80ecfe6011a0298149a2416a3fc70739","0393671fe071c6dd8fe81fa72b9a2e5011f90099cde26426f27b2b0f27d20b16"],"honey_basket":["c81c2e64dbaccb72a5e84d2af587c7ed388df47533a2f8b1237ad7860b0e853d","8cfa204336eb85474eb1fe496831171b25749d2035097ee196f53c9806d4cb2a","234e0b1d3cc982754bc0a8e4f3d8e0d82f3b21af211653be487c8f561620b957","277872a44280865755683f86aae8895b4f45a37f7f54d112be924d6a5d859088"],"jewelry_box":["e87234f9494c5cd8136c248716271d378cfd28a647cbc36a6e31f414133d10b1","f904fe6081214a1a49aa46cfe713956ea0b44b9b2ff8516a6d0eeb3371767b22","ae37a1a743e99b2f0c7c727f4cec94812532e3521e6124e875eb0a70f342cce8","0ef4713c8c5e3dfc3978f84c78e0ec887e16723fc25cbe787c48afba8f9baf80"],"letter_rack":["19c08b5b1b31c18bf5f785ec80d385f175f7c83827538100d5dd7901f0a9cd78","1ceb3466d27db7ce390f6f107a84c185efeb94786f36aec2335f8918fd75b10f","ad0e0ee916a61c09d47673bb5d74c3b85d835da372f8ac88fddc732c7a3845cf","0312eafd8d2c611dc9e75add2a1f60712cee903cf7141ff88c019a8f720077b4"],"milk_bottle":["fa81ebbaee64ae78e5cb046da31d3e68cd3b95c47225d4b9a91bd8ca06a2415a","0bc29bbc2622968d6ccf712e14d1e86c85d4e9dace1bc472f98f0f11ea1b0e8e","784d3b1ee86e716fcdd6540900555af583e8f61381f37881ecf0ae85149932e9","fc4af07226a7bd618275085a7a29673a2d71d0dd9b4b7c816e6695fa6d9c4dae"],"mushroom_lamp":["85dc26ec9bcb6b90cf47f0170812b58c0dbce9f317f4ca9890667144ca089ca8","60c140e4fb0776abfea27468162c9ffe922fa5ae73580c7307e671794394ce06","f34032ea68775339581e4729688794b1e25882f13f26a64f714f7fcd54bff450","fbe1b9f432d3c1bfa02681232ed4cfd1d2433d35f1917adff8d02f5b0f6f0b5e"],"notebook":["a3f990615686625628bd7af612cc10a6ed9079f0ce47b06249ec6ed418c3246d","200664d85b545b680c55878552d5be7839a8061da3684403b2d538bc7630e3ed","d0adfde3f84c75c66bde1bab9196fc3cc841ca1dfcfec19fe9f8a1e1a7f2ee39","dc9973b47dbe309d72fdb96c038e32ddbd597cb83c51630d4868931973667de6"],"patchwork_rug":["6c9f65cc1ec7134f1abb45f7016376082d3aa9fa711322889b512fd4af551aa1","a427fbcd28a0c06222fed08d4d211e5aaf66f9973d63dd13bcf8f0c1e40bdbf9","84eb156cb66944fe67fed3aaf61dbfe1c284d4c4c3b8015703755976d3b97af1","d29af640480db77123ebfebdd1e05e8505792fd4c61998135bc684f50c1b6631"],"peg_rail":["7567a04401281437464bc87d09feb573f7b10d580b3199ab67afc2aa50f6d1f3","284bc65a68b4f64e4f5e184eaa45d2a425b66b71d6cced5c9a5082476eba142b","1df722e95695b834bbd2480225e2d84f4341d9a2f298b1d73a6ef27c4b2ea0e0","d7a152b4aae950d7f9234323cb2258d5427d15744821b1ddde5421479a71b2c4"],"perfume_bottle":["0351dcebdacb274e4339634e853ee946a07d8379f74b2f9a9a90b7547d6993b4","690ed4c5ee83c464f22945d339cbc51fc929bc8135272210552d1ae4866db383","e6d3d4d10eef1e38598c1750847b741ff40dc3a319e88f6bacdb0d1b36d64e64","77cc1358202c394c7a0f803d9ad9fb753648a86fbe377877581d6a16e1553fe7"],"petal_bed":["a4f2ba8196623ad6b0489b23fda60bb4e9a14b483609e48385c57cd46f229fe1","e5359535260ec57f373b3d41cb3b16b609a174528707ff1ca58a1af3f9a45d25","23082a0b8cb5543133274b198b9bdd3c077908ef414184aa4c9a4ccd64efb42e","53edd95e17c6dba7105c46bfbc5ba35d9861e5e7d290dfbc593a0891d248bb45"],"postcard_garland":["ab2f0011689981bc86e08d4be128688f016c0d17e6f6c7819f3f9c1cf2f8d220","dfd1a4aa645122df2a9f29a16892d98afe57e49208e3e0d7814638a00eb8c73d","cd2a4f2e6e044bee0176ec4e3b793a084e37abc1e9793b2c9819f206e821f6e2","cb68f6d6a2c2e11945cf8bd38d0d9c57aff661b43a0a4c6f389c2f5c296dfb67"],"reading_floor_lamp":["9f19c189883a4799c37001a2e1acedeb366557b752be90e8599e285de364e1aa","0d8044844465a076d4fa8e96885f8c6a01e57786ae232eedc145bd5571eff8d7","f511ffa79234c3d4e55f310117b3c379a24792b9a002d1816728193c350e0f73","04a194b840bb605ce399551c075bf31c6962306eda5f077c49d9d436aa627657"],"ribbon_stool":["4ec67f69409bca62973ea3b8bee607e17d802c75784aa06a549cc0e53b7636d5","77cb25c94de6fe13b5755a8b7a3cd34bcbf28e18b09940259006d31bb48272d4","52f4ddcb326688a4382ad2509f247437f842f863481c5a591c3821c9bd0a1668","6439c606c11eb2b9eab8d0e17873989b4f656c3bf527fac983cd4cebacc7a89b"],"ribbon_trunk":["d2c73dc17838cf19db88ce881bebd323d05486cfd2041129307fa6ebf08e08c4","7c951f9db889c322b0eb722bffd615107ddc51df4c2181bf5483d51c183c6dfa","ed0d04a9fdc807b468f53afc61f1189291b3fee3ab77c2bee4e70164292546f6","2d3307853583aa2ff8bb08ccd733da2bb803c508473ab75f4438fcef289c5c18"],"scallop_dresser":["3ee404d362a3201a3b46039be3c29cade62f996cb295a28919a36c565b9d5c23","35d0229a0559c13873db8fff3d1bbf105bb280d6067e8e8f9fef28a9d6ad2288","b241d1227e9b2dedf275ff2fe8f4438772752db8ebae8a628870cfff08fa2213","508c84eeb41803bbbc79e74d121f529e2b4543401fb9f14fb274dde3f000537e"],"scallop_shelf":["847ba9df82975401020d22adfb86f517835fe1641b588394fbddbe49f0ab537d","8f865fe38d3a5b7d0733becaf6f2856ff99cb7cc77e532046ac7ab56db178df3","d4b93db3628852f5f1302c2266fa8a926dfb52bd994f3f9e6fcdbee4599bb89d","da7d6ad7fbc86e63f6c09da19373f8a448e3baa5b61b886d4ee896ce402eb5b0"],"sewing_caddy":["d43ad4759366fc8c862a9c75602af62133e8be84fc94a2a602f81c8c7c4a8a3f","770f8dbaab267412ede4f72a57ad1fde278a005571c2bc76f93e9c1fa2eae974","ecbb79f654511cca3a6c0740c4e9f23606128df6a5beb69d55efa471f0c3aabc","8422be2eba36b7a73c2916e3f04b859f80f90e9ce2d3eccd0e2ae3ba9fbe479e"],"sewing_desk":["d33754204f100bc945c9041881bf71bef86bfc81a708e26123493a2a822c8d00","33a01caf9966368fbe1c15c1a80a8af0c0aeb6634fa561eb57cec78696cc685a","f192121f663f69b27d2aa2bc5904fa82588d086cf3a0ed9b16211b8f853b602f","8bf548e6d174ce8384adadd5c42a98b743b75e1e0cddf89dd3574b0bcf750781"],"spool_tray":["8e86548ca3d882acb011af60ed1e303bcf4c4382defa471d83344f51e1777ae4","a248d07770b83363d44a984af48d99710bfed1150ef8f7a6aa5faf85b3071a59","c3a417b5f4830d22b9dab82fb0bdf5f36693edb4d089b031a443f5d42d2d02b5","ec3713575d721aeacb962cf402597e9be307bef0806be610c35ec1d83278596e"],"star_pillow":["321c3fc268b0d3e6a3cc8130f884fa769cb599d856eea8f65030d8641b9f5a5f","873c412db314c34f26a6686d728ac24f209ee6b6b737accc21458e520ec9824f","c7f23053ba7c7bfe959f9fd0b9e590e835dd2f42507fdb29397d8e37d6c30083","96a22cc748637a8d4f8f5788f816a43d222f9c0d0b7310c7f2fac360b70482c4"],"strawberry_clock":["1a364cf7081e41b4da33be2dbaadf8ad1f9fbb9dc694bdc95b162f8d5f30680b","26a9adad52f3c884b29f1f3176011f2500d73cf1170d4e9ed5c322988f899214","f62a265e6f0a3f27091e2782a2d61e113e091f36fcd92b49082eaa49a1c801f8","7fdc2df193cc48109ce94f0469f8c6f5b2b40c1202bec463c84b7955f31e27dd"],"succulent_bowl":["3929ceb35b64e5399a1d78e7995d2719c833ac1ab75178b4a45791f4cea6c93a","f1e725b56a951f7dc9996a695d73cb09524d313ae5b50725672ce78e78abc681","36746094ba4174e5e5f7d51aa32a73e79a522e4e151a5f1dde4778a366a903ef","e7e6c750e2a07b00a0d3b325839695b376a56b92b4c1377e73ff3aa3635d8457"],"tea_cup":["df51fcf49af3a5348ae76277b9d7f0205df704ee7deb8ef12a92f0de16a66ab4","58475ca75fd4e1c60b747fab3247da04748ecc9f431d78b2f9417a4f435c2c14","c74b69c482f1c5895ea70dd15543ee344fafd7eb8a88463456812316dede5b7a","ae6d83affc0b31c332f2d5dce6fbae4fd6cef4f9ea9551c8b0b588264a640206"],"tea_table":["ee38f74e71189e2b9e7305e6e7924dc00a1a3f0991fbf6a12df0eeca4265e89e","781339c79969a23f9b7286522a0d8607f91bfa4fe26a535d19531f9afcfe97ec","8e008a1736c646f190d405253959bc253ad1747e5a6d9239571b2ce8a3ed8bba","b9fc1dc089bfd7b19c26feaf38b27fb0551f4a2ee95d33d4adbc9fb0587be5ad"],"teapot":["76b6ba0d432f7155caca0ff2b0a8a5e96e8ee6a9d528b4d1c10a829d446ab286","0f8e0de8ab25bce5edbe9c6c95ebd3f19db6efc80d88b93501b0954efa05f027","dca12984bf44f4657fe00df524f2b97c131c02b0e70e5ede9901f773a2a78c4e","886411ae36a83bc6df555107d5404da646967776147674c20e1a7535bb7467a9"],"tulip_planter":["f03ed0d5955168f7e70e6683ac05cb50644191ca93265259b924ce0f5ac4e401","cb193973942e17aa3e58b3fcbb4e48849b27f13b5a984172c8ff80a29fc779b2","581264bb16aa7a0eb48cae70810a837e669b7f1099cf257877ededd7f9e2f4ff","7dcd0ffda8ee27e1cbba0872b0f485e6a6a9f41d81de69634549de6187d6723e"],"tulip_stand":["5a20f0093eda17ac4ffbc8d5154fafd5778a8b9c66b2e4e387049d5774e755f2","5bd44848337b16d254d2faefee715395d32fead1c539ad672280d25e12a814fd","284f12819d319d589199c903db9d132271615401189e17a29c425d8b5d7112d2","fc744b3f2e1b51eb19f9433ff7b17807bef22dceb248ed7c8ba36b7df99e9bbe"],"window_bench":["b93b70df1d39ca7943347eeb57bad8349ddeb8055d73207d40d5335b984d92b6","eb2111dafaa5e0fafd9998b7c6d1ff67a82fc610c9cc5a62167969692e81dc3e","7bfbb5c4ee3254d81edbbebda7f1eadee8692bae8f5295468060a7028596d9fd","be2f226970377ad4f036df076192e4ac1ceb6f019dcad85ebf6556ba89e87030"]}'''

var failed:=0
var checks:=0
var changed_parts:=0
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL: ",label)
func arrays(node:Node,label:String)->Array:
	var part:=node.get_node_or_null(label) as MeshInstance3D
	return part.mesh.surface_get_arrays(0) if part!=null else []
func same_geom(a:Array,b:Array)->bool:
	return a.is_empty()==b.is_empty() and (a.is_empty() or (a[Mesh.ARRAY_VERTEX]==b[Mesh.ARRAY_VERTEX] and a[Mesh.ARRAY_NORMAL]==b[Mesh.ARRAY_NORMAL] and a[Mesh.ARRAY_INDEX]==b[Mesh.ARRAY_INDEX]))
func surface_raw(node:Node,label:String)->Dictionary:
	var part:=node.get_node_or_null(label) as MeshInstance3D
	if not part:return {}
	return part.mesh.get("_surfaces")[0]
func raw_geometry_equal(a:Dictionary,b:Dictionary)->bool:
	return a.get("vertex_data")==b.get("vertex_data") and a.get("index_data")==b.get("index_data")
func raw_hash(node:Node)->String:
	var ctx:=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	for label in ["Body","Drawer","Bulb"]:
		var surface:=surface_raw(node,label)
		if surface.is_empty():continue
		ctx.update(label.to_utf8_buffer())
		for key in ["vertex_data","index_data","attribute_data"]:
			ctx.update(surface[key])
	return ctx.finish().hex_encode()
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var baseline:Dictionary=JSON.parse_string(BASELINE_JSON)
	ck(Catalog.get_defs().filter(func(d):return not d.id.begins_with("home_")).size()==40 and baseline.size()==40,"all archived SKUs accounted")
	for def in Catalog.get_defs().filter(func(d):return not d.id.begins_with("home_")):
		var sku:String=def.id
		var schema:=Catalog.get_color_parts(sku)
		ck(schema.size()>=3,"multiple named real parts "+sku)
		var keys:={}
		for p in schema:
			ck(not keys.has(p.id) and Catalog._valid_rgb(p.default),"valid unique part "+sku+"/"+p.id)
			keys[p.id]=true
		var node:=Catalog.create(sku)
		var other:=Catalog.create(sku)
		root.add_child(node);root.add_child(other)
		ck(raw_hash(node)==baseline[sku][0],"byte exact QA1.1 default "+sku)
		var template:Dictionary=Catalog._template(sku,0,"plush")
		var source:Dictionary={}
		var labels:=[]
		var active_regions:={}
		var raw_source:Dictionary={}
		var indexed:Dictionary={}
		for label in ["Body","Drawer","Bulb"]:
			var arr:=arrays(node,label)
			if arr.is_empty():continue
			labels.append(label)
			source[label]=arr
			raw_source[label]=surface_raw(node,label)
			ck(node.get_node(label).mesh==other.get_node(label).mesh,"default cache shared "+sku+"/"+label)
			var regions:PackedByteArray=template[label.to_lower()+"_regions"]
			ck(regions.size()==arr[Mesh.ARRAY_VERTEX].size(),"vertex region count "+sku+"/"+label)
			var used:Dictionary={}
			for index in arr[Mesh.ARRAY_INDEX]:
				active_regions[regions[index]]=true
				used[index]=true
			indexed[label]=used
		ck(active_regions.size()==schema.size(),"every advertised part has indexed geometry "+sku+" "+str(active_regions.size()))
		for i in schema.size():
			var part:Dictionary=schema[i]
			var chosen:="#1234F1" if part.default!="#1234F1" else "#E82980"
			ck(Catalog.apply_part_colors(node,sku,{part.id:chosen}),"apply "+sku+"/"+part.id)
			var changed:=0
			var changed_visible:=0
			var mismatch:=0
			var geom_ok:=true
			for label in labels:
				var arr:=arrays(node,label)
				geom_ok=geom_ok and same_geom(arr,source[label]) and raw_geometry_equal(surface_raw(node,label),raw_source[label])
				var regions:PackedByteArray=template[label.to_lower()+"_regions"]
				var colors:PackedColorArray=arr[Mesh.ARRAY_COLOR]
				var base:PackedColorArray=source[label][Mesh.ARRAY_COLOR]
				for k in colors.size():
					if colors[k]!=base[k]:
						if regions[k]==i:
							changed+=1
							if indexed[label].has(k):changed_visible+=1
						else:mismatch+=1
				ck(arrays(other,label)[Mesh.ARRAY_COLOR]==base,"other instance unchanged "+sku+"/"+part.id)
			ck(changed>0 and changed_visible>0 and mismatch==0 and geom_ok,"only selected region changed "+sku+"/"+part.id+" count="+str(changed)+" wrong="+str(mismatch))
			if changed_visible>0 and mismatch==0 and geom_ok:changed_parts+=1
			ck(Catalog.apply_part_colors(node,sku,{}),"reset "+sku+"/"+part.id)
		# Invalid edits are atomic; variant/style swaps retain absolute override.
		var first:String=schema[0].id
		var last:String=schema[-1].id
		var overrides:Dictionary={first:"#12ABEF",last:"#F09230"}
		ck(Catalog.apply_part_colors(node,sku,overrides),"multi-part apply "+sku)
		var snapshot:Dictionary=node.get_meta("part_colors").duplicate(true)
		ck(not Catalog.apply_part_colors(node,sku,{"not_part":"#ABCDEF"}) and node.get_meta("part_colors")==snapshot,"unknown part rejected atomically "+sku)
		ck(not Catalog.apply_part_colors(node,sku,{first:"#12A"}) and node.get_meta("part_colors")==snapshot,"invalid hex rejected atomically "+sku)
		if def.interactive!="none":
			ck(Catalog.apply_state(node,sku,true),"interaction still works "+sku)
		for variant in range(4):
			for style in ["plush","clay","anime","toy"]:
				ck(Catalog.apply_variant(node,sku,variant,style) and node.get_meta("part_colors")==overrides,"retain override all styles "+sku)
				var material:StandardMaterial3D=node.get_node("Body").material_override
				if style=="anime":ck(material.diffuse_mode==BaseMaterial3D.DIFFUSE_TOON and material.specular_mode==BaseMaterial3D.SPECULAR_DISABLED,"anime actual toon material")
				if style=="toy":ck(material.clearcoat_enabled and material.roughness<.5,"toy actual satin material")
				if def.interactive!="none":ck(node.get_meta("state"),"retain interaction "+sku)
			var plain:=Catalog.create(sku,variant)
			root.add_child(plain)
			ck(raw_hash(plain)==baseline[sku][variant],"byte exact QA1.1 variant "+sku+"/"+str(variant))
			plain.free()
		ck(Catalog.apply_part_colors(node,sku,{}) and raw_hash(node)==baseline[sku][3],"reset restores exact default")
		ck(other.get_meta("part_colors")=={} and raw_hash(other)==baseline[sku][0],"default instance immutable")
		node.free();other.free()
		ck(Catalog.is_valid_part_colors(sku,{}) and Catalog.validate_part_colors(sku,{})=={},"empty valid "+sku)
		ck(Catalog.validate_part_colors(sku,{first:"#abc123"})=={first:"#ABC123"},"canonical uppercase "+sku)
		ck(not Catalog.is_valid_part_colors(sku,{first:123}) and not Catalog.is_valid_part_colors(sku,[]),"malformed types "+sku)
	ck(not Catalog.is_valid_part_colors("unknown",{}),"unknown SKU false")
	var lamp:=Catalog.create("buttercup_lamp",1,"toy",true,{"bulb":"#12ABEF"})
	root.add_child(lamp)
	ck(lamp.get_node("LampLight").light_color==Color("#12ABEF"),"bulb color drives actual light")
	ck(lamp.get_node("Bulb").material_override.emission==Color("#12ABEF"),"bulb color drives emission")
	ck(Catalog.apply_part_colors(lamp,"buttercup_lamp",{}) and lamp.get_node("LampLight").light_color==Color("#FFE9B7"),"reset light warm")
	lamp.free()
	var cache_before:=Catalog._templates.size()
	var stool:=Catalog.create("ribbon_stool")
	root.add_child(stool)
	for i in range(100):
		Catalog.apply_part_colors(stool,"ribbon_stool",{"seat":"#%06X"%(i*5313)})
	ck(cache_before==160 and Catalog._templates.size()==cache_before,"custom palette cache never grows")
	stool.free()
	ck(changed_parts==263,"all 263 actual independently colored regions")
	print("QA2_REGION_METRICS parts=%d default_templates=%d baseline_hashes=160" % [changed_parts,cache_before])
	print("QA2_REGION_RESULT checks=%d failed=%d" % [checks,failed])
	quit(1 if failed else 0)
