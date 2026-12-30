extends "res://ui/phase2_panel.gd"
## A pocket sewing notebook. Draft art never writes the world until Apply;
## authoritative room edits and persistence belong to the placement system.
signal pattern_requested(part:String,design:Dictionary)
signal sticker_place_requested(kind:String,color:String,size:float,angle:float)
signal sticker_update_requested(id:String,patch:Dictionary)
signal sticker_remove_requested(id:String)
signal stickers_clear_requested

const Canvas=preload("res://ui/stitch_canvas.gd")
const MOTIFS:=["heart","star","berry","daisy","bow","moon"]
const STITCH_PAGES:=["patterns","tile","threads","stickers","motifs","patch","sticker_ink","clear_stickers","remove_pattern"]
const StickerArt=preload("res://scene/surface_stickers.gd")
const TileArt=preload("res://core/fabric_patterns.gd")
var _patch_paper:TextureRect
var _patch_sample:TextureRect
var _ink:=0
var _eraser:=false
var _design:Dictionary={}
var _region:Dictionary={}
var _tile:Control
var _swatch:Control
var _sheet_label:Label
var _fabric_name:Label
var _sticker:Dictionary={}
var _selection_key:=""
var _motif_cache:Dictionary={}

func _belongs()->bool:
	return int(_context.get("selection_count",0))==1 and not _key(_context).is_empty()

func _key(ctx:Dictionary)->String:
	if int(ctx.get("selection_count",0))!=1:return ""
	return str(ctx.get("selection_id",ctx.get("selection_label","")))

func open_panel(mode:String,bounds:Rect2,unit:float)->void:
	if mode in STITCH_PAGES:
		_selection_key=_key(_context)
		_region={}
		_design={}
		_sticker={}
	super.open_panel(mode,bounds,unit)

func set_item_context(info:Dictionary)->void:
	var changed:bool=visible and _mode in STITCH_PAGES and _key(info)!=_selection_key
	super.set_item_context(info)
	if changed:
		dismiss()
	elif visible and _mode in ["stickers","patterns"]:
		_rebuild()

func _clear_panel()->void:
	_patch_paper=null
	_patch_sample=null
	_tile=null
	_swatch=null
	_sheet_label=null
	_fabric_name=null
	super._clear_panel()

func _fresh_tile()->Dictionary:
	var palette:Array=[]
	for p:Array in THREADS:palette.append(str(p[1]))
	return {"cells":".".repeat(256),"colors":palette,"repeat":2}

func _tiles()->Array:
	var raw:Array=_context.get("pattern_parts",_context.get("color_parts",[]))
	var result:Array=[]
	for value in raw:
		if value is Dictionary:
			result.append(value)
		elif value is String or value is StringName:
			result.append({"id":str(value),"name":str(value).capitalize()})
	return result

func _start_tile(part:Dictionary)->void:
	_region=part.duplicate(true)
	var prev:Dictionary=_context.get("patterns",{}).get(str(part.id),{})
	_design=_fresh_tile() if prev.is_empty() else prev.duplicate(true)
	_ink=0
	_eraser=false
	_show("tile")

func _mode_ink(idx:int)->void:
	_ink=idx
	_eraser=false
	_show("threads")

func _tile_refresh()->void:
	if is_instance_valid(_tile):
		_tile.ink=_ink
		_tile.erase=_eraser
		_tile.set_design(_design)
	if is_instance_valid(_swatch):_swatch.set_design(_design)
	if _buttons.has("repeat"):_buttons.repeat.text="Repeat ×"+str(_design.repeat)
	if _buttons.has("brush"):
		_style(_buttons.brush,not _eraser)
		_style(_buttons.eraser,_eraser)
	if _buttons.has("threads"):
		_buttons.threads.icon=_thread_icon(str(_design.colors[_ink]))
		_buttons.threads.accessibility_name="Edit eight thread colors; current "+str(_design.colors[_ink])

func _make_canvas(small:bool)->Control:
	var c:=Canvas.new()
	c.preview=small
	c.set_design(_design)
	_panel.add_child(c)
	return c

