extends Node3D
## Transactional free-build layout: canonical room-local metre coordinates.
## No physics bodies are necessary for static decor. One support graph, OBB
## collision and navigation-clearance update are validated before publishing.
const Finish=preload("res://core/item_finish.gd")
const Catalog = preload("res://scene/catalog.gd")
const FabricPatterns = preload("res://core/fabric_patterns.gd")
const SurfaceStickers = preload("res://scene/surface_stickers.gd")
var footprint := Rect2(-3.4,-2.48,6.8,4.96)
const FLOOR_Y := 0.045
const MAX_ITEMS := 256
const HISTORY_LIMIT := 32
const MIN_SCALE := 0.35
const MAX_SCALE := 2.5
const SPAWN := Vector2(.77,.67)
const SPAWN_CELL := Vector2(.76,.70)
const NAV_CLEARANCE := .654
const WALL_MIN_Y := 1.45
const WALL_MAX_Y := 3.0
const EPS := 0.0001
const STATIC_BLOCKS := [
	Rect2(-3.42,-1.79,2.36,3.46),
	Rect2(-3.42,1.71,1.51,0.59),
	Rect2(-1.00,-2.24,1.15,0.95),
	Rect2(0.95,-2.34,2.46,1.00),
	Rect2(1.73,-1.54,0.92,0.81),
]
signal changed
signal selection_changed
var last_error := ""
var _room: Node3D
var _layout: Array[Dictionary] = []
var _selected: Array[String] = []
var _nodes: Dictionary = {}
var _undo: Array[Array] = []
var _redo: Array[Array] = []
var _seq := 0
var _sticker_seq := 0
var _style := "plush"
var _snap_mode := "grid"
var _snap_step := .10
var _outline: MeshInstance3D

func setup(room: Node3D) -> bool:
	if _room != null or not is_instance_valid(room) or not room.has_method("set_dynamic_blocks"):
		return _fail("Placement requires a live room")
	_room=room
	name="SandboxPlacement"
	_outline=MeshInstance3D.new()
	_outline.name="SelectionStitch"
	_outline.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_outline)
	return true

func _fail(message: String) -> bool:
	last_error=message
	return false

func get_layout()->Array[Dictionary]: return _layout.duplicate(true)
func get_selection()->Array[String]: return _selected.duplicate()
func get_style()->String: return _style
func get_snap()->Dictionary: return {"mode":_snap_mode,"step":_snap_step}
func get_selected_info()->Dictionary:
	if _selected.is_empty(): return {}
	var r:=_find(_layout,_selected[0])
	if r.is_empty(): return {}
	var d:Dictionary=Catalog.get_def(r.catalog)
	var info:=r.duplicate(true)
	info["name"]=d.get("name",r.catalog)
	info["interactive"]=d.get("interactive","none")
	info["count"]=_selected.size()
	info["color_parts"]=Catalog.get_color_parts(r.catalog,int(r.variant))
	info["part_colors"]=r.get("part_colors",{}).duplicate(true)
	info["pattern_parts"]=Catalog.get_pattern_parts(r.catalog,int(r.variant))
	info["patterns"]=r.get("patterns",{}).duplicate(true)
	info["stickers"]=r.get("stickers",[]).duplicate(true)
	info["color_editable"]=_editable_id()!=""
	info["pattern_editable"]=info.color_editable and not info.pattern_parts.is_empty()
	info["sticker_editable"]=info.color_editable
	return info

func set_snap(mode:String,step:float=.10)->bool:
	if mode not in ["grid","free","surface"] or not is_finite(step) or step<.025 or step>1.0:
		return _fail("Invalid snap setting")
	_snap_mode=mode
	_snap_step=step
	last_error=""
	return true

func _find(rows:Array,id:String)->Dictionary:
	for r in rows:
		if r.id==id: return r
	return {}

func _next_id(prefix: String, rows:Array)->String:
	while true:
		_seq+=1
		var id:="%s_%d" % [prefix,_seq]
		if prefix=="g":
			var found:=false
			for r in rows:
				if r.group==id: found=true; break
			if not found: return id
		elif _find(rows,id).is_empty(): return id
	return ""

func _number(v:Variant)->bool: return (v is int or v is float) and is_finite(float(v))

func _ident(v:Variant,empty:=false)->bool:
	if not v is String or v.length()>48 or (not empty and v.is_empty()): return false
	for c in v:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-": return false
	return true

func _wall(s:String)->bool: return s in ["wall_back","wall_left"]

func _pos(r:Dictionary)->Vector3: return Vector3(r.x,r.y,r.z)
func _xz(r:Dictionary)->Vector2: return Vector2(r.x,r.z)
func _axis(yaw:float)->Vector2: return Vector2(cos(deg_to_rad(yaw)),-sin(deg_to_rad(yaw)))
func _to_room(v:Vector3)->Vector3: return _room.to_local(v)

func _half(r:Dictionary,d:Dictionary)->Vector2:
	return Vector2(d.size)*float(r.scale)*.5

func _corners(r:Dictionary,d:Dictionary)->PackedVector2Array:
	var h:=_half(r,d)
	var x:=_axis(r.yaw)
	var z:=Vector2(-x.y,x.x)
	var c:=_xz(r)
	return PackedVector2Array([c+x*h.x+z*h.y,c-x*h.x+z*h.y,c-x*h.x-z*h.y,c+x*h.x-z*h.y])

func _rect(r:Dictionary,d:Dictionary)->Rect2:
	var p:=_corners(r,d)
	var lo:=p[0]
	var hi:=lo
	for v in p:
		lo=lo.min(v);hi=hi.max(v)
	return Rect2(lo,hi-lo)

