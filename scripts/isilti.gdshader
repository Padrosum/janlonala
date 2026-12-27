shader_type canvas_item;
// Dünya görüntüsünün üstünden geçer (arayüze değmez): ısı ve patlama bükülmesi, ışıma, bölgenin renk tonu, kenar kararması.
uniform float guc = 0.55;
uniform float esik = 0.7;
uniform float kenar = 0.34;
uniform vec4 dalga[4];         // oyun pikseli: x, y, yarıçap, şiddet
uniform int dalga_n = 0;
uniform vec4 isi[8];           // x, y, yarıçap, şiddet
uniform int isi_n = 0;
uniform vec3 golge_ton = vec3(1.0);
uniform vec3 isik_ton = vec3(1.0);

vec3 parlak(sampler2D t, vec2 uv) {
	vec3 c = texture(t, uv).rgb;
	return c * smoothstep(esik, 1.0, max(c.r, max(c.g, c.b)));
}
void fragment() {
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 kay = vec2(0.0);
	for (int i = 0; i < dalga_n; i++) {
		vec2 f = p - dalga[i].xy;
		float u = length(f);
		kay -= f / max(u, 1.0) * dalga[i].w * smoothstep(12.0, 0.0, abs(u - dalga[i].z));
	}
	for (int i = 0; i < isi_n; i++) {
		vec2 f = (p - isi[i].xy + vec2(0.0, isi[i].z * 0.5)) / isi[i].z;          // sıcak hava yukarı çıkar
		kay.x += sin(p.y * 0.55 + TIME * 8.0 + sin(p.x * 0.2 + TIME * 3.0)) * isi[i].w * smoothstep(1.0, 0.2, length(f));
	}
	kay = floor(kay + 0.5) * TEXTURE_PIXEL_SIZE;          // bükülme de tam piksel
	vec3 c = texture(TEXTURE, UV + kay).rgb;
	vec2 uv = (p + 0.5) * TEXTURE_PIXEL_SIZE + kay;
	vec3 b = vec3(0.0);
	for (int i = 0; i < 6; i++) {
		vec2 y = vec2(cos(float(i) * 1.0472), sin(float(i) * 1.0472)) * TEXTURE_PIXEL_SIZE;
		vec2 z = vec2(y.x * 0.866 - y.y * 0.5, y.y * 0.866 + y.x * 0.5);
		b += parlak(TEXTURE, uv + y * 2.0) * 0.5 + parlak(TEXTURE, uv + z * 5.0) * 0.3 + parlak(TEXTURE, uv + y * 9.0) * 0.2;
	}
	c += b / 6.0 * guc * (1.0 - c);
	c *= mix(golge_ton, isik_ton, smoothstep(0.04, 0.55, dot(c, vec3(0.3, 0.59, 0.11))));
	vec2 k = UV - 0.5;
	c *= 1.0 - kenar * smoothstep(0.18, 0.62, dot(k, k) * 1.25);
	COLOR = vec4(c, 1.0);
}