func _apply_tile()->void:
	if not _belongs() or _key(_context)!=_selection_key:return
	var id:=str(_region.get("id",""))
	if not _region_allowed(id):return
	var value:Dictionary={} if str(_design.cells).count(".")==256 else _design.duplicate(true)
	get_viewport().set_input_as_handled()
	dismiss()
	pattern_requested.emit(id,value)

func _region_allowed(id:String)->bool:
	for p:Dictionary in _tiles():
		if str(p.get("id",""))==id:return true
	return false

func _stickers()->Array:return _context.get("stickers",[])
func _new_patch(kind:String)->void:
	_sticker={"id":"","kind":kind,"color":"#C34F75","size":0.11,"angle":0.0}
	_show("patch")

func _find_patch(id:String)->Dictionary:
	for patch:Dictionary in _stickers():
		if str(patch.get("id",""))==id:return patch
	return {}

func _apply_patch()->void:
	if not _belongs() or _key(_context)!=_selection_key:return
	var id:=str(_sticker.get("id",""))
	get_viewport().set_input_as_handled()
	if id.is_empty():
		if _stickers().size()>=6 or not bool(_context.get("sticker_editable",true)):return
		dismiss()
		sticker_place_requested.emit(_sticker.kind,_sticker.color,_sticker.size,_sticker.angle)
	elif not _find_patch(id).is_empty():
		_show("stickers")
		sticker_update_requested.emit(id,{"color":_sticker.color,"size":_sticker.size,"angle":_sticker.angle})

func _motif_icon(kind:String,hex:String)->Texture2D:
	var key:=kind+hex
	if _motif_cache.has(key):return _motif_cache[key]
	# The tin and sample use the exact same original line art as the actual
	# 3D transfer. Mix its mask channels as the surface shader does.
	var shape:String=StickerArt.MOTIFS.get(kind,"")
	var fabric:=Color(hex)
	for code:String in ["#f00","#0f0","#00f","#ad0","#820","#a00","#c00"]:
		var m:=Color(code)
		var tint:Color=fabric*m.r+Color(1,.955,.827)*m.g+Color(.32,.60,.46)*m.b
		shape=shape.replace('"'+code+'"','"#'+tint.to_html(false)+'"')
	var svg:="<svg xmlns='http://www.w3.org/2000/svg' width='96' height='96' viewBox='0 0 96 96'><g stroke-linejoin='round' stroke-linecap='round'>%s</g></svg>"%shape
	var im:=Image.new()
	if im.load_svg_from_string(svg)!=OK:return null
	var texture:=ImageTexture.create_from_image(im)
	if _motif_cache.size()>=48:_motif_cache.clear()
	_motif_cache[key]=texture
	return texture

func _thread_icon(hex:String)->Texture2D:
	var key:="thread"+hex
	if _motif_cache.has(key):return _motif_cache[key]
	var im:=Image.new()
	var svg:="<svg xmlns='http://www.w3.org/2000/svg' width='20' height='22' viewBox='0 0 20 22'><rect x='2' y='2' width='16' height='18' rx='5' fill='%s' stroke='#744B58' stroke-width='1.5'/><path d='M5 7h10 M5 10h10 M5 13h10' stroke='#553B4455' stroke-width='1.2'/></svg>"%hex
	if im.load_svg_from_string(svg)!=OK:return null
	var texture:=ImageTexture.create_from_image(im)
	if _motif_cache.size()>=48:_motif_cache.clear()
	_motif_cache[key]=texture
	return texture

func _set_swatch(b:Button,hex:String,active:bool)->void:
	var fill:=Color(hex)
	var ink:=_swatch_ink(fill)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
		b.add_theme_color_override(key,ink)
	b.add_theme_stylebox_override("normal",_box(fill,ink if active else THREAD,3 if active else 1))
	b.add_theme_stylebox_override("hover",_box(fill,ink,2))
	b.add_theme_stylebox_override("pressed",_box(fill,INK,2))
	b.accessibility_name=b.tooltip_text+" "+hex+(", selected" if active else "")

