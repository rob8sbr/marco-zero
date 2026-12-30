shader_type spatial;
// Superfície construída: UV em metros, COLOR.rgb = tinta, COLOR.a = conservação (1 = nova, 0 = abandonada)
#include "comum.gdshaderinc"
uniform sampler2D cor_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D baixo_cor : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D baixo_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 escala = vec2(3.0);
uniform vec2 escala_baixo = vec2(2.0);
uniform float cinza = 0.0;    // tira a cor da foto, para a tinta mandar
uniform float clara = 1.0;
uniform float relevo = 1.0;
uniform float aspereza = 1.0;
uniform float metal = 0.0;
uniform float descasca = 0.0; // quanto a tinta solta e mostra o que há embaixo
uniform float sujeira = 1.0;
uniform float emenda = 0.0;   // mistura duas escalas para esconder a repetição no chão
varying vec3 mundo; varying vec2 rumo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; rumo = (MODEL_MATRIX * vec4(TANGENT, 0.0)).xz; }
void fragment() {
	vec2 uv = UV / escala;
	vec3 c = texture(cor_tex, uv).rgb;
	c = mix(c, vec3(dot(c, vec3(0.333))), cinza) * clara;
	vec3 orm = texture(orm_tex, uv).rgb;
	vec3 n = texture(normal_tex, uv).rgb;
	float deita = abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y);
	vec2 q = mix(vec2(dot(mundo.xz, normalize(rumo + vec2(1e-5, 0.0))), mundo.y * 1.15), mundo.xz, step(0.7, deita));
	float m1 = nuvem(q * 0.33);
	if (emenda > 0.0) c *= mix(1.0, 0.72 + 0.56 * nuvem(mundo.xz * 0.21), emenda);
	c *= COLOR.rgb;
	float gasto = 1.0 - COLOR.a;
	float asp = orm.g * aspereza;
	if (descasca > 0.0) {
		float mapa = nuvem(q * 0.9 + 11.0) * 0.72 + orm.b * 0.12 + nuvem(q * 5.0) * 0.16;
		float baixo = 1.0 - smoothstep(0.0, 2.6, -UV.y);
		float corte = mix(0.17, 0.52, sqrt(clamp(gasto * descasca, 0.0, 1.0))) + baixo * gasto * 0.16;
		float solto = 1.0 - smoothstep(corte - 0.006, corte + 0.006, mapa);
		float borda = smoothstep(corte + 0.035, corte, mapa) * (1.0 - solto);
		vec2 ub = UV / escala_baixo;
		c = mix(c * (1.0 - borda * 0.25), texture(baixo_cor, ub).rgb * 0.92, solto);
		n = mix(n, texture(baixo_normal, ub).rgb, solto);
		asp = mix(asp, 0.92, solto);
	}
	// água que sobe do chão, escorridos e poeira
	float pe = (1.0 - smoothstep(0.1, 0.5 + m1 * 1.3, -UV.y)) * step(-0.05, -UV.y);
	float parede = 1.0 - deita;
	float esc = smoothstep(0.50, 0.85, nuvem(vec2(UV.x * 2.6, UV.y * 0.16) + 3.0));
	float suj = sujeira * (0.22 + gasto * 1.5) * parede;
	c = mix(c, c * vec3(0.47, 0.44, 0.36), clamp((pe * 0.8 + esc * 0.5) * suj, 0.0, 0.85));
	c *= mix(1.0, 0.84 + 0.3 * m1, 0.6 * sujeira);
	float mo = molhado * mix(0.55, 1.0, 1.0 - parede);
	float poca = mo * (1.0 - parede) * smoothstep(0.50, 0.62, nuvem(mundo.xz * 0.45 + 5.0) + (0.5 - orm.b) * 0.25);
	ALBEDO = c * mix(1.0, 0.55, mo * asp);
	ROUGHNESS = mix(mix(asp, asp * 0.45, mo), 0.03, poca);
	METALLIC = metal;
	AO = orm.r;
	AO_LIGHT_AFFECT = 0.35;
	NORMAL_MAP = mix(n, vec3(0.5, 0.5, 1.0), poca);
	NORMAL_MAP_DEPTH = relevo;
}
