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
varying vec3 mundo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float fundo_y(vec2 uv, mat4 ip, mat4 iv) { vec4 v = ip * vec4(uv * 2.0 - 1.0, textureLod(fundura, uv, 0.0).r, 1.0); return (iv * vec4(v.xyz / v.w, 1.0)).y; }
void fragment() {
	vec2 p = mundo.xz; float t = TIME, d = length(VERTEX);
	vec3 a = texture(ondas, p / 7.0 + vento_dir * t * 0.035).xyz * 2.0 - 1.0, b = texture(ondas, p.yx / 2.6 - vento_dir * t * 0.06).xyz * 2.0 - 1.0;
	vec2 on = (a.xy * 0.16 + b.xy * 0.10) * (0.5 + vento_forca) / (1.0 + d * 0.006);
	vec3 nm = normalize(vec3(on.x, 1.0, -on.y));
	float prof = max(0.0, mundo.y - fundo_y(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX));
	vec2 uv = SCREEN_UV + nm.xz * 0.04 * clamp(prof, 0.0, 1.0) / (1.0 + d * 0.02);
	float p2 = mundo.y - fundo_y(uv, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); if (p2 < 0.0) { uv = SCREEN_UV; p2 = prof; }
	vec3 passa = exp(-absorve * p2 * 1.25);
	vec3 corpo = textureLod(tela, uv, 0.0).rgb * passa + turva * (0.15 + dot(horizonte, vec3(0.36))) * (1.0 - passa);
	vec3 V = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz), R = reflect(-V, nm);
	float fr = 0.02 + 0.90 * pow(1.0 - clamp(dot(nm, V), 0.0, 1.0), 5.0);
	vec3 ceu = mix(horizonte, zenite, pow(clamp(R.y, 0.0, 1.0), 0.55));
	float es = texture(ruidos, p / 3.1 + vento_dir * t * 0.02).g, beira = 1.0 - smoothstep(0.0, 0.32 + 0.08 * sin(t * 1.1 + p.x * 0.3), prof);
	float ep = smoothstep(0.50, 0.70, es + beira * 0.42 - 0.12) * beira * 0.75 * (1.0 - smoothstep(150.0, 500.0, d));
	ALBEDO = vec3(0.86, 0.88, 0.85) * ep; EMISSION = mix(corpo, ceu, fr) * (1.0 - ep);
	NORMAL = normalize((VIEW_MATRIX * vec4(nm, 0.0)).xyz); ROUGHNESS = mix(0.10, 0.9, ep); SPECULAR = 0.35 * sol;
	ALPHA = smoothstep(0.0, 0.05, prof);
}
