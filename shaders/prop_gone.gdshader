shader_type canvas_item;
// A prop for someone who's gone (M1-41b): every other pixel of its fill turns to paper, a fixed
// checker on the art's own pixel grid. Its outline (the darkest pixels) stays, so the thing is
// still there, just washed out. Output is always a palette colour or the art's own colour.

uniform vec4 paper : source_color = vec4(1.0, 0.886, 0.761, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	ivec2 p = ivec2(floor(UV / TEXTURE_PIXEL_SIZE));
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	if (c.a > 0.5 && lum > 0.2 && ((p.x + p.y) & 1) == 0) {
		c.rgb = paper.rgb;
	}
	COLOR = c;
}
