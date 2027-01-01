extends SceneTree
## Test the real gallery/album store in a fresh sandbox. No owner's files are touched.
## godot --headless -s tests/test_album.gd; rerun with a display for actual decoration pixels.
const Album := preload("res://play/album.gd")
const Store := preload("res://play/play_store.gd")
const Data := preload("res://play/studio_data.gd")
const Backup := preload("res://play/backup.gd")
var checks := 0
var failed := 0
var folder := ""
var store
var album
var source:Image

func _initialize()->void:run.call_deferred()

func check(ok:bool, label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)

func scenario(label:String, test:Callable)->void:
	# A script error halfway through also fails the runner.
	check(await test.call()==true, label+" finished")

func write_bytes(path:String, bytes:PackedByteArray)->void:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f!=null:
		f.store_buffer(bytes)
		f.close()

func run()->void:
	folder="user://test-album-%d-%d/"%[OS.get_process_id(),Time.get_ticks_usec()]
	source=Image.create(48,36,false,Image.FORMAT_RGB8)
	source.fill(Color("#e5bb77"))
	await scenario("capture and decoration",capture)
	await scenario("broken album",broken)
	await scenario("full album",full)
	await scenario("failed saves",failed_save)
	await scenario("decoration transaction",transaction)
	Backup.wipe(folder)
	print("Album: %d checks, %d failed (%s)"%[checks,failed,DisplayServer.get_name()])
	quit(1 if failed else 0)

func fresh(label:String)->void:
	store=Store.new(folder+label+"/")
	album=Album.new(store)

func capture()->bool:
	fresh("capture")
	check(album.add(null).is_empty(),"a null image is never recorded")
	var s:Dictionary=album.add(source)
	if s.is_empty():return false
	var file:String=s.file
	check(file.ends_with(".jpg") and file==s.raw,"gallery and undecorated original are paired")
	var initial:=FileAccess.get_file_as_bytes(store.root+"album/"+file)
	check(not initial.is_empty(),"raw JPEG was written")
	check(store.gallery()==[file] and store.load_picture(file,true)!=null,"gallery and thumbnail are readable")
	var s2:Dictionary=album.add(source)
	check(not s2.is_empty() and s2.file!=file,"second snap retains first photo")
	if s2.is_empty():return false
	check(album.shots.size()==2 and album.shots[0].file==s2.file,"newest first")
	var draft:Dictionary=s.duplicate(true)
	draft.look="moon"
	draft.frame=1 # Strawberry milk, backed by the actual frame asset.
	draft.words="Hello, garden!"
	draft.stickers=[["say:Hi!",.27,.6,.22,.31,-1.],["bunny",.75,.4,.28,-.08,1.]]
	var during:={"observed":false,"isolated":false}
	if DisplayServer.get_name()!="headless":
		Engine.get_main_loop().process_frame.connect(func():
			during.observed=true
			during.isolated=s.look=="plain" and store._read("album.json").shots[1].get("look","plain")=="plain",CONNECT_ONE_SHOT)
	write_bytes(store.root+"gallery/"+file,"invalid JPEG".to_utf8_buffer())
	# A damaged gallery copy is repaired by rendering the intact raw image.
	var got:bool=await album.finish(root,s,draft)
	check(s.look=="moon" and s.words==draft.words,"successful commit updates the exact shot object only after saving")
	if DisplayServer.get_name()!="headless":
		check(during.observed and during.isolated,"other UI still sees the committed photo during offscreen rendering")
	check(got,"save a decorated photo")
	check(initial==FileAccess.get_file_as_bytes(store.root+"album/"+file),"decorating preserves pristine JPEG")
	var displayed:Image=store.load_picture(file)
	var thumb:Image=store.load_picture(file,true)
	check(displayed!=null and thumb!=null,"decorating repairs a broken gallery JPEG; picture and thumbnail both reopen")
	if DisplayServer.get_name()!="headless" and displayed!=null and thumb!=null:
		# The 'moon' look changes the whole image. Test an area away from caption/sticker.
		var before:Color=album.raw(s).get_pixel(2,2)
		var after:Color=displayed.get_pixel(displayed.get_width()/3,displayed.get_height()/3)
		var preview:Color=thumb.get_pixel(thumb.get_width()/3,thumb.get_height()/3)
		check(absf(after.r-before.r)+absf(after.g-before.g)+absf(after.b-before.b)>.14,"rendered tint changed real gallery pixels")
		check(absf(after.r-preview.r)+absf(after.g-preview.g)+absf(after.b-preview.b)<.08,"thumbnail shows the same decoration")
	write_bytes(store.root+"gallery/small/"+file,PackedByteArray())
	var repaired_preview:Image=store.load_picture(file,true)
	check(repaired_preview!=null and repaired_preview.get_size()==displayed.get_size(),"empty thumbnail falls back to the intact main photo")
	var reopened=Album.new(Store.new(store.root))
	var found:Dictionary=reopened.find(file)
	if found.is_empty():return false
	check(found.look=="moon" and found.words=="Hello, garden!","look and words survived reopening")
	check(found.frame==1 and found.stickers.size()==2 and found.stickers[0][0]=="say:Hi!" and is_equal_approx(found.stickers[0][1],.27) and found.stickers[1][0]=="bunny","frame, word ribbon and bunny sticker survived reopening")
	check(reopened.shots.size()==2 and reopened.shots[0].file==s2.file,"order survives save/load")
	check(reopened.raw(found)!=null,"original remains editable after reopening")
	# A missing master uses the surviving gallery copy. Never null-dereference two missing copies.
	DirAccess.remove_absolute(store.root+"album/"+file)
	check(reopened.raw(found)!=null,"fallback to visible gallery image when master is missing")
	var flattened:=FileAccess.get_file_as_bytes(store.root+"gallery/"+file)
	var another:Dictionary=found.duplicate(true)
	another.words="Second caption"
	check(not reopened.has_original(found) and reopened.editable_source(found)==null,"a flattened gallery JPEG isn't mistaken for editable layers")
	check(not await reopened.finish(root,found,another),"missing original prevents stamping decorations twice")
	check(found.words=="Hello, garden!" and FileAccess.get_file_as_bytes(store.root+"gallery/"+file)==flattened,"a finished photo with a missing original stays viewable and byte-for-byte intact")
	store.world("test").hung.append({"file":file,"room":0,"wall":"back","at":[.5,.5],"item":""})
	store.dirty=true
	check(store.save(),"wall attachment was actually persisted")
	album.drop(s)
	check(album.find(file).is_empty() and store.world("test").hung.is_empty(),"discard removes album and wall links")
	check(not FileAccess.file_exists(store.root+"gallery/"+file) and not FileAccess.file_exists(store.root+"gallery/small/"+file),"discard removes gallery and thumbnail")
	check(Album.new(Store.new(store.root)).shots.size()==1,"discard persists after reopening")
	check(Store.new(store.root).world("test").hung.is_empty(),"wall attachment stays removed after reopening")
	check(not await album.finish(root,s),"discarded shot cannot be resurrected by a late decorator")
	# Gallery can also discard a studio picture without calling Album.drop.
	store.drop_picture(s2.file)
	check(not await album.finish(root,s2),"discard in gallery also wins over a late studio save")
	album.tidy()
	check(album.shots.is_empty() and not FileAccess.file_exists(store.root+"album/"+s2.raw),"gallery discard removes its raw master and album row")
	return true

