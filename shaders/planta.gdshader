shader_type spatial;
render_mode cull_disabled, diffuse_burley, world_vertex_coords;
// Lavouras: cada folha é geometria. COLOR.rgb = cor, COLOR.a = luz que chega ali, UV.y = altura acima do pé, UV.x = sorteio da planta
#include "comum.gdshaderinc"
varying vec3 cor; varying float luz_f;
void vertex() {
	vec3 w = VERTEX; vec2 r = rajada(w.xz, TIME); float h = UV.y, f = UV.x * 6.283 + TIME * (1.6 + 2.0 * vento_forca);
	vec2 mov = r * h * h * 0.10 + vec2(sin(f), cos(f * 0.83)) * h * 0.022 * (0.4 + vento_forca);
	w.xz += mov; w.y -= dot(mov, mov) * 0.25; VERTEX = w;
	cor = COLOR.rgb * mix(0.86, 1.14, fract(UV.x * 7.7 + MODEL_MATRIX[3].x * 0.031)); luz_f = COLOR.a;
}
void fragment() {
	ALBEDO = cor * mix(0.35, 1.0, luz_f); ROUGHNESS = mix(0.6, 0.3, molhado); SPECULAR = 0.35; BACKLIGHT = cor * vec3(1.2, 1.3, 0.5) * luz_f; AO = mix(0.3, 1.0, luz_f); AO_LIGHT_AFFECT = 0.3;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
