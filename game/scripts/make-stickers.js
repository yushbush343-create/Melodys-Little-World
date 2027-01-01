// Draws the photo studio's 100 stickers and 30 photo frames.
//   node scripts/make-stickers.js OUT_DIR   then   scripts/pack_stickers.gd turns them into assets
const fs=require('fs'),{chromium}=require('playwright');
const OUT=process.argv[2];
const L='#6b3a50',W=5;
const P=(d,f,s=L,w=W,x='')=>`<path d="${d}" fill="${f}" stroke="${s}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round" ${x}/>`;
const C=(x,y,r,f,s=L,w=W)=>E(x,y,r,r,f,s,w);
const E=(x,y,a,b,f,s=L,w=W,t=0)=>`<ellipse cx="${x}" cy="${y}" rx="${a}" ry="${b}" fill="${f}" stroke="${s}" stroke-width="${w}" transform="rotate(${t} ${x} ${y})"/>`;
const R=(x,y,w,h,r,f,s=L,k=W)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${f}" stroke="${s}" stroke-width="${k}"/>`;
const G=(t,c)=>`<g transform="${t}">${c}</g>`;
const at=(x,y,s,c,r=0)=>G(`translate(${x} ${y}) rotate(${r}) scale(${s})`,c);
const mir=c=>c+G('scale(-1 1)',c);
const shine=(x,y,s=1)=>E(x,y,13*s,7*s,'#ffffffb8','none',0,-28)+C(x+15*s,y-8*s,3.5*s,'#ffffffb8','none',0);
const HEART='M0 34C-50 2-44-34-20-34C-8-34 0-24 0-16C0-24 8-34 20-34C44-34 50 2 0 34Z';
const poly=(n,a,b,t=-90)=>Array.from({length:n*2},(_,i)=>{const r=i%2?b:a,q=(t+i*180/n)*Math.PI/180;return (i?'L':'M')+(Math.cos(q)*r).toFixed(1)+' '+(Math.sin(q)*r).toFixed(1)}).join('')+'Z';
const heart=(x,y,s,f,r=0,st=L)=>at(x,y,s,P(HEART,f,st,W/Math.max(s,.5))+shine(-20,-16,.6),r);
const star=(x,y,s,f,r=0)=>at(x,y,s,P(poly(5,44,24),f,L,W/Math.max(s,.5)),r);
const spark=(x,y,s,f)=>at(x,y,s,`<path d="M0-40Q5-5 40 0Q5 5 0 40Q-5 5-40 0Q-5-5 0-40Z" fill="${f}"/>`);
const flower=(x,y,s,f,m='#ffd66b',n=5)=>at(x,y,s,Array.from({length:n},(_,i)=>{const q=i*360/n;return G(`rotate(${q})`,E(0,-25,16,21,f))}).join('')+C(0,0,14,m));
const leaf=(x,y,s,r,f='#8fce9b')=>at(x,y,s,P('M0 0C-22-18-20-48 0-62C20-48 22-18 0 0Z',f)+P('M0-4L0-44','none','#5b9a6b',3),r);
// Faces: eyes and mouth in one of nine moods, drawn about the nose.
const eye=(x,k)=>({dot:C(x,0,9.5,'#4a2438','none',0)+C(x-3,-4,3.6,'#fff','none',0)+C(x+3.5,3,1.8,'#fff','none',0),
 happy:P(`M${x-10} 3Q${x}-12 ${x+10} 3`,'none'),sleep:P(`M${x-10}-2Q${x} 10 ${x+10}-2`,'none')+P(`M${x-9} 3l-4 5M${x+9} 3l4 5`,'none',L,3),
 love:at(x,0,.34,P(HEART,'#f2557f','#b02c56',9)),star:at(x,0,.3,P(poly(5,44,24),'#ffcf4d','#a8701c',9)),
 wow:C(x,0,11,'#4a2438','none',0)+C(x-3.5,-4,5,'#fff','none',0)+C(x+4,4,2.5,'#fff','none',0),
 wet:C(x,0,11,'#4a2438','none',0)+C(x-3.5,-4,4.6,'#fff','none',0)+C(x+3,5,3.4,'#bfe4ff','none',0)}[k]);
const MO={smile:P('M-8 9Q-4 16 0 10Q4 16 8 9','none',L,4),open:P('M-9 9Q0 7 9 9Q8 23 0 23Q-8 23-9 9Z','#d9466b',L,4)+E(0,19,5,3,'#ff9db4','none',0),
 o:E(0,14,5,6.5,'#d9466b',L,4),tongue:P('M-9 9Q0 15 9 9','none',L,4)+P('M0 12Q0 23 6 22Q11 20 8 10','#ff8fae',L,3.5),pout:P('M-7 15Q0 7 7 15','none',L,4),cat:P('M-10 8Q-5 16 0 8Q5 16 10 8','none',L,4)};
const MOOD={dot:['dot','dot','smile'],joy:['happy','happy','open'],wink:['dot','happy','tongue'],sleep:['sleep','sleep','o'],love:['love','love','open'],star:['star','star','open'],wow:['wow','wow','o'],wet:['wet','wet','pout'],cheek:['happy','dot','cat']};
const face=(x,y,s,mood='dot',g=26,nose='')=>{const m=MOOD[mood];return at(x,y,s,eye(-g,m[0])+eye(g,m[1])+G(`translate(0 ${nose?4:-3})`,MO[m[2]])+nose+E(-g-15,13,10,6.5,'#ff8fa9a0','none',0)+E(g+15,13,10,6.5,'#ff8fa9a0','none',0)
 +(m[0]=='wet'?P(`M${g+13} 6q8 13 0 17q-8-4 0-17`,'#a5daf7',L,3):''))};
const nose=(f='#e0708d')=>E(0,1,6,4.3,f,L,3);
// 25 little friends
const EAR={bunny:f=>mir(G('translate(-32 -48) rotate(-9)',E(0,-32,18,43,f[0])+E(0,-28,8,29,f[1],'none',0))),bear:f=>mir(C(-50,-44,21,f[0])+C(-50,-42,11,f[1],'none',0)),
 cat:f=>mir(P('M-72-22L-66-82L-22-58Z',f[0])+P('M-62-44L-59-66L-41-55Z',f[1],'none',0)),flop:f=>mir(P('M-44-54C-88-62-98-6-80 22C-58 22-56-20-44-54Z',f[1])),
 tiny:f=>mir(E(-52,-46,14,11,f[0],L,W,-30)+E(-52,-46,6,5,f[1],'none',0,-30)),mouse:f=>mir(C(-56,-46,31,f[0])+C(-56,-46,19,f[1],'none',0)),none:f=>'',
 frog:f=>mir(C(-37,-48,22,f[0])),side:f=>mir(E(-76,-22,24,12,f[0],L,W,18)+E(-76,-22,13,6,f[1],'none',0,18))};
