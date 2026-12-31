shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Vertex colour says where the belly, markings and blush are; the three
// colours are the player's to change.
uniform vec3 fur : source_color = vec3(1.0);
uniform vec3 belly : source_color = vec3(1.0);
uniform vec3 mark : source_color = vec3(.6);
uniform vec3 blush : source_color = vec3(.98,.55,.60);
uniform float glow = 0.0;
uniform float foam = 0.0;
uniform float happy = 0.0;
varying vec3 spot;
void vertex(){spot=VERTEX;}
float grain(vec3 p){
	vec3 i=floor(p);vec3 f=fract(p);f=f*f*(3.-2.*f);
	vec2 e=vec2(0.,1.);
	#define H(o) fract(sin(dot(i+o,vec3(12.99,78.23,37.72)))*43758.5)
	return mix(mix(mix(H(e.xxx),H(e.yxx),f.x),mix(H(e.xyx),H(e.yyx),f.x),f.y),mix(mix(H(e.xxy),H(e.yxy),f.x),mix(H(e.xyy),H(e.yyy),f.x),f.y),f.z);
}
void fragment(){
	vec3 base=mix(mix(fur,belly,COLOR.r),mark,COLOR.g);
	base=mix(base,blush,COLOR.b*(.5+.35*happy));
	// Short strokes of fur, longer than they are wide.
	float hair=grain(spot*vec3(420.,130.,420.))*.6+grain(spot*vec3(900.,300.,900.))*.4;
	base*=.93+.14*hair;
	base=mix(base,vec3(1.),foam*.35);
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.6);
	ALBEDO=base;
	ROUGHNESS=.86;
	SPECULAR=.18;
	EMISSION=base*(rim*(.22+hair*.14)+glow*(COLOR.g*.9+rim*.5));
}
