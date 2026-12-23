shader_type canvas_item;
render_mode unshaded;
// Av Ormanı'nın sisi: oyuncunun ve meşalelerin çevresi açık kalır.
uniform vec2 kose;
uniform vec2 boy = vec2(480.0, 270.0);
uniform vec2 oyuncu;
uniform vec2 isik[8];
uniform int adet = 0;
uniform float guc = 1.0;
uniform vec4 renk : source_color = vec4(0.24, 0.33, 0.33, 1.0);

float rast(vec2 p) { return fract(sin(dot(mod(p, 97.0), vec2(12.9898, 78.233))) * 437.585); }
float bulut(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rast(i), rast(i + vec2(1.0, 0.0)), f.x), mix(rast(i + vec2(0.0, 1.0)), rast(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 w = floor(kose + UV * boy);
	float n = bulut(w / 40.0 + vec2(TIME * 0.18, TIME * 0.07)) * 0.6 + bulut(w / 17.0 - vec2(TIME * 0.14, 0.0)) * 0.4;
	float a = smoothstep(58.0, 140.0, distance(w, oyuncu) + (n - 0.5) * 46.0);
	for (int i = 0; i < adet; i++) a *= 0.25 + 0.75 * smoothstep(26.0, 84.0, distance(w, isik[i]));
	a *= guc * (0.58 + 0.34 * n);
	COLOR = vec4(renk.rgb * (0.8 + 0.4 * n), floor(a * 9.0 + 0.5) / 9.0);
}
