shader_type canvas_item;
render_mode unshaded, blend_add;
// Kan ve suyun yüzü: yakındaki alevlerin uzayan yansıması ve ince parıltılar.
uniform sampler2D maske : filter_nearest;
uniform vec2 boy = vec2(1.0);
uniform vec2 kose;
uniform vec2 alan = vec2(480.0, 270.0);
uniform vec4 isik[8];          // x, y, güç, -
uniform vec3 renk[8];
uniform int adet = 0;
void fragment() {
	vec2 p = floor(kose + UV * alan);
	if (texture(maske, p / 16.0 / boy).r < 0.5) discard;
	float d = sin(p.y * 0.9 + sin(p.x * 0.13 + TIME) * 1.6 + TIME * 1.7);
	vec3 c = vec3(0.0);
	for (int i = 0; i < adet; i++) {
		vec2 f = p - isik[i].xy;
		float en = 5.0 + abs(f.y) * 0.10 + d * 3.0;
		float s = smoothstep(en, en * 0.3, abs(f.x)) * step(0.0, f.y) * exp(-f.y / 70.0);
		s += 0.35 * exp(-dot(f, f) / 5200.0) * step(0.86, d);
		c += renk[i] * isik[i].z * s * 0.32;
	}
	COLOR = vec4(floor(c * 12.0 + 0.5) / 12.0, 1.0);
}