const pal=(ear,fur,inner,mood,more={})=>(more.back||'')+EAR[ear]([fur,inner])+(more.under||'')+E(0,8,82,66,fur)+(more.mark||'')+(more.muzzle?E(0,29,30,21,more.muzzle,'none',0):'')+shine(-44,-28,1.1)+face(0,18,1.18,mood,more.g||27,more.nose===0?'':(more.nose||nose()))+(more.top||'');
const bowtie=(x,y,s,f,r=0)=>at(x,y,s,mir(P('M0 0C-20-30-52-26-48 0C-52 26-20 30 0 0Z',f))+C(0,0,12,f)+P('M-14-3L-32-9M14-3L32-9','none',L,3),r);
const S={};
S.bunny=pal('bunny','#fff6f2','#ffb9cb','joy',{top:bowtie(38,-50,.62,'#f5708f',14)});
S.bear=pal('bear','#d9a27a','#f6cfae','love',{muzzle:'#fbe6cf',top:star(-46,-44,.36,'#ffd76a',-12)});
S.kitten=pal('cat','#ffd9a8','#ffb9c4','cheek',{mark:P('M0-56L0-34M-20-52L-17-37M20-52L17-37','none','#e79b54',7),top:P('M-96 14L-70 17M-94 32L-69 28M96 14L70 17M94 32L69 28','none',L,3.5)});
S.puppy=pal('flop','#fff3e2','#b98058','wink',{mark:E(30,2,26,30,'#dba878','none',0),nose:nose('#5a3344')});
S.panda=pal('bear','#ffffff','#55404e','sleep',{back:'',mark:mir(E(-31,14,21,25,'#8f7f95','none',0,24)),top:leaf(50,-38,.7,38)}).replace(/fill="#ffffff" stroke="#6b3a50" stroke-width="5" transform="rotate\(0 (-?50) -44\)"/g,'fill="#55404e" stroke="#6b3a50" stroke-width="5"');
S.fox=pal('cat','#f79a5b','#5b3947','star',{mark:mir(P('M0 20Q-40 2-78 18Q-62 72 0 74Z','#fff4e6','none',0)),nose:nose('#4b2b3b')});
S.chick=pal('none','#ffe17a','#ffb35c','joy',{back:P('M-6-54Q-22-88-34-76M0-56Q0-94 10-90M6-54Q24-84 32-72','none','#eeb23f',8),nose:P('M-12 2Q0-9 12 2Q0 13-12 2Z','#ff9d4d',L,4)});
S.frog=pal('frog','#9ddb8a','#fff','cheek',{nose:0,top:mir(C(-37,-50,12,'#fff',L,4)+C(-36,-49,6.5,'#4a2438','none',0))+flower(0,-50,.5,'#ff9fbb'),g:30}).replace(/EYES/g,'');
S.penguin=pal('none','#6c84b8','#fff','wow',{mark:mir(E(-25,20,36,43,'#ffffff','none',0)),nose:P('M-11 2Q0-7 11 2Q0 15-11 2Z','#ffb04d',L,4),top:P('M-66-38Q0-92 66-38','none','#f27b98',13)+mir(C(-72,-18,17,'#f9a9be'))});
S.koala=pal('mouse','#b9b6cb','#f7c7d6','sleep',{nose:E(0,1,10,14,'#55465c',L,3)});
S.pig=pal('tiny','#ffb9c9','#f58aa6','love',{nose:E(0,5,17,12,'#f58aa6',L,4)+mir(E(-6,5,2.6,4,L,'none',0)),top:flower(44,-46,.55,'#fff7ea')});
S.lamb=pal('side','#ffe8dc','#ffb9c4','dot',{top:[-52,-26,0,26,52].map((x,i)=>C(x,-44-[2,15,20,15,2][i],22,'#fffaf4')).join('')+`<rect x="-52" y="-54" width="104" height="20" fill="#fffaf4"/>`+bowtie(0,-34,.42,'#8ec8f2')});
S.hamster=pal('bear','#f6c689','#ffc0cb','wow',{mark:mir(E(-52,30,31,26,'#fff4e2','none',0)),top:G('translate(0 66)',P('M-22 6Q0-38 22 6Q0 20-22 6Z','#e8b057')+P('M-7-8L-4 8M7-8L4 8','none',L,3))});
S.tiger=pal('bear','#ffb65c','#fff0d6','tongue'in MOOD?'dot':'wink',{muzzle:'#fff4e0',mark:P('M-13-54L0-32L13-54Z','#7b4450','none',0)+mir(P('M-80 4L-56 10L-78 20ZM-76 30L-54 31L-70 44Z','#7b4450','none',0))});
S.unicorn=pal('cat','#fff8fd','#e6c8ff','star',{under:P('M0-112L15-52L-15-52Z','#ffd76a')+P('M-7-72L9-80M-10-58L12-66','none','#c98a2e',4),mark:[['#ff9fbb',-50],['#ffd98a',-32],['#a9e0c4',-14],['#a9c9ff',4]].map(([c,x])=>P(`M8-56Q${x}-54 ${x-16}-16`,'none',c,13)).join('')});
S.seal=pal('none','#dfe7f4','#fff','wet',{muzzle:'#ffffff',nose:nose('#4a3a4c'),top:P('M-34 34L-62 30M-34 42L-60 46M34 34L62 30M34 42L60 46','none','#8f93aa',3)+at(0,-66,.55,C(0,0,34,'#ff9fb4')+P('M-34 0Q0-18 34 0M0-34Q16 0 0 34','none','#fff',8))});
S.hedgehog=pal('none','#ffe3c6','#fff','joy',{back:P(poly(15,104,80),'#a87b62'),nose:nose('#5a3344'),top:at(40,-64,.42,C(0,0,34,'#f0506b')+leaf(0,-28,.6,20))});
S.cow=pal('side','#fffaf6','#ffb9c4','tongue'in MOOD?'dot':'wink',{back:mir(P('M-34-50Q-52-62-44-84Q-22-76-18-56Z','#ffe3a6')),mark:P('M30-52Q80-44 80 2Q54 18 36-2Q18-24 30-52Z','#7a5566','none',0),nose:E(0,10,29,15,'#ffc2cd',L,4)+mir(E(-10,9,3,4.5,L,'none',0))});
S.fawn=pal('side','#dba06c','#ffd9c2','love',{back:mir(P('M-26-54Q-40-80-30-104M-35-82L-56-94','none','#8a5b42',9)),mark:[[-20,-40],[0,-46],[20,-40],[-8,-30],[10,-30]].map(([x,y])=>C(x,y,4,'#fff4e0','none',0)).join(''),muzzle:'#fff0de'});
S.duck=pal('none','#fff6d8','#fff','wink',{nose:P('M-20 6Q0-9 20 6Q0 20-20 6Z','#ffad4a',L,4),top:P('M-58-36Q0-86 58-36Q0-52-58-36Z','#8ec8f2')+P('M-60-34Q0-52 78-28','none','#5f9fd0',9)});
S.raccoon=pal('bear','#aab0bf','#fff','cheek',{mark:mir(P('M0 2Q-36-16-72 10Q-58 44-16 34Z','#5d5568','none',0))+E(0,38,26,17,'#fff','none',0)+mir(E(-27,18,17,15,'#fff','none',0)),nose:nose('#3f3040')});
S.lion=pal('bear','#ffd383','#ffb36b','joy',{back:Array.from({length:13},(_,i)=>{const q=i*Math.PI*2/13;return C(Math.cos(q)*82,8+Math.sin(q)*68,25,'#e98b52')}).join(''),muzzle:'#fff2d8'});
S.elephant=pal('none','#b7cdea','#ffc7d6','dot',{back:mir(E(-80,2,38,48,'#b7cdea')+E(-82,4,22,31,'#ffc7d6','none',0)),nose:0,top:P('M-12 30Q-14 76 20 76Q34 76 32 62Q16 66 14 52L14 30','#b7cdea')});
S.octopus=`<g>${[-60,-30,0,30,60].map(x=>P(`M${x} 30Q${x-12} 76 ${x+6} 80`,'none',L,31)+P(`M${x} 30Q${x-12} 76 ${x+6} 80`,'none','#f58fb0',22)).join('')}${E(0,-10,76,68,'#f58fb0')}${shine(-38,-48,1.2)}${face(0,2,1.2,'wow')}${[[40,-50,8],[55,-34,5],[28,-62,4]].map(a=>C(a[0],a[1],a[2],'#ffc4d6','none',0)).join('')}</g>`;
S.ghost=P('M-62 70L-62-20Q-60-86 0-86Q60-86 62-20L62 70Q46 48 31 70Q15 48 0 70Q-15 48-31 70Q-46 48-62 70Z','#fbf8ff')+shine(-32,-52,1.2)+face(0,-12,1.2,'joy')+bowtie(36,-70,.5,'#b79cf0',16)+heart(0,38,.42,'#ff9fbb');
// 20 treats with faces
const wrap=(c,f,y=0)=>c+f;
S.cupcake=P('M-58 14L-42 84L42 84L58 14Z','#ffcf8d')+P('M-34 16L-26 82M-11 16L-9 82M11 16L9 82M34 16L26 82','none','#e09c52',4)+P('M-72 20Q-84-16-46-22Q-46-60-8-62Q8-90 22-60Q54-54 48-22Q84-12 72 20Q0 38-72 20Z','#ff9fbd')+[[-44,-4,'#fff'],[-22,-38,'#ffe27a'],[28,-36,'#9fe0cf'],[50,0,'#fff']].map(a=>C(a[0],a[1],4.5,a[2],'none',0)).join('')+C(8,-78,15,'#ef4a63')+face(0,4,1,'joy',22);
S.donut=C(0,0,82,'#e9b077')+P('M-76 0A76 76 0 1 1 76 0Q66 22 50 8Q38 36 18 24Q0 44-18 24Q-38 36-50 8Q-64 22-76 0Z','#ff9fbd')+C(0,-4,19,'#fffaf3')+[[-46,-34,30,'#ffe27a'],[-14,-60,70,'#9fe0cf'],[24,-54,10,'#fff'],[54,-24,-40,'#a9c9ff'],[-60,-6,80,'#fff']].map(a=>at(a[0],a[1],1,R(-8,-3,16,6,3,a[3],'none',0),a[2])).join('')+face(0,36,.9,'wink',30);
S.onigiri=P('M0-80C34-80 88 30 78 60C70 80-70 80-78 60C-88 30-34-80 0-80Z','#fffdf7')+R(-27,26,54,49,6,'#4d5b52')+face(0,-8,1.05,'dot');
S.strawberry=P('M0 84C-70 54-88-20-56-44C-30-62 30-62 56-44C88-20 70 54 0 84Z','#f5536f')+[[-40,-14],[-12,-26],[24,-24],[46,-8],[-34,44],[30,46],[0,60]].map(a=>E(a[0],a[1],3.5,5.5,'#ffe39b','none',0)).join('')+mir(P('M0-46Q-26-78-54-54Q-30-34 0-46Z','#7cc47e'))+P('M0-48L4-80','none','#5b9a6b',8)+face(0,12,1.1,'love');
S.boba=P('M-50-46L-36 84L36 84L50-46Z','#f3d2b3')+P('M-44 10L-36 84L36 84L44 10Q0 24-44 10Z','#dda77b','none',0)+[[-22,70],[0,74],[22,70],[-12,54],[12,55],[-27,50],[28,51]].map(a=>C(a[0],a[1],8,'#5a3344','none',0)).join('')+P('M-56-46Q0-104 56-46Z','#ffffffc8')+P('M6-64L22-110','none',L,17)+P('M6-64L22-110','none','#ff9fbd',10)+R(-60,-52,120,15,7,'#ff9fbd')+face(0,-8,1,'star',22);
S.toast=P('M-66-20C-96-50-66-78-36-72Q0-82 36-72C66-78 96-50 66-20L62 70Q0 80-62 70Z','#d9965a')+P('M-54-22C-78-46-54-64-32-60Q0-68 32-60C54-64 78-46 54-22L50 60Q0 66-50 60Z','#ffe9bd','none',0)+P('M-22-40Q10-52 28-34Q34-12 12-12Q-26-10-22-40Z','#ffd45e',L,4)+face(0,20,1.05,'sleep');
S.pudding=P('M-50-46L-76 58Q0 84 76 58L50-46Q0-62-50-46Z','#ffdf8d')+P('M-51-46Q0-64 51-46L58-18Q44 2 34-14Q20 8 4-10Q-12 10-26-12Q-44 4-58-18Z','#b4683a')+C(0,-64,14,'#ef4a63')+E(0,70,92,12,'#d7e8f7')+face(0,24,1.1,'joy');
S.icecream=P('M-44 2L0 92L44 2Z','#f2bd78')+P('M-30 30L16 2M-16 58L36 14M30 30L-16 2M16 58L-36 14','none','#cf8f48',4)+P('M-58 8Q-74-78 0-80Q74-78 58 8Q44 24 30 8Q15 26 0 8Q-15 26-30 8Q-44 24-58 8Z','#bfe9d6')+[[-30,-50],[10,-62],[36,-34]].map(a=>E(a[0],a[1],5,3,'#6b4638','none',0,30)).join('')+face(0,-22,1,'tongue'in MOOD?'dot':'wink')+P('M40-70L66-104L80-92L54-58Z','#f2bd78');
S.macaron=E(0,-32,78,38,'#c7b3f2')+E(0,38,78,36,'#c7b3f2')+R(-76,-10,152,26,13,'#fff6e8')+P('M-72-12q9 12 18 0q9 12 18 0q9 12 18 0q9 12 18 0q9 12 18 0q9 12 18 0q9 12 18 0q9 12 18 0','none','#a78bdc',5)+shine(-40,-50,1.1)+face(0,-36,.9,'cheek');
S.egg=P('M-76 6C-98-38-50-50-38-62C-10-90 24-64 46-60C92-52 84-10 82 12C78 64 34 54 6 72C-34 84-62 52-76 6Z','#fffef8')+C(0,0,41,'#ffc94a')+shine(-16,-20,.9)+face(0,6,.82,'dot',20);
S.milk=P('M-50-30L-50 82L50 82L50-30L24-66L-24-66Z','#fffdf8')+R(-27,-90,54,26,5,'#ff9fbd')+P('M-50-30L50-30','none')+P('M-50 50Q-25 36 0 50Q25 64 50 50L50 82L-50 82Z','#ffb3c7')+face(0,8,1.05,'wink',22)+heart(0,-46,.3,'#f5536f');
S.cookie=P(Array.from({length:12},(_,i)=>{const q=i*Math.PI/6,r=80;return (i?'':`M${r} 0`)+`Q${(Math.cos(q+Math.PI/12)*93).toFixed(1)} ${(Math.sin(q+Math.PI/12)*93).toFixed(1)} ${(Math.cos(q+Math.PI/6)*r).toFixed(1)} ${(Math.sin(q+Math.PI/6)*r).toFixed(1)}`}).join('')+'Z','#e5ab6c')+[[-48,-34,11],[-4,-58,10],[44,-38,12],[58,22,9],[-56,26,10],[6,60,12],[38,52,7]].map(a=>C(a[0],a[1],a[2],'#6b4030','none',0)).join('')+face(0,4,1.1,'love');
S.cherries=P('M-36 24Q-30-50 26-82Q36-30 40 14','none','#6da86f',8)+leaf(26,-80,.8,76)+C(-38,42,39,'#f0506b')+C(42,34,37,'#ef3f62')+shine(-54,24,.8)+shine(28,16,.8)+face(-38,46,.72,'joy',18)+face(42,38,.7,'wink',18);
S.peach=P('M0 82C-90 60-96-30-46-52C-22-62-4-50 0-34C4-50 30-64 50-50C96-26 88 62 0 82Z','#ffbfa6')+P('M0-34Q-16 6-4 40','none','#ef8f7c',4)+leaf(2,-44,.95,48)+leaf(0,-44,.75,-52,'#7cc47e')+E(40,10,24,34,'#ff9a93a0','none',0)+face(2,22,1.05,'wet');
S.avocado=P('M0-88C34-88 36-44 58-14C92 42 50 86 0 86C-50 86-92 42-58-14C-36-44-34-88 0-88Z','#5f9a57')+P('M0-72C22-72 26-36 44-6C72 40 40 70 0 70C-40 70-72 40-44-6C-26-36-22-72 0-72Z','#e4f0a8','none',0)+C(0,32,30,'#a8693f')+shine(-10,18,.7)+face(0,-18,.85,'joy',20);
S.pancakes=E(0,66,92,17,'#d7e8f7')+[48,26,4].map((y,i)=>P(`M-74 ${y}Q-80 ${y+18} 0 ${y+22}Q80 ${y+18} 74 ${y}Z`,'#c9793f')+E(0,y,75,20,'#f3bd74')).join('')+P('M-44-2Q-20-20 30-12Q62-4 50 8Q52 42 42 42Q32 42 34 14Q10 20-10 14Q-10 32-20 32Q-30 32-28 10Q-50 10-44-2Z','#ffdb5e',L,4)+R(-16,-36,32,24,5,'#fff3b0')+face(0,36,.85,'sleep',28);
S.sushi=P('M-76 20Q-84 66 0 68Q84 66 76 20Q60-8 0-8Q-60-8-76 20Z','#fffdf7')+P('M-88 4Q-80-52 6-50Q84-46 90 0Q64 18 0 12Q-66 18-88 4Z','#ff9a72')+P('M-52-34Q-40-14-52 8M-16-46Q-4-20-14 8M22-48Q34-22 26 8','none','#ffd2bd',7)+face(0,38,1,'star');
S.candy=mir(P('M-48 0L-98-38Q-84 0-98 38Z','#ffd0de')+P('M-60 0L-88-16M-60 0L-88 16','none',L,3))+C(0,0,58,'#8fd6ee')+P('M-50-28Q0 0-22 54M-8-58Q34-8 22 54M38-44Q64 0 52 26','none','#ffffffb8',10)+face(0,6,1.1,'dot');
S.lollipop=P('M0 30L0 112','none',L,16)+P('M0 30L0 112','none','#fffaf0',8)+C(0,-22,66,'#ffb3c9')+P('M0-22q10-14 20 0q0 30-28 26q-34-6-26-42q12-36 54-26q40 18 26 62','none','#f0648c',9)+bowtie(0,52,.55,'#b79cf0')+face(0,-14,1,'cheek');
S.dango=P('M0-106L0 108','none',L,13)+P('M0-106L0 108','none','#e8c48e',6)+C(0,-62,37,'#ffb3c9')+C(0,2,37,'#fffaf0')+C(0,66,37,'#a9d99a')+face(0,-58,.78,'joy',18)+face(0,6,.78,'sleep',18)+face(0,70,.78,'wink',18);
// 20 from the sky and the garden
S.sun=P(poly(12,100,72),'#ffb84a')+C(0,0,62,'#ffdb68')+shine(-28,-30)+face(0,6,1.15,'joy');
S.moon=P('M34-86A88 88 0 1 0 70 52A72 72 0 0 1 34-86Z','#ffe48a')+face(-38,14,.85,'sleep',20)+star(50,-26,.5,'#fff3b8',12)+P('M40 0L40-10','none','#fff0',1);
S.cloud=P('M-62 50C-104 50-104-6-62-8C-62-54-6-66 12-34C40-58 84-34 70 0C104 4 100 50 64 50Z','#fdfeff')+face(0,16,1.15,'dot')+P('M-44 66l-6 20M-6 66l-6 20M32 66l-6 20','none','#8ec8f2',8);
S.rainbow=[['#ff8fa6',86],['#ffc078',70],['#ffe588',54],['#a5e0b5',38],['#a9cdfb',22]].map(([c,r])=>P(`M${-r} 40A${r} ${r} 0 0 1 ${r} 40`,'none',c,16)).join('')+P('M-95 40A95 95 0 0 1 95 40M-13 40A13 13 0 0 1 13 40','none')+mir(P('M-98 66C-120 66-116 36-94 40C-92 18-58 18-56 38C-34 32-26 66-50 66Z','#fff'))+face(-74,48,.5,'joy',20)+face(74,48,.5,'wink',20);
S.star=star(0,6,2.1,'#ffd95e')+shine(-22,-36)+face(0,16,1.1,'star',23);
S.heart=heart(0,0,2.2,'#ff7f9f')+face(0,-2,1.2,'love');
S.hearts=heart(-34,20,1.25,'#ff8fab',-14)+heart(44,-22,.95,'#ffc0d0',16)+heart(36,56,.6,'#f2557f',8)+heart(-52,-62,.5,'#f2557f',-18);
S.sparkles=spark(-22,10,1.7,'#ffd24d')+spark(54,-50,.95,'#ffe48a')+spark(50,52,.75,'#ffb3c9')+spark(-62,-66,.55,'#a9cdfb')+C(8,-78,6,'#ffb3c9','none',0)+C(84,6,5,'#a9cdfb','none',0);
S.daisy=P('M0 10Q10 60-4 108','none','#6bb07a',9)+leaf(4,82,.8,62)+leaf(0,94,.7,-58)+at(0,-20,1,Array.from({length:10},(_,i)=>G(`rotate(${i*36})`,E(0,-54,17,31,'#fff'))).join('')+C(0,0,35,'#ffcf57')+face(0,4,.72,'joy',18));
S.tulip=P('M0 16L0 108','none','#6bb07a',10)+leaf(0,104,1.25,-32)+leaf(0,104,1.25,32)+P('M-54-50Q-30-46-26-76Q-8-60 0-88Q8-60 26-76Q30-46 54-50Q66 36 0 36Q-66 36-54-50Z','#ff8fb3')+face(0,-8,1,'wink',22);
S.clover=P('M6 18Q6 70 36 100','none','#5fa872',10)+[0,90,180,270].map(a=>G(`rotate(${a+45})`,G('translate(0 -42) scale(1.02) rotate(180)',G('rotate(180)',P(HEART,'#8fd49a'))))).join('')+face(0,2,.9,'cheek',22);
S.mushroom=P('M-32 4Q-44 82 0 84Q44 82 32 4Z','#fff3e0')+P('M-92 12Q-92-76 0-78Q92-76 92 12Q0 34-92 12Z','#f0566e')+[[-50,-20,15],[-4,-50,17],[46,-24,14],[74,2,8],[-76,4,7]].map(a=>C(a[0],a[1],a[2],'#fff','none',0)).join('')+face(0,46,.9,'wow',18);
S.planet=C(0,0,62,'#b9a2f0')+P('M-58-20Q0-2 58-20M-60 14Q0 32 60 14','none','#9c82de',9)+face(0,-2,1.05,'wink')+P('M-52 30C-110 52-118 30-64-4M58-28C112-52 122-30 62 10C20 38-24 46-54 34','none',L,17)+P('M-52 30C-110 52-118 30-64-4M58-28C112-52 122-30 62 10C20 38-24 46-54 34','none','#ffd980',9)+spark(70,62,.4,'#fff3b8');
S.snowflake=[0,60,120,180,240,300].map(a=>G(`rotate(${a})`,P('M0-18L0-98M0-72L-20-90M0-72L20-90M0-48L-16-62M0-48L16-62','none','#5f9fd0',17)+P('M0-18L0-98M0-72L-20-90M0-72L20-90M0-48L-16-62M0-48L16-62','none','#d6efff',9))).join('')+C(0,0,37,'#d6efff','#5f9fd0')+face(0,2,.75,'joy',18);
S.butterfly=mir(P('M-4-6C-22-84-104-78-94-22C-90 14-40 14-4-6Z','#ffb0cc')+P('M-4 0C-50-4-84 20-68 54C-52 84-10 50-4 0Z','#c5b0f5')+C(-62,-34,14,'#fff3b8','none',0)+C(-46,34,9,'#fff','none',0)+P('M-4-36Q-10-70-28-74','none',L,4)+C(-29,-75,5,'#ffd76a',L,3))+E(0,4,13,44,'#7c5568')+at(0,-34,1,C(0,0,23,'#ffe3cc')+face(0,1,.56,'joy',16));
S.bee=mir(E(-34,-58,24,36,'#e4f4ffdd',L,W,-28))+E(0,12,78,56,'#ffd75e')+P('M-32-38Q-46 12-32 62L-10 68Q-22 12-10-44ZM22-42Q10 12 22 66L44 58Q58 12 44-34Z','#6b4454','none',0)+`<ellipse cx="0" cy="12" rx="78" ry="56" fill="none" stroke="${L}" stroke-width="5"/>`+P('M-22-42Q-30-74-46-76M10-44Q14-76 30-80','none',L,5)+C(-47,-77,6,'#ffb3c9')+C(31,-81,6,'#ffb3c9')+E(5,16,30,24,'#ffd75e','none',0)+face(5,14,.78,'dot',16);
S.ladybird=C(0,-44,34,'#5d4454')+P('M-16-72Q-26-96-38-92M16-72Q26-96 38-92','none',L,5)+E(0,22,80,64,'#f0566e')+P('M0-40L0 86','none')+mir(C(-44,0,14,'#5d4454','none',0)+C(-48,44,12,'#5d4454','none',0)+C(-18,64,9,'#5d4454','none',0))+E(0,-44,27,20,'#ffe3cc','none',0)+face(0,-46,.66,'wow',17);
S.raindrop=P('M0-98C26-50 68-16 68 28C68 68 38 88 0 88C-38 88-68 68-68 28C-68-16-26-50 0-98Z','#9fd6f7')+shine(-34,8,1.2)+face(0,34,1.1,'wet');
S.comet=P('M-4-36L-108-78L-60-32L-116-16L-62 4L-104 44L-20 46Z','#a9cdfb')+P('M-14-20L-72-42M-16 6L-74 0M-18 28L-66 32','none','#fff',7)+star(28,10,1.65,'#ffd95e',10)+face(28,16,.9,'star',20);
S.cactus=P('M-46 40L-36 92L36 92L46 40Z','#f2a07c')+R(-54,30,108,18,8,'#f7b593')+P('M-34 32L-34-38Q-34-82 0-82Q34-82 34-38L34 32Z','#93d2a0')+P('M34 6Q66 8 64-26Q50-40 42-24Q42-10 34-10ZM-34-4Q-70-2-66-42Q-52-54-44-38Q-44-22-34-22Z','#93d2a0')+flower(10,-84,.62,'#ff8fb3')+face(0,-10,1,'dot',19)+P('M-20-58l0 8M16-54l0 8M-18 20l0 8M20 18l0 8','none','#fff',4);
S.shell=P('M0 76L-22 60C-86 50-98-14-66-46C-50-80-18-72 0-84C18-72 50-80 66-46C98-14 86 50 22 60Z','#ffc3b4')+P('M-8 58L-56-34M-4 56L-24-66M4 56L24-66M8 58L56-34','none','#ef8f86',5)+face(0,6,1.1,'sleep')+C(0,76,13,'#fff8ef');
// 20 little words
const say=(words,fill,ink,kind,extra='')=>{const ls=words.split('|'),big=Math.min(ls.length>1?40:50,({heart:150,ribbon:150,tag:136,bubble:132}[kind]||158)/Math.max(...ls.map(x=>x.length))/.56);
 const B={bubble:P('M-96-34Q-96-66-58-66L58-66Q96-66 96-34L96 16Q96 48 58 48L-10 48L-40 82L-36 48L-58 48Q-96 48-96 16Z',fill),cloud:P('M-70 46C-118 46-116-10-80-16C-84-58-30-70-10-50C14-78 66-66 66-36C112-38 118 40 68 46Q0 62-70 46Z',fill),burst:P(poly(14,108,84),fill),
  ribbon:mir(P('M-70-26L-112-10L-94 14L-112 40L-70 30Z',fill))+R(-84,-40,168,78,12,fill),heart:P('M0 92C-120 20-104-76-46-76C-18-76 0-54 0-38C0-54 18-76 46-76C104-76 120 20 0 92Z',fill),tag:P('M-98 0L-62-50L90-50Q100-50 100-40L100 40Q100 50 90 50L-62 50Z',fill)+C(-66,0,8,'#fff')}[kind];
 const y=kind=='bubble'?-9:(kind=='heart'?-8:0);
 return B+ls.map((t,i)=>`<text x="${kind=='tag'?16:0}" y="${y+(i-(ls.length-1)/2)*big*.94+big*.34}" text-anchor="middle" font-family="Fraunces" font-weight="700" font-size="${big}" fill="${ink}" stroke="#fff" stroke-width="7" paint-order="stroke">${t}</text>`).join('')+extra};
