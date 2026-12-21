shader_type canvas_item;
// Five inks (M2-03). Everything drawn so far is read back from the screen and matched to the
// nearest of the 32 palette colours; each of those is one ink, or two of them in a fixed
// screentone (scripts/ui/tone.gd ROLES). The inks come from the current mood's set, so the whole
// picture is only ever ink, paper, a mid tone, an accent and a second colour, plus one soft ink
// for small text. A change of mood dissolves in 4x4 blocks: no blending, ever.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform vec3 pal[32];
uniform ivec3 roles[32];           // ink a, ink b, pattern
uniform vec3 inks[6];
uniform vec3 old_inks[6];
uniform float swap = 1.0;          // 0 = old set everywhere, 1 = new set everywhere
uniform bool enabled = true;

// patterns: 0 solid a, 1 checker, 2 b dots on a (1 in 4), 3 b dots on a (1 in 8)
int pick(ivec3 r, ivec2 p) {
	bool even = (p.x & 1) == 0 && (p.y & 1) == 0;
	bool b = (r.z == 1 && ((p.x + p.y) & 1) == 0) || (r.z == 2 && even)
		|| (r.z == 3 && even && (((p.x >> 1) + (p.y >> 1)) & 1) == 0);
	return b ? r.y : r.x;
}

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
		int k = pick(roles[best], p);
		COLOR = vec4(bayer4(p / 4) < swap ? inks[k] : old_inks[k], 1.0);
	}
}
