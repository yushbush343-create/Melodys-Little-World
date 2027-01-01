shader_type canvas_item;

// Grade the photo only; stickers, frames and lettering keep their original ink.
uniform vec3 tint : source_color = vec3(1.0);
uniform float much = 0.0;
uniform float sat = 1.0;
uniform float brightness = 1.0;
uniform float edge = 0.0;

void fragment() {
	vec4 photo = texture(TEXTURE, UV);
	vec3 color = photo.rgb * brightness;
	float luminance = dot(color, vec3(0.30, 0.59, 0.11));
	color = mix(vec3(luminance), color, sat);
	color = mix(color, tint * (0.35 + 0.75 * luminance), much);
	float vignette = smoothstep(0.45, 0.95, length((UV - 0.5) * vec2(1.15, 1.0) * 1.35));
	COLOR = vec4(color * (1.0 - edge * vignette), photo.a);
}
