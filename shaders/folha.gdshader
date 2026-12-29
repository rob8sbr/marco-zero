shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// COLOR.r = quanto balança com o tronco, COLOR.g = fase, COLOR.b = sombra por dentro da copa, COLOR.a = tremor
#include "comum.gdshaderinc"
uniform sampler2D folha_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tinta : source_color = vec3(1.0);
uniform vec3 luz_atras : source_color = vec3(0.35, 0.45, 0.10);
uniform float corte = 0.42;
varying float dentro;
varying vec3 tom;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 raiz = MODEL_MATRIX[3].xyz;
	vec2 r = rajada(raiz.xz, TIME);
	float fase = COLOR.g * 6.283 + TIME * (2.2 + 3.2 * vento_forca);
	vec3 mov = vec3(r.x, 0.0, r.y) * COLOR.r * 1.5;
	mov.xz += vec2(sin(fase * 0.7), cos(fase * 0.6)) * COLOR.r * 0.10 * vento_forca;
	mov += vec3(sin(fase * 2.1), sin(fase * 2.7 + 1.0) * 0.8, cos(fase * 2.3)) * COLOR.a * (0.02 + 0.10 * vento_forca);
	w += mov; w.y -= dot(mov.xz, mov.xz) * 0.06;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	dentro = COLOR.b;
	tom = mix(vec3(0.86, 0.90, 0.84), vec3(1.08, 1.06, 0.92), fract(COLOR.g * 3.7 + raiz.x * 0.13 + raiz.z * 0.07));
}
void fragment() {
	vec4 f = texture(folha_tex, UV);
	// mantém o volume da copa quando a textura encolhe com a distância
	vec2 tam = UV * vec2(textureSize(folha_tex, 0));
	float nivel = max(0.0, 0.5 * log2(max(dot(dFdx(tam), dFdx(tam)), dot(dFdy(tam), dFdy(tam)))));
	float a = f.a * (1.0 + nivel * 0.22);
	ALPHA = clamp((a - corte) / max(fwidth(a), 0.0001) + 0.5, 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = f.rgb * tinta * tom * mix(0.45, 1.0, dentro);
	ROUGHNESS = mix(0.55, 0.25, molhado); SPECULAR = 0.35;
	BACKLIGHT = luz_atras * f.rgb * 2.2 * dentro;
	AO = mix(0.25, 1.0, dentro); AO_LIGHT_AFFECT = 0.25;
	if (!FRONT_FACING) NORMAL = -NORMAL; // a normal acompanha a copa, não a folha
}
