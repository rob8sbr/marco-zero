shader_type spatial;
render_mode cull_back;
// Gente andando. COLOR: r = parte (0 pele, 1 camisa, 2 calça ou saia, 3 cabelo, 4 chapéu, 5 sapato), g = balanço (0 e 1 opostos, 0,5 parado), b = altura da junta / 2, a = época (0 antiga, 1 moderna)
// INSTANCE_CUSTOM: x = fase, y e w = sorteios de cor, z = passo (0 parado)
#include "comum.gdshaderinc"
const vec3 PELE[5] = vec3[5](vec3(0.62, 0.40, 0.27), vec3(0.44, 0.25, 0.15), vec3(0.24, 0.13, 0.08), vec3(0.72, 0.50, 0.37), vec3(0.34, 0.19, 0.11));
const vec3 CABELO[4] = vec3[4](vec3(0.02, 0.015, 0.012), vec3(0.05, 0.03, 0.02), vec3(0.12, 0.07, 0.035), vec3(0.35, 0.34, 0.33));
const vec3 ANTIGA[8] = vec3[8](vec3(0.72, 0.67, 0.56), vec3(0.45, 0.36, 0.25), vec3(0.20, 0.13, 0.09), vec3(0.30, 0.10, 0.08), vec3(0.12, 0.17, 0.24), vec3(0.62, 0.55, 0.42), vec3(0.16, 0.20, 0.13), vec3(0.80, 0.77, 0.70));
const vec3 NOVA[10] = vec3[10](vec3(0.80, 0.80, 0.78), vec3(0.55, 0.06, 0.05), vec3(0.05, 0.16, 0.42), vec3(0.75, 0.50, 0.06), vec3(0.06, 0.30, 0.16), vec3(0.03, 0.03, 0.035), vec3(0.70, 0.24, 0.30), vec3(0.25, 0.45, 0.62), vec3(0.42, 0.42, 0.40), vec3(0.78, 0.33, 0.08));
varying vec3 cor_g;
void vertex() {
	float s = (COLOR.g - 0.5) * 2.0, junta = COLOR.b * 2.0, passo = sin(TIME * 6.5 + INSTANCE_CUSTOM.x * 40.0);
	float a = s * passo * INSTANCE_CUSTOM.z * 0.55, dy = VERTEX.y - junta; vec2 r = vec2(VERTEX.x * cos(a) - dy * sin(a), VERTEX.x * sin(a) + dy * cos(a));
	VERTEX.x = r.x; VERTEX.y = junta + r.y + abs(passo) * 0.03 * INSTANCE_CUSTOM.z;
	int p = int(COLOR.r * 8.0 + 0.5); float u = INSTANCE_CUSTOM.y, w = INSTANCE_CUSTOM.w; vec3 c = PELE[int(fract(u * 7.3) * 4.99)];
	if (p == 1) c = COLOR.a > 0.5 ? NOVA[int(u * 9.99)] : ANTIGA[int(u * 7.99)];
	if (p == 2) c = COLOR.a > 0.5 ? mix(vec3(0.04, 0.07, 0.14), NOVA[int(w * 9.99)], step(0.62, fract(w * 13.0))) : ANTIGA[int(w * 7.99)] * 0.8;
	if (p == 3) c = CABELO[int(fract(u * 17.0) * 3.99)];
	if (p == 4) c = fract(w * 5.0) > 0.4 ? vec3(0.62, 0.50, 0.30) : vec3(0.06, 0.05, 0.045);
	if (p == 5) c = vec3(0.05, 0.035, 0.025);
	cor_g = c;
}
void fragment() { ALBEDO = cor_g * mix(1.0, 0.75, molhado); ROUGHNESS = 0.85; SPECULAR = 0.25; }
