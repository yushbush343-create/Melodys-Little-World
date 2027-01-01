extends RefCounted
## Original sewn garments for the private character's Body attachment. The
## original torso is an ellipsoid with radii (.72,.57,.53), center (0,-.04,0).
## Local +Z faces the berry. Every patch / button follows curved cloth, not a
## floating flat decal. No image textures, mesh replacements or source exports.
const N := 72
const ROWS := 16
const ROSE := Color("#CA526F")
const LEAF := Color("#799780")
const GOLD := Color("#DAA56D")

static func _tail(a:float)->float:
	var d:=absf(wrapf(a+PI,-PI,PI))
	return exp(-pow(d/.44,2.0))

static func _pt(id:String,a:float,t:float,pad:=0.0)->Vector3:
	# The larger skirt flares at 3/9 o'clock, clear of the strawberry in
	# front. The rear center rises over the separate round cotton tail.
	var side:=pow(absf(sin(a)),1.55)
	var far_side:=side*(1.0-.22*maxf(0.0,cos(a)))
	var hem:float
	var flare:float
	var ripple:float
	var top:float
	match id:
		"photo_booth_gown":
			hem=-.411+.026*cos(10.*a);flare=.159;ripple=.023;top=.18-.052*side
		"berry_market_apron":
			hem=-.392-.046*far_side+.016*cos(12.0*a);flare=.092;ripple=.014;top=.035
		"picnic_check_dress":
			hem=-.455+.022*cos(12.0*a);flare=.207;ripple=.031;top=.210-.05*side
		"moonbeam_bed_jacket":
			hem=-.265-.047*cos(a)+.015*cos(a*2.0);flare=.035;ripple=.007;top=.265-.052*side
		"almond_bakery_pinafore":
			hem=-.431+.021*cos(8.0*a);flare=.155;ripple=.017;top=.04
		"ribbon_ballet_tutu":
			hem=-.355+.044*cos(14.0*a);flare=.233;ripple=.042;top=.175-.043*side
		"rain_garden_coat":
			hem=-.371-.055*far_side+.019*cos(6.0*a);flare=.112;ripple=.009;top=.265-.046*side
		"sailor_day_dress":
			hem=-.422-.024*cos(14.0*a);flare=.170;ripple=.029;top=.203-.031*side
		"cloud_sleep_set":
			hem=-.329+.026*cos(8.0*a);flare=.058;ripple=.012;top=.23-.054*side
		_:
			hem=-.414+.055*cos(8.0*a);flare=.164;ripple=.025;top=.198-.050*side
	hem=lerpf(hem,.117,_tail(a))
	top=maxf(top,hem+.065)
	var y:=lerpf(top,hem,t)
	var ell:=sqrt(maxf(.1,1.0-pow((y+.04)/.57,2.0)))
	var folds:=ripple*sin(a*(9.0 if id=="moonbeam_bed_jacket" else 12.0))*t*t
	var drape:float=flare*pow(maxf(0.0,t),1.6)+folds
	# Lower edge spreads from the seated hips rather than clinging to fur.
	var rx:=.72*ell+.034+drape*(.55+.45*far_side)
	# The sitting feet span 1.74 units; a straight torso shell disappears
	# behind them head-on. Fan a real lap skirt outside their silhouettes,
	# without pushing fabric in front of the held strawberry or the paw pads.
	var spread:=1.10
	match id:
		"picnic_check_dress":spread=1.18
		"moonbeam_bed_jacket":spread=.97
		"tulip_tea_frock":spread=1.16
		"almond_bakery_pinafore":spread=1.12
		"ribbon_ballet_tutu":spread=1.24
		"rain_garden_coat":spread=1.13
		"sailor_day_dress":spread=1.18
		"photo_booth_gown":spread=1.17
		"cloud_sleep_set":spread=1.00
	var flourish:=pow(clampf(t,0,1),1.13)*(.48+.52*side)*(1.0-_tail(a))
	rx=lerpf(rx,spread+folds,flourish)
	return Vector3((rx+pad)*sin(a),y,(.53*ell+.032+drape*(.20+.80*side)+pad)*cos(a))

static func _normal(id:String,a:float,t:float)->Vector3:
	var horizontal:=_pt(id,a+.002,t)-_pt(id,a-.002,t)
	var down:=_pt(id,a,t+.002)-_pt(id,a,t-.002)
	var n:=down.cross(horizontal).normalized()
	if n.dot(Vector3(sin(a),0,cos(a)))<0:n=-n
	return n

