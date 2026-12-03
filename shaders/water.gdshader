shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;
// Agua: ondas "pixeladas" que se desplazan, brillo especular del sol, reflejo del cielo en los bordes
// (fresnel) y recibe las sombras de arboles y edificios porque usa la luz de la escena.

uniform vec4 deep_color : source_color = vec4(0.10, 0.32, 0.50, 0.93);
uniform vec4 shallow_color : source_color = vec4(0.30, 0.58, 0.70, 0.93);
uniform vec4 sky_color : source_color = vec4(0.9, 0.7, 0.7, 1.0);
uniform float pixels = 14.0;

varying vec3 wpos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = floor(wpos.xz * pixels) / pixels;
	float w1 = vnoise(p * 1.3 + vec2(TIME * 0.25, TIME * 0.1));
	float w2 = vnoise(p * 2.6 - vec2(TIME * 0.18, TIME * 0.3));
	float h = w1 * 0.6 + w2 * 0.4;
	float edge = clamp(length(UV - vec2(0.5)) * 2.0, 0.0, 1.0);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, clamp(edge * 0.9 + (h - 0.5) * 0.6, 0.0, 1.0));
	col += vec3(step(0.72, h) * 0.12);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	col = mix(col, sky_color.rgb, fres * 0.3);
	// Normal rizada para que el brillo del sol salte entre ondas.
	vec3 n = normalize(vec3((w1 - 0.5) * 0.5, 1.0, (w2 - 0.5) * 0.5));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = col;
	ROUGHNESS = 0.12;
	SPECULAR = 1.0;
	METALLIC = 0.0;
	ALPHA = deep_color.a;
}