func _palette_rows(for_tile:bool)->void:
	for r in 2:
		var row:Array=[]
		for i in range(r*4,r*4+4):
			var hex:String=_design.colors[i] if for_tile else str(THREADS[i][1])
			var picked:bool=i==_ink if for_tile else hex==str(_sticker.color)
			var caption:="Thread "+str(i+1) if for_tile else str(THREADS[i][0])
			var b:=_button("ink"+str(i),caption,caption,func():
				if for_tile:_mode_ink(i)
				else:
					_sticker.color=hex
					_show("sticker_ink"))
			_set_swatch(b,hex,picked)
			row.append(b)
		_body_rows.append(row)
	_field=_line_edit("Hex color #RRGGBB",str(_design.colors[_ink] if for_tile else _sticker.color))
	_field.max_length=7
	var use_hex:=func():
		var hex:=_normalize_hex(_field.text)
		if hex.is_empty():
			_status.text="Use six hex digits, such as #C34F75."
			return
		if for_tile:_design.colors[_ink]=hex
		else:_sticker.color=hex
		_show("threads" if for_tile else "sticker_ink")
	_button("set_hex","Set hex","Set the selected thread to this hex color",use_hex)
	_field.text_submitted.connect(func(_v):use_hex.call())
	_status=_label("Thread %d · %s"%[_ink+1,_design.colors[_ink]] if for_tile else "Patch color · "+str(_sticker.color))

func _paper_sample()->void:
	_patch_paper=TextureRect.new()
	_patch_paper.texture=SWATCH_PAPER
	_patch_paper.stretch_mode=TextureRect.STRETCH_SCALE
	_patch_paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_patch_paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_patch_paper)
	_patch_sample=TextureRect.new()
	_patch_sample.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_patch_sample.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_patch_sample.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_patch_paper.add_child(_patch_sample)

func _position_patch_sample()->void:
	if not is_instance_valid(_patch_sample):return
	var card:=_patch_paper.size
	var fit:=minf(card.x,card.y)*.70*sqrt(float(_sticker.size)/.22)
	_patch_sample.size=Vector2.ONE*fit
	_patch_sample.position=(card-_patch_sample.size)/2.0
	_patch_sample.pivot_offset=_patch_sample.size/2.0
	_patch_sample.rotation=deg_to_rad(float(_sticker.angle))

func _shift_patch(key:String,delta:float)->void:
	if key=="size":
		_sticker.size=clampf(snappedf(float(_sticker.size)+delta,.005),.035,.22)
	else:_sticker.angle=clampf(float(_sticker.angle)+delta,-180.,180.)
	_update_patch_fields()

func _update_patch_fields()->void:
	_sheet_label.text="%s   ·   %d mm   ·   %d°"%[str(_sticker.kind).capitalize(),roundi(float(_sticker.size)*1000),roundi(float(_sticker.angle))]
	_buttons.smaller.disabled=float(_sticker.size)<=.03501
	_buttons.larger.disabled=float(_sticker.size)>=.21999
	_buttons.left.disabled=float(_sticker.angle)<=-180.
	_buttons.right.disabled=float(_sticker.angle)>=180.
	_buttons.patch_color.icon=_thread_icon(str(_sticker.color))
	_patch_sample.texture=_motif_icon(str(_sticker.kind),str(_sticker.color))
	_position_patch_sample()