func _overlap(a:Dictionary,da:Dictionary,b:Dictionary,db:Dictionary)->bool:
	var a_hi:=float(a.y)+float(da.height)*float(a.scale)
	var b_hi:=float(b.y)+float(db.height)*float(b.scale)
	if a_hi<=float(b.y)+EPS or b_hi<=float(a.y)+EPS: return false
	# A rug lies below furniture; it does not reserve a walk or standing surface.
	if ((not da.get("blocks_navigation",true) and a.support=="floor" and float(da.height)<=.08)
		!= (not db.get("blocks_navigation",true) and b.support=="floor" and float(db.height)<=.08)):
		return false
	var ab:=_half(a,da)
	var bb:=_half(b,db)
	var u:=_axis(a.yaw)
	var v:=_axis(b.yaw)
	var au:=Vector2(-u.y,u.x)
	var bv:=Vector2(-v.y,v.x)
	var dc:=_xz(a)-_xz(b)
	for axis in [u,au,v,bv]:
		var radius:=ab.x*absf(axis.dot(u))+ab.y*absf(axis.dot(au))+bb.x*absf(axis.dot(v))+bb.y*absf(axis.dot(bv))
		if absf(dc.dot(axis))>=radius-EPS: return false
	return true

func _surface_center(parent:Dictionary,pd:Dictionary)->Vector2:
	var offset:Vector2=pd.get("surface_offset",Vector2.ZERO)
	var u:=_axis(parent.yaw)
	var z:=Vector2(-u.y,u.x)
	return _xz(parent)+(u*offset.x+z*offset.y)*float(parent.scale)

func _contained(r:Dictionary,d:Dictionary,parent:Dictionary,pd:Dictionary)->bool:
	var size:Vector2=pd.get("surface_size",Vector2.ZERO)
	var h:=size*float(parent.scale)*.5
	if h.x<=EPS or h.y<=EPS: return false
	var u:=_axis(parent.yaw)
	var z:=Vector2(-u.y,u.x)
	for corner in _corners(r,d):
		var off:=corner-_surface_center(parent,pd)
		if absf(off.dot(u))>h.x+EPS or absf(off.dot(z))>h.y+EPS: return false
	return true

