shader_type canvas_item;
// Television de tubo antigua ("barrigona"): curvatura, bordes redondeados, lineas de barrido,
// mascara de fosforo, aberracion cromatica, brillo difuso, vineta, ruido, parpadeo,
// barra de interferencia y posterizado con tramado.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float curvature = 0.22;
uniform float corner = 0.07;
uniform float scan_lines = 240.0;
uniform float scan_strength = 0.16;
uniform float mask_strength = 0.10;
uniform float aberration = 1.6;
uniform float bloom = 0.30;
uniform float vignette = 0.38;
uniform float noise_amount = 0.045;
uniform float flicker = 0.03;
uniform float bar_strength = 0.05;
uniform float bar_speed = 0.11;
uniform float color_levels = 32.0;
uniform float gain = 1.25;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int i = x + y * 4;
	float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return m[i] / 16.0;
}

void fragment() {
	vec2 cc = UV * 2.0 - 1.0;
	cc *= 1.0 + curvature * dot(cc, cc) * 0.5;
	vec2 uv = cc * 0.5 + 0.5;

	vec2 px = SCREEN_PIXEL_SIZE;
	vec2 dir = normalize(cc + vec2(0.0001));
	float ab = aberration * length(cc);
	vec3 col;
	col.r = texture(screen_tex, uv + dir * px * ab).r;
	col.g = texture(screen_tex, uv).g;
	col.b = texture(screen_tex, uv - dir * px * ab).b;

	vec3 glow = texture(screen_tex, uv + vec2(px.x * 3.0, 0.0)).rgb
		+ texture(screen_tex, uv - vec2(px.x * 3.0, 0.0)).rgb
		+ texture(screen_tex, uv + vec2(0.0, px.y * 3.0)).rgb
		+ texture(screen_tex, uv - vec2(0.0, px.y * 3.0)).rgb;
	col += glow * 0.25 * bloom * smoothstep(0.35, 1.0, dot(glow * 0.25, vec3(0.333)));

	float scan = 0.5 - 0.5 * cos(uv.y * scan_lines * 6.28318);
	col *= 1.0 - scan_strength * scan;

	int mx = int(mod(FRAGCOORD.x, 3.0));
	vec3 mask = vec3(1.0 - mask_strength);
	mask[mx] = 1.0 + mask_strength * 0.5;
	col *= mask;

	float bar = smoothstep(0.0, 0.12, 1.0 - abs(fract(uv.y - TIME * bar_speed) - 0.5) * 2.0 - 0.88);
	col += bar_strength * bar;

	col *= 1.0 - flicker * (0.5 + 0.5 * sin(TIME * 7.3)) - flicker * 0.5 * hash(vec2(floor(TIME * 24.0), 1.0));
	col += (hash(FRAGCOORD.xy + fract(TIME) * 100.0) - 0.5) * noise_amount;

	col *= 1.0 - vignette * smoothstep(0.45, 1.25, length(cc));

	col *= gain;
	col = floor(col * color_levels + bayer4(FRAGCOORD.xy)) / color_levels;

	vec2 d = abs(cc);
	vec2 q = max(d - vec2(1.0 - corner), 0.0);
	float inside = 1.0 - smoothstep(corner * 0.85, corner, length(q));
	inside *= step(max(abs(uv.x - 0.5), abs(uv.y - 0.5)), 0.5);

	COLOR = vec4(col * inside, 1.0);
}