func _rebuild()->void:
	if not _mode in STITCH_PAGES:
		super._rebuild()
		return
	_clear_panel()
	_body_rows.clear()
	match _mode:
		"patterns":
			_header("Pattern book")
			_paged_list()
			if _belongs():
				for part:Dictionary in _tiles():
					var id:=str(part.get("id",""))
					var saved:Dictionary=_context.get("patterns",{}).get(id,{})
					var full:bool=_context.get("patterns",{}).size()>=TileArt.MAX_REGIONS and saved.is_empty()
					var label:="Four regions used · remove one first" if full else ("Blank fabric" if saved.is_empty() else "Your tile · repeat ×"+str(saved.get("repeat",2)))
					var b:=_make_entry(_part_name(part),label,func():_start_tile(part))
					b.disabled=full or not bool(_context.get("pattern_editable",true))
					_entry_rows[id]=[b]
			_status=_label(str(_context.get("selection_label","Item"))+" · choose a fabric region" if not _entry_rows.is_empty() else "Select one item with a fabric region.")
		"tile":
			_back_header("Stitch pad",func():_show("patterns"))
			_tile=_make_canvas(false)
			_swatch=_make_canvas(true)
			_tile.cells_changed.connect(func(cells:String):
				_design.cells=cells
				_swatch.set_design(_design))
			_fabric_name=_label(_part_name(_region)+" · 16 × 16")
			_sheet_label=_label("Repeat swatch")
			_button("brush","Brush","Paint with the current thread",func():_eraser=false;_tile_refresh())
			_button("eraser","Erase","Erase stitches",func():_eraser=true;_tile_refresh())
			_button("threads","Threads","Choose or mix a thread",func():_show("threads"))
			_button("repeat","Repeat ×2","Cycle pattern repetition: 1, 2, 4 or 8",func():
				var scales:=[1,2,4,8]
				_design.repeat=scales[(scales.find(_design.repeat)+1)%4]
				_tile_refresh())
			_body_row(["clear_tile","reset_tile","apply_tile"],["Clear pad","Remove tile","Apply"],[func():_design.cells=".".repeat(256);_tile_refresh(),func():_show("remove_pattern"),_apply_tile],[false,false,true])
			_buttons.reset_tile.disabled=not _context.get("patterns",{}).has(str(_region.id))
			_tile_refresh()
		"threads","sticker_ink":
			var for_tile:=_mode=="threads"
			_back_header("Thread box" if for_tile else "Patch color",func():_show("tile" if for_tile else "patch"))
			_palette_rows(for_tile)
		"remove_pattern":
			_back_header("Remove tile?",func():_show("tile"))
			_status=_label("Restore the material beneath this region.")
			_body_row(["keep","confirm"],["Keep tile","Remove"],[func():_show("tile"),func():_design.cells=".".repeat(256);_apply_tile()])
		"stickers":
			_header("Sticker book")
			_body_row(["new_patch","clear_patches"],["Choose a patch","Clear all"],[func():_show("motifs"),func():_show("clear_stickers")],[true,false])
			_buttons.new_patch.disabled=not _belongs() or _stickers().size()>=6 or not bool(_context.get("sticker_editable",true))
			_buttons.clear_patches.disabled=not _belongs() or _stickers().is_empty()
			_paged_list()
			if _belongs():
				for patch:Dictionary in _stickers():
					var id:=str(patch.get("id",""))
					var title:=str(patch.get("kind","Patch")).capitalize()
					var b:=_make_entry(title,"%s  ·  %d°"%[str(patch.get("color","")),roundi(float(patch.get("angle",0)))],func():_sticker=patch.duplicate(true);_show("patch"),false,str(patch.get("color","#C34F75")))
					_entry_rows[id]=[b]
			if _entry_rows.is_empty():
				_tool_section("No patches sewn on yet")
			_status=_label(str(_context.get("selection_label","Item"))+" · %d of 6 patches"%_stickers().size() if _belongs() else "Select one item to place a patch.")
		"motifs":
			_back_header("Patch tin",func():_show("stickers"))
			for r in 2:
				var row:Array=[]
				for i in range(r*3,r*3+3):
					var kind:String=MOTIFS[i]
					var b:=_button(kind,kind.capitalize(),"Choose "+kind+" patch",func():_new_patch(kind))
					b.icon=_motif_icon(kind,THREADS[[0,3,0,2,5,3][i]][1])
					b.add_theme_constant_override("icon_max_width",24)
					row.append(b)
				_body_rows.append(row)
			_status=_label("Choose a motif, then tap the furniture.")
		"patch":
			var is_new:=str(_sticker.get("id","")).is_empty()
			_back_header("New patch" if is_new else "Edit patch",func():_show("motifs" if is_new else "stickers"))
			_paper_sample()
			_sheet_label=_label("")
			_fabric_name=_label("Size & turn")
			_button("smaller","Smaller","Make the sticker smaller",func():_shift_patch("size",-.015))
			_button("larger","Larger","Make the sticker larger",func():_shift_patch("size",.015))
			_button("left","Turn −","Rotate the sticker counterclockwise",func():_shift_patch("angle",-15.))
			_button("right","Turn +","Rotate the sticker clockwise",func():_shift_patch("angle",15.))
			_button("patch_color","Color","Choose the sticker's color",func():_show("sticker_ink"))
			_body_row(["remove_patch","apply_patch"],["Remove patch","Place on item" if is_new else "Apply changes"],[func():
				var id:=str(_sticker.get("id",""))
				if not _find_patch(id).is_empty():
					_show("stickers")
					sticker_remove_requested.emit(id),_apply_patch],[false,true])
			_buttons.remove_patch.disabled=is_new
			_status=_label("Placement begins after you choose Place." if is_new else "Only this patch will change.")
			_update_patch_fields()
		"clear_stickers":
			_back_header("Clear patches?",func():_show("stickers"))
			_status=_label("Remove all patches from this one item.")
			_body_row(["keep","confirm"],["Keep patches","Clear all"],[func():_show("stickers"),func():_show("stickers");stickers_clear_requested.emit()])
	_layout()