static func _on(id:String,a:float,t:float,lift:=0.0)->Vector3:
	return _pt(id,a,t)+_normal(id,a,t)*lift

static func _face(b,p:Vector3,n:Vector3,c:Color)->int:
	var i:int=b.v.size();b.v.append(p);b.n.append(n.normalized());b.c.append(c);return i

static func _tube(b,pts:PackedVector3Array,r:float,col:Color,closed:=false,sides:=5)->void:
	if pts.size()<2:return
	var start:int=b.v.size();var count:=pts.size()
	for i in count:
		var l:=pts[(i-1+count)%count] if i or closed else pts[i]
		var h:=pts[(i+1)%count] if i<count-1 or closed else pts[i]
		var d:=(h-l).normalized()
		if d.is_zero_approx():d=Vector3.UP
		var u:=d.cross(Vector3.BACK if absf(d.dot(Vector3.UP))>.88 else Vector3.UP).normalized()
		var v:=d.cross(u).normalized()
		for j in sides:
			var a:=TAU*j/sides;var n:=u*cos(a)+v*sin(a)
			_face(b,pts[i]+n*r,n,col)
	for i in range(count if closed else count-1):
		for j in sides:
			var a:=start+i*sides+j;var q:=start+i*sides+(j+1)%sides
			var c:=start+(i+1)%count*sides+j;var d:=start+(i+1)%count*sides+(j+1)%sides
			b.ix.append_array(PackedInt32Array([a,q,c,q,d,c]))

static func _panel_color(id:String,i:int,j:int,a:float,t:float,main:Color,trim:Color)->Color:
	match id:
		"photo_booth_gown":
			# Film perforations set into the two stitch rails, not stripes across the face.
			if j in [11,14]:return trim if i%4<2 else main.darkened(.20)
			if j in [12,13]:return main.lerp(trim,.63 if i%8<6 else .18)
			if j<2:return trim.lerp(main,.17)
			return main.lightened(.055*(.5+.5*cos(a*10.)))
		"berry_market_apron":
			# Woven micro-stripes run around a straight band at the waist,
			# an otherwise quiet canvas leaves space for the berry pockets.
			if j in [0,1]:return trim.lerp(main,.15 if j==0 else .34)
			if j==14:return trim.lerp(main,.18)
			return main.lightened(.04*(.5+.5*cos(a*12)))
		"picnic_check_dress":
			# Real checked fabric, yarn overlap darker than either stripe.
			var col:=main.lerp(trim,.80)
			if (i%8)<4:col=main.lerp(trim,.43)
			if (j%4)<2:col=col.lerp(main,.41)
			if (i%8)==0 or (j%4)==0:col=col.lerp(trim,.16)
			return col
		"moonbeam_bed_jacket":
			# Offset, low-contrast quilt diamonds with a contrasting facing.
			if absf(wrapf(a,-PI,PI))<.17:return trim.lerp(main,.27)
			var checker:=((i+2*j)%12)<6 and ((i-2*j+48)%12)<6
			return main.lightened(.065 if checker else .009)
		"almond_bakery_pinafore":
			if j in [0,1,15]:return trim
			return main.lerp(trim,.36 if (i%9)<2 else .11)
		"ribbon_ballet_tutu":
			return main.lerp(trim,lerpf(.06,.55,t)+.08*cos(a*14))
		"rain_garden_coat":
			if j<2 or j>13:return trim.lerp(main,.30)
			var front:=absf(wrapf(a,-PI,PI))
			if front<.16:return trim.lerp(main,.22)
			return main.lightened(.07*(.5+.5*cos(a*6)))
		"sailor_day_dress":
			if j<3:return trim
			if j in [11,14]:return trim
			return main.lightened(.07*(.5+.5*cos(a*14)))
		"cloud_sleep_set":
			var stripes:=(j/2)%2
			return main.lerp(trim,.18 if stripes else .38)
		_:
			if j<3:return trim.lerp(main,.18)
			if j>=13:return main.lerp(trim,.24)
			return main.lightened(.045*(.5+.5*cos(a*8)))

