shader_type spatial;
// Prédio visto de longe: janelas desenhadas na parede. UV em metros; COLOR.rgb = parede, COLOR.a = 0 a 0,45 antiga, 0,55 a 1 moderna
#include "comum.gdshaderinc"
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float mod = step(0.5, COLOR.a), vidro = smoothstep(0.80, 1.0, COLOR.a);
	vec2 u = vec2(UV.x, -UV.y), pas = mix(vec2(2.2, 3.7), vec2(2.9, 3.15), mod), id = floor(u / pas), f = fract(u / pas);
	vec2 meia = mix(vec2(0.24, 0.27), mix(vec2(0.31, 0.24), vec2(0.47, 0.42), vidro), mod);
	vec2 q = abs(f - vec2(0.5, 0.52)) - meia; float j = 1.0 - step(0.0, max(q.x, q.y)), mold = (1.0 - step(0.045, max(q.x, q.y))) - j;
	float d = length(VERTEX), s = sorte(id + floor(mundo.xz * 0.02)); vec3 c = COLOR.rgb * (0.86 + 0.24 * nuvem(vec2(mundo.x + mundo.z, mundo.y) * 0.25));
	c = mix(c, mix(vec3(0.80, 0.77, 0.70), c * 0.8, mod), mold);
	vec3 v = mix(vec3(0.05, 0.06, 0.07), vec3(0.16, 0.22, 0.24), max(vidro, s * 0.4));
	ALBEDO = mix(c, v, j) * mix(1.0, 0.72, molhado * (1.0 - j)); ROUGHNESS = mix(0.9, 0.12, j); SPECULAR = mix(0.25, 0.8, j); METALLIC = vidro * j * 0.35;
	EMISSION = j * step(0.62, s) * smoothstep(0.35, 0.8, noite) * mix(vec3(1.0, 0.62, 0.30), vec3(1.0, 0.84, 0.62), sorte(id.yx + 3.0)) * 0.5;
}
