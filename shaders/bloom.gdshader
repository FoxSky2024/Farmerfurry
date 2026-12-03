shader_type canvas_item;
// Resplandor: las zonas brillantes se desparraman suavemente (farolillo, luciernagas, rayos).
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float strength = 0.6;
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * 3.0;
	vec3 base = texture(screen_tex, SCREEN_UV).rgb;
	vec3 glow = vec3(0.0);
	for (int i = -2; i <= 2; i++) {
		for (int j = -2; j <= 2; j++) {
			vec3 c = texture(screen_tex, SCREEN_UV + vec2(float(i), float(j)) * px).rgb;
			glow += max(c - vec3(0.62), vec3(0.0));
		}
	}
	COLOR = vec4(base + glow / 25.0 * 5.0 * strength, 1.0);
}
