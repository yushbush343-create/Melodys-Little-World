shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

// Satin lacquered miniature furniture, softly burnished wood and matte cloth.
// Only renderer material finish changes. Original authored geometry and
// assigned fabric texture remain untouched.
uniform vec4 albedo_multiplier : source_color = vec4(1.0);
uniform sampler2D source_albedo : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_vertex_palette = true;
varying vec3 object_position;

void vertex() {
	object_position=VERTEX;
}

void fragment() {
	vec3 source = albedo_multiplier.rgb * texture(source_albedo, UV).rgb;
	if (use_vertex_palette) {
		source *= COLOR.rgb;
	}
	float lum=dot(source,vec3(0.299,0.587,0.114));
	float saturation=max(source.r,max(source.g,source.b))-min(source.r,min(source.g,source.b));
	// The room uses a single baked vertex-colour material, so derive gentle
	// finish cues from its existing warm wood / light ceramic / coloured cloth.
	float honey=smoothstep(0.66,0.80,source.g/max(source.r,0.001))
		*(1.0-smoothstep(0.76,0.90,source.b/max(source.g,0.001)))
		*smoothstep(0.08,0.18,source.r-source.b);
	float cream=(1.0-smoothstep(0.12,0.30,saturation))*smoothstep(0.60,0.87,lum);
	float lacquer=max(honey*0.85,cream);
	// Fine stationary toy turning marks on amber timber only. Small amplitude
	// prevents artificial striping at mobile scale.
	float grain=sin(object_position.z*94.0+sin(object_position.x*12.0)*0.65+object_position.y*7.0);
	vec3 tinted=mix(source,source*vec3(0.92,0.94,0.91),0.55);
	ALBEDO=clamp(tinted*(0.88+0.08*lum)+vec3(0.018)+vec3(grain*0.012*honey),0.0,1.0);
	ROUGHNESS=mix(0.72,0.37,lacquer);
	SPECULAR=mix(0.30,0.46,lacquer);
	METALLIC=0.0;
}
