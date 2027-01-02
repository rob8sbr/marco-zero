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
uniform sampler2D capa_l : source_color, filter_linear, repeat_disable;
uniform sampler2D dono : filter_nearest, repeat_disable; // de que quadra é cada pedaço de 3 m: a cor da zona para na rua, mesmo quando ela sai da grade
vec4 cor_de(ivec2 s) { ivec2 t = textureSize(dono, 0); s = clamp(s, ivec2(0), t - 1); ivec2 q = s / 4 + ivec2(round(texelFetch(dono, s, 0).rg * 255.0)) - 128; return texelFetch(capa, clamp(q, ivec2(0), t / 4 - 1), 0); }
uniform sampler2D campo : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D ruidos : filter_linear_mipmap, repeat_enable;
uniform sampler2D uso : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D piso_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 aneis[24]; // raio de ação: x, z, raio, 1 novo ou 0 semelhante
uniform int n_aneis = 0;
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
	// manchas grandes de capim: viçoso e escuro, comum, e queimado de sol
	float mg = nuvem(p * 0.011 + 3.0), mm = nuvem(p * 0.034 + 17.0); gr *= mix(vec3(0.60, 0.76, 0.56), vec3(0.92, 0.90, 0.72), smoothstep(0.30, 0.66, mg * 0.65 + mm * 0.35)); gr = mix(gr, gr * vec3(1.22, 1.02, 0.66), smoothstep(0.60, 0.78, mm) * 0.7);
	vec3 c = mix(gr, texture(terra_cor, u).rgb * vec3(0.90, 0.84, 0.78), barro);
	vec3 n = mix(texture(grama_normal, u).rgb, texture(terra_normal, u).rgb, barro);
	c = mix(c, texture(rocha_cor, p / 9.0).rgb * 1.7, pedra); n = mix(n, texture(rocha_normal, p / 9.0).rgb, pedra);
	c = mix(c, texture(piso_cor, p / 3.0).rgb * vec3(0.60, 0.575, 0.53) * (0.82 + 0.36 * g), smoothstep(0.25, 0.6, us.g + (f - 0.5) * 0.25) * (1.0 - areia));
	c = mix(c, texture(leito_cor, u).rgb, areia); n = mix(n, texture(leito_normal, u).rgb, areia);
	if (alto < 0.05) { // leito: areia ondulada, manchas escuras de alga e pedrisco, luz que dança no raso
		float fd = clamp(-alto / 5.0, 0.0, 1.0), on = sin(p.x * 2.1 + p.y * 3.3 + f * 7.0 + g * 5.0); c *= 0.94 + 0.13 * on * (1.0 - fd) * (1.0 - longe);
		float al = smoothstep(0.52, 0.66, nuvem(p * 0.11 + 4.0) * 0.65 + f * 0.35) * smoothstep(-0.35, -1.0, alto); c = mix(c, vec3(0.105, 0.15, 0.055) * (0.6 + 0.8 * f), al * 0.75);
		float pd = smoothstep(0.60, 0.72, nuvem(p * 0.23 + 31.0)) * (1.0 - al); c = mix(c, texture(rocha_cor, p / 2.2).rgb * 1.25, pd * 0.7);
		float q1 = texture(ruidos, p / 5.5 + vec2(TIME * 0.021, TIME * 0.013)).g, q2 = texture(ruidos, p / 4.3 - vec2(TIME * 0.017, TIME * 0.024)).g; float ca = pow(clamp(1.0 - abs(q1 - q2) * 2.2, 0.0, 1.0), 9.0); c *= 1.0 + 1.1 * ca * smoothstep(0.0, -0.35, alto) * (1.0 - fd) * (1.0 - longe);
	}
	float umido = max(molhado * 0.8, 1.0 - smoothstep(0.02, 0.35, alto));
	c *= mix(1.0, 0.55, umido);
	vec4 k = p.x >= 0.0 && p.y >= 0.0 ? cor_de(ivec2(floor(p / 3.0))) : vec4(0.0); if (texture(capa, p / tam).a > 0.9) k = texture(capa, p / tam);
	float nevoa = 0.0;
	if (p.x >= 0.0 && p.y >= 0.0 && p.x < tam.x && p.y < tam.y) {
		// névoa com borda macia
		vec2 cv = texture(campo, (p + (vec2(textureLod(ruido_tex, p / 210.0, 0.0).r, textureLod(ruido_tex, p / 190.0 + 0.37, 0.0).r) - 0.5) * 30.0) / tam).rg; nevoa = smoothstep(0.05, 0.5, cv.r) * smoothstep(0.22, 0.62, cv.g); // mesma forma da névoa de cima (nevoa.gdshader)
vec2 pz = (p + vec2(f - 0.5, g - 0.5) * 1.2) / 3.0 - 0.5; ivec2 iz = ivec2(floor(pz)); vec2 fz = fract(pz); vec4 kl = mix(mix(cor_de(iz), cor_de(iz + ivec2(1, 0)), fz.x), mix(cor_de(iz + ivec2(0, 1)), cor_de(iz + ivec2(1, 1)), fz.x), fz.y); // mancha contínua: cantos redondos e só um contorno por fora
		if (kl.a > 0.02 && nevoa < 0.5) { float w = clamp(kl.a / 0.4, 0.0, 1.0); vec3 kc = k.a > 0.02 && k.a < 0.9 ? k.rgb : kl.rgb / max(w, 0.2); float dentro = smoothstep(0.42, 0.52, w), beira = dentro * (1.0 - smoothstep(0.55, 0.72, w)); bool so = k.a > 0.455 && k.a < 0.5; if (!so) c = mix(c, kc, dentro * 0.42 + beira * 0.38); }
		if (k.a > 0.425 && k.a < 0.5 && nevoa < 0.5) { float r = length(fract(p / 6.0) - 0.5) * 6.0, af = clamp(fwidth(p.x) * 1.5, 0.15, 2.0); c = mix(c, vec3(0.03, 0.22, 0.75), 0.85 * (1.0 - smoothstep(0.95, 0.95 + af, r))); } // lençol freático: pontos azuis
	}
	float soma = 0.0, linha = 0.0, novo = 0.0, ln = 0.0;
	for (int q = 0; q < n_aneis; q++) { float D = distance(p, aneis[q].xy) - aneis[q].z, L = 1.0 - smoothstep(0.5, 1.1 + d * 0.004, abs(D)), I = step(D, 0.0); if (aneis[q].w > 0.5) { novo = max(novo, I); ln = max(ln, L); } else { soma = max(soma, I); linha = max(linha, L * (1.0 - step(0.0, -1.0))); } }
	if (n_aneis > 0) { c = mix(c, vec3(0.10, 0.30, 0.75), soma * 0.17 + linha * 0.5); c = mix(c, vec3(1.0, 0.72, 0.16), novo * 0.13 + ln * 0.7); }
	ALBEDO = mix(c, vec3(0.50, 0.53, 0.55) * (0.72 + 0.5 * nuvem(p * 0.012 + TIME * 0.02)), nevoa);
	ROUGHNESS = mix(0.95, 0.45, umido * areia); SPECULAR = 0.3 * (1.0 - nevoa);
	NORMAL_MAP = mix(n, vec3(0.5, 0.5, 1.0), max(longe, nevoa));
}
