shader_type canvas_item;
// Mood frame, pixel lock (M1-10). A thin hard-edged band hugging the bezel, nothing else:
//   outer band  2 px (calm) -> 3 px (strained) -> 4 px (critical, 1-px heartbeat)
//   inner line  1 px on the bezel face, 3 px in from its edge
// Colour steps through the 8-colour mood ramp (palette 24..31) with no blending between steps.
// Alpha is 0 or 1. No glow, no gradient, no noise texture, no stamps on the wall.
// Collapse: blood -> rot-black floods out from the monitor in 4x4-pixel blocks.

uniform float mood : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D ramp : filter_nearest;   // 8x1, palette indices 24..31
uniform vec2 rect_size = vec2(640.0, 360.0);
uniform vec4 monitor = vec4(12.0, 10.0, 464.0, 306.0);
uniform float collapse = 0.0;

vec3 ramp_at(float i) {
	return texture(ramp, vec2((clamp(floor(i), 0.0, 7.0) + 0.5) / 8.0, 0.5)).rgb;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 px = floor(UV * rect_size) + 0.5;            // pixel centre on the 640x360 grid
	vec2 lo = monitor.xy;
	vec2 hi = monitor.xy + monitor.zw;
	// Chebyshev distance to the bezel rectangle: square pixel corners, no rounding
	vec2 o = max(lo - px, px - hi);
	float d = max(o.x, o.y);                            // > 0 outside the bezel, < 0 inside
	float stress = 1.0 - mood;
	// pleasant for longer, then steps quickly into red; blood (6) is reserved for collapse
	float step_i = min(floor(pow(stress, 1.3) * 6.0 + 0.0001), 5.0);
	float crit = step(0.8, stress);
	float beat = crit * step(0.85, fract(TIME * 1.1));  // one 1-px pulse per heartbeat
	float w = 2.0 + step(0.45, stress) + crit + beat;
	vec3 col = ramp_at(step_i);
	float a = 0.0;
	if (d > 0.0 && d <= w) a = 1.0;                      // outer band
	if (d > -4.0 && d <= -3.0) a = 1.0;                  // inner line on the bezel face
	if (collapse > 0.0) {
		col = ramp_at(collapse < 0.5 ? 6.0 : 7.0);
		float front = collapse * 700.0;
		float jag = hash(floor(px / 4.0)) * 24.0;
		if (d > 0.0 && d + jag < front) a = 1.0;
	}
	COLOR = vec4(col, a);
}
