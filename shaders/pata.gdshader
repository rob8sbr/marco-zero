shader_type spatial;
render_mode cull_disabled;
// Pernas de cavalos e bois puxando ou montados. COLOR.a = par da passada (0 ou 1), UV.x = altura do quadril, UV.y = lugar no corpo. INSTANCE_CUSTOM: x = fase, z = passo (0 parado)
#include "comum.gdshaderinc"
void vertex() {
	float f = TIME * 7.0 + INSTANCE_CUSTOM.x * 40.0 + UV.y * 0.9, s = sin(f + COLOR.a * PI), dy = VERTEX.y - UV.x, a = s * 0.42 * INSTANCE_CUSTOM.z;
	float joelho = max(0.0, cos(f + COLOR.a * PI)) * 0.16 * INSTANCE_CUSTOM.z * smoothstep(-0.25, -0.95, dy);
	VERTEX.x += -dy * sin(a) * -1.0 - joelho * 0.6; VERTEX.y += dy * (cos(a) - 1.0) + joelho;
}
void fragment() { ALBEDO = COLOR.rgb * mix(1.0, 0.75, molhado); ROUGHNESS = 0.8; SPECULAR = 0.3; if (!FRONT_FACING) NORMAL = -NORMAL; }
