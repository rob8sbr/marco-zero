shader_type spatial;
// Chão da partida: grama, terra, areia e rocha; por cima, a camada de cores por quadra e a névoa do que ninguém viu
#include "comum.gdshaderinc"
uniform sampler2D grama_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grama_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D terra_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D terra_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D leito_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D leito_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rocha_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rocha_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D capa : source_color, filter_nearest, repeat_disable;
uniform sampler2D uso : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D piso_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tam = vec2(3072.0, 2112.0);
varying vec3 mundo;
void vertex() { mundo = VERTEX; }
void fragment() {
	vec2 p = mundo.xz; float d = length(VERTEX); float longe = smoothstep(120.0, 500.0, d);
	float g = nuvem(p * 0.05), f = nuvem(p * 0.45);
	vec3 n0 = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float alto = mundo.y - nivel_agua;
	float areia = 1.0 - smoothstep(0.35, 1.05, alto + (f - 0.5) * 0.8);
	float barro = max(smoothstep(0.92, 0.80, n0.y + (f - 0.5) * 0.12), smoothstep(0.62, 0.80, g * 0.5 + f * 0.5) * 0.6);
	vec2 us = texture(uso, (p + vec2(f - 0.5, g - 0.5) * 5.0) / tam).rg; float batido = us.r * 1.5 * (0.55 + 0.9 * f); barro = max(barro, smoothstep(0.30, 0.85, batido));
	float pedra = smoothstep(0.80, 0.62, n0.y + (f - 0.5) * 0.2) * smoothstep(6.0, 18.0, mundo.y);
	vec2 u = p / 3.5, U = p / 26.0;
	vec3 gr = mix(texture(grama_cor, u).rgb, texture(grama_cor, U).rgb, 0.35 + longe * 0.5) * mix(0.70, 1.20, nuvem(p * 0.02 + 9.0)) * mix(vec3(1.0), vec3(1.18, 1.03, 0.70), g * 0.8);
	vec3 c = mix(gr, texture(terra_cor, u).rgb, barro);
	vec3 n = mix(texture(grama_normal, u).rgb, texture(terra_normal, u).rgb, barro);
	c = mix(c, texture(rocha_cor, p / 9.0).rgb * 1.7, pedra); n = mix(n, texture(rocha_normal, p / 9.0).rgb, pedra);
	c = mix(c, texture(piso_cor, p / 3.0).rgb * 0.95, smoothstep(0.25, 0.6, us.g + (f - 0.5) * 0.25) * (1.0 - areia));
	c = mix(c, texture(leito_cor, u).rgb, areia); n = mix(n, texture(leito_normal, u).rgb, areia);
	float umido = max(molhado * 0.8, 1.0 - smoothstep(0.02, 0.35, alto));
	c *= mix(1.0, 0.55, umido);
	vec4 k = texture(capa, p / tam);
	float nevoa = 0.0;
	if (p.x >= 0.0 && p.y >= 0.0 && p.x < tam.x && p.y < tam.y) {
		// névoa com borda macia
		vec2 e = 9.0 / tam; nevoa = (step(0.9, texture(capa, p / tam + e * vec2(f - 0.5, g - 0.5)).a) + step(0.9, texture(capa, p / tam + vec2(e.x, 0.0)).a) + step(0.9, texture(capa, p / tam - vec2(e.x, 0.0)).a) + step(0.9, texture(capa, p / tam + vec2(0.0, e.y)).a) + step(0.9, texture(capa, p / tam - vec2(0.0, e.y)).a)) * 0.2;
		if (k.a > 0.02 && k.a < 0.9) { vec2 q = abs(fract(p / 12.0) - 0.5); float borda = smoothstep(0.44, 0.5, max(q.x, q.y)); c = mix(c, k.rgb, clamp(k.a * 1.5 + borda * 0.25, 0.0, 0.9)); }
	}
	ALBEDO = mix(c, vec3(0.50, 0.53, 0.55) * (0.72 + 0.5 * nuvem(p * 0.012 + TIME * 0.02)), nevoa);
	ROUGHNESS = mix(0.95, 0.45, umido * areia); SPECULAR = 0.3 * (1.0 - nevoa);
	NORMAL_MAP = mix(n, vec3(0.5, 0.5, 1.0), max(longe, nevoa));
}
