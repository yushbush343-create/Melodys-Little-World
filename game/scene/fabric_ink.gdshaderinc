// Physical ink printed over the authored fabric. No ALPHA output: blank cells
// discard, retaining the original base pass exactly (including tone and shine).
uniform sampler2D tile_atlas : source_color, filter_nearest, repeat_disable;
uniform sampler2D vertex_slots : filter_nearest, repeat_disable;
uniform int slot_width = 256;
uniform vec4 tile_repeats = vec4(2.0);
uniform vec3 region_origins[4];
uniform vec3 region_sizes[4];
uniform float fabric_roughness = 0.94;
uniform float fabric_specular = 0.18;
uniform float fabric_clearcoat = 0.0;

varying flat int tile_slot;
varying vec3 cloth_position;
varying vec3 cloth_normal;

void vertex() {
	int index = VERTEX_ID;
	tile_slot = int(round(texelFetch(vertex_slots, ivec2(index % slot_width, index / slot_width), 0).r * 255.0));
	cloth_position = VERTEX;
	cloth_normal = NORMAL;
}

void fragment() {
	if (tile_slot < 1 || tile_slot > 4) { discard; }
	int region = tile_slot - 1;
	vec3 pos = cloth_position - region_origins[region];
	vec3 size = region_sizes[region];
	vec3 n = abs(cloth_normal);
	vec2 plane;
	vec2 extent;
	// Pick the dominant local normal, so top, face and side panels all carry
	// a square motif even after the player rotates the item or opens a drawer.
	if (n.y >= n.x && n.y >= n.z) {
		plane = pos.xz;
		extent = size.xz;
	} else if (n.z >= n.x) {
		plane = vec2(pos.x, -pos.y);
		extent = size.xy;
	} else {
		plane = vec2(pos.z, -pos.y);
		extent = size.zy;
	}
	// Fit a whole square tile into the shorter visible axis of this region.
	// Along a long panel the pattern repeats instead of stretching the artwork.
	float span = min(extent.x, extent.y);
	if (span < 0.001) { span = max(max(extent.x, extent.y), 0.001); }
	vec2 cell = floor(fract((plane / span) * tile_repeats[region]) * 16.0);
	vec2 at = (vec2(float(region * 16), 0.0) + cell + 0.5) / vec2(64.0, 16.0);
	vec4 ink = texture(tile_atlas, at);
	if (ink.a < 0.5) { discard; }
	ALBEDO = ink.rgb;
	ROUGHNESS = fabric_roughness;
	SPECULAR = fabric_specular;
	CLEARCOAT = fabric_clearcoat;
	CLEARCOAT_ROUGHNESS = 0.38;
}
