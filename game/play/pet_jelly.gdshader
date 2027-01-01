shader_type spatial;
render_mode blend_mix, depth_draw_always, diffuse_burley, specular_schlick_ggx;
uniform vec3 fur : source_color = vec3(1.0);
uniform vec3 belly : source_color = vec3(1.0);
uniform vec3 mark : source_color = vec3(.6);
uniform vec3 blush : source_color = vec3(.98,.50,.62);
uniform float glow = 0.0;
uniform float foam = 0.0;
uniform float happy = 0.0;
uniform float seen = 1.0;
void fragment(){
	vec3 base=mix(mix(fur,belly,COLOR.r),mark,COLOR.g);
	base=mix(base,blush,COLOR.b*(.6+.3*happy));
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.2);
	ALBEDO=mix(base,vec3(1.),foam*.3);
	ALPHA=clamp(mix(.72,.98,rim)+COLOR.b*.2,0.,1.)*seen;
	ROUGHNESS=.12;
	SPECULAR=.6;
	EMISSION=base*(.10+rim*.35+glow*.35);
}
