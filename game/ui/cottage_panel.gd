extends CanvasLayer
const H=preload("res://core/cottage.gd")
const Shell=preload("res://scene/cottage_shell.gd")
const Catalog=preload("res://scene/catalog.gd")
signal requested(plan:Dictionary,target:int)
signal finish_requested(all_items:bool,index:int)
signal inventory(owner_id:String,item_id:String,retrieve:bool)
signal overview_requested
signal cutaway_changed(open:bool)
var plan:Dictionary
var selected:int
var list:VBoxContainer
var hint:Label
var scroll:ScrollContainer
var direction:=1
var kind:=1
var furnished:=true
var confirm:=false
var open:=true
var picked:Dictionary

func _ready():
	layer=80
	hide()
	var veil=ColorRect.new()
	veil.color=Color("#41273877")
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel=PanelContainer.new()
	veil.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.anchor_top=0
	panel.anchor_bottom=1
	panel.offset_top=12
	panel.offset_bottom=-12
	panel.offset_right=-12
	var resize=func():panel.offset_left=-minf(470,get_viewport().get_visible_rect().size.x-12)
	get_viewport().size_changed.connect(resize)
	resize.call()
	var paper=StyleBoxFlat.new()
	paper.bg_color=Color("#FFF6E9")
	paper.set_corner_radius_all(22)
	paper.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel",paper)
	var stack=VBoxContainer.new()
	panel.add_child(stack)
	var top=HBoxContainer.new()
	stack.add_child(top)
	title("My cottage",top)
	button(top,"Done",hide,true)
	hint=title("",stack)
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size",15)
	scroll=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(scroll)
	list=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

func title(text:String,parent:Control)->Label:
	var label=Label.new()
	label.text=text
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size",20)
	label.add_theme_color_override("font_color",Color("#694353"))
	parent.add_child(label)
	return label

func line()->HBoxContainer:
	var row=HBoxContainer.new()
	list.add_child(row)
	return row

func button(row:Control,text:String,action:Callable,accent:=false)->Button:
	var b=Button.new()
	b.custom_minimum_size=Vector2(48,50)
	b.text=text
	b.tooltip_text=text
	b.clip_text=true
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var style=StyleBoxFlat.new()
	style.bg_color=Color("#9D4461") if accent else Color("#F6DEDB")
	style.set_corner_radius_all(13)
	b.add_theme_stylebox_override("normal",style)
	b.add_theme_color_override("font_color",Color.WHITE if accent else Color("#623646"))
	b.pressed.connect(action)
	row.add_child(b)
	return b

func present(h:Dictionary,info:Dictionary):
	plan=h
	selected=int(h.active)
	picked=info
	confirm=false
	open=true
	show()
	scroll.scroll_vertical=0
	refresh()

func submit(h:Dictionary,target:int):
	if not H.valid(h):
		hint.text="Choose a free square and keep every room connected."
		return
	requested.emit(h,target)

func refresh():
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	var active=int(plan.active)
	var r:Dictionary=plan.rooms[selected]
	hint.text="Here: "+plan.rooms[active].kind+"   /   "+str(plan.rooms.size())+" rooms"
	button(list,"Whole house   ·   Roof & walls",func():overview_requested.emit(),true)
	var map=ScrollContainer.new()
	map.custom_minimum_size.y=174
	list.add_child(map)
	var grid=GridContainer.new()
	map.add_child(grid)
	var lo=H.cell(r)
	var hi=lo
	for item in plan.rooms:
		lo=lo.min(H.cell(item))
		hi=hi.max(H.cell(item))
	grid.columns=hi.x-lo.x+1
	for z in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			var idx=H.index_at(plan,Vector2i(x,z))
			if idx<0:
				var gap=Control.new()
				gap.custom_minimum_size=Vector2(96,50)
				grid.add_child(gap)
			else:
				var cell=button(grid,plan.rooms[idx].kind,func():
					selected=idx
					confirm=false
					refresh(),idx==selected)
				cell.custom_minimum_size.x=99
				cell.add_theme_font_size_override("font_size",14)
	title(r.kind+"   ·   "+str(int(r.rotation)*90)+"°",list)
	var row=line()
	if active!=selected:button(row,"Enter",func():submit(plan,selected),true)
	button(row,"Rotate",func():cycle("rotation"))
	button(row,"Cutaway" if not open else "Exterior",func():
		open=not open
		cutaway_changed.emit(open)
		refresh())
	var doors=line()
	for side in 4:
		var dst=H.neighbor(plan,selected,side)
		if dst>=0:button(doors,["↑ ","→ ","↓ ","← "][side]+plan.rooms[dst].kind,func():submit(plan,dst))
	title("Floor plan",list)
	var directions=line()
	for i in 4:
		button(directions,["North","East","South","West"][i],func():
			direction=i
			refresh(),direction==i)
	row=line()
	button(row,H.TYPES[kind]+" ›",func():
		kind=(kind+1)%H.TYPES.size()
		refresh())
	button(row,"Furnished" if furnished else "Empty",func():
		furnished=not furnished
		refresh())
	starter_preview()
	row=line()
	button(row,"Add room",func():change("add"),true)
	button(row,"Move",func():change("move"))
	if plan.rooms.size()>1:button(row,"Confirm" if confirm else "Remove",func():change("remove"))
	title("Finishes",list)
	if r.template=="furnished":
		title("Original bedroom uses fixed finishes",list).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	elif selected==active:
		button(list,"Room size   ·   "+["Standard","Large","Grand","Ballroom"][int(r.extension)]+"   ›",func():cycle("extension"))
	for key in ["floor","back","left","door","window","roof"]:
		if r.template=="furnished":break
		if key=="roof" and r.kind=="Garden":continue
		var value=int(r[key])
		var chip=button(list,key.capitalize()+"   ·   "+str(value+1)+" / "+str(H.LIMITS[key])+"    ›",func():cycle(key))
		var swatch=ColorRect.new()
		swatch.color=Color(Shell.COLORS[value%(10 if key in ["back","left"] else 12)])
		swatch.position=Vector2(12,11)
		swatch.size=Vector2(28,28)
		swatch.mouse_filter=Control.MOUSE_FILTER_IGNORE
		chip.add_child(swatch)
	if selected==active:
		storage(r)
		palette_controls()
		title("Material palette",list)
		var finishes=preload("res://core/item_finish.gd").PRESETS
		for i in finishes.size():
			var choice=line()
			button(choice,finishes[i][0],func():finish_requested.emit(false,i)).disabled=picked.is_empty()
			button(choice,"Whole room",func():finish_requested.emit(true,i))