func _canonical(input:Array,fix_y:bool)->Dictionary:
	if _room==null or input.size()>MAX_ITEMS:
		_fail("The layout exceeds the local item capacity"); return {}
	var rows:Array[Dictionary]=[]
	var defs:Dictionary={}
	var by_id:Dictionary={}
	for value in input:
		if not value is Dictionary:
			_fail("Invalid layout record"); return {}
		var r:Dictionary=value
		if r.size()!=11+int(r.has("part_colors"))+int(r.has("patterns"))+int(r.has("stickers"))+int(r.has("mirror"))+int(r.has("locked"))+int(r.has("finish"))+int(r.has("tray")):
			_fail("Unknown layout fields");return {}
		for key in ["id","catalog","support","group"]:
			if not _ident(r.get(key),key=="group"):
				_fail("Invalid layout identity");return {}
		if r.id in ["floor","wall_back","wall_left"] or by_id.has(r.id):
			_fail("Duplicate or reserved instance ID");return {}
		for key in ["x","y","z","yaw","scale","variant"]:
			if not _number(r.get(key)):
				_fail("Invalid numeric transform");return {}
		if float(r.scale)<MIN_SCALE or float(r.scale)>MAX_SCALE or float(r.variant)!=floorf(float(r.variant)) or int(r.variant) not in range(4) or not r.get("state") is bool:
			_fail("Invalid scale, variant or interaction");return {}
		if absf(float(r.x))>4.5 or absf(float(r.z))>3.5 or absf(float(r.y))>4.0:
			_fail("Item outside room");return {}
		var d:Dictionary=Catalog.get_def(r.catalog)
		if d.is_empty():
			_fail("Unknown catalog item");return {}
		if r.state and d.get("interactive","none")=="none":
			_fail("Item is not interactive");return {}
		var part_colors:Variant=r.get("part_colors",{})
		if not Catalog.is_valid_part_colors(r.catalog,part_colors):
			_fail("Invalid item part colours");return {}
		var normalized:Dictionary={"id":r.id,"catalog":r.catalog,"x":float(r.x),"y":float(r.y),"z":float(r.z),"yaw":fposmod(float(r.yaw),360.0),"scale":float(r.scale),"variant":int(r.variant),"support":r.support,"group":r.group,"state":r.state}
		var validated_colors:Dictionary=Catalog.validate_part_colors(r.catalog,part_colors)
		if not validated_colors.is_empty():normalized["part_colors"]=validated_colors
		var patterns:Variant=r.get("patterns",{})
		if not patterns is Dictionary or (not patterns.is_empty() and not FabricPatterns.is_valid(r.catalog,patterns)):
			_fail("Invalid fabric design");return {}
		if not patterns.is_empty():
			var ink:Dictionary=FabricPatterns.canonical(r.catalog,patterns)
			if not ink.is_empty():normalized["patterns"]=ink
		var stickers:Variant=r.get("stickers",[])
		if not stickers is Array or (not stickers.is_empty() and not SurfaceStickers.is_valid(r.catalog,stickers)):
			_fail("Invalid furniture stickers");return {}
		if not stickers.is_empty():normalized["stickers"]=SurfaceStickers.canonical(r.catalog,stickers)
		if not Finish.read(r,normalized):return {}
		rows.append(normalized)
		by_id[r.id]=normalized
		defs[r.id]=d
	# Support parent ordering and cycle protection. Recompute height from
	# actual support top. Imported layouts must already match the canonical Y.
	var resolved:Dictionary={}
	var depths:Dictionary={}
	for depth in range(9):
		var progress:=false
		for r in rows:
			if resolved.has(r.id): continue
			var d:Dictionary=defs[r.id]
			var s:String=r.support
			var y:float=r.y
			var stack_depth:=0
			if s=="floor":
				if d.mount=="wall":
					_fail("This decoration needs a wall");return {}
				y=FLOOR_Y
			elif _wall(s):
				if d.mount!="wall":
					_fail("Only wall decor fits here");return {}
				var wall_yaw:=0.0 if s=="wall_back" else 90.0
				var fixed:float=footprint.position.y+float(d.size.y)*r.scale*.5 if s=="wall_back" else footprint.position.x+float(d.size.y)*r.scale*.5
				if not fix_y and (absf(wrapf(r.yaw-wall_yaw,-180,180))>EPS or absf((r.z if s=="wall_back" else r.x)-fixed)>EPS):
					_fail("Wall mount transform is not flush");return {}
				var was:=_xz(r)
				r.yaw=wall_yaw
				if s=="wall_back": r.z=fixed
				else: r.x=fixed
				# A resize changes the depth of a wall mounting. Move its
				# supported descendants by the same flush-offset correction.
				var correction:=_xz(r)-was
				if fix_y and correction.length_squared()>EPS*EPS:
					var affected:Array[String]=[r.id]
					for layer in range(8):
						var added:=false
						for child in rows:
							if child.id not in affected and child.support in affected:
								child.x+=correction.x;child.z+=correction.y
								affected.append(child.id);added=true
						if not added:break
				if y<WALL_MIN_Y-EPS or y+float(d.height)*r.scale>WALL_MAX_Y+EPS:
					_fail("Wall decor needs clearance");return {}
			else:
				if d.mount!="table" or not by_id.has(s):
					_fail("Missing or unsuitable support");return {}
				if not resolved.has(s): continue
				var parent:Dictionary=by_id[s]
				var pd:Dictionary=defs[s]
				stack_depth=int(depths[s])+1
				if stack_depth>8:
					_fail("Support stack exceeds safe depth");return {}
				if float(pd.get("surface_height",0.0))<=EPS or not _contained(r,d,parent,pd):
					_fail("The entire item must fit on its support");return {}
				y=parent.y+float(pd.surface_height)*parent.scale
			if not fix_y and absf(y-r.y)>EPS:
				_fail("Saved item height does not match support");return {}
			r.y=y
			var rect:=_rect(r,d)
			if rect.position.x<footprint.position.x-EPS or rect.end.x>footprint.end.x+EPS or rect.position.y<footprint.position.y-EPS or rect.end.y>footprint.end.y+EPS or r.y+float(d.height)*r.scale>WALL_MAX_Y+EPS:
				_fail("Item extends outside room");return {}
			depths[r.id]=stack_depth
			resolved[r.id]=true;progress=true
		if resolved.size()==rows.size(): break
		if not progress: break
	if resolved.size()!=rows.size():
		_fail("Circular or excessively deep support stack");return {}
	var blocks:Array[Rect2]=[]
	var static_blocks:Array=STATIC_BLOCKS
	if _room.has_method("get_placement_blocks"):
		static_blocks=_room.call("get_placement_blocks")
	for i in rows.size():
		var a:=rows[i]
		var da:Dictionary=defs[a.id]
		var rect:=_rect(a,da)
		if a.support=="floor":
			if da.blocks_navigation:
				for threshold in doorways:
					if threshold.intersects(rect):return _blocked_door()
			for fixed in static_blocks:
				if fixed.intersects(rect):
					_fail("Existing bedroom furniture occupies that spot");return {}
			if da.get("blocks_navigation",true):
				if rect.grow(NAV_CLEARANCE).has_point(SPAWN) or rect.grow(NAV_CLEARANCE).has_point(SPAWN_CELL):
					_fail("Keep Melody's home spot clear");return {}
				blocks.append(rect)
		if _wall(a.support):
			var wall_rect := Rect2(Vector2(rect.position.x if a.support=="wall_back" else rect.position.y,a.y),Vector2(rect.size.x if a.support=="wall_back" else rect.size.y,float(da.height)*a.scale))
			var forbidden:Array=[]
			if _room.has_method("get_wall_placement_blocks"):
				forbidden=_room.call("get_wall_placement_blocks",a.support)
			elif a.support=="wall_back":
				forbidden=[Rect2(-1.70,1.45,3.40,1.50)]
			for fixed in forbidden:
				if fixed.intersects(wall_rect):
					_fail("Keep the window and existing wall decor clear");return {}
		# Wall art is checked against other newly placed items in true 3-D.
		for k in range(i):
			var b:=rows[k]
			# A declared surface is a verified usable region, potentially below
			# the parent's aggregate AABB (bench's backrest). Containment was
			# checked above, so the direct support pair may contact there.
			if a.support==b.id or b.support==a.id:continue
			if _overlap(a,da,b,defs[b.id]):
				_fail("Two items would overlap");return {}
	return {"rows":rows,"blocks":blocks}

func _make(r:Dictionary,style:String,original:=false)->Node3D:
	var prop:Node3D=Catalog.create(r.catalog,r.variant,style,r.state,r.get("part_colors",{}),r.get("patterns",{}),original)
	if prop:
		Finish.apply(prop,r.get("finish",0))
		prop.name="Item_"+r.id
		prop.position=_pos(r)
		prop.rotation_degrees.y=r.yaw
		prop.scale=Vector3.ONE*float(r.scale)
		# Anchor verification needs the actual rendered section mesh. This candidate
		# is not in the live tree yet, so failure cannot partially publish an edit.
		if r.has("stickers") and not SurfaceStickers.attach(prop,r.catalog,r.stickers):
			prop.free()
			if not original and str(r.catalog).begins_with("home_"):return _make(r,style,true)
			return null
		if r.state and Catalog.get_def(r.catalog).get("trays",1)>1:
			_extend_tray(prop,r)
	return prop

var protected_ids:Array=[]
var doorways:Array[Rect2]=[]