static func _shell(b,id:String,main:Color,trim:Color)->void:
	var pts:=PackedVector3Array();var ns:=PackedVector3Array()
	for j in range(ROWS+1):
		for i in N:
			var a:=TAU*i/N;var t:=float(j)/ROWS
			pts.append(_pt(id,a,t));ns.append(_normal(id,a,t))
	# Flat cell colour with continuously evaluated smooth normals (no bleeding
	# between crossed yarn colours). All rings meet exactly, including the seam.
	for j in ROWS:
		for i in N:
			var ids:=[j*N+i,j*N+(i+1)%N,(j+1)*N+i,(j+1)*N+(i+1)%N]
			var c:=_panel_color(id,i,j,TAU*(i+.5)/N,(j+.5)/ROWS,main,trim)
			var k:int=b.v.size()
			for n in ids:_face(b,pts[n],ns[n],c)
			b.ix.append_array(PackedInt32Array([k,k+2,k+1,k+1,k+2,k+3]))

static func _edge(b,id:String,t:float,r:float,col:Color)->void:
	var p:=PackedVector3Array()
	for i in N:p.append(_on(id,TAU*i/N,t,.003))
	_tube(b,p,r,col,true,5)

static func _line(b,id:String,a0:float,t0:float,a1:float,t1:float,r:float,col:Color,n:=12)->void:
	var pts:=PackedVector3Array()
	for i in range(n+1):
		var f:=float(i)/n;pts.append(_on(id,lerpf(a0,a1,f),lerpf(t0,t1,f),.006))
	_tube(b,pts,r,col)

## Small sculpted appliqués are parameterized in garment space. The backing
## curves around the body and the center is padded like a sewn felt patch.
static func _cutout(b,id:String,a:float,t:float,shape:PackedVector2Array,sx:float,sy:float,col:Color,edging:Color,depth:=.011)->void:
	var start:int=b.v.size();var cnt:=shape.size()
	var center:=_face(b,_on(id,a,t,.010+depth),_normal(id,a,t),col)
	var rim:=PackedVector3Array()
	for ring in [0,1]:
		var k:=.83 if ring==0 else 1.0
		for v in shape:
			var an:=a+v.x*sx*k;var v_t:=t-v.y*sy*k
			var pt:=_on(id,an,v_t,.012+depth*(.65 if ring==0 else .04))
			_face(b,pt,_normal(id,an,v_t),col)
			if ring==1:rim.append(pt)
	for i in cnt:
		var j:=(i+1)%cnt;var f:=start+1+i;var g:=start+1+j
		b.ix.append_array(PackedInt32Array([center,f,g,f,f+cnt,g,g,f+cnt,g+cnt]))
	_tube(b,rim,.0046,edging,true,4)

static func _shape(kind:String,count:=20)->PackedVector2Array:
	var p:=PackedVector2Array()
	for i in count:
		var a:=TAU*i/count;var v:=Vector2(cos(a),sin(a))
		match kind:
			"berry":
				v.x*=.86+.18*v.y
				v.y+=.10*pow(absf(v.x),2)
			"petal":
				v.x*=.73+.24*v.y
			"star":
				v*=.67+.33*cos(5.0*(a-PI/2))
			"flower":
				v*=.72+.28*cos(5.0*(a-PI/2))
			"leaf":
				v=Vector2(cos(a),.55*sin(a)*(1.0-.63*absf(cos(a)))+.35*cos(a))
			"heart":
				v=Vector2(pow(sin(a),3),(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a))/16.0+.12)
		p.append(v)
	return p

static func _button(b,id:String,a:float,t:float,r:float,col:Color)->void:
	var circ:=_shape("oval",12)
	_cutout(b,id,a,t,circ,r,r*1.18,col,col.darkened(.14),.006)

static func _stitches(b,id:String,t:float,col:Color,count:int,span:=.047)->void:
	for i in count:
		var a:=TAU*i/count
		_tube(b,PackedVector3Array([_on(id,a-span,t,.012),_on(id,a+span,t,.012)]),.0038,col,false,4)

static func _ribbon_field(b,id:String,a0:float,a1:float,t0:float,t1:float,w:float,col:Color)->void:
	# Actual bias-cut strap with a folded center and both turned edges.
	var n:=13;var start:int=b.v.size()
	for j in range(n+1):
		var f:=float(j)/n;var a:=lerpf(a0,a1,f);var t:=lerpf(t0,t1,f)
		for k in 3:
			var an:=a+(k-1)*w
			_face(b,_on(id,an,t,.016 if k==1 else .009),_normal(id,an,t),col)
	for j in n:
		for k in 2:
			var q:=start+j*3+k;b.ix.append_array(PackedInt32Array([q,q+1,q+3,q+1,q+4,q+3]))

