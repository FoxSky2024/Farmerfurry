shader_type canvas_item;
// Gradacion por rampa de color, inspirada en LutLight2D (NullTale, MIT): la luminosidad
// elige una banda y cada banda tiene su propio color. Sombras moradas, luces de atardecer.
uniform vec3 shadow_col : source_color = vec3(0.24, 0.13, 0.26);
uniform vec3 mid_col : source_color = vec3(0.68, 0.52, 0.44);
uniform vec3 light_col : source_color = vec3(1.0, 0.80, 0.52);
uniform float grades = 6.0;
uniform float smooth_amount = 0.6;   // 0 = bandas duras, 1 = degradado
uniform float strength = 0.55;

vec3 ramp(float t) {
	return t < 0.5 ? mix(shadow_col, mid_col, t * 2.0) : mix(mid_col, light_col, (t - 0.5) * 2.0);
}

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	float x = clamp(lum, 0.0, 1.0) * grades;
	float band = floor(x);
	float t0 = band / grades;
	float t1 = min(band + 1.0, grades) / grades;
	float f = mix(0.0, fract(x), smooth_amount);
	vec3 graded = mix(ramp(t0), ramp(t1), f);
	// conserva el matiz original y empuja la luminosidad hacia la rampa
	vec3 tinted = c * (graded / max(lum, 0.05)) * 0.5 + graded * 0.5;
	COLOR = vec4(mix(c, tinted, strength), 1.0);
}
