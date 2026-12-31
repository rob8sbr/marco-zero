shader_type spatial;
// Névoa espessa sobre a terra que ninguém viu: folhas empilhadas, recortadas por ruído. De perto e de cima lê-se um corpo só, que rola devagar e se abre quando alguém passa
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "comum.gdshaderinc"
uniform sampler2D campo : filter_linear, repeat_disable; // r = desconhecido, g = o mesmo, espalhado
uniform sampler2D campo_a : filter_linear, repeat_disable; // como era antes da última descoberta
uniform sampler2D teto : filter_linear, repeat_disable; // altura do chão, alisada por cima dos morros
uniform float abre = 1.0;
uniform vec2 tam = vec2(3072.0, 2112.0);
uniform vec3 claro : source_color = vec3(0.86, 0.89, 0.91);
uniform vec3 escuro : source_color = vec3(0.50, 0.55, 0.60);
varying vec2 pm; varying float s;
float den(vec2 p) {
	vec2 u = (p + (vec2(textureLod(ruido_tex, p / 210.0, 0.0).r, textureLod(ruido_tex, p / 190.0 + 0.37, 0.0).r) - 0.5) * 30.0) / tam; vec2 a = texture(campo, u).rg, b = texture(campo_a, u).rg; a = mix(b, a, abre);
	vec2 f = max(max(-p, p - tam), vec2(0.0)); // além da borda do mapa a névoa segue e se desfaz
	return smoothstep(0.05, 0.55, a.r) * smoothstep(0.22, 0.80, a.g) * (1.0 - smoothstep(120.0, 370.0, max(f.x, f.y)));
}
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; pm = w.xz; s = UV2.x; float d = den(pm); float t = TIME;
	float o = textureLod(ruido_tex, (pm + vec2(t * 1.6, t * 0.9)) / 1500.0, 0.0).r;
	float h = max(textureLod(teto, pm / tam, 0.0).r, 0.0);
	w.y = h * d + 1.2 + d * (3.0 + s * (9.0 + 15.0 * o)); VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}
void fragment() {
	float d = den(pm); if (d < 0.01) discard;
	float t = TIME;
	float a = nuvem((pm + vec2(t * 1.3, t * 0.7)) * 0.045), b = nuvem((pm - vec2(t * 0.8, -t * 1.1)) * 0.16 + 7.0), c = nuvem(pm * 0.55 + vec2(t * 0.12, -t * 0.09));
	float n = clamp((a * 0.60 + b * 0.30 + c * 0.10 - 0.22) * 1.75, 0.0, 1.0);
	float cheio = n * 0.85 + 0.22; // até que altura a névoa chega neste ponto
	float al = s < 0.01 ? 1.0 : smoothstep(0.0, 0.20, cheio - s);
	float luz = clamp(0.25 + s * 0.75 + (b - 0.5) * 0.35, 0.0, 1.0);
	ALBEDO = mix(escuro, claro, luz);
	ALPHA = clamp(al * smoothstep(0.0, 0.55, d + (b - 0.5) * 0.35 * (1.0 - d)), 0.0, 1.0);
}