static func _apron_bib(b,id:String,main:Color,trim:Color)->void:
	# _pt extrapolates the same measured body upwards above this apron's waist.
	# Bib flares from a compact square neck to rounded front side seams.
	var start:int=b.v.size()
	for j in 9:
		var f:=j/8.0
		for i in 23:
			var x:=(i/22.0)*2-1;var a:=x*lerpf(.61,1.03,f)
			var t:=lerpf(-.64+.07*x*x,.13,f)
			_face(b,_on(id,a,t,.009),_normal(id,a,t),main.lerp(trim,.17))
	for j in 8:
		for i in 22:
			var q:=start+j*23+i;b.ix.append_array(PackedInt32Array([q,q+1,q+23,q+1,q+24,q+23]))
	var neckline:=PackedVector3Array()
	for i in 23:neckline.append(b.v[start+i])
	_tube(b,neckline,.011,trim)
	for side in [-1,1]:
		_ribbon_field(b,id,side*.55,side*1.38,-.48,-.55,.07,trim)
		_ribbon_field(b,id,side*1.38,side*2.82,-.55,.13,.073,trim)
	# Berry-shaped pockets on the two outside hips stay visible beside paws.
	for side in [-1,1]:
		var a:float=side*1.36
		_cutout(b,id,a,.54,_shape("berry",24),.19,.25,main.darkened(.19),trim,.030)
		_cutout(b,id,a-.07,.325,_shape("leaf",12),.10,.065,LEAF,LEAF.lightened(.18),.009)
		_cutout(b,id,a+.07,.33,_shape("leaf",12),.083,.055,LEAF.lightened(.12),LEAF,.009)
		for k in 5:
			var x:=sin(k*4.1)*.078;var y:=cos(k*2.42)*.10
			_button(b,id,a+x,.55+y,.011,trim)
	_stitches(b,id,.88,trim,30)

# Short, open-sided panels from the waist over each seated thigh. Their lower
# front edge is above the original toe embroidery; the free sides join the
# fuller lateral gores. Cropped jacket panels read as the two shawl fronts.
static func _lap(b,id:String,main:Color,trim:Color,side:float)->void:
	var n:=19;var m:=5;var left:=PackedVector3Array();var right:=PackedVector3Array();var rim:=PackedVector3Array()
	var pts:=PackedVector3Array();var norms:=PackedVector3Array()
	for j in range(m+1):
		for i in range(n+1):
			var s:=i/float(n);var t:=j/float(m)
			var a:=lerpf(-.66,2.26,s)
			var scallop:=.042*cos(s*TAU*5) if id in ["berry_market_apron","tulip_tea_frock"] else 0.0
			var end:=.95+.43*maxf(0,sin(a))+.20*maxf(0,-cos(a))+scallop
			end=lerpf(end,minf(end,1.03),smoothstep(.54,.75,cos(a)))
			if id in ["moonbeam_bed_jacket","cloud_sleep_set"]:end-=.145
			elif id=="ribbon_ballet_tutu":end-=.09
			var ph:=lerpf(.36,end,t)
			var norm:=Vector3(side*sin(a)*sin(ph)/.396,cos(ph)/.425,cos(a)*sin(ph)/.346).normalized()
			var pt:=Vector3(side*(.49+.396*sin(a)*sin(ph)),-.19+.425*cos(ph),.37+.347*cos(a)*sin(ph))
			pts.append(pt);norms.append(norm)
			if j==m:rim.append(pt+norm*.002)
			if i==0:left.append(pt)
			if i==n:right.append(pt)
	for j in m:
		for i in n:
			var col:=main
			if id=="picnic_check_dress":
				col=main.lerp(trim,.83 if int(i/3.0)%2==0 else .33)
				if j%3==0:col=col.lerp(main,.35)
			elif id=="moonbeam_bed_jacket":col=main.lerp(trim,.14)
			elif id=="tulip_tea_frock":col=main.lerp(trim,.21 if int(i/4.0)%2 else .43)
			elif id=="almond_bakery_pinafore":col=main.lerp(trim,.47 if i%7<2 else .13)
			elif id=="ribbon_ballet_tutu":col=main.lerp(trim,.14+float(j)*.097)
			elif id=="rain_garden_coat":col=main.lerp(trim,.25 if j==4 else .035)
			elif id=="sailor_day_dress":col=trim if j in [2,4] else main
			elif id=="cloud_sleep_set":col=main.lerp(trim,.43 if j%2 else .19)
			elif j in [0,4]:col=trim.lerp(main,.26)
			var k:int=b.v.size()
			for z in [j*(n+1)+i,j*(n+1)+i+1,(j+1)*(n+1)+i,(j+1)*(n+1)+i+1]:
				_face(b,pts[z],norms[z],col)
			b.ix.append_array(PackedInt32Array([k,k+1,k+2,k+1,k+3,k+2]))
	_tube(b,rim,.010,trim)
	_tube(b,left,.007,trim.lerp(main,.30))
	_tube(b,right,.007,trim.lerp(main,.30))