func _commit(input:Array,fix_y:bool,style:String,record_history:bool)->bool:
	var clean:=_canonical(input,fix_y)
	if clean.is_empty(): return false
	var rows:Array[Dictionary]=clean.rows
	if record_history:
		for old in _layout:
			if old.get("locked",false):
				var candidate=_find(rows,old.id)
				var unlocked=old.duplicate(true)
				unlocked.erase("locked")
				if candidate!=old and candidate!=unlocked:return _fail("Unlock the item before changing it")
		for id in protected_ids:
			if _find(rows,id).is_empty():return _fail("Empty the drawer before removing it")
	var blocks:Array[Rect2]=clean.blocks
	if rows==_layout and style==_style:
		last_error=""
		return true
	var staged:Dictionary={}
	for r in rows:
		var prev:=_find(_layout,r.id)
		if not _nodes.has(r.id) or prev.get("tray",0)!=r.get("tray",0) or prev.get("finish",0)!=r.get("finish",0) or prev.get("catalog")!=r.catalog or prev.get("variant")!=r.variant or style!=_style or prev.get("state")!=r.state or prev.get("part_colors",{})!=r.get("part_colors",{}) or prev.get("patterns",{})!=r.get("patterns",{}) or prev.get("stickers",[])!=r.get("stickers",[]):
			var node:=_make(r,style)
			if not node:
				for v in staged.values(): v.free()
				return _fail("Could not build the requested item")
			staged[r.id]=node
	if not bool(_room.call("set_dynamic_blocks",blocks)):
		for v in staged.values(): v.free()
		return _fail("Melody is too close; guide her away first")
	if record_history:
		_undo.append(get_layout())
		if _undo.size()>HISTORY_LIMIT: _undo.pop_front()
		_redo.clear()
	for id in _nodes.keys():
		if staged.has(id) or _find(rows,id).is_empty():
			var n:Node3D=_nodes[id]
			remove_child(n);n.queue_free()
			_nodes.erase(id)
	for id in staged:
		_nodes[id]=staged[id]
		add_child(staged[id])
	for r in rows:
		var n:Node3D=_nodes[r.id]
		n.position=_pos(r)
		n.rotation_degrees.y=r.yaw
		n.scale=Vector3(-1 if r.get("mirror",false) else 1,1,1)*float(r.scale)
	_layout=rows
	_style=style
	var keep:Array[String]=[]
	for id in _selected:
		if _nodes.has(id): keep.append(id)
	_selected=keep
	last_error=""
	_update_outline()
	changed.emit()
	selection_changed.emit()
	return true

func replace_layout(rows:Array)->bool:
	if not _commit(rows,false,_style,false): return false
	_undo.clear();_redo.clear();clear_selection()
	return true

# Trusted, in-memory checkpoint for Main's transactional world switch. Do not
# serialize it: history belongs only to the current editor session. Snapshot
# arrays are owned copies; even a subsequent edit cannot mutate the checkpoint.
func capture_editor_history()->Dictionary:
	return {"undo":_undo.duplicate(true),"redo":_redo.duplicate(true),"selection":get_selection(),"snap":get_snap()}

func restore_editor_history(snapshot:Dictionary)->void:
	if not snapshot.has_all(["undo","redo","selection","snap"]):return
	var undo_data:Variant=snapshot.undo
	var redo_data:Variant=snapshot.redo
	if not undo_data is Array or not redo_data is Array or undo_data.size()>HISTORY_LIMIT or redo_data.size()>HISTORY_LIMIT:return
	if not snapshot.selection is Array or not snapshot.snap is Dictionary:return
	for history in [undo_data,redo_data]:
		for layout in history:
			if not layout is Array or layout.size()>MAX_ITEMS:return
	var mode:Variant=snapshot.snap.get("mode")
	var step:Variant=snapshot.snap.get("step")
	if not mode is String or not _number(step) or not set_snap(mode,float(step)):return
	_undo.assign(undo_data.duplicate(true));_redo.assign(redo_data.duplicate(true))
	_selected.clear()
	for id in snapshot.selection:
		if id is String and _nodes.has(id) and id not in _selected:_selected.append(id)
	_update_outline()
	selection_changed.emit()

func set_style(style:String)->bool:
	if style not in ["plush","clay","anime","toy"]:
		return _fail("Unknown visual style")
	return _commit(_layout,false,style,false)

func _edit(rows:Array)->bool: return _commit(rows,true,_style,true)

func _snap_position(p:Vector3,support:String)->Vector3:
	if _snap_mode in ["grid","surface"] and support!="floor" and not _wall(support):
		var parent:=_find(_layout,support)
		if not parent.is_empty():
			var center:=_surface_center(parent,Catalog.get_def(parent.catalog))
			var off:=Vector2(p.x,p.z)-center
			var u:=_axis(parent.yaw)
			var v:=Vector2(-u.y,u.x)
			var q:=center+u*snappedf(off.dot(u),_snap_step)+v*snappedf(off.dot(v),_snap_step)
			p.x=q.x;p.z=q.y
	elif _snap_mode=="grid":
		p.x=snappedf(p.x,_snap_step)
		p.z=snappedf(p.z,_snap_step)
		if _wall(support): p.y=snappedf(p.y,_snap_step)
	return p

func add_item(catalog:String,at:Vector3,support:String="floor")->String:
	if _room==null or not at.is_finite() or _layout.size()>=MAX_ITEMS:
		_fail("No room for this item");return ""
	var d:Dictionary=Catalog.get_def(catalog)
	if d.is_empty():
		_fail("Unknown catalog item");return ""
	var local:=_snap_position(_to_room(at),support)
	var rows:=get_layout()
	var id:=_next_id("i",rows)
	rows.append({"id":id,"catalog":catalog,"x":local.x,"y":local.y,"z":local.z,"yaw":0.0,"scale":1.0,"variant":0,"support":support,"group":"","state":false})
	if not _edit(rows):return ""
	select(id)
	return id

