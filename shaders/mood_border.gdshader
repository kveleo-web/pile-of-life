shader_type canvas_item;
// Mood frame, drawn over the outer rim of the monitor bezel and a short glow on the wall around it.
// The room itself stays calm (see backdrop.gd); only this band carries the mood.
// Colour walks the mood ramp (mood_ramp.png: teal -> slate -> bruise -> amber -> blood -> rot-black)
// with smooth interpolation, no dither.
// Below ~45% mood the band thickens, rot veins (rot_noise) crawl outward and it pulses with a
// heartbeat. `collapse` 0..1 lets the rot swallow the whole room for the ending.

uniform float mood : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D ramp : filter_nearest;                          // 8x1
uniform sampler2D rot_noise : filter_nearest, repeat_enable;      // 64x64
uniform vec2 rect_size = vec2(640.0, 360.0);
uniform vec4 monitor = vec4(8.0, 6.0, 460.0, 300.0);              // x, y, w, h
uniform float band = 4.0;                                         // px of bezel that carry colour
uniform float collapse = 0.0;
uniform int part = 0;    // 0 both, 1 band + ending flood (in front of the bezel), 2 wall glow (behind)

vec3 ramp_at(float pos) {
	pos = clamp(pos, 0.0, 7.0);
	float a = floor(pos);
	vec3 c0 = texture(ramp, vec2((a + 0.5) / 8.0, 0.5)).rgb;
	vec3 c1 = texture(ramp, vec2((min(a + 1.0, 7.0) + 0.5) / 8.0, 0.5)).rgb;
	return mix(c0, c1, fract(pos));
}

float sd_box(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 px = floor(UV * rect_size) + 0.5;
	float stress = 1.0 - mood;
	vec2 c = monitor.xy + monitor.zw * 0.5;
	float d = sd_box(px - c, monitor.zw * 0.5, 3.0);    // <0 inside the bezel

	float n = texture(rot_noise, px / 64.0 + vec2(TIME * 0.02, TIME * 0.011)).r;
	float creep = clamp((stress - 0.55) * 2.4, 0.0, 1.0);
	float beat = pow(max(0.0, sin(TIME * mix(1.1, 3.4, creep))), 14.0) * creep;

	vec3 col = ramp_at(stress * 6.2 + creep * 0.8);
	float a = 0.0;
	// coloured rim on the bezel itself
	float inner = band + creep * 2.0;
	if (d < 0.0 && d > -inner && part != 2) {
		a = 1.0;
		// one-pixel lighter top edge so the band reads as part of the plastic
		if (d > -1.0) col = mix(col, vec3(1.0), 0.12 * mood);
	}
	// glow on the wall: short and soft when calm, long rotting veins when low
	if (d >= 0.0 && part != 1) {
		float reach = mix(5.0, 22.0, creep) + beat * 6.0;
		float g = exp(-d / reach);
		float veins = smoothstep(0.55, 0.75, n + creep * 0.25 - d / 60.0) * creep * (1.0 - smoothstep(18.0, 46.0, d));
		a = max(g * mix(0.28, 0.6, creep), veins * 0.85);
		// 3 alpha steps keep the glow in pixel-art terms without dithering
		a = floor(a * 6.0) / 6.0;
	}
	// ending: the rot front leaves the bezel and floods the room
	if (collapse > 0.0 && part != 2) {
		col = mix(col, ramp_at(7.0), clamp(collapse * 1.6, 0.0, 1.0));
		if (d >= 0.0) a = max(a, step(d + n * 40.0, collapse * 720.0));
	}
	COLOR = vec4(col, a);
}