Object.assign(S,{w_cute:say('So cute!','#ffd3df','#b5305c','bubble',heart(78,-62,.5,'#f2557f',14)),w_yay:say('Yay!','#ffe48a','#b5561c','burst',spark(74,-70,.5,'#ffb3c9')),w_hi:say('Hi there','#cfeadb','#2f7a5b','bubble',flower(-82,-58,.6,'#fff')),
 w_love:say('Love|you','#ff9fb8','#a02350','heart'),w_bff:say('Best|friends','#dccff6','#6a46a8','cloud',star(82,-44,.5,'#ffd95e',14)),w_yum:say('Yummy!','#ffdcb0','#b0502a','bubble',at(80,-60,.34,S.strawberry,12)),
 w_nap:say('Nap time','#cfdcf8','#48609f','cloud',`<text x="74" y="-50" font-family="Fraunces" font-weight="700" font-size="36" fill="#48609f" stroke="#fff" stroke-width="6" paint-order="stroke">z</text>`),w_wow:say('Wow!','#a9e0f2','#226e90','burst'),
 w_bday:say('Happy|birthday','#ffe1ea','#b5305c','ribbon',at(0,-62,.3,S.cupcake)),w_thanks:say('Thank you','#ffe9a8','#8f5b16','tag',heart(84,-48,.4,'#f2557f',12)),w_good:say('Good|morning','#fff0b8','#b5561c','cloud',at(78,-50,.34,S.sun)),
 w_night:say('Good|night','#b9b4ee','#43357f','cloud',at(78,-48,.34,S.moon)),w_home:say('Home|sweet home','#ffdcd0','#a04434','ribbon'),w_oops:say('Oops!','#f6c6f0','#8f3a90','burst'),w_tiny:say('Tiny but|mighty','#cdeec0','#3d7a3a','tag'),
 w_star:say('Superstar','#ffe48a','#96551a','ribbon',star(0,-58,.55,'#ffb84a')),w_hug:say('Big hug','#ffc8d6','#a02350','heart'),w_party:say('Party!','#bfeee2','#1f7768','burst',at(70,-72,.4,bowtie(0,0,1,'#ff8fb3'),20)),
 w_dream:say('Sweet|dreams','#e6d3fb','#6a46a8','bubble',at(80,-60,.36,S.cloud)),w_today:say('Best day|ever','#ffd0b8','#a8432c','tag',spark(84,-50,.5,'#ffd24d'))});