func _selection_ids(descendants:bool=true)->Array[String]:
	var ids:=get_selection()
	# Selection includes every member of a group even if tapped via one node.
	var grow:=true
	while grow:
		grow=false
		for r in _layout:
			if r.id in ids: continue
			var include:bool=descendants and r.support in ids
			if not include and not r.group.is_empty():
				for id in ids:
					var other:=_find(_layout,id)
					if other.get("group")==r.group: include=true;break
			if include: ids.append(r.id);grow=true
	return ids

func select(id:String,append:=false)->bool:
	if not _nodes.has(id): return false
	if append:
		if id in _selected: _selected.erase(id)
		else: _selected.append(id)
	else:
		_selected.assign([id])
	_update_outline();selection_changed.emit()
	return true

func clear_selection()->void:
	_selected.clear();_update_outline();selection_changed.emit()

func _update_outline()->void:
	if not is_instance_valid(_outline): return
	var ids:=_selection_ids()
	if ids.is_empty(): _outline.mesh=null;return
	var mesh:=ImmediateMesh.new()
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#bd416f")
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.surface_begin(Mesh.PRIMITIVE_LINES,mat)
	for id in ids:
		var r:=_find(_layout,id)
		if r.is_empty(): continue
		var d:Dictionary=Catalog.get_def(r.catalog)
		var c:=_corners(r,d)
		var bottom:=float(r.y)+.007
		var top:=bottom+float(d.height)*float(r.scale)
		for i in range(4):
			var j:=(i+1)%4
			for y in [bottom,top]:
				mesh.surface_add_vertex(Vector3(c[i].x,y,c[i].y))
				mesh.surface_add_vertex(Vector3(c[j].x,y,c[j].y))
			mesh.surface_add_vertex(Vector3(c[i].x,bottom,c[i].y))
			mesh.surface_add_vertex(Vector3(c[i].x,top,c[i].y))
	mesh.surface_end();_outline.mesh=mesh

func _ray_hit(camera:Camera3D,screen:Vector2)->String:
	if _room==null or not is_instance_valid(camera) or not screen.is_finite(): return ""
	var origin:=camera.project_ray_origin(screen)
	var direction:=camera.project_ray_normal(screen)
	var nearest:=INF
	var id:=""
	for r in _layout:
		var n:Node3D=_nodes[r.id]
		var d:Dictionary=Catalog.get_def(r.catalog)
		var inverse:=n.global_transform.affine_inverse()
		var box:=AABB(Vector3(-d.size.x/2.0,0,-d.size.y/2.0),Vector3(d.size.x,d.height,d.size.y))
		var point:Variant=box.intersects_ray(inverse*origin,inverse.basis*direction)
		if point is Vector3:
			var dist:float=((n.global_transform*point)-origin).dot(direction)
			if dist>=0.0 and dist<nearest:
				nearest=dist;id=r.id
	return id

func select_at(camera:Camera3D,screen:Vector2,append:=false)->String:
	var id:=_ray_hit(camera,screen)
	if not id.is_empty(): select(id,append)
	return id

func _plane_hit(o:Vector3,d:Vector3,axis:int,h:float)->Variant:
	if absf(d[axis])<EPS:return null
	var t:float=(h-o[axis])/d[axis]
	return null if t<0 else o+d*t

func target_from_ray(camera:Camera3D,screen:Vector2,catalog:String="")->Dictionary:
	if _room==null or not is_instance_valid(camera) or not screen.is_finite(): return {}
	var moving_existing:=catalog.is_empty()
	if moving_existing: catalog=get_selected_info().get("catalog","")
	var spec:Dictionary=Catalog.get_def(catalog)
	if spec.is_empty(): return {}
	var o:=_room.to_local(camera.project_ray_origin(screen))
	var d:=_room.global_transform.basis.inverse()*camera.project_ray_normal(screen)
	var best:=INF
	var p:Variant
	var support:=""
	if spec.mount=="wall":
		for wall in ["wall_back","wall_left"]:
			var axis:=2 if wall=="wall_back" else 0
			var h:=footprint.position.y if axis==2 else footprint.position.x
			var q:Variant=_plane_hit(o,d,axis,h)
			if q is Vector3 and q.y>=WALL_MIN_Y and q.y<=WALL_MAX_Y and q.x>=footprint.position.x-EPS and q.x<=footprint.end.x+EPS and q.z>=footprint.position.y-EPS and q.z<=footprint.end.y+EPS:
				var t:float=o.distance_to(q)
				if t<best: p=q;support=wall;best=t
	else:
		p=_plane_hit(o,d,1,FLOOR_Y)
		if p is Vector3 and footprint.has_point(Vector2(p.x,p.z)):
			best=o.distance_to(p);support="floor"
		if spec.mount=="table":
			var ignore_ids:Array[String]=[]
			if moving_existing:ignore_ids=_selection_ids()
			for row in _layout:
				if row.id in ignore_ids:continue
				var sd:Dictionary=Catalog.get_def(row.catalog)
				if float(sd.get("surface_height",0.0))<=EPS:continue
				var q:Variant=_plane_hit(o,d,1,row.y+float(sd.surface_height)*row.scale)
				if not q is Vector3:continue
				var off:=Vector2(q.x,q.z)-_surface_center(row,sd)
				var u:=_axis(row.yaw)
				var v:=Vector2(-u.y,u.x)
				var h:Vector2=sd.surface_size*row.scale*.5
				if absf(off.dot(u))<=h.x and absf(off.dot(v))<=h.y and o.distance_to(q)<best:
					best=o.distance_to(q);p=q;support=row.id
	return {} if support.is_empty() else {"position":_room.to_global(p),"support":support}

func _pivot(ids:Array[String])->Vector3:
	var center:=Vector3.ZERO
	var count:=0
	for r in _layout:
		if r.id in ids and not r.support in ids:
			center+=_pos(r);count+=1
	return center/maxf(1.0,float(count))

