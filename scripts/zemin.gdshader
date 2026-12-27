shader_type canvas_item;
// Karolar: taşın ışığa bakan kenarı parlar, arkası kararır; ıslak yerler ışığı geri verir. İki ayar da 0 iken düz ışık.
uniform float kabart = 0.0;
uniform float islak = 0.0;
varying vec2 yer;
varying float su;

float rast(vec2 p) { return fract(sin(dot(mod(p, 97.0), vec2(12.9898, 78.233))) * 437.585); }
float bulut(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rast(i), rast(i + vec2(1.0, 0.0)), f.x), mix(rast(i + vec2(0.0, 1.0)), rast(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() { yer = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec2 p = floor(yer);
	su = islak * smoothstep(0.5, 0.72, bulut(p / 34.0) * 0.7 + bulut(p / 11.0) * 0.3);
	COLOR.rgb *= 1.0 - su * 0.22;          // ıslak taş koyulaşır
}
void light() {
	vec2 f = LIGHT_POSITION.xy - LIGHT_VERTEX.xy;
	float u = length(f);
	float d = dot(NORMAL.xy, f / max(u, 0.001)) * smoothstep(2.0, 26.0, u);
	vec3 l = LIGHT_COLOR.rgb * LIGHT_ENERGY;
	LIGHT = vec4(COLOR.rgb * l * clamp(1.0 + kabart * d, 0.35, 2.0) + l * su * (0.05 + 0.5 * max(d, 0.0)), LIGHT_COLOR.a);
}