func broken()->bool:
	fresh("broken")
	var one:Dictionary=album.add(source)
	var two:Dictionary=album.add(source)
	if one.is_empty() or two.is_empty():return false
	var painting:String=store.keep_picture(source)
	var top:Dictionary=two.duplicate(true)
	top.raw=one.file
	top.stickers=[null,[1,2],["say:Good",9.,-5.,12.,0.,0.]]
	top.look="not a look"
	top.frame=9000
	top.words={"bad":"caption"}
	check(store._write("album.json",{"shots":[top,one,one,12,{},{"file":""},{"file":painting,"raw":painting}]}),"write damaged metadata")
	album=Album.new(store)
	check(album.shots.size()==2,"only one row per valid photo")
	var restored:Dictionary=album.find(two.file)
	if restored.is_empty():return false
	check(restored.raw!=one.file,"one shot cannot adopt another shot's original")
	check(restored.stickers.size()==1 and restored.stickers[0][1]==1. and restored.stickers[0][2]==0.,"sanitize corrupt sticker settings")
	check(restored.words=="" and album.find(painting).is_empty() and FileAccess.file_exists(store.root+"gallery/"+painting),"malformed caption is blank; gallery painting never becomes a discardable album shot")
	check(restored.look=="plain" and restored.frame==-1,"unknown look/frame use stable defaults")
	album.drop(restored)
	check(FileAccess.file_exists(store.root+"album/"+one.file),"deleting the malformed row preserves neighbor's original")
	# store keeps a last-good backup, even when the current JSON is truncated.
	check(album.save() and album.save(),"two good writes retain fallback")
	write_bytes(store.root+"album.json","{".to_utf8_buffer())
	album=Album.new(store)
	check(album.shots.size()==1 and album.shots[0].file==one.file,"invalid primary falls back to backup")
	write_bytes(store.root+"album.json.bak","{".to_utf8_buffer())
	check(Album.new(store).shots.is_empty(),"two broken JSON files do not crash startup")
	# Wrong top-level shape, and malformed/missing image sources must fail without a script error.
	write_bytes(store.root+"album.json",JSON.stringify({"shots":42}).to_utf8_buffer())
	check(Album.new(store).shots.is_empty(),"non-list shots are ignored")
	check(FileAccess.file_exists(store.root+"gallery/"+one.file),"parser recovery never erases photos")
	return true

