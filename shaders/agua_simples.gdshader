shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, shadows_disabled;
// Água do jogo: fundo visível no raso e um reflexo aproximado, só com as cores do céu
#include "comum.gdshaderinc"
uniform sampler2D tela : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D fundura : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D ondas : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ruidos : filter_linear_mipmap, repeat_enable;
uniform vec3 absorve = vec3(0.36, 0.13, 0.15);
uniform vec3 turva : source_color = vec3(0.055, 0.125, 0.095);
uniform vec3 horizonte : source_color = vec3(0.70, 0.78, 0.84);
uniform vec3 zenite : source_color = vec3(0.18, 0.40, 0.68);
uniform float sol = 1.0;
uniform sampler2D costa : filter_linear, repeat_disable; // ver mare.gd
uniform sampler2D fluxo : filter_linear, repeat_disable;
uniform sampler2D mascara : filter_nearest, repeat_disable;
uniform vec2 tam = vec2(1.0);
uniform int fios = 8; // leituras por ponto na correnteza; menos no gráfico leve
instance uniform float recorte = 0.0; // 1 na chapa grande: some onde há malha com ondas
varying vec3 mundo;
const float ALCANCE = 46.0;
// Uma onda: x = altura, y = quanto tempo faz que a crista passou (0 a 1), z = força
vec3 onda(vec2 p, float d, float forca, float t) {
	float des = textureLod(ruido_tex, p / 1900.0, 0.0).r * 2.6 + textureLod(ruido_tex, p / 520.0, 0.0).r * 0.5; float serie = textureLod(ruido_tex, p / 1300.0 + t * 0.0016, 0.0).r;
	float f = fract(d / 17.0 - 0.55 * exp(-d / 8.0) + t / 5.6 + des); float s = 0.5 + 0.5 * cos(6.28318 * pow(f, 1.4));
	float env = forca * smoothstep(ALCANCE, 24.0, d) * mix(0.30, 1.0, smoothstep(0.0, 9.0, d)) * smoothstep(0.18, 0.62, serie + 0.12) * (0.75 + 0.5 * vento_forca);
	return vec3(0.62 * env * s * s * sqrt(s), f, env);
}
void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (recorte < 0.5) { vec2 c = textureLod(costa, mundo.xz / tam, 0.0).rg; float h = onda(mundo.xz, c.r, c.g, TIME).x; VERTEX.y += h; mundo.y += h; }
}
float fundo_y(vec2 uv, mat4 ip, mat4 iv) { vec4 v = ip * vec4(uv * 2.0 - 1.0, textureLod(fundura, uv, 0.0).r, 1.0); return (iv * vec4(v.xyz / v.w, 1.0)).y; }
void fragment() {
	vec2 p = mundo.xz, um = p / tam; float t = TIME, d = length(VERTEX); bool no_mapa = all(greaterThan(um, vec2(0.0))) && all(lessThan(um, vec2(1.0)));
	if (recorte > 0.5 && no_mapa) { vec2 q = 0.5 / tam; if (textureLod(mascara, um + q, 0.0).r > 0.5 && textureLod(mascara, um - q, 0.0).r > 0.5 && textureLod(mascara, um + vec2(q.x, -q.y), 0.0).r > 0.5 && textureLod(mascara, um + vec2(-q.x, q.y), 0.0).r > 0.5) discard; } // sobra um palmo para não abrir fresta
	vec3 a = texture(ondas, p / 7.0 + vento_dir * t * 0.035).xyz * 2.0 - 1.0, b = texture(ondas, p.yx / 2.6 - vento_dir * t * 0.06).xyz * 2.0 - 1.0;
	vec2 on = (a.xy * 0.16 + b.xy * 0.10) * (0.5 + vento_forca) / (1.0 + d * 0.006);
	float risco = 0.0, corre = 0.0, quebra = 0.0, renda = 0.0; vec2 rampa = vec2(0.0);
	vec4 fc = textureLod(fluxo, clamp(um, vec2(0.0), vec2(1.0)), 0.0); float queda = no_mapa ? clamp(fc.a, 0.0, 1.0) : 0.0; vec2 fl = no_mapa ? fc.rg : vec2(0.0); float calma = clamp(fc.b, 0.0, 1.0); on *= mix(1.0, 0.32, calma); float vel = length(fl);
	if (vel > 0.03) { // rio: o desenho da água anda com a corrente, em dois tempos que se revezam
		vec2 dir = fl / vel, lado = vec2(-dir.y, dir.x); float per = 5.0, f1 = fract(t / per + nuvem(p * 0.05) * 0.06), f2 = fract(f1 + 0.5), m = abs(1.0 - 2.0 * f1);
		vec2 q1 = p - fl * 2.9 * (f1 - 0.5) * per, q2 = p - fl * 2.9 * (f2 - 0.5) * per + 17.3;
		vec3 n1 = texture(ondas, q1 / 4.2).xyz * 2.0 - 1.0, n2 = texture(ondas, q2 / 4.2).xyz * 2.0 - 1.0; on = mix(on, mix(n1.xy, n2.xy, m) * (0.26 + 0.55 * queda) / (1.0 + d * 0.006), min(vel * 1.6, 1.0));
		float r1 = 0.0, r2 = 0.0; for (int k = 0; k < fios; k++) { vec2 o = dir * (float(k) - float(fios - 1) * 0.5) * 2.1; r1 += nuvem((q1 + o) * 0.62); r2 += nuvem((q2 + o) * 0.62); } // manchas esticadas no rumo da corrente
		risco = 0.5 + (mix(r1, r2, m) / float(fios) - 0.5) * sqrt(float(fios) / 8.0); corre = min(vel * 1.5, 1.0);
	}
	if (recorte < 0.5) { // costa: a frente da onda, a quebra e a renda de espuma que fica
		vec2 c = textureLod(costa, um, 0.0).rg; vec2 e = 5.0 / tam; vec2 g = vec2(textureLod(costa, um + vec2(e.x, 0.0), 0.0).r - textureLod(costa, um - vec2(e.x, 0.0), 0.0).r, textureLod(costa, um + vec2(0.0, e.y), 0.0).r - textureLod(costa, um - vec2(0.0, e.y), 0.0).r); g /= max(length(g), 0.5);
		vec3 o = onda(p, c.r, c.g, t); float dh = (onda(p, c.r + 0.5, c.g, t).x - onda(p, c.r - 0.5, c.g, t).x); rampa = -g * dh * 1.5;
		quebra = smoothstep(27.0, 15.0, c.r) * o.z * max(exp(-o.y * 5.5), smoothstep(0.93, 1.0, o.y)); renda = smoothstep(22.0, 6.0, c.r) * o.z * exp(-o.y * 1.5);
	}
	vec3 nm = normalize(vec3(on.x + rampa.x, 1.0, -on.y + rampa.y));
	float prof = max(0.0, mundo.y - fundo_y(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX));
	vec2 uv = SCREEN_UV + nm.xz * 0.04 * clamp(prof, 0.0, 1.0) / (1.0 + d * 0.02);
	float p2 = mundo.y - fundo_y(uv, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); if (p2 < 0.0) { uv = SCREEN_UV; p2 = prof; }
	vec3 passa = exp(-absorve * p2 * 1.25);
	vec3 corpo = textureLod(tela, uv, 0.0).rgb * passa + turva * (0.15 + dot(horizonte, vec3(0.36))) * (1.0 - passa);
	vec3 V = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz), R = reflect(-V, nm);
	float fr = 0.02 + 0.90 * pow(1.0 - clamp(dot(nm, V), 0.0, 1.0), 5.0);
	vec3 ceu = mix(horizonte, zenite, pow(clamp(R.y, 0.0, 1.0), 0.55));
	float es = texture(ruidos, p / 3.1 + vento_dir * t * 0.02).g, beira = (1.0 - smoothstep(0.0, mix(0.32, 0.14, calma) + mix(0.08, 0.02, calma) * sin(t * 1.1 + p.x * 0.3), prof)) * mix(1.0, 0.72, calma);
	float ep = smoothstep(0.50, 0.70, es + beira * 0.42 - 0.12) * beira * 0.75 * (1.0 - smoothstep(150.0, 500.0, d));
	float es2 = texture(ruidos, p / 5.3 + 0.31).g; float perto = 1.0 - smoothstep(500.0, 1100.0, d);
	ep = max(ep, perto * smoothstep(0.34, 0.74, quebra * 1.10 * mix(0.55, 1.25, es2) + (es - 0.5) * 0.9) * 0.92); ep = max(ep, perto * smoothstep(0.50, 0.74, renda * 0.62 + (es2 * 0.6 + es * 0.4) * 0.50) * 0.62);
	ep = max(ep, (1.0 - smoothstep(180.0, 520.0, d)) * corre * smoothstep(0.55, 0.62, risco) * smoothstep(0.35, 0.60, es2) * mix(0.30, 0.08, calma)); ep = max(ep, perto * queda * smoothstep(0.60 - 0.13 * queda, 0.70, risco * 0.75 + es2 * 0.30) * 0.85);
	corpo *= 1.0 + corre * clamp((risco - 0.5) * 3.6, -0.24, 0.34);
	ALBEDO = vec3(0.86, 0.88, 0.85) * ep; EMISSION = mix(corpo, ceu, fr) * (1.0 - ep);
	NORMAL = normalize((VIEW_MATRIX * vec4(nm, 0.0)).xyz); ROUGHNESS = mix(0.10, 0.9, ep); SPECULAR = 0.35 * sol;
	ALPHA = smoothstep(0.0, 0.05, prof);
}
