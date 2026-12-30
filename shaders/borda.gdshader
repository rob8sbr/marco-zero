shader_type spatial;
render_mode cull_disabled;
// Terra batida que junta a construção ao chão. COLOR.a = força (some na beirada), COLOR.r = sombra junto da parede
#include "comum.gdshaderinc"
uniform sampler2D terra_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D terra_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = mundo.xz; float f = nuvem(p * 0.9) * 0.6 + nuvem(p * 3.1) * 0.4;
	ALPHA = clamp((COLOR.a - f * 0.85) * 5.0 + 0.5, 0.0, 1.0) ; ALPHA_SCISSOR_THRESHOLD = 0.5;
	vec3 c = texture(terra_cor, p / 3.5).rgb * mix(0.88, 1.08, nuvem(p * 0.3)); ALBEDO = c * mix(0.42, 1.0, COLOR.r) * mix(1.0, 0.55, molhado * 0.8);
	NORMAL_MAP = texture(terra_normal, p / 3.5).rgb; ROUGHNESS = 0.95; SPECULAR = 0.25; AO = mix(0.4, 1.0, COLOR.r);
}