func move_selected(to:Vector3,support:String="")->bool:
	if _selected.is_empty() or not to.is_finite():return _fail("Select an item first")
	var ids:=_selection_ids()
	var center:=_pivot(ids)
	var root_info:=_find(_layout,_selected[0])
	if not support.is_empty() and support in ids:return _fail("An item cannot support itself")
	var effective:String=root_info.support if support.is_empty() else support
	var target:=_snap_position(_to_room(to),effective)
	var wall_turn:=0.0
	if _wall(effective):
		var roots:=0
		var anchor:Dictionary={}
		for r in _layout:
			if r.id in ids and r.support not in ids:
				roots+=1;anchor=r
		if roots!=1:return _fail("Move wall groups using directional nudges")
		var spec:Dictionary=Catalog.get_def(anchor.catalog)
		var wall_yaw:=0.0 if effective=="wall_back" else 90.0
		wall_turn=wall_yaw-float(anchor.yaw)
		if effective=="wall_back":target.z=footprint.position.y+float(spec.size.y)*float(anchor.scale)*.5
		else:target.x=footprint.position.x+float(spec.size.y)*float(anchor.scale)*.5
	var delta:=target-center
	var rows:=get_layout()
	for r in rows:
		if r.id not in ids:continue
		var off:=(_xz(r)-Vector2(center.x,center.z)).rotated(-deg_to_rad(wall_turn))
		r.x=center.x+off.x+delta.x;r.y+=delta.y;r.z=center.z+off.y+delta.z
		r.yaw+=wall_turn
		if not support.is_empty() and r.support not in ids:
			r.support=support
	return _edit(rows)

func move_by(delta:Vector3)->bool:
	if _selected.is_empty() or not delta.is_finite():return _fail("Select an item first")
	var ids:=_selection_ids()
	var rows:=get_layout()
	for r in rows:
		if r.id in ids:
			r.x+=delta.x;r.y+=delta.y;r.z+=delta.z
	return _edit(rows)

func rotate_selected(degrees:float=15.0)->bool:
	if _selected.is_empty() or not is_finite(degrees):return _fail("Select an item first")
	var ids:=_selection_ids()
	var center:=_pivot(ids)
	var rows:=get_layout()
	for r in rows:
		if r.id not in ids:continue
		if _wall(r.support):return _fail("Wall decor stays flush to the wall")
		var off:=(_xz(r)-Vector2(center.x,center.z)).rotated(-deg_to_rad(degrees))
		r.x=center.x+off.x;r.z=center.z+off.y;r.yaw+=degrees
	return _edit(rows)

func resize_selected(factor:float)->bool:
	if _selected.is_empty() or not is_finite(factor) or factor<=0:return _fail("Select an item first")
	var ids:=_selection_ids()
	var center:=_pivot(ids)
	var rows:=get_layout()
	for r in rows:
		if r.id not in ids:continue
		r.scale*=factor
		r.x=center.x+(r.x-center.x)*factor
		r.z=center.z+(r.z-center.z)*factor
	return _edit(rows)

func duplicate_selected()->bool:
	if _selected.is_empty():return _fail("Select an item first")
	var ids:=_selection_ids()
	if _layout.size()+ids.size()>MAX_ITEMS:return _fail("Item capacity reached")
	# Try deterministic nearby offsets without mutating history or the live
	# scene on failed attempts. All descendants keep their mapped supports.
	var copies:Dictionary={}
	var groups:Dictionary={}
	for id in ids: copies[id]=_next_id("i",_layout)
	var result_ids:Array[String]=[]
	for id in copies.values(): result_ids.append(id)
	for r in _layout:
		if r.id in ids and not r.group.is_empty() and not groups.has(r.group):groups[r.group]=_next_id("g",_layout)
	for off in [Vector2(.28,0),Vector2(-.28,0),Vector2(0,.28),Vector2(0,-.28),Vector2(.55,0),Vector2(-.55,0),Vector2(0,.55),Vector2(0,-.55),Vector2(1.1,0),Vector2(-1.1,0),Vector2(0,1.1),Vector2(0,-1.1),Vector2(1.7,0),Vector2(-1.7,0),Vector2(0,1.7),Vector2(0,-1.7)]:
		var rows:=get_layout()
		for id in ids:
			var r:=_find(_layout,id).duplicate(true)
			r.id=copies[id]
			r.group=groups.get(r.group,"")
			if copies.has(r.support):r.support=copies[r.support]
			r.x+=off.x;r.z+=off.y
			if r.support=="wall_back" and off.y!=0:r.y+=off.y
			if r.support=="wall_left" and off.x!=0:r.y+=off.x
			rows.append(r)
		if _edit(rows):
			_selected=result_ids
			_update_outline();selection_changed.emit()
			return true
	return _fail("No nearby space to duplicate the items")

func remove_selected()->bool:
	if _selected.is_empty():return _fail("Select an item first")
	var ids:=_selection_ids()
	var rows:Array[Dictionary]=[]
	for r in _layout:
		if r.id not in ids:rows.append(r.duplicate(true))
	return _edit(rows)

func group_selected()->bool:
	var ids:=_selection_ids(false)
	if ids.size()<2:return _fail("Select at least two items")
	var rows:=get_layout()
	var group:=_next_id("g",rows)
	for r in rows:
		if r.id in ids:r.group=group
	return _edit(rows)

func ungroup_selected()->bool:
	if _selected.is_empty():return _fail("Select a group first")
	var ids:=_selection_ids(false)
	var rows:=get_layout()
	for r in rows:
		if r.id in ids:r.group=""
	return _edit(rows)

func set_variant(variant:int)->bool:
	if _selected.is_empty() or variant not in range(4):return _fail("Select a valid colour")
	var rows:=get_layout()
	for r in rows:
		if r.id in _selection_ids(false):r.variant=variant
	return _edit(rows)

