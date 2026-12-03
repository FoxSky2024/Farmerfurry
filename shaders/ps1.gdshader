shader_type spatial;
render_mode cull_back, depth_draw_opaque, specular_disabled;
// Aspecto PlayStation 1 con luz real: vertices ajustados a una rejilla, textura afin sin filtrar,
// luz posterizada en escalones. Recibe el sol (con sombras) y las luces puntuales de la escena.
// La niebla es la del Environment del GameView.

uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float snap_res = 120.0;
uniform float exposure = 1.45;
uniform float emission : hint_range(0.0, 1.0) = 0.0;
uniform float uv_scale = 1.0;
uniform float world_uv = 0.0;
uniform float light_steps = 4.0;

uniform float sway = 0.0;     // cuanto se mueve con el viento (pasto, flores, cultivos)
global uniform vec4 wind;     // xy: direccion, z: fuerza, w: tiempo
global uniform vec4 push;     // xy: jugador (x, z), zw: su velocidad (0..1)

varying vec3 aff;
varying vec3 vcolor;

void vertex() {
	if (sway > 0.0) {
		vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float h = max(VERTEX.y, 0.0) * sway;
		float ph = wp.x * 0.35 + wp.z * 0.27;
		float gust = sin(wind.w * 1.6 + ph) * 0.5 + 0.5;
		vec2 off = wind.xy * wind.z * (0.35 + gust) * 0.16 * h;
		off += vec2(cos(wind.w * 2.3 + ph * 1.7), sin(wind.w * 2.0 + ph * 1.3)) * 0.04 * h * (0.4 + wind.z);
		float inf = smoothstep(2.4, 0.2, distance(wp.xz, push.xy));
		off += push.zw * inf * 0.45 * h;
		vec3 wo = vec3(off.x, -length(off) * 0.35, off.y);
		VERTEX += (inverse(MODEL_MATRIX) * vec4(wo, 0.0)).xyz;
	}
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip = PROJECTION_MATRIX * view;
	vec2 uv = UV;
	if (world_uv > 0.5) {
		uv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz * 0.25;
	}
	aff = vec3(uv * uv_scale * clip.w, clip.w);
	vcolor = COLOR.rgb;

	// Ajuste a rejilla en pantalla, devuelto al espacio del modelo para no romper las sombras.
	// Solo para vertices claramente delante de la camara y dentro de un margen razonable.
	vec2 ndc = clip.xy / clip.w;
	if (clip.w > 1.0 && abs(ndc.x) < 2.5 && abs(ndc.y) < 2.5) {
		ndc = floor(ndc * snap_res + 0.5) / snap_res;
		vec4 snapped = INV_PROJECTION_MATRIX * vec4(ndc * clip.w, clip.z, clip.w);
		VERTEX = (inverse(MODELVIEW_MATRIX) * vec4(snapped.xyz / snapped.w, 1.0)).xyz;
	}
}

void fragment() {
	vec2 uv = aff.xy / aff.z;
	vec3 c = texture(albedo_tex, uv).rgb * tint.rgb * vcolor * exposure;
	ALBEDO = c * (1.0 - emission);
	EMISSION = c * emission / exposure;
	ROUGHNESS = 1.0;
}

void light() {
	float nl = max(dot(NORMAL, LIGHT), 0.0);
	nl = floor(nl * light_steps + 0.5) / light_steps;
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * nl;
}
