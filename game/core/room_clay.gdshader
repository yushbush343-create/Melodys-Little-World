shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

// Private room art only. Never assigned to My Melody or catalog.
uniform vec4 albedo_multiplier : source_color = vec4(1.0);
uniform sampler2D source_albedo : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool use_vertex_palette = true;
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}
void fragment() {
	vec3 source = albedo_multiplier.rgb * texture(source_albedo, UV).rgb;
	if (use_vertex_palette) {
		source *= COLOR.rgb;
	}
	float luma = dot(source, vec3(0.299, 0.587, 0.114));
	float high = max(source.r, max(source.g, source.b));
	float low = min(source.r, min(source.g, source.b));
	float chroma = high - low;
	// Warm fired rose, muted sage, soft terracotta, buttery cream.
	vec3 clay = vec3(0.89, 0.56, 0.48);
	if (source.g > source.r * 1.03) {
		clay = vec3(0.52, 0.68, 0.52);
	} else if (source.b > source.r * 1.03) {
		clay = vec3(0.59, 0.62, 0.72);
	} else if (source.g > source.r * 0.76 && source.b < source.g * 0.78) {
		clay = vec3(0.87, 0.70, 0.47);
	}
	// Preserve the original painted lightness hierarchy, soften hue and saturation.
	clay += vec3(luma - dot(clay, vec3(0.299, 0.587, 0.114)));
	vec3 neutral = vec3(luma + 0.032, luma + 0.006, luma - 0.025);
	vec3 target = mix(neutral, clay, smoothstep(0.03, 0.30, chroma));
	vec3 tinted = mix(source, target, 0.68);
	// Small stationary clay speckling; no displaced vertices or texture allocation.
	vec3 cell = floor(local_position * 88.0);
	float grain = fract(52.9829189 * fract(dot(cell, vec3(0.06711056, 0.00583715, 0.07891621))));
	ALBEDO = clamp(tinted * 0.91 + vec3(0.015) + (grain - 0.5) * 0.021, 0.0, 1.0);
	ROUGHNESS = 0.86;
	SPECULAR = 0.22;
	METALLIC = 0.0;
}
