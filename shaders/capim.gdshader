shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "comum.gdshaderinc"
uniform vec3 pe : source_color = vec3(0.20, 0.25, 0.10);
uniform vec3 ponta : source_color = vec3(0.42, 0.50, 0.22);
uniform vec3 seca : source_color = vec3(0.60, 0.54, 0.33);
uniform float some_ini = 34.0;
uniform float some_fim = 48.0;
uniform float surge_ini = -2.0;
uniform float surge_fim = -1.0;
varying vec3 cor;
varying float alt;
void vertex() {
	vec3 raiz = MODEL_MATRIX[3].xyz; vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	alt = UV.y;
	float d = distance(raiz.xz, CAMERA_POSITION_WORLD.xz), s = sorte(raiz.xz);
	float vivo = (1.0 - smoothstep(some_ini, some_fim, d + s * 8.0)) * smoothstep(surge_ini, surge_fim, d + s * 8.0);
	vec2 r = rajada(raiz.xz, TIME);
	float h = w.y - raiz.y;
	float tre = sin(TIME * (5.0 + 5.0 * vento_forca) + s * 30.0 + UV.x * 5.0) * (0.03 + 0.10 * vento_forca);
	vec2 mov = (r * 1.15 + vento_dir.yx * tre) * alt * alt * max(h, 0.05) * 1.5;
	w.xz += mov; w.y -= min(dot(mov, mov) * 0.55 / max(h, 0.1), h * 0.55);
	w = mix(raiz - vec3(0.0, 0.05, 0.0), w, vivo);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.75));
	float g = nuvem(raiz.xz * 0.12);
	cor = mix(pe, mix(ponta, seca, clamp(smoothstep(0.45, 0.8, g) * 0.6 + step(0.86, fract(s * 9.1 + UV.x)) * 0.6 + COLOR.r, 0.0, 1.0)), pow(alt, 0.8)) * mix(0.8, 1.2, s) * (1.0 + (r.x + r.y) * 0.25 * alt);
}
void fragment() {
	ALBEDO = cor * mix(1.0, 0.75, molhado); ROUGHNESS = mix(0.62, 0.35, molhado); SPECULAR = 0.12;
	AO = mix(0.35, 1.0, alt); AO_LIGHT_AFFECT = 0.5;
	BACKLIGHT = cor * vec3(0.45, 0.5, 0.2) * alt;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