func _layout()->void:
	if not _mode in STITCH_PAGES:
		super._layout()
		return
	if not is_instance_valid(_title):return
	super._layout()
	var w:=_panel.size.x
	var h:=_panel.size.y
	if _buttons.has("back"):
		_title.size.x=w-206
	match _mode:
		"patterns":_layout_scroll(64,h-36)
		"stickers":
			_place_row(_body_rows[0],64)
			_layout_scroll(118,h-36)
		"threads","sticker_ink":
			_place_row(_body_rows[0],68)
			_place_row(_body_rows[1],122)
			_place(_field,10,180,w-112)
			_place(_buttons.set_hex,w-96,180,86)
		"motifs":
			_place_row(_body_rows[0],78)
			_place_row(_body_rows[1],138)
		"patch":
			var side:=minf((w-32)*.46,h-177)
			var x:=side+24.
			var right:=w-x-10
			var half:=(right-6)/2.
			_patch_paper.position=Vector2(10,73)
			_patch_paper.size=Vector2.ONE*side
			_position_patch_sample()
			_sheet_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			_sheet_label.position=Vector2(6,side+74)
			_sheet_label.size=Vector2(side+8,24)
			_fabric_name.position=Vector2(x,58)
			_fabric_name.size=Vector2(right,22)
			_place(_buttons.smaller,x,84,half)
			_place(_buttons.larger,x+half+6,84,half)
			_place(_buttons.left,x,138,half)
			_place(_buttons.right,x+half+6,138,half)
			_place(_buttons.patch_color,x,192,right)
			_place_row(_body_rows[0],h-58)
			_status.visible=false
		"clear_stickers","remove_pattern":_place_row(_body_rows[0],110)
		"tile":
			var bottom:=h-60
			var side:=floorf(minf(bottom-85,w-150))
			var left:=10.
			var x:=left+side+12.
			var right:=w-x-10.
			var half:=(right-6)/2.
			_fabric_name.position=Vector2(left,59)
			_fabric_name.size=Vector2(side,22)
			_tile.position=Vector2(left,80)
			_tile.size=Vector2.ONE*side
			_place(_buttons.brush,x,64,half)
			_place(_buttons.eraser,x+half+6,64,half)
			_place(_buttons.threads,x,118,right)
			var s:=minf(84,maxf(54,minf(right*.36,bottom-172)))
			_place(_buttons.repeat,x,172,right-s-6)
			_swatch.position=Vector2(x+right-s,172)
			_swatch.size=Vector2.ONE*s
			_sheet_label.position=Vector2(x+right-s,172+s)
			_sheet_label.size=Vector2(s,22)
			_sheet_label.text="Sample"
			_sheet_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			_sheet_label.visible=172+s+22<=bottom
			_place_row(_body_rows[0],h-58)
