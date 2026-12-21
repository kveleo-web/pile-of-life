shader_type canvas_item;
// Three-ink look (M1-17). Everything drawn so far is read back from the screen, each pixel is
// matched to the nearest of the 32 palette colours, and that colour's role decides what it becomes:
// paper, accent or ink, or a fixed dot pattern of two of them (halftone for the mid tones).
// The three inks come from the current tone set (mood and status, scripts/ui/tone.gd), all
// palette colours, so the output stays on the palette. A set change dissolves in 4x4 blocks
// (ordered threshold, no blending): every pixel is always exactly one palette colour.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform vec3 pal[32];
uniform int roles[32];
uniform vec3 paper = vec3(1.0, 0.886, 0.761);
uniform vec3 accent = vec3(1.0, 0.302, 0.369);
uniform vec3 ink = vec3(0.078, 0.086, 0.129);
uniform vec3 old_paper = vec3(1.0, 0.886, 0.761);
uniform vec3 old_accent = vec3(1.0, 0.302, 0.369);
uniform vec3 old_ink = vec3(0.078, 0.086, 0.129);
uniform float swap = 1.0;          // 0 = old set everywhere, 1 = new set everywhere
uniform bool enabled = true;

// roles: 0 paper, 1 accent, 2 ink, 3 ink/paper checker, 4 ink dots on paper (1 in 4),
//        5 paper dots on ink (1 in 4), 6 accent/paper checker, 7 accent/ink checker,
//        8 accent dots on paper (1 in 4)
int pick(int role, ivec2 p) {
	bool chk = ((p.x + p.y) & 1) == 0;
	bool dot4 = (p.x & 1) == 0 && (p.y & 1) == 0 && (((p.x >> 1) + (p.y >> 1)) & 1) == 0;
	if (role == 0) return 0;
	if (role == 1) return 1;
	if (role == 2) return 2;
	if (role == 3) return chk ? 2 : 0;
	if (role == 4) return dot4 ? 2 : 0;
	if (role == 5) return dot4 ? 0 : 2;
	if (role == 6) return chk ? 1 : 0;
	if (role == 7) return chk ? 1 : 2;
	return dot4 ? 1 : 0;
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
		bool use_new = bayer4(p / 4) < swap;
		vec3 P = use_new ? paper : old_paper;
		vec3 A = use_new ? accent : old_accent;
		vec3 K = use_new ? ink : old_ink;
		COLOR = vec4(k == 0 ? P : (k == 1 ? A : K), 1.0);
	}
}
