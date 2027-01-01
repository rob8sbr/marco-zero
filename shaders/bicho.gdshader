shader_type spatial;
render_mode cull_disabled;
// Bichos. COLOR.rgb = cor (vezes a cor do indivíduo), COLOR.a = perna: 0,5 parada, 0 e 1 em lados opostos do passo
// Em gente, 0,56 é a arma e 0,44 é o braço que a segura: giram em combate
// INSTANCE_CUSTOM: x = fase, y = 1 asas (de 0,01 a 0,49: giro da arma, 0,25 = nenhum), z = passo, w = altura do quadril
#include "comum.gdshaderinc"
void vertex() {
	float f = INSTANCE_CUSTOM.x * 40.0;
	if (INSTANCE_CUSTOM.y > 0.5) { float a = sin(TIME * mix(1.2, 9.0, INSTANCE_CUSTOM.z) + f) * mix(0.10, 0.75, INSTANCE_CUSTOM.z) + 0.12; float z = abs(VERTEX.z); VERTEX.y += z * a; VERTEX.z *= 1.0 - abs(a) * 0.25; }
	else if (abs(COLOR.a - 0.5) > 0.1) { float a = (COLOR.a - 0.5) * 2.0 * sin(TIME * 5.0 + f) * 0.5 * INSTANCE_CUSTOM.z; float dy = min(VERTEX.y - INSTANCE_CUSTOM.w, 0.0); VERTEX.x += dy * sin(a); }
	else if (INSTANCE_CUSTOM.y > 0.005 && abs(COLOR.a - 0.5) > 0.03) {
		float g = (INSTANCE_CUSTOM.y - 0.25) / 0.15; bool arma = COLOR.a > 0.5; vec2 c = arma ? vec2(0.18, 1.18) : vec2(0.02, 1.38); float a = arma ? g : abs(g) * 0.6;
		mat2 m = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))); VERTEX.xy = c + m * (VERTEX.xy - c); NORMAL.xy = m * NORMAL.xy;
		if (arma) VERTEX.xy += vec2(0.26, 0.20) * clamp(abs(g) / 1.4, 0.0, 1.0);
	}
}
void fragment() { ALBEDO = COLOR.rgb * mix(1.0, 0.75, molhado); ROUGHNESS = 0.8; SPECULAR = 0.3; if (!FRONT_FACING) NORMAL = -NORMAL; }