static func build(b,id:String,main:Color,trim:Color)->bool:
	if id not in ["berry_market_apron","picnic_check_dress","moonbeam_bed_jacket","tulip_tea_frock","almond_bakery_pinafore","ribbon_ballet_tutu","rain_garden_coat","sailor_day_dress","cloud_sleep_set","photo_booth_gown"]:return false
	_shell(b,id,main,trim)
	for side in [-1,1]:_lap(b,id,main,trim,side)
	_edge(b,id,1,.012,trim)
	_edge(b,id,0,.009,trim)
	match id:
		"berry_market_apron":
			_apron_bib(b,id,main,trim)
		"picnic_check_dress":
			_edge(b,id,.29,.013,main.darkened(.18))
			for side in [-1,1]:
				_ribbon_field(b,id,side*.59,side*1.57,.24,-.15,.082,trim)
				_ribbon_field(b,id,side*1.57,side*2.84,-.15,.22,.082,trim)
				_cutout(b,id,side*1.90,.62,_shape("heart",22),.163,.115,trim,main.darkened(.20),.023)
				_button(b,id,side*.63,.20,.037,GOLD)
			for k in 14:
				var a:=TAU*k/14
				_cutout(b,id,a,.91,_shape("petal",12),.089,.039,trim,trim.lerp(main,.26),.002)
		"moonbeam_bed_jacket":
			for side in [-1,1]:
				var sign_:float=side
				# Folded shawl lapels wrap round each shoulder, then curve back.
				_ribbon_field(b,id,sign_*.08,sign_*1.38,.52,-.035,.097,trim)
				_ribbon_field(b,id,sign_*1.38,sign_*2.73,-.035,.11,.097,trim)
				_stitches_partial(b,id,sign_,trim)
				_cutout(b,id,sign_*1.64,.69,_shape("star",30),.126,.14,trim,main.darkened(.15),.021)
			for k in range(3):_button(b,id,.11,.30+k*.21,.043,trim)
			# A crescent above the tail, embroidered over the quilted back.
			var moon:=PackedVector3Array()
			for i in 19:
				var s:=i/18.0
				moon.append(_on(id,PI-.08+.24*sin(PI*s),.22+.57*s,.014))
			_tube(b,moon,.016,trim)
			_stitches(b,id,.91,trim,32,.034)
		"tulip_tea_frock":
			_edge(b,id,.27,.014,trim.lerp(ROSE,.34))
			# Eight curved, overlaid tulip petals, with a running stitch down
			# each vein. Outline follows the outer shell rather than a flat XY.
			for k in 8:
				var a:=TAU*(k+.5)/8
				_cutout(b,id,a,.63,_shape("petal",24),.307,.27,main.lerp(trim,.12 if k%2 else .33),trim,.024)
				_line(b,id,a,.63,a,.82,.0055,trim.lerp(main,.43),5)
			for k in range(6):
				var a:=TAU*k/6+.22
				_cutout(b,id,a,.14,_shape("flower",25),.088,.072,trim,ROSE.lerp(trim,.6),.008)
				_button(b,id,a,.14,.019,GOLD)
		"almond_bakery_pinafore":
			_bakery(b,id,main,trim)
		"ribbon_ballet_tutu":
			_tutu(b,id,main,trim)
		"rain_garden_coat":
			_raincoat(b,id,main,trim)
		"sailor_day_dress":
			_sailor(b,id,main,trim)
		"cloud_sleep_set":
			_pajamas(b,id,main,trim)
		"photo_booth_gown":
			_snapshots(b,id,main,trim)
	return true