func cycle(key:String):
	var h=plan.duplicate(true)
	var r:Dictionary=h.rooms[selected]
	var before=int(r[key])
	r[key]=(before+1)%H.LIMITS[key]
	if key=="extension":
		var change=H.MARGINS[int(r[key])]-H.MARGINS[before]
		for item in r.layout:
			if item.support=="wall_left":item.x-=change
			if item.support=="wall_back":item.z-=change
	submit(h,int(h.active))

func change(action:String):
	var h=plan.duplicate(true)
	var r:Dictionary=h.rooms[selected]
	var pos=H.cell(r)+H.SIDES[direction]
	match action:
		"add":
			h.rooms.append(H.furnished(H.TYPES[kind],pos.x,pos.y) if furnished else H.room(H.TYPES[kind],pos.x,pos.y))
			h.active=h.rooms.size()-1
		"move":
			r.x=pos.x
			r.z=pos.y
		"remove":
			if not confirm:
				confirm=true
				refresh()
				hint.text="Remove "+r.kind+" and all its contents? Tap Confirm."
				return
			h.rooms.remove_at(selected)
			if h.active>=selected:h.active=maxi(0,int(h.active)-1)
	submit(h,int(h.active))

func storage(r:Dictionary):
	title("Storage",list)
	title("Open a drawer in Tools to organize it.",list).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	for owner in r.layout:
		var spec=Catalog.get_def(owner.catalog)
		if spec.interactive!="drawer" or not owner.state:continue
		title(spec.name,list)
		var tray=int(owner.get("tray",0))
		if spec.get("trays",1)>1:
			var drawers=line()
			for i in int(spec.trays):
				button(drawers,str(i+1),func():
					var next=plan.duplicate(true)
					for obj in next.rooms[next.active].layout:
						if obj.id==owner.id:obj.tray=i
					submit(next,next.active),tray==i)
		if picked.get("count")==1 and picked.id!=owner.id:
			button(list,"Store "+picked.name,func():inventory.emit(owner.id,picked.id,false))
		for item in r.storage.get(owner.id,[]):
			if item.group not in ["","tray_"+str(tray)]:continue
			button(list,"Retrieve "+Catalog.get_def(item.catalog).name,func():inventory.emit(owner.id,item.id,true))

signal palette_requested(index:int,whole:bool)
var palettes:Array=[]
func palette_controls():
	title("Saved colors",list)
	button(list,"Save selected colors",func():palette_requested.emit(-1,false)).disabled=picked.is_empty() or palettes.size()>=12
	for i in palettes.size():
		var row=line()
		var paint=button(row,"",func():palette_requested.emit(i,false))
		paint.tooltip_text="Apply saved colors to selection"
		paint.disabled=picked.is_empty()
		for j in palettes[i].size():
			var square=ColorRect.new()
			square.color=Color(palettes[i][j])
			square.position=Vector2(7+j*19,14)
			square.size=Vector2(18,22)
			square.mouse_filter=Control.MOUSE_FILTER_IGNORE
			paint.add_child(square)
		button(row,"Whole room",func():palette_requested.emit(i,true))
		var remove=button(row,"×",func():palette_requested.emit(-i-2,false))
		remove.size_flags_horizontal=Control.SIZE_SHRINK_END
		remove.tooltip_text="Forget this palette"

var _sample_cache={}
func starter_preview():
	var row=line()
	row.custom_minimum_size.y=62
	if not furnished:
		title("Empty room   ·   ready to decorate",row)
		return
	var sample=H.furnished(H.TYPES[kind],0,0)
	for item in sample.layout.slice(0,5):
		if not _sample_cache.has(item.catalog):
			_sample_cache[item.catalog]=ImageTexture.create_from_image(preload("res://ui/cottage_preview.gd").render(item.catalog))
		var icon=TextureRect.new()
		icon.texture=_sample_cache[item.catalog]
		icon.tooltip_text=Catalog.get_def(item.catalog).name
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(icon)
