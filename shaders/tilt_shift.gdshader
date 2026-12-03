shader_type canvas_item;
// Miniatura: arriba y abajo se desenfocan y se satura el color, como una maqueta.
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float strength = 0.6;
void fragment() {
	float edge = smoothstep(0.25, 0.5, abs(SCREEN_UV.y - 0.5)) * strength;
	vec2 px = SCREEN_PIXEL_SIZE * (1.0 + edge * 5.0);
	vec3 c = vec3(0.0);
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			c += texture(screen_tex, SCREEN_UV + vec2(float(i), float(j)) * px).rgb;
		}
	}
	c /= 9.0;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 1.0 + 0.35 * strength);
	COLOR = vec4(c, 1.0);
}
