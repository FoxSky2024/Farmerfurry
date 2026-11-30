shader_type canvas_item;
// Capa de ambiente del bioma: color suave + vineta en los bordes.
// En el volcan late lentamente (pulse > 0).

uniform vec4 overlay : source_color = vec4(0.0);
uniform float vignette = 0.28;
uniform float pulse = 0.0;

void fragment() {
	float edge = smoothstep(0.35, 0.95, length(UV - vec2(0.5)));
	float beat = 1.0 + pulse * sin(TIME * 1.6);
	float a = overlay.a * beat + vignette * edge;
	COLOR = vec4(mix(overlay.rgb, vec3(0.05, 0.04, 0.06), edge), clamp(a, 0.0, 0.85));
}