// 15 things to dress a photo with
S.d_hearts=mir(heart(-48,0,1.25,'#ff8fabd8'))+P('M-10-8Q0-16 10-8','none',L,8);
S.d_round=mir(C(-50,0,42,'#ffffff70','#8a5b42',10)+P('M-66-14L-48-28M-60 4L-34-20','none','#fff',6))+P('M-9-6Q0-18 9-6','none','#8a5b42',9);
S.d_shades=mir(P('M-6-22L-96-24Q-98 30-56 32Q-12 32-6-22Z','#5b4870')+P('M-80-12L-58 18M-60-14L-42 10','none','#ffffff90',7))+P('M-10-20L10-20','none','#5b4870',12);
S.d_crown=P('M-84 46L-96-38L-46 0L0-66L46 0L96-38L84 46Q0 64-84 46Z','#ffd35e')+[[-96,-42,'#ff8fab'],[0,-70,'#8fd6ee'],[96,-42,'#ff8fab']].map(a=>C(a[0],a[1],12,a[2])).join('')+heart(0,20,.6,'#f2557f')+mir(C(-48,26,9,'#a9e0c4'));
S.d_tiara=P('M-94 40Q0 2 94 40Q84-6 58-16L46 6L26-34L12 0L0-62L-12 0L-26-34L-46 6L-58-16Q-84-6-94 40Z','#eef3ff')+heart(0,-2,.5,'#ff8fb3')+mir(C(-28,-36,8,'#c5b0f5')+C(-60,-18,7,'#8fd6ee'))+C(0,-66,9,'#ffd35e');
S.d_party=P('M-64 74L0-84L64 74Q0 96-64 74Z','#a9cdfb')+P('M-46 30Q0 48 46 30M-30-10Q0 4 30-10','none','#ff8fb3',12)+[[-18,58],[22,56],[0,14],[-4,-34]].map(a=>C(a[0],a[1],7,'#ffe48a','none',0)).join('')+C(0,-88,20,'#fff')+mir(C(-52,76,13,'#fff')+C(-28,84,13,'#fff'))+C(0,87,13,'#fff');
S.d_flowers=P('M-96 24Q0-46 96 24','none','#6bb07a',11)+leaf(-76,4,.5,-60)+leaf(76,4,.5,60)+flower(-82,14,.75,'#ffb3c9')+flower(-44,-12,.9,'#fff')+flower(0,-22,1.05,'#ff8fb3')+flower(44,-12,.9,'#d3c0fb')+flower(82,14,.75,'#ffe1a0','#ff9d6b');
S.d_bow=mir(P('M0 14Q-34 84-58 78Q-50 40-10 6Z','#f5708f'))+bowtie(0,0,1.85,'#ff8fab')+[[-54,-14],[-66,14],[54,-14],[66,14]].map(a=>C(a[0],a[1],7,'#fff','none',0)).join('');
S.d_catears=P('M-98 54Q0-46 98 54','none',L,13)+mir(P('M-88 32L-80-66L-22-4Z','#6b5568')+P('M-74 8L-70-38L-42-8Z','#ffb9cb','none',0))+bowtie(44,-4,.4,'#ff8fab',20);
S.d_bunnyears=P('M-88 84Q0 26 88 84','none','#ff8fab',13)+mir(G('translate(-34 48) rotate(-10)',E(0,-62,25,74,'#fffaf6')+E(0,-56,12,54,'#ffc3d2','none',0)));
S.d_halo=`<ellipse cx="0" cy="0" rx="88" ry="27" fill="none" stroke="${L}" stroke-width="27"/><ellipse cx="0" cy="0" rx="88" ry="27" fill="none" stroke="#ffe07a" stroke-width="17"/><path d="M-60-20Q0-34 50-22" fill="none" stroke="#fffbe0" stroke-width="6" stroke-linecap="round"/>`+spark(84,-38,.42,'#fff3b8')+spark(-88,-30,.3,'#fff3b8');
S.d_wings=mir(P('M-10 34C-30-10-60-60-104-62C-112-40-106-26-98-18C-112-10-106 8-92 10C-98 26-84 36-70 32C-64 50-30 58-10 34Z','#ffffff')+P('M-92-20Q-70-16-54-4M-86 10Q-66 8-50 12','none','#b9c8ea',5))+heart(0,26,.52,'#ffb3c9');
S.d_tache=mir(P('M0-6C-20-34-50-24-58 0C-68 20-92 14-98-8C-106 30-66 48-38 36C-16 28-4 12 0 2Z','#8a5b42'));
S.d_blush=mir(E(-62,0,38,24,'#ff8fabcc','none',0)+P('M-78-8l-8 16M-62-8l-8 16M-46-8l-8 16','none','#e2557d',5));
S.d_phones=P('M-74 30Q-82-76 0-78Q82-76 74 30','none',L,23)+P('M-74 30Q-82-76 0-78Q82-76 74 30','none','#c5b0f5',13)+mir(R(-98,2,40,66,18,'#ff9fbd')+heart(-78,36,.36,'#fff'));

