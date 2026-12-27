shader_type canvas_item;
render_mode unshaded, blend_add;
// Yukarıdan eğik süzülen ışık; yalnız odaların içinde.
uniform sampler2D maske : filter_nearest;
uniform vec2 boy = vec2(1.0);
uniform vec2 kose;
uniform vec2 alan = vec2(480.0, 270.0);
uniform vec4 renk : source_color = vec4(0.8, 0.9, 0.5, 1.0);
uniform float guc = 0.16;
float rast(float x) { return fract(sin(mod(x, 512.0) * 12.9898) * 437.585); }
float gur(float x) { float i = floor(x), f = fract(x); return mix(rast(i), rast(i + 1.0), f * f * (3.0 - 2.0 * f)); }
void fragment() {
	vec2 p = floor(kose + UV * alan);
	if (texture(maske, p / 16.0 / boy).g < 0.5) discard;
	float x = p.x + p.y * 0.55;
	float a = smoothstep(0.62, 0.9, gur(x / 46.0 + TIME * 0.015)) * (0.6 + 0.4 * gur(x / 7.0 - TIME * 0.05));
	a *= 0.35 + 0.65 * smoothstep(0.25, 0.8, gur(p.y / 90.0 + floor(x / 46.0) * 3.7));
	COLOR = vec4(renk.rgb * floor(a * guc * 40.0 + 0.5) / 40.0, 1.0);
}
