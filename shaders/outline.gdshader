shader_type canvas_item;
// Contorno: dibuja una linea oscura donde cambia mucho el brillo, estilo dibujo animado.
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float strength = 0.6;
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * 2.0;
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	float a = dot(texture(screen_tex, SCREEN_UV + vec2(px.x, 0.0)).rgb, vec3(0.299, 0.587, 0.114));
	float b = dot(texture(screen_tex, SCREEN_UV + vec2(0.0, px.y)).rgb, vec3(0.299, 0.587, 0.114));
	float edge = smoothstep(0.05, 0.22, abs(l - a) + abs(l - b));
	COLOR = vec4(mix(c, c * 0.15, edge * strength), 1.0);
}
