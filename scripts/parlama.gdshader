shader_type canvas_item;
// Vuruş parlaması, renk tonu ve ölürken erime.
uniform vec4 renk : source_color = vec4(1.0);
uniform float parla : hint_range(0.0, 1.0) = 0.0;
uniform float erime : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	float n = fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
	if (n < erime) c.a = 0.0;
	c.rgb = mix(c.rgb, renk.rgb, parla);
	COLOR = c * COLOR;
}