func set_part_color(part:String,color:String)->bool:
	# Group selections are visibly multi-item even when just one group member
	# was tapped. Never broadcast a named region to unrelated models.
	if _editable_id()=="":return _fail("Select one ungrouped belonging first")
	var id:=_selected[0]
	var rows:=get_layout()
	for r in rows:
		if r.id!=id:continue
		var valid_part:=false
		for region in Catalog.get_color_parts(r.catalog):
			if region.id==part:valid_part=true;break
		if not valid_part:return _fail("Unknown colour region")
		var colors:Dictionary=r.get("part_colors",{}).duplicate(true)
		if color.is_empty():colors.erase(part)
		else:colors[part]=color
		if not Catalog.is_valid_part_colors(r.catalog,colors):return _fail("Enter #RRGGBB colour")
		var canonical:Dictionary=Catalog.validate_part_colors(r.catalog,colors)
		if canonical.is_empty():r.erase("part_colors")
		else:r["part_colors"]=canonical
		return _edit(rows)
	return _fail("Selected belonging is missing")

func reset_part_colors()->bool:
	# Reset the selected belonging as one history record; never touch its
	# variant, style, transform, group, support, or interactive state.
	if _editable_id()=="":return _fail("Select one ungrouped belonging first")
	var rows:=get_layout()
	for r in rows:
		if r.id!=_selected[0]:continue
		r.erase("part_colors")
		return _edit(rows)
	return _fail("Selected belonging is missing")

# These tools target exactly one instance. A lone surviving member of a
# previously larger group is still grouped and must first be ungrouped.
func _editable_id()->String:
	if _selected.size()!=1:return ""
	var r:=_find(_layout,_selected[0])
	return _selected[0] if not r.is_empty() and r.group=="" else ""

func set_pattern(part:String,design:Dictionary)->bool:
	var id:=_editable_id()
	if id=="":return _fail("Select one ungrouped belonging first")
	var rows:=get_layout()
	var r:=_find(rows,id)
	var eligible:=false
	for region in Catalog.get_pattern_parts(r.catalog,int(r.variant)):
		if region.id==part:eligible=true;break
	if not eligible:return _fail("This part has no fabric to paint")
	var designs:Dictionary=r.get("patterns",{}).duplicate(true)
	if design.is_empty():designs.erase(part)
	else:designs[part]=design # Validate before allocating an owned canonical representation.
	if not FabricPatterns.is_valid(r.catalog,designs):return _fail("Invalid fabric design")
	if designs.is_empty():r.erase("patterns")
	else:r["patterns"]=FabricPatterns.canonical(r.catalog,designs)
	return _edit(rows)

func reset_patterns()->bool:
	var id:=_editable_id()
	if id=="":return _fail("Select one ungrouped belonging first")
	var rows:=get_layout()
	_find(rows,id).erase("patterns")
	return _edit(rows)

func _next_sticker_id(records:Array)->String:
	var occupied:Dictionary={}
	for rec in records:occupied[rec.id]=true
	while true:
		_sticker_seq+=1
		var id:="_s"+str(_sticker_seq)
		if not occupied.has(id):return id
	return ""

func add_sticker_from_ray(camera:Camera3D,screen:Vector2,kind:String,color:String,size:float,angle:float)->bool:
	var id:=_editable_id()
	if id=="":return _fail("Select one ungrouped belonging first")
	if not is_instance_valid(camera) or not camera.is_inside_tree() or not screen.is_finite():
		return _fail("Tap a visible furniture face")
	var rows:=get_layout()
	var r:=_find(rows,id)
	var records:Array=r.get("stickers",[]).duplicate(true)
	if records.size()>=6:return _fail("Six stickers already decorate this item")
	var picked:Dictionary=SurfaceStickers.hit_item(_nodes[id],camera,screen)
	if picked.is_empty():return _fail("Tap the selected item's surface")
	# Do not decorate a hidden item through another belonging. hit_ray first
	# eliminates bounds misses cheaply and then checks real section triangles.
	var origin:=camera.project_ray_origin(screen)
	var direction:=camera.project_ray_normal(screen)
	for other in _nodes:
		if other==id:continue
		var blocker:Dictionary=SurfaceStickers.hit_ray(_nodes[other],origin,direction,float(picked.distance)-EPS)
		if not blocker.is_empty():return _fail("Another belonging covers that spot")
	if picked.section=="Drawer" and r.state:
		var def=Catalog.get_def(r.catalog)
		if def.get("trays",1)>1 and int(picked.p[1]*def.trays/def.height)==r.get("tray",0):
			picked.p[2]-=.19
	records.append({"id":_next_sticker_id(records),"kind":kind,"color":color,"size":size,"angle":angle,
		"section":picked.section,"p":picked.p,"n":picked.n})
	return _save_stickers(rows,r,records)

func _save_stickers(rows:Array,r:Dictionary,records:Array)->bool:
	if not SurfaceStickers.is_valid(r.catalog,records):return _fail("Invalid furniture sticker")
	if records.is_empty():r.erase("stickers")
	else:r["stickers"]=SurfaceStickers.canonical(r.catalog,records)
	return _edit(rows)

func update_sticker(sticker_id:String,patch:Dictionary)->bool:
	var id:=_editable_id()
	if id=="":return _fail("Select one ungrouped belonging first")
	if patch.is_empty() or patch.size()>3:return _fail("No sticker settings to change")
	for k in patch:
		if k not in ["angle","size","color"]:return _fail("Only sticker colour, size and angle can change")
	var rows:=get_layout()
	var r:=_find(rows,id)
	var records:Array=r.get("stickers",[]).duplicate(true)
	for rec in records:
		if rec.id==sticker_id:
			for key in patch:rec[key]=patch[key]
			return _save_stickers(rows,r,records)
	return _fail("That sticker is no longer on the selected item")

func remove_sticker(sticker_id:String)->bool:
	var id:=_editable_id()
	if id=="":return _fail("Select one ungrouped belonging first")
	var rows:=get_layout()
	var r:=_find(rows,id)
	var records:Array=r.get("stickers",[]).duplicate(true)
	for i in records.size():
		if records[i].id==sticker_id:
			records.remove_at(i)
			return _save_stickers(rows,r,records)
	return _fail("That sticker is no longer on the selected item")