static func _stitches_partial(b,id:String,sg:float,trim:Color)->void:
	# Darning lines down the blanket-coat side, with honest interrupted ends.
	for k in 5:
		var a:=sg*(1.77+.16*k)
		_line(b,id,a,.16,a+sg*.195,.49,.0044,trim.lerp(Color("#B39BC6"),.54),5)

static func _bakery(b,id:String,main:Color,trim:Color)->void:
	# Widening pinny front, smooth cream base, crossed bias tape at shoulders.
	var start:int=b.v.size()
	for j in range(9):
		for i in range(25):
			var s:float=i/24.0;var f:float=j/8.0
			var a:float=(s*2-1)*(.56+.51*f)
			var t:float=lerpf(-.51+.10*cos(TAU*s),.16,f)
			_face(b,_on(id,a,t,.012),_normal(id,a,t),trim.lerp(main,.09+.045*cos(s*TAU*6)))
	for j in range(8):
		for i in range(24):
			var k:=start+j*25+i;b.ix.append_array(PackedInt32Array([k,k+1,k+25,k+1,k+26,k+25]))
	var neckline:=PackedVector3Array()
	for i in 25:neckline.append(b.v[start+i])
	_tube(b,neckline,.0084,main.lightened(.16))
	for side in [-1,1]:
		_ribbon_field(b,id,side*.60,side*1.6,-.42,-.57,.07,trim)
		_ribbon_field(b,id,side*1.6,side*2.7,-.57,.15,.072,trim)
		# Deep, padded catch-all apron pocket, blanket stitch and a little biscuit.
		_cutout(b,id,side*1.65,.61,_shape("oval",26),.24,.22,trim,main.darkened(.13),.037)
		_line(b,id,side*1.84,.46,side*1.46,.46,.0074,main,10)
		_cutout(b,id,side*1.65,.59,_shape("heart",20),.086,.104,main.darkened(.14),trim,.045)
		for k in 3:
			var ang:float=side*1.65+.043*cos(TAU*k/3)
			_button(b,id,ang,.58+.035*sin(TAU*k/3),.009,trim)
	_stitches(b,id,.88,trim,26,.045)

# Real layered ruffle panels, not another printed shell. Circumferential
# bands drape between different radii. Tutu overskirt flares in side/back
# quadrants while the lifted front and tail notch remain clear.
static func _tutu(b,id:String,main:Color,trim:Color)->void:
	for tier in range(2):
		var t0:=.27+.32*tier;var t1:=t0+.29
		var rim:=PackedVector3Array();var inner:=PackedVector3Array()
		var start:int=b.v.size();var count:=72
		for j in range(4):
			var q:=j/3.0
			for i in count:
				var a:=TAU*i/count;var t:=lerpf(t0,t1,q)
				var extra:=.014+.038*q*pow(absf(sin(a)),3.0)*(1.0-_tail(a))
				var n:=_normal(id,a,t)
				var pt:=_pt(id,a,t)+n*extra
				pt.y+=.016*cos(14*a)*q
				pt.z=clampf(pt.z,-.98,.633)
				_face(b,pt,n,trim.lerp(main,.49 if tier==0 else .25))
				if j==0:inner.append(pt)
				if j==3:rim.append(pt)
		for j in 3:
			for i in count:
				var k:=start+j*count+i;var l:=start+j*count+(i+1)%count
				b.ix.append_array(PackedInt32Array([k,k+count,l,l,k+count,l+count]))
		_tube(b,rim,.008,trim,true,5)
	_edge(b,id,.20,.016,main.darkened(.17))
	for side in [-1,1]:
		_cutout(b,id,side*1.58,.20,_shape("heart",22),.144,.088,trim,main,.019)
		_line(b,id,side*1.63,.25,side*1.94,.40,.006,trim,7)

static func _raincoat(b,id:String,main:Color,trim:Color)->void:
	# Double-breasted coat piping, waist seam, raised drop-shaped side pockets.
	_edge(b,id,.43,.012,main.darkened(.18))
	for side in [-1,1]:
		_ribbon_field(b,id,side*.09,side*1.30,.36,-.04,.15,trim.lerp(main,.32))
		_ribbon_field(b,id,side*1.30,side*2.55,-.04,.14,.13,trim.lerp(main,.32))
		_line(b,id,side*1.25,.32,side*1.25,.62,.009,main.darkened(.16),9)
		for k in 3:_button(b,id,side*.42,.30+k*.21,.035,trim)
		_cutout(b,id,side*1.63,.69,_shape("petal",24),.17,.175,trim,main.darkened(.12),.026)
		for k in range(2):
			_cutout(b,id,side*(1.92+.13*k),.43+.12*k,_shape("petal",12),.050,.061,trim.lerp(main,.4),main.darkened(.1),.012)
	# Back vent with the seam lifted over the tail.
	for side in [-1,1]:_line(b,id,PI+side*.54,.49,PI+side*.53,.98,.011,trim,8)

