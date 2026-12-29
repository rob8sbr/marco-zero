shader_type spatial;
#include "comum.gdshaderinc"
group_uniforms chao;
uniform sampler2D grama_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grama_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D terra_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D terra_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D leito_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D leito_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	// A câmera do reflexo fica embaixo da água e não pode ver o fundo do rio
	if (CAMERA_POSITION_WORLD.y < nivel_agua && mundo.y < nivel_agua + 0.02) discard;
	vec2 p = mundo.xz;
	float g = nuvem(p * 0.12), f = nuvem(p * 0.9);
	vec3 n0 = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float alto = mundo.y - nivel_agua;
	float areia = 1.0 - smoothstep(0.25, 0.75, alto + (f - 0.5) * 0.7);
	float barro = max(smoothstep(0.93, 0.80, n0.y + (f - 0.5) * 0.12), smoothstep(0.62, 0.78, g * 0.5 + f * 0.5) * 0.85);
	vec3 cg = texture(grama_cor, p / 3.0).rgb * mix(0.72, 1.18, nuvem(p * 0.05 + 9.0)) * mix(vec3(1.0), vec3(1.16, 1.02, 0.72), g * 0.8);
	vec3 c = mix(cg, texture(terra_cor, p / 3.0).rgb, barro);
	vec3 n = mix(texture(grama_normal, p / 3.0).rgb, texture(terra_normal, p / 3.0).rgb, barro);
	c = mix(c, texture(leito_cor, p / 3.0).rgb, areia);
	n = mix(n, texture(leito_normal, p / 3.0).rgb, areia);
	float umido = max(molhado * 0.8, 1.0 - smoothstep(0.02, 0.30, alto + (f - 0.5) * 0.15));
	ALBEDO = c * mix(1.0, 0.55, umido);
	ROUGHNESS = mix(0.95, 0.42, umido * areia + molhado * 0.3);
	SPECULAR = 0.35;
	NORMAL_MAP = n;
}