// 30 frames: [name, paper, second colour, pattern, edge, corners, bottom lip]
const F=[['Plain white','#fffdf8','#f3e6da','none','round',[],150],['Strawberry milk','#ffdbe4','#ffffff','dots','scallop',['strawberry','milk'],0],['Gingham picnic','#fff','#ff9fb0','gingham','round',['cherries','toast'],0],['Night sky','#3f3a78','#8f86d8','stars','round',['moon','comet'],0],
['Lemon stripes','#fff5c8','#ffdb68','stripes','stamp',['sun','bee'],0],['Cloud edge','#cfe7fb','#ffffff','clouds','cloud',['cloud','rainbow'],0],['Film strip','#4b3544','#ffe9d0','film','round',[],0],['Love letter','#fff1ea','#f27b98','airmail','round',['heart','w_love'],0],
['Cookie wood','#e7b37e','#d0935a','wood','round',['cookie','cupcake'],0],['Mint lace','#c9eedd','#ffffff','lace','scallop',['tulip','clover'],0],['Grape soda','#d9c8fb','#b79cf0','bubbles','round',['octopus','candy'],0],['Postage stamp','#fffaf0','#f0b9a0','none','stamp',['w_hi'],0],
['Rainy day','#bcd8f2','#7fb0dc','rain','round',['raindrop','frog'],0],['Birthday','#fff0d2','#ff8fab','confetti','scallop',['d_party','w_bday'],0],['Kitten paws','#ffe3c9','#e79b54','paws','round',['kitten','w_cute'],0],['Snow globe','#e2f2ff','#ffffff','snow','cloud',['snowflake','penguin'],0],
['Garden','#dff2cf','#9bcf8e','leaves','round',['daisy','ladybird'],0],['Heart parade','#ffc4d3','#ff7f9f','hearts','scallop',['hearts','bunny'],0],['Tea time','#f7e3d0','#c98f6a','checks','round',['macaron','pudding'],0],['Sea breeze','#c6ecf0','#67bfcf','waves','round',['shell','seal'],0],
['Harvest','#ffdfb0','#e98b52','leaves','stamp',['mushroom','hedgehog'],0],['Little star','#fff3b8','#ffcc4d','stars','cloud',['star','unicorn'],0],['Bubble bath','#dff1fb','#9fd0ee','bubbles','cloud',['duck','bear'],0],['Notebook page','#fffdf5','#a9cdfb','lines','round',['w_today'],150],
['Boba cafe','#f0d6bf','#7b4a3c','pearls','round',['boba','panda'],0],['Spooky sweet','#cbb6ee','#6b4f98','bats','scallop',['ghost','lollipop'],0],['Royal','#f9dfa0','#d79a3a','diamonds','scallop',['d_crown','lion'],0],['Cherry blossom','#ffe6ee','#ff9fbd','petals','round',['sushi','dango'],0],
['Space trip','#2f3a68','#a9cdfb','planets','stamp',['planet','w_wow'],0],['Rainbow','#fff','#ff8fa6','rainbow','round',['rainbow','sparkles'],0]];
const WID=1600,HEI=1200;
const rnd=s=>()=>(s=(s*16807)%2147483647)/2147483647;
function pattern(k,a,b,r){const o=[];const scat=(n,fn)=>{for(let y=40;y<HEI;y+=n)for(let x=40+((y/n|0)%2)*n/2;x<WID;x+=n)o.push(fn(x,y,r))};
 const grid=(w,h,fn)=>{for(let y=0;y<HEI;y+=h)for(let x=0;x<WID;x+=w)o.push(fn(x,y,(x/w|0),(y/h|0)))};
 ({none(){},dots(){scat(56,(x,y)=>C(x,y,11,b,'none',0))},gingham(){grid(50,50,(x,y,i,j)=>(i%2||j%2)?`<rect x="${x}" y="${y}" width="50" height="50" fill="${b}" opacity="${i%2&&j%2?.95:.45}"/>`:'')},
 stars(){scat(70,(x,y,r)=>at(x+r()*16,y+r()*16,.22+r()*.22,P(poly(5,44,24),b,'none',0),r()*60))},stripes(){for(let x=-HEI;x<WID;x+=76)o.push(`<path d="M${x} 0L${x+38} 0L${x+38+HEI} ${HEI}L${x+HEI} ${HEI}Z" fill="${b}" opacity=".7"/>`)},
 clouds(){scat(130,(x,y)=>at(x,y,.42,P('M-62 50C-104 50-104-6-62-8C-62-54-6-66 12-34C40-58 84-34 70 0C104 4 100 50 64 50Z',b,'none',0)))},film(){for(let x=26;x<WID;x+=80)for(const y of [26,HEI-74])o.push(R(x,y,46,48,10,b,'none',0))},
 airmail(){const n=22;for(let i=0;i<70;i++){const c=i%2?'#8ec8f2':b;for(const y of [0,HEI-34])o.push(`<path d="M${i*n*2} ${y}l${n} 0l-16 34l-${n} 0Z" fill="${c}"/>`);for(const x of [0,WID-34])o.push(`<path d="M${x} ${i*n*2}l34-16l0 ${n}l-34 16Z" fill="${c}"/>`)}},
 wood(){for(let y=0;y<HEI;y+=60){o.push(`<path d="M0 ${y}H${WID}" stroke="${b}" stroke-width="6"/>`);for(let i=0;i<7;i++){const x=r()*WID;o.push(`<path d="M${x} ${y+18+r()*24}q60-9 120 0" stroke="${b}" stroke-width="4" fill="none"/>`)}}},
 lace(){scat(74,(x,y)=>[0,72,144,216,288].map(q=>G(`translate(${x} ${y}) rotate(${q})`,E(0,-15,8,12,b,'none',0))).join('')+C(x,y,6,a,'none',0))},bubbles(){scat(84,(x,y,r)=>{const s=14+r()*22;return C(x+r()*20,y+r()*20,s,'#ffffff60',b,5)+C(x+r()*4-s*.3+10,y-s*.3+8,s*.2,'#fff','none',0)})},
 rain(){scat(62,(x,y)=>P(`M${x} ${y}l-12 30`,'none',b,8))},confetti(){const c=[b,'#8ec8f2','#ffcf57','#a5e0b5','#c5b0f5'];scat(50,(x,y,r)=>at(x+r()*20,y+r()*20,1,R(-11,-5,22,10,5,c[r()*5|0],'none',0),r()*180))},
 paws(){scat(104,(x,y,r)=>at(x,y,.9,E(0,8,15,12,b,'none',0)+[-17,-6,6,17].map((q,i)=>E(q,i%3?-13:-4,5,7,b,'none',0)).join(''),r()*60-30))},snow(){scat(58,(x,y,r)=>C(x+r()*20,y+r()*20,5+r()*9,b,'none',0))},
 leaves(){scat(84,(x,y,r)=>at(x+r()*14,y+r()*14,.72,P('M0 30C-22 12-20-18 0-32C20-18 22 12 0 30Z',b,'none',0)+P('M0 26L0-18','none',a,4),r()*360))},hearts(){scat(76,(x,y,r)=>at(x,y,.36+r()*.2,P(HEART,b,'none',0),r()*40-20))},
 checks(){grid(64,64,(x,y,i,j)=>(i+j)%2?`<rect x="${x}" y="${y}" width="64" height="64" fill="${b}" opacity=".5"/>`:'')},waves(){for(let y=20;y<HEI;y+=46)o.push(`<path d="M0 ${y}${'q20-24 40 0t40 0'.repeat(21)}" fill="none" stroke="${b}" stroke-width="8"/>`)},
 lines(){for(let y=44;y<HEI;y+=46)o.push(`<path d="M0 ${y}H${WID}" stroke="${b}" stroke-width="5"/>`);o.push(`<path d="M76 0V${HEI}" stroke="#ff9fb0" stroke-width="6"/>`)},pearls(){scat(64,(x,y,r)=>C(x+r()*12,y+r()*12,15,b,'none',0)+C(x-2,y-2,4,'#ffffff90','none',0))},
 bats(){scat(120,(x,y,r)=>at(x,y,.62,mir(P('M0-8L-10-22L-14-8Q-40-26-62 0Q-44-4-36 12Q-22 2 0 20Z',b,'none',0)),r()*40-20))},diamonds(){scat(60,(x,y)=>P(`M${x} ${y-24}l17 24l-17 24l-17-24Z`,b,'none',0))},
 petals(){scat(92,(x,y,r)=>at(x+r()*16,y+r()*16,.5+r()*.25,[0,72,144,216,288].map(q=>G(`rotate(${q})`,E(0,-25,14,20,b,'none',0))).join('')+C(0,0,9,'#fff3b8','none',0),r()*70))},planets(){scat(110,(x,y,r)=>r()>.5?C(x,y,18,b,'none',0)+E(x,y,32,8,'none','#ffe48a',5,-20):at(x,y,.3,`<path d="M0-40Q5-5 40 0Q5 5 0 40Q-5 5-40 0Q-5-5 0-40Z" fill="#fff3b8"/>`))},
 rainbow(){['#ff8fa6','#ffc078','#ffe588','#a5e0b5','#a9cdfb','#c9b4f6'].forEach((c,i)=>o.push(R(i*17,i*17,WID-i*34,HEI-i*34,60-i*6,c,'none',0)))}})[k]();return o.join('')}
