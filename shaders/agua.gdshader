shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, specular_schlick_ggx, shadows_disabled;
#include "comum.gdshaderinc"
uniform sampler2D tela : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D fundura : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D ondas : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ruidos : filter_linear_mipmap, repeat_enable; // R rede de luz, G espuma, B e A manchas
uniform sampler2D reflexo : source_color, filter_linear_mipmap, repeat_disable, hint_default_black;
uniform float tem_reflexo = 0.0;
uniform float correnteza = 0.55;
uniform vec3 absorve = vec3(0.62, 0.23, 0.27);
uniform vec3 turva : source_color = vec3(0.055, 0.125, 0.095);
uniform vec3 ceu : source_color = vec3(0.45, 0.6, 0.75);
uniform float sol = 1.0;
varying vec3 mundo;
varying vec2 rumo;
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; rumo = COLOR.rg * 2.0 - 1.0; }
vec3 pos_vista(vec2 uv, mat4 inv) {
	float z = textureLod(fundura, uv, 0.0).r;
	vec4 v = inv * vec4(uv * 2.0 - 1.0, z, 1.0);
	return v.xyz / v.w;
}
void fragment() {
	vec2 p = mundo.xz; float t = TIME;
	// duas fases que se alternam: a água corre sem esticar a textura
	float vel = correnteza * COLOR.b * 2.0;
	float a1 = fract(t * 0.16), a2 = fract(t * 0.16 + 0.5), peso = abs(a1 * 2.0 - 1.0);
	vec2 d1 = -rumo * vel * a1 / 0.16, d2 = -rumo * vel * a2 / 0.16;
	vec3 n1 = texture(ondas, (p + d1) / 5.5).xyz * 2.0 - 1.0, n2 = texture(ondas, (p + d2) / 5.5 + 0.37).xyz * 2.0 - 1.0;
	vec3 m1 = texture(ondas, (p + d1).yx / 1.7 + 0.2).xyz * 2.0 - 1.0, m2 = texture(ondas, (p + d2).yx / 1.7 + 0.7).xyz * 2.0 - 1.0;
	vec2 on = mix(n1.xy + m1.xy * 0.55, n2.xy + m2.xy * 0.55, peso);
	vec3 r1 = texture(ondas, p / 2.3 + vento_dir * t * 0.11).xyz * 2.0 - 1.0;
	on = on * (0.16 + vel * 0.22) + r1.xy * (0.05 + vento_forca * 0.26);
	if (molhado > 0.02) { // pingos
		vec2 c = p * 3.0, i = floor(c); float s = sorte(i), q = fract(t * 1.4 + s), r = length(fract(c) - 0.5 - (s - 0.5) * 0.4);
		on += normalize(fract(c) - 0.5 + 1e-4) * sin((r - q * 0.5) * 60.0) * smoothstep(0.08, 0.0, abs(r - q * 0.5)) * (1.0 - q) * molhado * 1.3;
	}
	float longe = 1.0 / (1.0 + length(VERTEX) * 0.012);
	vec3 nm = normalize(vec3(on.x * longe, 1.0, -on.y * longe));
	vec3 nv = normalize((VIEW_MATRIX * vec4(nm, 0.0)).xyz);

	vec3 f0 = pos_vista(SCREEN_UV, INV_PROJECTION_MATRIX);
	float prof0 = max(0.0, mundo.y - (INV_VIEW_MATRIX * vec4(f0, 1.0)).y);
	vec2 uv = SCREEN_UV + nm.xz * 0.055 * clamp(prof0 * 0.8, 0.0, 1.0) * longe;
	vec3 f1 = pos_vista(uv, INV_PROJECTION_MATRIX);
	if (f1.z > VERTEX.z) { uv = SCREEN_UV; f1 = f0; } // não puxar para a água o que está na frente dela
	vec3 chao = (INV_VIEW_MATRIX * vec4(f1, 1.0)).xyz;
	float prof = max(0.0, mundo.y - chao.y), anda = distance(f1, VERTEX);
	vec3 fundo_c = textureLod(tela, uv, 0.0).rgb;
	// rede de luz no fundo
	float ca = min(texture(ruidos, chao.xz / 3.4 + vec2(t * 0.021, t * 0.013)).r, texture(ruidos, chao.xz / 2.9 - vec2(t * 0.017, -t * 0.019)).r);
	fundo_c *= 1.0 + ca * 0.9 * sol * smoothstep(0.03, 0.4, prof) * exp(-prof * 0.7);
	vec3 passa = exp(-absorve * (prof * 0.9 + anda * 0.35));
	vec3 claro = turva * (0.12 + 1.1 * dot(ceu, vec3(0.333)));
	vec3 corpo = fundo_c * passa + claro * (1.0 - passa);

	vec3 v = VIEW;
	float fr = 0.02 + 0.98 * pow(1.0 - clamp(dot(nv, v), 0.0, 1.0), 5.0);
	vec2 ur = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + vec2(nm.x, -nm.z * 1.0) * 0.09;
	vec3 esp = mix(ceu, textureLod(reflexo, clamp(ur, vec2(0.002), vec2(0.998)), 1.0).rgb, tem_reflexo);

	// espuma onde a água encosta em alguma coisa
	float es1 = texture(ruidos, (p + d1) / 2.1).g, es2 = texture(ruidos, (p + d2) / 2.1 + 0.4).g, es = mix(es1, es2, peso);
	float beira = 1.0 - smoothstep(0.0, 0.09 + 0.03 * sin(t * 1.3 + p.x * 0.8 + p.y), prof0);
	float esp2 = smoothstep(0.50, 0.68, es + beira * 0.42 - 0.12) * beira;
	float fio = smoothstep(0.70, 0.86, es) * smoothstep(0.45, 0.75, texture(ruidos, (p + d1 * 0.3) / 23.0).b) * vel * 0.5;
	float ep = clamp(esp2 * 0.85 + fio, 0.0, 1.0);

	ALBEDO = vec3(0.86, 0.88, 0.85) * ep;
	EMISSION = mix(corpo, esp, clamp(fr, 0.0, 1.0)) * (1.0 - ep);
	NORMAL = nv;
	ROUGHNESS = mix(0.06, 0.8, ep);
	SPECULAR = 0.5;
	METALLIC = 0.0;
	ALPHA = smoothstep(0.0, 0.03, prof0);
}
void light() { // só o brilho do sol: o reflexo do céu já vem pronto
	vec3 h = normalize(LIGHT + VIEW);
	float b = pow(max(dot(NORMAL, h), 0.0), 420.0) * 1.6;
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * b * (1.0 - ROUGHNESS);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * max(dot(NORMAL, LIGHT), 0.0) * 0.3183;
}
