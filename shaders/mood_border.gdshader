shader_type canvas_item;
// Mood frame. Fills the room around the monitor with the mood ramp
// (palette mood_0 teal -> mood_7 rot-black). Every output pixel is one of the 8 ramp colours:
// in-between values are ordered-dithered (4x4 Bayer) between two neighbouring ramp entries,
// so the frame stays palette-exact at any mood.
//
// Below ~55% mood a rot mask (mood_noise texture) creeps in from the screen edges toward the
// monitor; at the bottom it pulses like a slow heartbeat. mood = 0 is solid rot-black.

uniform float mood : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D ramp : filter_nearest;                          // 8x1, mood_ramp.png
uniform sampler2D rot_noise : filter_nearest, repeat_enable;      // 64x64, mood_noise.png
uniform vec2 rect_size = vec2(640.0, 360.0);
uniform vec2 focus = vec2(240.0, 160.0);   // centre of the monitor; rot avoids it longest
uniform float collapse = 0.0;              // 0..1, used by the ending to drown everything

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int i = x + y * 4;
	// 4x4 Bayer matrix, normalised to (0,1)
	float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
	                        3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

float lum(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 px = floor(UV * rect_size);
	float stress = 1.0 - mood;

	// slow-drifting noise, sampled per pixel
	float n = lum(texture(rot_noise, (px + vec2(TIME * 1.5, TIME * 0.7)) / 64.0).rgb);
	float n2 = lum(texture(rot_noise, (px * 0.5 - vec2(TIME * 0.6, 0.0)) / 64.0).rgb);

	// base position on the ramp: 0 (teal) .. 6 (blood)
	float pos = stress * 6.2;
	pos += (n - 0.5) * 0.55 * (0.25 + stress);

	// rot creep: distance from the monitor centre, normalised
	float d = length((px - focus) / rect_size);
	float creep = clamp((stress - 0.45) * 2.2, 0.0, 1.0);
	float heartbeat = pow(max(0.0, sin(TIME * mix(1.2, 3.6, creep))), 12.0) * creep;
	float reach = creep * 0.75 + heartbeat * 0.06;
	float rot = smoothstep(0.0, 0.18, d - (0.62 - reach) + (n2 - 0.5) * 0.25) * creep;
	pos += rot * 3.5;

	pos = mix(pos, 7.0, clamp(collapse, 0.0, 1.0));
	pos = clamp(pos, 0.0, 7.0);

	float base = floor(pos);
	float idx = min(base + step(bayer4(px), pos - base), 7.0);
	COLOR = texture(ramp, vec2((idx + 0.5) / 8.0, 0.5));
}