function frame([,a,b,pat,edge,corners,lip],n){const m=104,x0=m,y0=m-(lip?24:0),x1=WID-m,y1=HEI-m-(lip?lip-60:0),w=x1-x0,h=y1-y0;let d;
 const run=(u,v,nn,bulge)=>{let s='';for(let i=1;i<=nn;i++){const p=[u[0]+(v[0]-u[0])*i/nn,u[1]+(v[1]-u[1])*i/nn];const q=Math.hypot(v[0]-u[0],v[1]-u[1])/nn*bulge;s+=`A${q} ${q} 0 0 ${edge=='stamp'?1:0} ${p[0]} ${p[1]}`}return s};
 if(edge=='round')d=`M${x0+36} ${y0}H${x1-36}Q${x1} ${y0} ${x1} ${y0+36}V${y1-36}Q${x1} ${y1} ${x1-36} ${y1}H${x0+36}Q${x0} ${y1} ${x0} ${y1-36}V${y0+36}Q${x0} ${y0} ${x0+36} ${y0}Z`;
 else{const k=edge=='cloud'?[7,5]:(edge=='stamp'?[30,21]:[20,14]);d=`M${x0} ${y0}`+run([x0,y0],[x1,y0],k[0],.55)+run([x1,y0],[x1,y1],k[1],.55)+run([x1,y1],[x0,y1],k[0],.55)+run([x0,y1],[x0,y0],k[1],.55)+'Z'}
 const outer=edge=='stamp'||pat=='film'?0:44;
 const body=`<defs><mask id="m"><rect width="${WID}" height="${HEI}" rx="${outer}" fill="#fff"/><path d="${d}" fill="#000"/></mask><filter id="sh" x="-10%" y="-10%" width="120%" height="120%"><feDropShadow dx="0" dy="6" stdDeviation="9" flood-color="#4a2438" flood-opacity=".38"/></filter></defs>
 <g filter="url(#sh)"><g mask="url(#m)"><rect width="${WID}" height="${HEI}" fill="${a}"/>${pattern(pat,a,b,rnd(n*77+5))}</g></g><path d="${d}" fill="none" stroke="#fffdf8" stroke-width="13"/><path d="${d}" fill="none" stroke="${b=='#ffffff'?'#e8a9bb':b}" stroke-width="5" opacity=".9"/>`;
 const spots=[[x1-34,y1-26,8],[x0+34,y0+40,-10]];
 return body+corners.map((c,i)=>at(spots[i][0],spots[i][1],1.02,`<g filter="url(#cut)">${S[c]}</g>`,spots[i][2])).join('')}
