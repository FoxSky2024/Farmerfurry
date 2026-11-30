shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque;
// Aspecto PlayStation 1: vertices ajustados a una rejilla, textura afin sin filtrar,
// luz por vertice posterizada y niebla calculada aqui (no depende del Environment).

global uniform vec4 ps1_fog_color : source_color;
global uniform vec2 ps1_fog_range;

uniform sampler2D albedo_tex : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float snap_res = 120.0;
uniform vec3 light_dir = vec3(0.35, 0.8, 0.45);
uniform float ambient = 0.52;
uniform float emission : hint_range(0.0, 1.0) = 0.0;
uniform float uv_scale = 1.0;
uniform float exposure = 2.2;
uniform float world_uv = 0.0;

varying vec3 aff;
varying float lit;
varying float vdist;
varying vec3 vcolor;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip = PROJECTION_MATRIX * view;
	vec2 ndc = clip.xy / clip.w;
	ndc = floor(ndc * snap_res + 0.5) / snap_res;
	clip.xy = ndc * clip.w;
	POSITION = clip;

	vec2 uv = UV;
	if (world_uv > 0.5) {
		uv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz * 0.25;
	}
	aff = vec3(uv * uv_scale * clip.w, clip.w);

	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float l = ambient + (1.0 - ambient) * max(dot(n, normalize(light_dir)), 0.0);
	lit = floor(l * 6.0 + 0.5) / 6.0;
	vdist = -view.z;
	vcolor = COLOR.rgb;
}

void fragment() {
	vec2 uv = aff.xy / aff.z;
	vec3 c = texture(albedo_tex, uv).rgb * tint.rgb * vcolor;
	c *= mix(lit * exposure, 1.0, emission);
	float f = clamp((vdist - ps1_fog_range.x) / max(ps1_fog_range.y - ps1_fog_range.x, 0.001), 0.0, 1.0);
	c = mix(c, ps1_fog_color.rgb, f * f * (3.0 - 2.0 * f));
	ALBEDO = c;
}