func full()->bool:
	fresh("full")
	var bytes:=source.save_jpg_to_buffer(.9)
	var rows:=[]
	for i in Data.MOST_SHOTS:
		var name:="fixture_%03d.jpg"%i
		write_bytes(store.root+"gallery/"+name,bytes)
		rows.append({"file":name,"raw":name})
	if not store._write("album.json",{"shots":rows}):return false
	album=Album.new(store)
	check(album.shots.size()==Data.MOST_SHOTS,"full 300-photo album opens")
	check(album.add(source).is_empty() and store.gallery().size()==Data.MOST_SHOTS,"full album rejects new photo without evicting a favorite")
	# A delete from the separate gallery while the studio is open must immediately free one spot.
	store.drop_picture(rows[0].file)
	var freed:Dictionary=album.add(source)
	check(not freed.is_empty() and album.shots.size()==Data.MOST_SHOTS,"gallery deletion makes one album slot available without reopening")
	return true

func failed_save()->bool:
	fresh("failed")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(store.root+"album.json.tmp"))
	# Directory at tmp deterministically prevents the metadata writer from opening that file.
	check(album.add(source).is_empty(),"capture reports a metadata write failure")
	check(album.shots.is_empty() and store.gallery().is_empty() and DirAccess.get_files_at(store.root+"album").is_empty(),"failed capture rolls back gallery, raw and album row")
	return true

# The album and its JPEG must agree even if space runs out between writes.
func transaction()->bool:
	fresh("transaction")
	var s:Dictionary=album.add(source)
	if s.is_empty():return false
	var file:String=s.file
	var original:String=store.root+"gallery/"+file
	var thumb:String=store.root+"gallery/small/"+file
	var old:=FileAccess.get_file_as_bytes(original)
	var old_small:=FileAccess.get_file_as_bytes(thumb)
	var old_master:=FileAccess.get_file_as_bytes(store.root+"album/"+s.raw)
	var changed:Image=source.duplicate()
	changed.fill(Color("#2e715b"))
	# The headless compositor passes its input through. Supply a visibly different
	# master so this probes an actual pixel replacement even without a display.
	write_bytes(store.root+"album/"+s.raw,changed.save_jpg_to_buffer(.95))
	var draft:Dictionary=s.duplicate(true)
	draft.words="Not saved yet"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(store.root+"album.json.tmp"))
	check(not await album.finish(root,s,draft),"unwritable metadata rejects editing")
	check(s.words=="","a rejected edit leaves the live album object unchanged")
	check(FileAccess.get_file_as_bytes(original)==old and FileAccess.get_file_as_bytes(thumb)==old_small,"failed edit preserves previous photo and thumbnail byte-for-byte")
	check(Album.new(Store.new(store.root)).find(file).words=="","failed decorations do not appear in reopened album")
	DirAccess.remove_absolute(store.root+"album.json.tmp")
	write_bytes(store.root+"album/"+s.raw,old_master)
	# Two crash windows: before the index commits, and after it commits but before
	# the old preview is retired. These are files our own transaction produces.
	var generation:int=1-int(store._read("album.json").get("edit_generation",0))
	var previous:String=store.root+"album/"+file+".edit%d.bak"%generation
	check(DirAccess.rename_absolute(original,previous)==OK,"simulate staged replacement")
	var new_bytes:=changed.save_jpg_to_buffer(.9)
	write_bytes(original,new_bytes)
	album=Album.new(Store.new(store.root))
	check(FileAccess.get_file_as_bytes(original)==old and not FileAccess.file_exists(previous),"interrupted edit before index commit restores previous JPEG")
	check(DirAccess.rename_absolute(original,previous)==OK,"simulate final index swap")
	write_bytes(original,new_bytes)
	var saved:Dictionary=album.find(file)
	if saved.is_empty():return false
	saved.words="Kept!"
	check(store._write("album.json",{"shots":album.shots,"edit_generation":generation}),"simulate committed metadata")
	album=Album.new(Store.new(store.root))
	check(album.find(file).words=="Kept!" and FileAccess.get_file_as_bytes(original)==new_bytes,"restart keeps exact committed photo and metadata")
	check(not FileAccess.file_exists(previous) and not FileAccess.file_exists(thumb),"recovery retires rollback and discards stale preview")
	check(store.load_picture(file,true)!=null,"committed photo still opens from album grid")
	return true