static func _sailor(b,id:String,main:Color,trim:Color)->void:
	# Square sailor yoke across the back. The overlay has a definite shoulder
	# silhouette, two rows of contrast braid and a rounded embroidered edge.
	var start:int=b.v.size();var count:=31
	var edge:=PackedVector3Array();var inset:=PackedVector3Array()
	for j in range(6):
		for i in count:
			var a:=lerpf(1.09,TAU-1.09,i/float(count-1));var v:=j/5.0
			var end:=.49+.07*pow(absf(cos(a)),.4)
			var t:=lerpf(-.03,end,v)
			var n:=_normal(id,a,t)
			var pt:=_on(id,a,t,.017+v*.014)
			_face(b,pt,n,trim.lerp(main,.04 if j<4 else .10))
			if j==5:edge.append(pt)
			if j==4:inset.append(pt+n*.004)
	for j in range(5):
		for i in count-1:
			var k:=start+j*count+i
			b.ix.append_array(PackedInt32Array([k,k+1,k+count,k+1,k+count+1,k+count]))
	_tube(b,edge,.013,main,false,6);_tube(b,inset,.006,main,false,5)
	for side in [-1,1]:
		_line(b,id,side*.59,.19,side*1.08,.02,.013,trim,10)
		_cutout(b,id,side*1.50,.62,_shape("star",25),.10,.114,trim,main.darkened(.21),.025)
	_edge(b,id,.70,.009,trim)

static func _pajamas(b,id:String,main:Color,trim:Color)->void:
	# Soft ribbed edge, broad pajama blouse with rounded cloud pockets and
	# little stitched moons. Short lap panels retain their separate paw shape.
	_edge(b,id,.80,.013,main.lerp(trim,.27))
	_stitches(b,id,.91,trim,36,.038)
	for side in [-1,1]:
		_ribbon_field(b,id,side*.08,side*.99,.5,-.04,.090,trim)
		for k in 3:
			_cutout(b,id,side*(1.50+.12*k),.67-.035*cos(k*PI/2),_shape("oval",14),.08,.086,trim,trim.lerp(main,.40),.017)
		_cutout(b,id,side*1.72,.36,_shape("star",20),.073,.090,trim,main.darkened(.14),.009)
		var cres:=PackedVector3Array()
		for k in 13:
			var a:=TAU*k/15+PI*.46
			cres.append(_on(id,side*1.79+cos(a)*.065,.44+sin(a)*.090,.014))
		_tube(b,cres,.012,trim,false,5)
	for k in 3:_button(b,id,.13,.23+k*.24,.028,trim)

# Two padded souvenir-photo pockets follow the flanks of the seated original.
# They remain visible beside the paws and berry, without changing the base mesh.
static func _snapshots(b,id:String,main:Color,trim:Color)->void:
	var square:=PackedVector2Array([Vector2(-1,-.94),Vector2(-.93,-1),Vector2(.93,-1),Vector2(1,-.94),Vector2(1,.94),Vector2(.93,1),Vector2(-.93,1),Vector2(-1,.94)])
	var mint:=Color("#8ECFC4")
	for side in [-1.,1.]:
		var a:float=side*1.53
		_ribbon_field(b,id,side*.53,side*1.48,.21,-.10,.055,mint)
		_ribbon_field(b,id,side*1.48,side*2.72,-.10,.19,.055,mint)
		_button(b,id,side*.58,.20,.032,GOLD)
		_cutout(b,id,a,.48,square,.19,.24,trim,main.darkened(.28),.015)
		_cutout(b,id,a,.44,square,.145,.153,Color("#A9D7E5"),mint,.038)
		_cutout(b,id,a,.47,_shape("heart",20),.07,.071,main,main.darkened(.16),.063)
		_line(b,id,a-.07,.645,a+.07,.645,.004,main.darkened(.32),5)
	_edge(b,id,.22,.011,mint)
	_stitches(b,id,.94,trim,32,.033)