func clear_stickers()->bool:
	var id:=_editable_id()
	if id=="":return _fail("Select one ungrouped belonging first")
	var rows:=get_layout()
	_find(rows,id).erase("stickers")
	return _edit(rows)

func toggle_state()->bool:
	if _selected.is_empty():return _fail("Select a lamp or drawer")
	var rows:=get_layout()
	var hit:=false
	for r in rows:
		if r.id in _selected and Catalog.get_def(r.catalog).get("interactive","none")!="none":
			r.state=not r.state;hit=true
	return _edit(rows) if hit else _fail("This item is not interactive")

func undo()->bool:
	if _undo.is_empty():return _fail("Nothing to undo")
	var current:=get_layout()
	if not _commit(_undo.back(),false,_style,false):return false
	_undo.pop_back();_redo.append(current)
	return true

func redo()->bool:
	if _redo.is_empty():return _fail("Nothing to redo")
	var current:=get_layout()
	if not _commit(_redo.back(),false,_style,false):return false
	_redo.pop_back();_undo.append(current)
	if _undo.size()>HISTORY_LIMIT:_undo.pop_front()
	return true

func can_undo()->bool: return not _undo.is_empty()
func can_redo()->bool: return not _redo.is_empty()

var copied_finish:Dictionary={}
func finish_action(action:String,index:=0)->bool:
	var rows=get_layout()
	if action=="room_finish":
		for item in rows:
			if not item.get("locked",false):item.finish=index
		return _edit(rows)
	if _selected.size()!=1:return _fail("Select a single item")
	var r=_find(rows,_selected[0])
	match action:
		"lock":r.locked=not r.get("locked",false)
		"mirror":r.mirror=not r.get("mirror",false)
		"finish":r.finish=index
		"copy_finish":
			copied_finish=r.duplicate(true)
			return true
		"paste_finish":
			if copied_finish.is_empty():return _fail("Copy an appearance first")
			r.variant=copied_finish.variant
			r.finish=copied_finish.get("finish",0)
			for field in ["part_colors","patterns"]:
				if r.catalog==copied_finish.catalog:
					r[field]=copied_finish.get(field,{}).duplicate(true)
		"reset_finish":
			for field in ["finish","patterns","part_colors","stickers"]:r.erase(field)
			r.variant=0
		_:return false
	return _edit(rows)


func _blocked_door()->Dictionary:
	_fail("Keep the doorway clear")
	return {}

func fits_doors(rows:Array,thresholds:Array[Rect2])->bool:
	for item in rows:
		var spec=Catalog.get_def(item.catalog)
		if spec.is_empty():return false
		if not spec.blocks_navigation or item.support!="floor":continue
		var rect=_rect(item,spec)
		for threshold in thresholds:
			if threshold.intersects(rect):return false
	return true

var ghost:Node3D
var ghost_material:StandardMaterial3D

func clear_preview():
	if is_instance_valid(ghost):
		ghost.free()
		ghost=null

func preview_item(camera:Camera3D,screen:Vector2,sku:String):
	var target=target_from_ray(camera,screen,sku)
	if target.is_empty():
		clear_preview()
		return
	if not is_instance_valid(ghost) or ghost.get_meta("catalog_id")!=sku:
		clear_preview()
		ghost=Catalog.create(sku)
		if not ghost:return
		ghost_material=StandardMaterial3D.new()
		ghost_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		for child in ghost.get_children():
			if child is MeshInstance3D:
				child.material_override=ghost_material
				child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ghost)
	var point=_snap_position(_to_room(target.position),target.support)
	var rows=get_layout()
	rows.append({"id":"preview","catalog":sku,"x":point.x,"y":point.y,"z":point.z,"yaw":0.,"scale":1.,"variant":0,"support":target.support,"group":"","state":false})
	var previous=last_error
	var result=_canonical(rows,true)
	last_error=previous
	ghost.position=point if result.is_empty() else _pos(result.rows.back())
	ghost.rotation_degrees.y=90 if target.support=="wall_left" else 0
	ghost_material.albedo_color=Color("#ea5a7199") if result.is_empty() else Color("#65cca9bc")

func capture_palette()->Array:
	var info=get_selected_info()
	var palette=[]
	for part in info.get("color_parts",[]):
		if part.id=="bulb":continue
		palette.append(info.part_colors.get(part.id,part.default))
		if palette.size()==6:break
	return palette

func apply_palette(palette:Array,whole:bool)->bool:
	if palette.is_empty():return false
	var rows=get_layout()
	for item in rows:
		if not whole and item.id not in _selected:continue
		if item.get("locked",false):continue
		var colors={}
		for part in Catalog.get_color_parts(item.catalog,item.variant):
			if part.id!="bulb":colors[part.id]=palette[colors.size()%palette.size()]
		item.part_colors=colors
	return _edit(rows)


# Chest faces and their trays occupy disjoint height bands. Copy the instance
# mesh so a second chest with the same SKU remains closed and independently dyed.
func _extend_tray(prop:Node3D,row:Dictionary):
	var drawer:MeshInstance3D=prop.get_node("Drawer")
	var spec=Catalog.get_def(row.catalog)
	var step:float=spec.height/spec.trays
	var selected=int(row.get("tray",0))
	var arrays=drawer.mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	for i in vertices.size():
		if int(vertices[i].y/step)==selected:vertices[i].z+=.19
	arrays[Mesh.ARRAY_VERTEX]=vertices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	drawer.mesh=mesh
	drawer.position.z=0
	for patch in drawer.get_children():
		if not patch.has_meta(SurfaceStickers.MARK):continue
		for sticker in row.get("stickers",[]):
			if sticker.id==patch.get_meta(SurfaceStickers.MARK) and int(sticker.p[1]/step)==selected:
				patch.position.z+=.19
