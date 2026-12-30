export async function makeMelody(T, GLTFExporter) {
  const show=new T.Group();show.name='Melody_Mariland_Bakery';const root=new T.Group();root.name='My_Melody';show.add(root);root.userData={artist:'Chat BBT',description:'Hand-authored personal fan art of the Sanrio character; no official affiliation.'};
  const group=(parent,name,p=[0,0,0])=>{const g=new T.Group();g.name=name;g.position.set(...p);parent.add(g);return g;};
  const makeTex=(normal=false)=>{
    const c=document.createElement('canvas');c.width=c.height=512;let ctx=c.getContext('2d'),im=ctx.createImageData(512,512);
    let rnd=773;const r=()=>((rnd=(rnd*1664525+1013904223)>>>0)/4294967296);
    const height=(x,y)=> .48*Math.sin(x*Math.PI/5)*Math.cos(y*Math.PI/5)+.20*Math.sin((x+y)*Math.PI/3)+.11*Math.sin((x-y)*Math.PI/2)+.06*Math.cos(x*2.4+y*.4);
    for(let y=0;y<512;y++)for(let x=0;x<512;x++){
      let i=(y*512+x)*4, noise=r()-.5;
      if(normal){const dx=height(x+1,y)-height(x-1,y),dy=height(x,y+1)-height(x,y-1);im.data[i]=128+46*dx+noise*8;im.data[i+1]=128+46*dy+noise*8;im.data[i+2]=254;}
      else {let v=241+13*height(x,y)+noise*12;im.data[i]=im.data[i+1]=im.data[i+2]=v;}
      im.data[i+3]=255;
    }
    ctx.putImageData(im,0,0);const tex=new T.CanvasTexture(c);tex.name=normal?'Woven microfiber normal':'Woven microfiber albedo';tex.wrapS=tex.wrapT=T.RepeatWrapping;tex.repeat.set(2,2);tex.colorSpace=normal?T.NoColorSpace:T.SRGBColorSpace;tex.anisotropy=4;return tex;
  };
  const albedo=makeTex(),norm=makeTex(true);
  const cloth=(name,color,scale=.24)=>new T.MeshPhysicalMaterial({name,color,roughness:.87,map:albedo,normalMap:norm,normalScale:new T.Vector2(scale,scale),sheen:.40,sheenColor:new T.Color(0xffdce2),sheenRoughness:.90});
  const pink=cloth('Strawberry pink brushed fleece',0xff6baa,.44), white=cloth('Ivory plush',0xfff6eb,.30), thread=cloth('Rosy embroidery thread',0xd04d85,.05), paleThread=cloth('Cream embroidery thread',0xfdf0dd,.05),
  petal=cloth('Buttercream felt petals',0xfff5dc,.13), bowmat=new T.MeshPhysicalMaterial({name:'Butter yellow satin ribbon',color:0xffcf55,roughness:.52,clearcoat:.22,clearcoatRoughness:.6,sheen:1,sheenColor:new T.Color(0xfff0a7)}),
  nose=new T.MeshStandardMaterial({name:'Golden yellow embroidered nose',color:0xffcc53,roughness:.55,normalMap:norm,normalScale:new T.Vector2(.12,.12)}),
  eye=new T.MeshPhysicalMaterial({name:'Dark cocoa button eyes',color:0x281a23,roughness:.29,clearcoat:.35,clearcoatRoughness:.3}),
  blush=new T.MeshStandardMaterial({name:'Pale rose appliqué',color:0xf48ca8,roughness:.87,map:albedo}), button=new T.MeshStandardMaterial({name:'Golden flower core',color:0xffc56b,roughness:.83,map:albedo});
  const spher=(parent,name,p,s,mat,seg=40,rings=28,rot=[0,0,0])=>{const m=new T.Mesh(new T.SphereGeometry(1,seg,rings),mat);m.name=name;m.position.set(...p);m.scale.set(...s);m.rotation.set(...rot);parent.add(m);return m;};
  const pir=(parent,name,geometry,material)=>{const m=new T.Mesh(geometry,material);m.name=name;parent.add(m);return m;};
  const curve=(pts)=>new T.CatmullRomCurve3(pts.map(p=>new T.Vector3(...p)),false,'centripetal');
  const tube=(parent,name,pts,r,mat,closed=false)=>{let c=curve(pts);c.closed=closed;return pir(parent,name,new T.TubeGeometry(c,Math.max(24,pts.length*3),r,7,closed),mat);};
  const merge=(parent,name,geoms,mat)=>{const a=[],n=[],u=[],idx=[];let base=0;for(const g of geoms){for(let x of g.attributes.position.array)a.push(x);for(let x of g.attributes.normal.array)n.push(x);for(let x of g.attributes.uv.array)u.push(x);for(let x of g.index.array)idx.push(x+base);base+=g.attributes.position.count;g.dispose();}
    const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(a,3));g.setAttribute('normal',new T.Float32BufferAttribute(n,3));g.setAttribute('uv',new T.Float32BufferAttribute(u,2));g.setIndex(idx);return pir(parent,name,g,mat);};
  const stitch=(parent,name,pts,material,r=.008)=>{
    const arr=[];for(let i=0;i<pts.length;i+=2){const a=new T.Vector3(...pts[i]),b=new T.Vector3(...pts[(i+1)%pts.length]),d=b.clone().sub(a),g=new T.CapsuleGeometry(r,Math.max(.001,d.length()-.014),2,6);
    g.applyQuaternion(new T.Quaternion().setFromUnitVectors(new T.Vector3(0,1,0),d.normalize()));g.translate(...a.lerp(b,.5).toArray());arr.push(g);}return merge(parent,name,arr,material);
  };
  const body=group(root,'Body',[0,.54,0]);
  spher(body,'Cuddly sitting torso',[0,-.04,0],[.72,.57,.53],white,48,36);
  spher(body,'Cotton tail',[0,-.18,-.51],[.27,.24,.26],white,32,20);
  const arms=[],feet=[],pawGroups=[];
  const pad=new T.MeshStandardMaterial({name:'Rose velveteen paw cushions',color:0xf492b2,roughness:.87,map:albedo,normalMap:norm,normalScale:new T.Vector2(.12,.12)});
  const capsuleBetween=(parent,name,a,b,r,mat)=>{
     const mid=new T.Vector3(...a).add(new T.Vector3(...b)).multiplyScalar(.5),d=new T.Vector3(...b).sub(new T.Vector3(...a));
     const m=spher(parent,name,mid.toArray(),[r,d.length()*.5+r*.75,r*.9],mat,36,28);m.quaternion.setFromUnitVectors(new T.Vector3(0,1,0),d.normalize()); return m;
  };
  for(const side of [-1,1]){
    const a=group(body,side<0?'Arm_L':'Arm_R',[side*.49,.23,.04]);arms.push(a);
    capsuleBetween(a,side<0?'Left cuddling arm':'Right cuddling arm',[side*.04,.03,0],[side*.015,-.025,.46],.205,white);
    spher(a,side<0?'Left mitten embracing berry':'Right mitten embracing berry',[-side*.085,-.018,.635],[.225,.245,.22],white,44,30,[.1,side*.2,side*.10]);
    const leg=group(body,side<0?'Foot_L':'Foot_R',[side*.49,-.19,.37]);feet.push(leg);
    const f=spher(leg,side<0?'Left seated foot':'Right seated foot',[0,0,0],[.38,.40,.33],white,48,34,[.08,side*.1,-side*.12]);
    const fg=group(leg,side<0?'Left pink paw embroidery':'Right pink paw embroidery',[0,0,.015]);fg.rotation.z=-side*.10;pawGroups.push(fg);
    spher(fg,'Paw pad '+side,[0,-.085,.295],[.206,.145,.034],pad,36,24,[0,0,.03]);
    const pStitch=[];for(let j=0;j<40;j++){let a=j*2*Math.PI/40;pStitch.push([.189*Math.cos(a),-.085+.128*Math.sin(a),.309]);}stitch(fg,'Pink paw pad embroidered rim '+side,pStitch,thread,.0045);
    for(let i=0;i<3;i++){let x=(i-1)*.136,y=.071+(i===1?.035:0),z=.326*Math.sqrt(1-(x/.38)**2-(y/.40)**2);
      spher(fg,'Toe bean '+side+' '+i,[x,y,z],[.064,.079,.024],pad,24,14,[0,0,(i-1)*-.13]);}
  }
  const head=group(root,'Head',[0,1.60,.025]);
  const rx=1.36,ry=.96,rz=.82;
  spher(head,'Pink fitted hood',[0,0,0],[rx,ry,rz],pink,72,52);
  // A face insert that follows the hood curvature, not a bulging ball stuck on top.
  const faceAt=(r,a,off=.018)=>{let x=1.07*r*Math.cos(a), y=-.145+.72*r*Math.sin(a);let z=rz*Math.sqrt(Math.max(0,1-(x/rx)**2-(y/ry)**2))+off;return [x,y,z];};
  const faceGeo=()=>{const pos=[...faceAt(0,0)],uv=[.5,.5],indices=[];const n=72,m=24;
    for(let j=1;j<=m;j++)for(let k=0;k<n;k++){let a=k*2*Math.PI/n,r=j/m;pos.push(...faceAt(r,a));uv.push(.5+.5*r*Math.cos(a),.5+.5*r*Math.sin(a));}
    for(let k=0;k<n;k++) indices.push(0,1+k,1+(k+1)%n);
    for(let j=1;j<m;j++)for(let k=0;k<n;k++){let a=1+(j-1)*n+k,b=1+(j-1)*n+(k+1)%n,c=1+j*n+k,d=1+j*n+(k+1)%n;indices.push(a,c,d,a,d,b);}
    // The outer ring is folded below the hood surface, making a closed face insert.
    const frontLast=1+(m-1)*n, rear=pos.length/3;for(let k=0;k<n;k++){const a=k*2*Math.PI/n;pos.push(...faceAt(1,a,-.04));uv.push(.5+.5*Math.cos(a),.5+.5*Math.sin(a));}
    let back=pos.length/3;pos.push(0,-.145,.38);uv.push(.5,.5);
    for(let k=0;k<n;k++){let l=(k+1)%n;indices.push(frontLast+k,rear+k,rear+l,frontLast+k,rear+l,frontLast+l,rear+k,back,rear+l);}
    const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(pos,3));g.setAttribute('uv',new T.Float32BufferAttribute(uv,2));g.setIndex(indices);g.computeVertexNormals();return g;};
  pir(head,'Ivory face inset',faceGeo(),white);
  const border=[];for(let i=0;i<72;i++)border.push(faceAt(1.008,i*Math.PI/36,.025));
  tube(head,'Raised hood piping',border,.026,pink,true);
  const qs=[];for(let i=0;i<128;i++)qs.push(faceAt(1.035,i*Math.PI/64,.027));stitch(head,'Fine blanket stitch around face',qs,thread,.007);
  const q2=[];for(let i=0;i<112;i++)q2.push(faceAt(1.059,2*Math.PI*i/112,.021));stitch(head,'Contrast topstitch along hood edge',q2,paleThread,.0046);
  // Centre back decorative seam carefully tracks the cloth surface.
  const backpts=[];for(let i=0;i<=60;i++){let a=-1.27+2.54*i/60;backpts.push([0,ry*Math.sin(a),-rz*Math.cos(a)-.01]);}
  stitch(head,'Back hood hand stitching',backpts,thread,.007);
  const faceZ=(x,y)=>rz*Math.sqrt(Math.max(0,1-(x/rx)**2-(y/ry)**2))+.025;
  const eyes=[];
  for(const side of [-1,1]){
    const x=side*.47,y=-.16, z=faceZ(x,y);
    const e=group(head,side<0?'Eye_L':'Eye_R',[x,y,z-.007]); eyes.push(e);e.rotation.y=side*.23;
    spher(e,side<0?'Left eye button':'Right eye button',[0,0,0],[.090,.143,.037],eye,36,26);
    const glint=new T.MeshStandardMaterial({name:'Soft satin eye glint',color:0x8e727c,roughness:.28});
    spher(e,'Eye glint '+side,[-.028,.064,.031],[.020,.025,.008],glint,18,12,[0,0,-.3]);
    const bx=side*.735, by=-.355;const b=spher(head,side<0?'Blush_L':'Blush_R',[bx,by,faceZ(bx,by)+.001],[.158,.09,.013],blush,36,24);b.rotation.y=side*.38;b.rotation.z=side*.12;
    for(let j=-1;j<=1;j++){let cx=bx+j*.057,y0=by-.031,y1=by+.028; tube(head,'Blush embroidered dash '+side+' '+j,[[cx-.008,y0,faceZ(cx-.008,y0)+.021],[cx+.002,by,faceZ(cx+.002,by)+.027],[cx+.013,y1,faceZ(cx+.013,y1)+.021]],.008,thread);}
  }
  spher(head,'Honey yellow oval nose',[0,-.30,faceZ(0,-.30)-.004],[.117,.068,.045],nose,32,24);
  const smCenter=[0,-.441,faceZ(0,-.441)+.024],mouth=group(head,'Embroidered_Smile',smCenter);
  let smile=[];for(let i=0;i<=20;i++){let x=-.126+.252*i/20,y=-.441+.061*(x/.126)**2;smile.push([x,y-smCenter[1],faceZ(x,y)+.024-smCenter[2]]);}
  tube(mouth,'Little U-shaped embroidered smile',smile,.015,eye);spher(mouth,'Smile end L',smile[0],[.015,.015,.015],eye,14,10);spher(mouth,'Smile end R',smile.at(-1),[.015,.015,.015],eye,14,10);
  // Smooth tapered sweep with manually placed control points; asymmetric iconic silhouette.
  const earMesh=(parent,name,points,rs,ds)=>{
    const c=curve(points),n=44,seg=56,frames=c.computeFrenetFrames(seg,false),p=[],uv=[],idx=[];
    for(let j=0;j<=seg;j++){let t=j/seg,center=c.getPointAt(t),x=t*(rs.length-1),lo=Math.min(rs.length-2,Math.floor(x)),f=x-lo;
      let swelling=.94+.11*Math.sin(Math.PI*Math.min(t/.78,1)); let rounding=t>.74?Math.sqrt(Math.max(.0002,1-((t-.74)/.26)**2)):1; let w=(rs[1]*swelling-(rs[1]-rs[0])*Math.max(0,1-t/.22)**2)*rounding,d=(ds[1]*swelling-(ds[1]-ds[0])*Math.max(0,1-t/.22)**2)*rounding;
      let along=frames.tangents[j],front=new T.Vector3(0,0,1).addScaledVector(along,-along.z).normalize(),side=new T.Vector3().crossVectors(along,front).normalize();
      for(let k=0;k<=n;k++){let a=2*Math.PI*k/n,v=center.clone().addScaledVector(side,w*Math.cos(a)).addScaledVector(front,d*Math.sin(a));p.push(...v.toArray());uv.push(k/n,t);}
    }
    for(let j=0;j<seg;j++)for(let k=0;k<n;k++){let a=j*(n+1)+k,b=a+1,c=a+n+1,d=c+1;idx.push(a,b,c,b,d,c);}
    // Cap rings with real triangles.
    let bottom=p.length/3;p.push(...c.getPointAt(0).toArray());uv.push(.5,0);
    let top=p.length/3;p.push(...c.getPointAt(1).toArray());uv.push(.5,1);
    for(let k=0;k<n;k++){idx.push(bottom,k+1,k);let a=seg*(n+1)+k;idx.push(top,a,a+1);}
    const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.setAttribute('uv',new T.Float32BufferAttribute(uv,2));g.setIndex(idx);g.computeVertexNormals();
    // Verify winding outward from middle profile; reverse if necessary.
    const q=(Math.floor(seg/2)*(n+1))*3, cp=c.getPointAt(.5);if((p[q]-cp.x)*g.attributes.normal.array[q]+(p[q+1]-cp.y)*g.attributes.normal.array[q+1]+(p[q+2]-cp.z)*g.attributes.normal.array[q+2]<0){let i=g.index.array;for(let k=0;k<i.length;k+=3){let v=i[k+1];i[k+1]=i[k+2];i[k+2]=v;}g.computeVertexNormals();}
    const m=pir(parent,name,g,pink);const seam=[];for(let j=5;j<seg-4;j++){let k=33,a=(j*(n+1)+k)*3;seam.push([p[a],p[a+1],p[a+2]-.006]);}stitch(parent,name+' rear seam',seam,thread,.0055);return m;
  };
  const left=group(head,'Ear_L',[-.64,.68,.005]),right=group(head,'Ear_R',[.77,.62,.015]);
  // One tall pill-shaped ear and one fully flopped rounded ear, matching the reference silhouette.
  earMesh(left,'Tall soft plush ear',[[0,0,0],[-.075,.41,.015],[-.13,.83,.025],[-.17,1.16,.005],[-.18,1.38,-.005]],[.26,.34,.33,.23,.008],[.22,.25,.25,.15,.008]);
  const floppy=spher(right,'Downturned floppy ear',[.39,-.06,.015],[.39,.72,.28],pink,56,40,[0,-.08,-1.99]);
  const earBack=[];for(let i=0;i<54;i++){let t=-1.22+2.44*i/53;let v=new T.Vector3(0,.69*Math.sin(t),-.28*Math.cos(t)-.008);v.applyEuler(floppy.rotation).add(floppy.position);earBack.push(v.toArray());}
  stitch(right,'Floppy ear back hand stitch',earBack,thread,.006);
  // Soft oversized lemon bow, folded textile rather than a flat icon.
  const bow=group(head,'Buttercup_Bow',[-.86,.61,.53]);bow.rotation.set(-.08,-.23,.32);
  for(const side of [-1,1]){
    const lobe=spher(bow,side<0?'Bow left puff':'Bow right puff',[side*.27,.008,0],[.33,.24,.14],bowmat,48,36,[.04,side*.10,side*.26]);
    let arr=lobe.geometry.attributes.position;for(let k=0;k<arr.count;k++){let x=arr.getX(k),y=arr.getY(k),z=arr.getZ(k);let tuck=1-.25*Math.exp(-(((x*side+.82)/.43)**2));arr.setXYZ(k,x,y*tuck,z*(.94+.06*Math.cos(y*3)));}lobe.geometry.computeVertexNormals();
    const ribbonThread=new T.MeshStandardMaterial({name:'Golden bow seam',color:0xe6a734,roughness:.8});
    tube(bow,side<0?'Left bow gather':'Right bow gather',[[side*.09,.014,.12],[side*.21,.036,.141],[side*.32,.055,.111]],.009,ribbonThread);
  }
  spher(bow,'Wrapped yellow bow knot',[0,0,.09],[.143,.154,.109],bowmat,44,32);
  const bowThread=new T.MeshStandardMaterial({name:'Honey-gold ribbon topstitch',color:0xe4aa43,roughness:.85});
  for(const side of [-1,1]){
    const lobe=bow.getObjectByName(side<0?'Bow left puff':'Bow right puff');let pts=[];for(let j=0;j<42;j++){let a=j*2*Math.PI/42,x=.86*Math.cos(a),y=.86*Math.sin(a),z=Math.sqrt(1-.86**2),tuck=1-.25*Math.exp(-(((x*side+.82)/.43)**2));const v=new T.Vector3(x,y*tuck,z*(.94+.06*Math.cos(y*3)));v.multiply(lobe.scale).applyQuaternion(lobe.quaternion).add(lobe.position);v.z+=.006;pts.push(v.toArray());}
    stitch(bow,'Fine bow topstitch '+side,pts,bowThread,.004);
    spher(bow,'Folded ribbon tail '+side,[side*.13,-.19,-.015],[.093,.21,.045],bowmat,28,20,[0,.05,side*.43]);
  }
  const charm=group(bow,'Strawberry Blossom Charm',[0,-.032,.18]);
  for(let j=0;j<5;j++){let a=j*2*Math.PI/5;spher(charm,'Ribbon charm blossom petal '+j,[.042*Math.cos(a),.042*Math.sin(a),.02],[.038,.024,.016],petal,18,12,[0,0,a]);}
  spher(charm,'Ribbon charm pearl',[0,0,.037],[.028,.028,.022],button,18,12);
  const patch=group(head,'Grandmas_Handmade_Label',[.53,-.06,-.771]);patch.rotation.y=Math.PI-.245;
  const patchMat=cloth('Ivory rear felt badge',0xffeec6,.13), patchPink=cloth('Strawberry felt embroidery',0xec5e7e,.14);
  spher(patch,'Hand-sewn oval patch',[0,0,0],[.20,.145,.026],patchMat,32,20);
  let patchBorder=[];for(let j=0;j<52;j++){let a=j*2*Math.PI/52;patchBorder.push([.177*Math.cos(a),.124*Math.sin(a),.021]);}stitch(patch,'Badge blanket stitch',patchBorder,thread,.0045);
  spher(patch,'Mini strawberry appliqué',[0,-.008,.026],[.069,.079,.014],patchPink,20,14);
  const patchLeaf=new T.MeshStandardMaterial({name:'Felt sage-green patch leaves',color:0x8bb36b,roughness:.91});
  for(let i=-1;i<=1;i++)spher(patch,'Applique leaf '+i,[i*.029,.063,.031],[.021,.037,.011],patchLeaf,16,10,[0,0,-i*.8]);
  for(let i=0;i<3;i++)spher(patch,'Applique seed '+i,[(i-1)*.032,-.016-(i===1?.025:0),.039],[.005,.009,.003],paleThread,10,8);
  // Soft pink hood neck tabs, peeking out at both sides under the chin.
  const neck=group(body,'Hood_ties',[0,.38,.05]);
  spher(neck,'Left pink hood tab',[-.58,.02,.05],[.25,.13,.15],pink,32,24,[0,0,.29]);
  spher(neck,'Right pink hood tab',[.58,.02,.05],[.25,.13,.15],pink,32,24,[0,0,-.29]);
  // Strawberry: tapered, smooth lathe with tiny individual golden achenes, leaf calyx and veins.
  const berry=group(body,'Strawberry',[0,-.025,.78]);
  const berryMat=new T.MeshPhysicalMaterial({name:'Strawberry red satin vinyl',color:0xed3150,roughness:.56,clearcoat:.14,clearcoatRoughness:.55});
  const seedMat=new T.MeshStandardMaterial({name:'Golden strawberry seeds',color:0xf8c768,roughness:.58});
  const leafMat=new T.MeshStandardMaterial({name:'Spring green calyx',color:0x8bc85c,roughness:.74});
  const veinMat=new T.MeshStandardMaterial({name:'Leaf veins',color:0x609448,roughness:.91});
  const profile=[[0,-.47],[.07,-.455],[.15,-.40],[.26,-.29],[.35,-.15],[.40,.005],[.405,.15],[.37,.28],[.29,.36],[.17,.39],[0,.38]];
  const spline=new T.SplineCurve(profile.map(p=>new T.Vector2(...p)));
  const lathe=new T.LatheGeometry(spline.getPoints(48),64);
  const colors=[];for(let i=0;i<lathe.attributes.position.count;i++){const yy=lathe.attributes.position.getY(i);const f=T.MathUtils.smoothstep(yy,-.46,.39);let c=new T.Color(0xb81c47).lerp(new T.Color(0xff526b),f);colors.push(...c.toArray());}lathe.setAttribute('color',new T.Float32BufferAttribute(colors,3));berryMat.vertexColors=true;berryMat.color.setHex(0xffffff);
  pir(berry,'Hand sculpted strawberry',lathe,berryMat);
  const seeded=[],seedSites=[],leafGroups=[];
  for(let row=0;row<8;row++){
    const t=.12+row*.105,pp=spline.getPoint(t),r=pp.x,y=pp.y;
    const count=Math.max(5,Math.round(13*r/.40));
    for(let n=0;n<count;n++){
      const a=2*Math.PI*(n+(row%2)*.5)/count,x=r*Math.sin(a),z=r*Math.cos(a);
      const before=spline.getPoint(Math.max(0,t-.001)),after=spline.getPoint(Math.min(1,t+.001));const dr=after.x-before.x,dy=after.y-before.y;
      const normal=new T.Vector3(dy*Math.sin(a),-dr,dy*Math.cos(a)).normalize();seedSites.push({p:new T.Vector3(x,y,z),n:normal.clone()});
      const g=new T.SphereGeometry(1,10,6);g.scale(.018,.031,.013);g.applyQuaternion(new T.Quaternion().setFromUnitVectors(new T.Vector3(0,0,1),normal));g.translate(x-normal.x*.004,y-normal.y*.004,z-normal.z*.004);seeded.push(g);
    }
  }
  merge(berry,'Individually placed golden achenes',seeded,seedMat);
  // Shallow seed dimples carved into the red surface and darker berry colour around the pockets.
  const lp=lathe.attributes.position,lc=lathe.attributes.color;
  for(let j=0;j<lp.count;j++){let v=new T.Vector3().fromBufferAttribute(lp,j),nearest=Infinity,site=null;for(let k of seedSites){let d=v.distanceToSquared(k.p);if(d<nearest){nearest=d;site=k;}}
    if(site&&nearest<.0024){let strength=Math.exp(-nearest/.00052);v.addScaledVector(site.n,-.014*strength);lp.setXYZ(j,...v.toArray());lc.setXYZ(j,lc.getX(j)*(1-.19*strength),lc.getY(j)*(1-.13*strength),lc.getZ(j)*(1-.13*strength));}}
  lathe.computeVertexNormals();
  // Leaves have tapered tips, domed surfaces and dark vein accents.
  for(let i=0;i<6;i++){
    let a=i*Math.PI/3; const leaf=group(berry,'Calyx leaf '+i,[0,.438,0]);leaf.rotation.y=a;leafGroups.push(leaf);
    const m=spher(leaf,'Calyx lobe '+i,[0,-.031,.165],[.105,.052,.235],leafMat,32,24,[.32,0,0]);
    let v=m.geometry.attributes.position;for(let k=0;k<v.count;k++){let x=v.getX(k),y=v.getY(k),z=v.getZ(k);v.setXYZ(k,x*(1-.38*Math.max(0,z)),y+.11*Math.sin(Math.PI*(z+1)*.5),z);}m.geometry.computeVertexNormals();
    tube(leaf,'Fine midrib '+i,[[0,.018,.02],[0,-.008,.15],[0,-.055,.29]],.007,veinMat);
  }
  spher(berry,'Strawberry stem',[0,.464,0],[.045,.072,.043],veinMat,24,16,[0,0,-.24]);
  // Presentation diorama built as independently editable meshes, outside the body animation group.
  const deco=group(show,'Dessert_stage',[0,0,0]);
  const cakeMat=new T.MeshStandardMaterial({name:'Strawberry cake base',color:0xc65272,roughness:.83});
  const frosting=new T.MeshPhysicalMaterial({name:'Vanilla buttercream icing',color:0xffe7ae,roughness:.70,clearcoat:.13});
  const gold=new T.MeshStandardMaterial({name:'Honey gold confetti',color:0xffcc5c,roughness:.49,metalness:.08});
  const icingBase=pir(deco,'Raspberry cake round',new T.CylinderGeometry(1.64,1.69,.22,88,1),cakeMat);icingBase.position.y=-.14;
  const top=pir(deco,'Vanilla icing top',new T.CylinderGeometry(1.655,1.66,.073,88),frosting);top.position.y=-.027;
  const edgeGeo=new T.BufferGeometry();let ep=[],eu=[],ei=[];let n=120;for(let j=0;j<3;j++)for(let i=0;i<=n;i++){let a=i*Math.PI*2/n,drip=.105+.027*Math.cos(a*10)+.012*Math.sin(a*17);let y=[.006,-.035,-drip][j],r=[1.65,1.685,1.683][j];ep.push(Math.cos(a)*r,y,Math.sin(a)*r);eu.push(i/n,j/2);}
  for(let j=0;j<2;j++)for(let i=0;i<n;i++){let a=j*(n+1)+i,b=a+1,c=a+n+1,d=c+1;ei.push(a,c,b,b,c,d);}
  edgeGeo.setAttribute('position',new T.Float32BufferAttribute(ep,3));edgeGeo.setAttribute('uv',new T.Float32BufferAttribute(eu,2));edgeGeo.setIndex(ei);edgeGeo.computeVertexNormals();let edgeMat=frosting.clone();edgeMat.side=T.DoubleSide;pir(deco,'Sculpted waved frosting edge',edgeGeo,edgeMat);
  const rim=new T.Mesh(new T.TorusGeometry(1.665,.032,12,96),gold);rim.rotation.x=Math.PI/2;rim.position.y=-.231;rim.name='Golden biscuit base piping';deco.add(rim);
  const flowerAt=(parent,name,p,scale)=>{
    const f=group(parent,name,p);f.scale.setScalar(scale);
    for(let i=0;i<5;i++){let a=i*Math.PI*2/5; spher(f,name+' petal '+i,[.111*Math.cos(a),0,.111*Math.sin(a)],[.105,.042,.068],petal,18,12,[0,-a,0]);}
    spher(f,name+' golden centre',[0,.024,0],[.068,.045,.068],button,18,12);return f;
  };
  for(let [i,pos] of [[-1.40,.052,.30],[1.40,.052,.29],[-1.40,.055,-.09],[1.37,.055,-.06],[-1.16,.052,-.62],[1.12,.052,-.67]].entries()) flowerAt(deco,'Buttercream daisy '+i,pos,i<2?1.0:.72);
  const pearls=[];for(let i=0;i<20;i++){let a=i*2*Math.PI/20+.05,r=1.48;const g=new T.SphereGeometry(.045+(i%3)*.006,14,10);g.translate(Math.sin(a)*r,.037,Math.cos(a)*r);pearls.push(g);}merge(deco,'Hand-piped edible pearl sprinkles',pearls,petal);
  // Bakery story details: her favourite almond pound cake and heart cookies, from Sanrio character lore.
  const porcelain=new T.MeshPhysicalMaterial({name:'Hand-glazed ivory ceramic',color:0xffe9e2,roughness:.32,clearcoat:.28});
  const cakeCrumb=new T.MeshStandardMaterial({name:'Toasted almond sponge',color:0xe7b56f,roughness:.92});
  const crust=new T.MeshStandardMaterial({name:'Golden baked crust',color:0xb87439,roughness:.89});
  const almond=new T.MeshStandardMaterial({name:'Toasted almond flakes',color:0xe9c58e,roughness:.83});
  const icingPink=new T.MeshPhysicalMaterial({name:'Whipped rose icing',color:0xf5a2b6,roughness:.69,clearcoat:.10});
  const detail=group(deco,'Mariland_Bakery_Story');
  const snack=group(detail,'Almond pound cake and saucer',[1.10,.045,.62]);snack.rotation.y=-.24;
  const dish=spher(snack,'Tiny ceramic snack plate',[0,.016,0],[.31,.033,.24],porcelain,40,18);
  let plateRim=new T.Mesh(new T.TorusGeometry(.245,.010,6,40),gold);plateRim.rotation.x=-Math.PI/2;plateRim.scale.y=.78;plateRim.position.y=.04;plateRim.name='Gold-rimmed saucer';snack.add(plateRim);
  const sliceShape=new T.Shape();sliceShape.moveTo(-.14,0);sliceShape.lineTo(.14,0);sliceShape.lineTo(.14,.125);sliceShape.quadraticCurveTo(.12,.23,0,.24);sliceShape.quadraticCurveTo(-.12,.23,-.14,.125);sliceShape.closePath();
  const sliceGeo=new T.ExtrudeGeometry(sliceShape,{depth:.12,bevelEnabled:true,bevelThickness:.018,bevelSize:.012,bevelSegments:3,steps:1,curveSegments:12});sliceGeo.translate(0,.065,-.06);
  const cakeSlice=pir(snack,'Miniature almond pound cake slice',sliceGeo,cakeCrumb);cakeSlice.rotation.y=.12;
  tube(snack,'Golden baked crust edge',[[-.15,.097,.079],[-.15,.195,.078],[-.09,.29,.078],[0,.315,.079],[.09,.29,.078],[.15,.195,.078],[.15,.097,.079]],.014,crust);
  const dots=[];for(let j=0;j<22;j++){let x=.10*Math.sin(j*2.39996),y=.095+.155*((j*.61803)%1);if(y>.225&&Math.abs(x)>.065)continue;let g=new T.SphereGeometry(.004+(j%3)*.001,8,6);g.scale(1,1.1,.5);g.translate(x,y,.081);dots.push(g);}merge(snack,'Handmade sponge crumb pores',dots,crust);
  for(let j=0;j<5;j++){let x=(j-2)*.044;spher(snack,'Toasted almond sliver '+j,[x,.298+.011*Math.cos(j),.004],[.043,.014,.018],almond,18,10,[0,.25+j*.30,.1]);}
  tube(snack,'Pink glaze ribbon on cake',[[ -.10,.260,.090],[-.060,.278,.095],[-.025,.248,.095],[.025,.281,.091],[.065,.249,.09],[.10,.26,.084]],.009,icingPink);
  const cookiePlate=group(detail,'Heart cookies on saucer',[-1.10,.044,.66]);cookiePlate.rotation.y=.38;
  spher(cookiePlate,'Cookie saucer',[0,.012,0],[.30,.034,.235],porcelain,36,18);
  const cookieShape=new T.Shape();cookieShape.moveTo(0,-.14);cookieShape.bezierCurveTo(-.10,-.05,-.19,.038,-.13,.12);cookieShape.bezierCurveTo(-.09,.19,-.02,.16,0,.105);cookieShape.bezierCurveTo(.02,.16,.09,.19,.13,.12);cookieShape.bezierCurveTo(.19,.038,.10,-.05,0,-.14);
  const cg=new T.ExtrudeGeometry(cookieShape,{depth:.038,bevelEnabled:true,bevelThickness:.010,bevelSize:.012,bevelSegments:3,curveSegments:18});cg.rotateX(-Math.PI/2);
  for(let j=0;j<2;j++){let k=pir(cookiePlate,'Heart shaped shortbread '+j,cg.clone(),cakeCrumb);k.position.set((j-.5)*.12,.045+.037*j,(j-.5)*.045);k.rotation.y=.28*j-.25;}
  const ci=cg.clone();ci.scale(.82,.40,.82);let topCookie=pir(cookiePlate,'Pink frosted heart cookie',ci,icingPink);topCookie.position.set(.06,.112,.02);topCookie.rotation.y=.03;
  const crumbs=[];for(let j=0;j<8;j++){const g=new T.SphereGeometry(.012,10,7);g.scale(1,.65,.85);g.translate(.205*Math.sin(j*2.4),.036,.135*Math.cos(j*2.4));crumbs.push(g);}merge(cookiePlate,'Golden cookie crumbs',crumbs,crust);
  // Tiny embroidery-like icing rosettes across the rear rim, piped in ridged spirals.
  const roses=[];
  for(let j=0;j<10;j++){let a=Math.PI*.65+j*Math.PI*.11,x=1.41*Math.cos(a),z=-Math.abs(1.41*Math.sin(a));let line=[];for(let k=0;k<30;k++){let u=k/29,r=.072*(1-u),aa=6*Math.PI*u;line.push([x+r*Math.cos(aa),.025+.075*u,z+r*Math.sin(aa)]);}roses.push(new T.TubeGeometry(curve(line),46,.020,8,false));}merge(deco,'Hand-piped ridged icing rosettes',roses,icingPink);
  // Leaf and blossom accents beside the existing flowers.
  for(let j=0;j<8;j++){let a=(j*Math.PI/4)+.1;let leaf=spher(deco,'Little marzipan leaf '+j,[1.33*Math.cos(a),.045,1.33*Math.sin(a)],[.095,.020,.042],leafMat,18,12,[0,-a+.4,0]);}
  // Floating hearts and blossoms, styled like the reference, subtly animated.
  const accents=[];const heartShape=new T.Shape();heartShape.moveTo(0,-.24);heartShape.bezierCurveTo(-.14,-.13,-.31,.035,-.23,.20);heartShape.bezierCurveTo(-.15,.35,-.04,.27,0,.19);heartShape.bezierCurveTo(.04,.27,.15,.35,.23,.20);heartShape.bezierCurveTo(.31,.035,.14,-.13,0,-.24);
  const heartMat=new T.MeshPhysicalMaterial({name:'Candy glazed hearts',color:0xff477f,roughness:.44,clearcoat:.24});
  const hgeo=new T.ExtrudeGeometry(heartShape,{depth:.075,bevelEnabled:true,bevelSize:.024,bevelThickness:.024,bevelSegments:4,curveSegments:24,steps:1});hgeo.translate(0,0,-.0375);
  for(let [i,p] of [[-1.68,1.22,.22],[1.54,2.70,.01]].entries()){
    let a=group(show,'Floating_heart_'+i,p);accents.push(a);const m=pir(a,'Glazed heart '+i,hgeo.clone(),heartMat);m.scale.setScalar(i===0?.58:.82);m.rotation.set(.08,.24,i===0?-.28:.28);
  }
  for(let [i,p] of [[-1.39,2.77,.04],[1.61,.99,.09]].entries()){
    let a=group(show,'Floating_daisy_'+i,p);accents.push(a);const f=flowerAt(a,'Floating flower '+i,[0,0,0],.64);f.rotation.x=Math.PI/2;
  }
  for(let [i,p] of [[-.09,3.18,.07],[1.77,2.13,.06],[-1.71,1.97,.07],[1.55,.63,.05]].entries()){
    let a=group(show,'Golden_dot_'+i,p);accents.push(a);spher(a,'Floating golden sugar pearl '+i,[0,0,0],[.065,.065,.065],gold,18,12);
  }
  // Original little orchard butterfly, with independently keyframed wing hinges.
  const butterfly=group(show,'Orchard_Butterfly',[-1.65,2.64,.6]);
  const bfmat=new T.MeshPhysicalMaterial({name:'Butterfly rose sugar-paper wings',color:0xff9bb9,roughness:.58,clearcoat:.15});
  const bfGold=new T.MeshStandardMaterial({name:'Butterfly honey accents',color:0xffda77,roughness:.72});
  const wingShape=new T.Shape();wingShape.moveTo(0,0);wingShape.bezierCurveTo(.08,.21,.31,.30,.31,.10);wingShape.bezierCurveTo(.31,-.01,.20,-.02,.16,-.01);wingShape.bezierCurveTo(.29,-.09,.18,-.25,.07,-.16);wingShape.quadraticCurveTo(.01,-.10,0,0);
  const wingGeo=new T.ExtrudeGeometry(wingShape,{depth:.009,bevelEnabled:true,bevelThickness:.009,bevelSize:.008,bevelSegments:3,curveSegments:18});wingGeo.translate(0,0,-.005);
  const wings=[];
  for(let side of [-1,1]){let w=group(butterfly,side<0?'Butterfly_Wing_L':'Butterfly_Wing_R');wings.push(w);let g=wingGeo.clone();if(side<0){g.scale(-1,1,1);if(g.index){const a=g.index.array;for(let i=0;i<a.length;i+=3){let b=a[i];a[i]=a[i+1];a[i+1]=b;}}else for(let at of Object.values(g.attributes)){let a=at.array,k=at.itemSize;for(let i=0;i<a.length;i+=3*k){for(let t=0;t<k;t++){let b=a[i+t];a[i+t]=a[i+k+t];a[i+k+t]=b;}}}g.computeVertexNormals();}
    pir(w,'Scalloped butterfly wing '+side,g,bfmat);
    spher(w,'Butterfly upper gold eye spot '+side,[side*.18,.11,.016],[.061,.084,.007],bfGold,20,14,[0,0,side*.35]);
    spher(w,'Butterfly lower gold eye spot '+side,[side*.109,-.095,.016],[.031,.038,.006],bfGold,18,12);
    tube(w,'Butterfly wing vein '+side,[[side*.034,-.01,.015],[side*.11,.022,.016],[side*.18,.027,.015]],.0045,thread);
  }
  spher(butterfly,'Butterfly velvet tiny body',[0,0,.02],[.035,.115,.03],thread,20,14);
  spher(butterfly,'Butterfly head',[0,.105,.024],[.039,.040,.034],thread,20,14);
  for(let side of [-1,1]){tube(butterfly,'Curled antenna '+side,[[side*.014,.12,.025],[side*.042,.168,.025],[side*.068,.188,.023]],.0055,thread);spher(butterfly,'Antenna tip '+side,[side*.068,.188,.023],[.012,.012,.012],bfGold,12,8);}
  butterfly.scale.setScalar(.80);
  // Hand-authored performance: defined action beats, smooth ease in/out, delayed accessory responses.
  // Keyframe sampled output is standard editable glTF transform animation.
  const pi=Math.PI,euler=(x,y,z)=>new T.Quaternion().setFromEuler(new T.Euler(x,y,z)).toArray();
  const sm=(v)=>{v=Math.max(0,Math.min(1,v));return v*v*(3-2*v);};
  const band=(t,a,b,c,d)=>sm((t-a)/(b-a))*(1-sm((t-c)/(d-c)));
  const pulse=(t,c,w)=>Math.exp(-(((t-c)/w)**2));
  const sample=(t,keys)=>{if(t<=keys[0][0])return keys[0][1];for(let i=1;i<keys.length;i++){if(t<=keys[i][0]){let k=sm((t-keys[i-1][0])/(keys[i][0]-keys[i-1][0]));return keys[i-1][1]+k*(keys[i][1]-keys[i-1][1]);}}return keys.at(-1)[1];};
  const flight=(t)=>{const pts=[[-1.63,2.73,.42],[-1.65,3.08,.46],[-.63,3.40,-.08],[.56,3.24,-.20],[1.57,2.83,.27],[1.83,2.16,.55],[1.47,1.82,.84],[1.60,2.53,.55],[.78,3.24,-.43],[-.73,3.28,-.56],[-1.63,2.73,.42]];let q=Math.max(0,Math.min(9.999,t));let i=Math.floor(q),f=sm(q-i);return pts[i].map((v,k)=>v+(pts[i+1][k]-v)*f);};
  const loops=(name,duration,kind)=>{
    const steps=Math.round(duration*24),times=Array.from({length:steps+1},(_,i)=>i/24),tracks=[];
    const add=(obj,prop,func)=>{let values=[];for(let i=0;i<=steps;i++){let t=i===steps?0:times[i];values.push(...func(t));}
      tracks.push(prop==='quaternion'?new T.QuaternionKeyframeTrack(obj.name+'.'+prop,times,values):new T.VectorKeyframeTrack(obj.name+'.'+prop,times,values));};
    const cycle=t=>2*pi*t/duration;
    const main=kind==='performance',hopClip=kind==='hop',waveClip=kind==='wave';
    const scaled=t=>main?t:kind==='idle'?0:t*10/duration;
    const offer=t=>main?band(t,1.35,2.2,2.95,3.65):0;
    const hug=t=>main?band(t,3.25,3.70,4.02,4.35):0;
    const wave=t=>main?band(t,5.65,6.12,7.17,7.70):waveClip?band(t,.15,.55,duration-.6,duration-.13):0;
    const crouch=t=>main?pulse(t,4.48,.22)+.68*pulse(t,5.15,.15):hopClip?pulse(t,.52,.16)+.7*pulse(t,1.4,.13):0;
    const jump=t=>main?sample(t,[[0,0],[4.44,0],[4.67,.14],[4.83,.31],[5.02,.16],[5.13,0],[10,0]]):hopClip?sample(t,[[0,0],[.48,0],[.76,.21],[.94,.34],[1.16,.17],[1.38,0],[duration,0]]):0;
    const nod=t=>main?sample(t,[[0,0],[.55,.14],[1.15,.055],[1.8,-.075],[2.6,-.08],[3.45,.07],[3.80,.19],[4.45,.10],[4.85,-.145],[5.15,.075],[5.60,0],[6.2,-.06],[7.2,.08],[8.4,-.04],[10,0]]):.03*Math.sin(cycle(t));
    const turn=t=>main?sample(t,[[0,0],[.65,-.19],[1.2,-.08],[2.1,.05],[3,0],[3.9,-.12],[4.6,0],[5.1,.11],[6.1,.23],[6.8,.12],[7.5,.23],[8.7,-.16],[10,0]]):.09*Math.sin(cycle(t));
    const tilt=t=>main?sample(t,[[0,0],[.65,.09],[1.25,-.08],[2.3,-.19],[3.0,-.135],[3.85,.13],[4.45,.03],[4.83,-.12],[5.3,.08],[5.9,-.13],[6.6,-.18],[7.4,-.08],[8.3,.16],[9.3,.04],[10,0]]):.045*Math.sin(cycle(t));
    const damp=(t,c,k=8,f=13)=>t<c?0:Math.exp(-k*(t-c))*Math.sin(f*(t-c));
    add(root,'position',t=>[0,jump(t)-.023*crouch(t),0]);
    add(root,'quaternion',t=>euler(0,.085*turn(t)+.04*Math.sin(cycle(t)),.018*tilt(t)));
    add(body,'scale',t=>{let c=crouch(t),j=jump(t);return [1+.065*c-.03*j+.012*Math.sin(cycle(t)),1-.15*c+.12*j+.015*Math.sin(cycle(t)),1+.055*c-.025*j]});
    add(body,'position',t=>[0,.54-.038*crouch(t)+.027*jump(t),0]);
    add(head,'position',t=>[.025*turn(t),1.60-.12*crouch(t)+.095*jump(t)+.027*Math.sin(cycle(t)),.025+.04*hug(t)-.038*offer(t)]);
    add(head,'scale',t=>[1+.027*crouch(t),1-.034*crouch(t)+.023*jump(t),1+.018*crouch(t)]);
    add(head,'quaternion',t=>euler(nod(t),turn(t),tilt(t)));
    // floppy ears, bow and hood tabs lag the leading head and spring after landing.
    add(left,'quaternion',t=>euler(.07*Math.sin(cycle(t)-.46)+.32*jump(Math.max(0,t-.10))+.12*damp(t,main?5.1:1.38,4,16),.06*turn(Math.max(0,t-.09)),.075*Math.sin(cycle(t)-.44)+.45*tilt(Math.max(0,t-.13))+.18*damp(t,main?5.1:1.38,4,18)));
    add(right,'quaternion',t=>euler(.08*Math.sin(cycle(t)-.65)-.22*jump(Math.max(0,t-.18))+.20*damp(t,main?5.1:1.38,3,15),.12*turn(Math.max(0,t-.14)),.10*Math.sin(cycle(t)-.64)-.80*tilt(Math.max(0,t-.20))-.42*jump(Math.max(0,t-.13))+.19*damp(t,main?5.1:1.38,3.5,15)));
    add(bow,'quaternion',t=>euler(-.08+.035*Math.sin(cycle(t)), -.23+.09*turn(Math.max(0,t-.11)),.32+.09*tilt(Math.max(0,t-.10))));
    add(neck,'quaternion',t=>euler(.07*damp(t,main?5.1:1.38,4,15),0,.10*tilt(Math.max(0,t-.15))));
    // At the offering beat both wrist assemblies translate with the strawberry. The left continues cradling it during the right-hand wave.
    const dx=t=>-.13*wave(t),dy=t=>.095*offer(t)+.065*hug(t),dz=t=>.20*offer(t)-.065*hug(t);
    add(berry,'position',t=>[dx(t),-.025+dy(t)+.015*Math.sin(cycle(t)),.78+dz(t)]);
    add(berry,'quaternion',t=>euler(.07*offer(t)-.08*hug(t)+.03*Math.sin(cycle(t)),.20*offer(t)+.09*Math.sin(cycle(t)),.12*wave(t)+.035*Math.sin(2*cycle(t))));
    for(let [i,a] of arms.entries()){
      const side=i?1:-1;
      add(a,'position',t=>[side*.49+dx(t)*(i?1-wave(t):1)+(i?.036*wave(t):0),.23+dy(t)*(i?1-wave(t):1)+(i?.032*wave(t):0),.04+dz(t)*(i?1-wave(t):1)]);
      add(a,'quaternion',t=>i?euler(-.18*offer(t)+.09*hug(t)-.52*wave(t),.10*offer(t)-.10*wave(t),wave(t)*(.86+.19*Math.sin(2*pi*2.2*t))+.035*Math.sin(cycle(t))):euler(-.15*offer(t)+.06*hug(t),-.08*wave(t),.085*hug(t)+.025*Math.sin(cycle(t))));
    }
    for(let [i,f] of feet.entries())add(f,'quaternion',t=>euler(-.60*jump(t)+.05*crouch(t),0,(i?1:-1)*(.028*Math.sin(cycle(t))+.15*jump(t))));
    for(let [i,e] of eyes.entries()){
      const blink=t=>main?Math.max(pulse(t,.38,.07),pulse(t,3.09,.09),pulse(t,4.48,.085),pulse(t,7.62,.085),pulse(t,9.25,.079),i===1?.78*pulse(t,6.37,.145):0):Math.max(pulse(t,duration*.26,.075),pulse(t,duration*.72,.08));
      const happy=t=>main?band(t,3.25,3.45,3.97,4.20):0;
      add(e,'scale',t=>[1+.03*happy(t),Math.max(.085,1-.92*blink(t)-.52*happy(t)),1]);
    }
    add(mouth,'scale',t=>[1+.25*offer(t)+.25*hug(t)+.18*wave(t),1+.26*hug(t)+.18*jump(t),1]);
    for(let [i,l] of leafGroups.entries()){let a=i*Math.PI/3;add(l,'quaternion',t=>euler(.07*Math.sin(cycle(t)*2+i)+.16*offer(Math.max(0,t-.08))-.12*jump(Math.max(0,t-.13)),a,.025*Math.sin(cycle(t)*3+i)));}
    for(let [i,a] of accents.entries()){
      const base=a.position.toArray(),phase=i*.73;
      add(a,'position',t=>[base[0]+.10*Math.sin(cycle(t)+phase)-.10*Math.sin(phase)+((i<2)?(i?1:-1)*.11*jump(t):0),base[1]+.12*Math.sin(cycle(t)*1.0+phase)-.12*Math.sin(phase)+.26*jump(t),base[2]+.035*Math.sin(cycle(t)+phase)]);
      add(a,'quaternion',t=>euler(.17*Math.sin(cycle(t)+i),.28*Math.sin(cycle(t)+i*.7),.16*Math.sin(cycle(t)+i)));
      if(i<2)add(a,'scale',t=>{let k=1+.15*offer(t)+.23*jump(t)+.10*wave(t)+.045*Math.sin(cycle(t)*2+i);return [k,k,k];});
    }
    add(butterfly,'position',t=>main?flight(t):[ -1.63+.14*Math.sin(cycle(t)),2.73+.10*Math.sin(2*cycle(t)),.42]);
    add(butterfly,'quaternion',t=>euler(0,.35*Math.sin(cycle(t)*2),-.30*Math.sin(cycle(t)*3)));
    for(let [i,w] of wings.entries())add(w,'quaternion',t=>euler(0,(i?1:-1)*(.24+.80*Math.sin(2*pi*5*t)),0));
    return new T.AnimationClip(name,duration,tracks);
  };
  const clips=[loops('01 - Mariland bakery surprise',10,'performance'),loops('02 - Sweet plush idle',4,'idle'),loops('03 - Excited hop and settle',3,'hop'),loops('04 - Happy little hello',4,'wave')];
  show.updateMatrixWorld(true);
  const out=await new GLTFExporter().parseAsync(show,{binary:true,animations:clips,trs:true,maxTextureSize:512});
  let meshes=0,triangles=0;show.traverse(o=>{if(o.isMesh){meshes++;triangles+=(o.geometry.index?.count??o.geometry.attributes.position.count)/3;}});
  return {bytes:new Uint8Array(out),meshes,triangles,clips:clips.map(c=>({name:c.name,duration:c.duration,tracks:c.tracks.length}))};
}
