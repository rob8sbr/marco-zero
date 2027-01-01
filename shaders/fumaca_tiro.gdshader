shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Fumaça (y = 0), fumaça de incêndio (0,2), poeira (0,5), água (0,7) e clarão (1) dos combates. INSTANCE_CUSTOM: x = idade de 0 a 1, z = sorteio
#include "comum.gdshaderinc"
varying vec3 inf;
void vertex() {
	inf = INSTANCE_CUSTOM.xyz; float e = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * e, INV_VIEW_MATRIX[1] * e, INV_VIEW_MATRIX[2] * e, MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float luz = mix(1.0, 0.16, noite);
	if (inf.y > 0.9) { float a = atan(p.y, p.x); float f = smoothstep(0.55 + 0.4 * sin(a * 5.0 + inf.z * 30.0), 0.0, r); ALBEDO = vec3(3.2, 2.1, 0.9); ALPHA = f * (1.0 - inf.x); }
	else {
		float n = nuvem(p * 3.0 + inf.z * 90.0 + inf.x * 1.5); float f = smoothstep(1.0, 0.25, r + (n - 0.5) * 0.7);
		ALBEDO = (inf.y > 0.6 ? vec3(0.90, 0.95, 0.97) : inf.y > 0.3 ? vec3(0.50, 0.40, 0.29) : inf.y > 0.1 ? vec3(0.10, 0.095, 0.09) : vec3(0.86, 0.86, 0.84)) * (0.8 + 0.3 * n) * luz; ALPHA = clamp(f * (inf.y > 0.6 ? 0.85 : inf.y > 0.3 ? 0.45 : inf.y > 0.1 ? 1.0 : 0.75) * pow(1.0 - inf.x, inf.y > 0.1 && inf.y < 0.3 ? 0.7 : 1.3), 0.0, 1.0);
	}
}
