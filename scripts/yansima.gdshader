shader_type canvas_item;
render_mode unshaded;
// Ters çevrilmiş gövde: yalnız sıvı hücrelerinde görünür, suyla dalgalanır, ayaktan uzaklaştıkça silinir.
uniform sampler2D maske : filter_nearest;
uniform vec2 boy = vec2(1.0);
uniform float ayak = 0.0;
uniform vec3 renk = vec3(0.6);
varying vec2 yer;
void vertex() { yer = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec2 p = floor(yer);
	float k = floor(sin(p.y * 0.7 + TIME * 3.0) * 1.4 + 0.5);
	vec4 c = texture(TEXTURE, UV + vec2(k * TEXTURE_PIXEL_SIZE.x, 0.0));
	float s = step(0.5, texture(maske, p / 16.0 / boy).r);
	COLOR = vec4(c.rgb * renk, c.a * s * 0.5 * (1.0 - smoothstep(6.0, 42.0, p.y - ayak)));
}
