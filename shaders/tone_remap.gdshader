shader_type canvas_item;
// The mood grade (M2-01). Everything drawn so far is read back from the screen, each pixel is
// matched to the nearest of the 32 palette colours, and that index is looked up in the current
// mood's table (scripts/ui/tone.gd). So the whole picture, art and UI alike, changes light with
// her mood, and every pixel is still exactly one of 32 colours. A change of mood dissolves in
// 4x4 blocks (ordered threshold, no blending).

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform vec3 pal[32];
uniform vec3 lut[32];
uniform vec3 old_lut[32];
uniform float swap = 1.0;          // 0 = old table everywhere, 1 = new table everywhere
uniform bool enabled = true;

float bayer4(ivec2 p) {
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[(p.y & 3) * 4 + (p.x & 3)]) + 0.5) / 16.0;
}

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	if (!enabled) {
		COLOR = vec4(c, 1.0);
	} else {
		int best = 0;
		float bd = 1e9;
		for (int i = 0; i < 32; i++) {
			vec3 d = c - pal[i];
			float e = dot(d, d);
			if (e < bd) { bd = e; best = i; }
		}
		ivec2 p = ivec2(floor(FRAGCOORD.xy));
		COLOR = vec4(bayer4(p / 4) < swap ? lut[best] : old_lut[best], 1.0);
	}
}
