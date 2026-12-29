shader_type spatial;
render_mode world_vertex_coords;
#include "comum.gdshaderinc"
uniform sampler2D cor_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tinta : source_color = vec3(1.0);
void vertex() {
	vec3 raiz = MODEL_MATRIX[3].xyz, w = VERTEX;
	float fase = COLOR.g * 6.283 + TIME * (2.2 + 3.2 * vento_forca);
	vec2 r = rajada(raiz.xz, TIME) * COLOR.r * 1.5 + vec2(sin(fase * 0.7), cos(fase * 0.6)) * COLOR.r * 0.10 * vento_forca;
	w.xz += r; w.y -= dot(r, r) * 0.06;
	VERTEX = w;
}
void fragment() {
	ALBEDO = texture(cor_tex, UV).rgb * tinta * mix(1.0, 0.6, molhado); ROUGHNESS = mix(0.95, 0.5, molhado);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
}
