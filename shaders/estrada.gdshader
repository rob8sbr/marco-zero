shader_type spatial;
render_mode cull_disabled;
// Via de terra. UV.x = de lado a lado (-1 a 1), UV.y = metros ao longo. COLOR: r = marcas de roda, g = trilha de pé, a = força (some na beirada)
#include "comum.gdshaderinc"
uniform sampler2D terra_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D terra_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float faixa(float x, float c, float l) { float d = (x - c) / l; return exp(-d * d); }
void fragment() {
	vec2 p = mundo.xz; float f = nuvem(p * 0.9) * 0.6 + nuvem(p * 3.1) * 0.4; float g = nuvem(p * 6.3 + 9.0);
	ALPHA = clamp((COLOR.a - f * 0.80) * 5.0 + 0.5, 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.5;
	float x = UV.x + (nuvem(vec2(UV.y * 0.16, 3.0)) - 0.5) * 0.10; float a = abs(x);
	vec3 t = texture(terra_cor, p / 3.5).rgb; float l = dot(t, vec3(0.33)) / 0.30;
	vec3 saibro = vec3(0.325, 0.215, 0.118) * mix(0.72, 1.16, clamp(l, 0.0, 1.4) * 0.6 + 0.2 * f) * mix(0.93, 1.07, nuvem(p * 0.21));
	float roda = faixa(a, 0.44, 0.105) * COLOR.r; float barranco = (faixa(a, 0.29, 0.05) + faixa(a, 0.60, 0.05)) * COLOR.r; float pe = faixa(a, 0.0, 0.42) * COLOR.g;
	vec3 c = saibro; c *= 1.0 - 0.42 * roda * mix(0.7, 1.0, f); c *= 1.0 + 0.13 * barranco; c = mix(c, c * 1.14, pe);
	float mato = COLOR.r * faixa(a, 0.0, 0.13) * smoothstep(0.42, 0.62, f * 0.6 + g * 0.4 + 0.08); float beira = smoothstep(0.70, 0.95, a) * smoothstep(0.40, 0.62, g * 0.55 + f * 0.45);
	c = mix(c, vec3(0.150, 0.180, 0.052) * mix(0.8, 1.35, g), clamp(mato * 0.85 + beira * 0.75, 0.0, 0.9));
	c = mix(c, c * 0.80, smoothstep(0.62, 0.85, a) * (1.0 - beira));
	ALBEDO = c * mix(1.0, 0.55, molhado * 0.8);
	NORMAL_MAP = texture(terra_normal, p / 3.5).rgb; NORMAL_MAP_DEPTH = 1.2; ROUGHNESS = mix(0.95, 0.45, molhado * roda); SPECULAR = 0.25;
}
