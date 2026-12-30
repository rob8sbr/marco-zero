shader_type spatial;
render_mode cull_disabled;
// Bichos. COLOR.rgb = cor (vezes a cor do indivíduo), COLOR.a = perna: 0,5 parada, 0 e 1 em lados opostos do passo
// INSTANCE_CUSTOM: x = fase, y = 1 asas, z = passo, w = altura do quadril
#include "comum.gdshaderinc"
void vertex() {
	float f = INSTANCE_CUSTOM.x * 40.0;
	if (INSTANCE_CUSTOM.y > 0.5) { float a = sin(TIME * mix(1.2, 9.0, INSTANCE_CUSTOM.z) + f) * mix(0.10, 0.75, INSTANCE_CUSTOM.z) + 0.12; float z = abs(VERTEX.z); VERTEX.y += z * a; VERTEX.z *= 1.0 - abs(a) * 0.25; }
	else if (abs(COLOR.a - 0.5) > 0.1) { float a = (COLOR.a - 0.5) * 2.0 * sin(TIME * 5.0 + f) * 0.5 * INSTANCE_CUSTOM.z; float dy = min(VERTEX.y - INSTANCE_CUSTOM.w, 0.0); VERTEX.x += dy * sin(a); }
}
void fragment() { ALBEDO = COLOR.rgb * mix(1.0, 0.75, molhado); ROUGHNESS = 0.8; SPECULAR = 0.3; if (!FRONT_FACING) NORMAL = -NORMAL; }
