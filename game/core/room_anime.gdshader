shader_type spatial;
render_mode diffuse_toon, specular_disabled, cull_back;

// Original room palettes and fabric textures, reinterpreted as clean painted
// pastel animation cels. No outlines, geometry expansion or texture swaps.
uniform vec4 albedo_multiplier : source_color = vec4(1.0);
uniform sampler2D source_albedo : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_vertex_palette = true;

void fragment() {
	vec3 source = albedo_multiplier.rgb * texture(source_albedo, UV).rgb;
	if (use_vertex_palette) {
		source *= COLOR.rgb;
	}
	float value = dot(source, vec3(0.299,0.587,0.114));
	float spread = max(source.r,max(source.g,source.b))-min(source.r,min(source.g,source.b));
	// Soft berry/lavender, pale mint and sunny cream; preserve painted value
	// hierarchy so wall mouldings, quilt seams and decor remain readable.
	vec3 palette = vec3(0.97,0.70,0.81);
	if (source.g>source.r*1.03) {
		palette=vec3(0.66,0.88,0.80);
	} else if (source.b>source.r*1.03) {
		palette=vec3(0.74,0.77,0.95);
	} else if (source.g>source.r*0.72 && source.b<source.g*0.80) {
		palette=vec3(1.0,0.86,0.61);
	}
	float aim=clamp(value*0.86+0.105,0.0,1.0);
	palette+=vec3(aim-dot(palette,vec3(0.299,0.587,0.114)));
	vec3 pale=mix(vec3(aim+0.02,aim+0.005,aim+0.026),palette,smoothstep(0.05,0.35,spread));
	ALBEDO=clamp(mix(source,pale,0.64),0.0,1.0);
	ROUGHNESS=0.95;
	METALLIC=0.0;
}