const CUT='<filter id="cut" x="-30%" y="-30%" width="160%" height="160%"><feMorphology in="SourceAlpha" operator="dilate" radius="7" result="o"/><feGaussianBlur in="o" stdDeviation="1.2" result="o2"/><feComponentTransfer in="o2" result="o3"><feFuncA type="linear" slope="3" intercept="-1"/></feComponentTransfer><feFlood flood-color="#fffdfb"/><feComposite in2="o3" operator="in" result="w"/><feDropShadow in="w" dx="0" dy="3" stdDeviation="3" flood-color="#4a2438" flood-opacity=".3" result="s"/><feMerge><feMergeNode in="s"/><feMergeNode in="w"/><feMergeNode in="SourceGraphic"/></feMerge></filter>';
(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:WID,height:HEI}});
 const font=fs.readFileSync(__dirname+'/../ui/type/Fraunces_700Bold.ttf').toString('base64');
 await p.setContent(`<style>@font-face{font-family:Fraunces;font-weight:700;src:url(data:font/ttf;base64,${font})}body{margin:0;background:none}#a{line-height:0;display:block}</style><span style="font:700 9px Fraunces">a</span><div id="a"></div>`);await p.evaluate(()=>document.fonts.ready);
 const shot=async(svg,w,h,f)=>{await p.evaluate(s=>{document.body.innerHTML='<div id="a">'+s+'</div>'},svg);await p.screenshot({path:`${OUT}/${f}.png`,omitBackground:true,clip:{x:0,y:0,width:w,height:h}})};
 for(const k in S)await shot(`<svg width="256" height="256" viewBox="-136 -136 272 272"><defs>${CUT}</defs><g filter="url(#cut)">${S[k]}</g></svg>`,256,256,'sticker_'+k);
 for(let i=0;i<F.length;i++)await shot(`<svg width="${WID}" height="${HEI}"><defs>${CUT}</defs>${frame(F[i],i+1)}</svg>`,WID,HEI,'photo_'+i);
 fs.writeFileSync(`${OUT}/names.json`,JSON.stringify({stickers:Object.keys(S),frames:F.map(f=>f[0])}));await b.close()})();
