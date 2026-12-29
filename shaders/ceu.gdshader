shader_type sky;
render_mode use_half_res_pass;
#include "comum.gdshaderinc"
uniform float nublado : hint_range(0, 1) = 0.35;
uniform vec3 sol_dir = vec3(0.4, 0.6, 0.3);
uniform vec3 lua_dir = vec3(-0.4, 0.6, -0.3);
uniform vec3 sol_cor : source_color = vec3(1.0, 0.95, 0.85);
uniform vec3 zenite : source_color = vec3(0.10, 0.26, 0.56);
uniform vec3 horizonte : source_color = vec3(0.60, 0.72, 0.82);
uniform vec3 clarao : source_color = vec3(1.0, 0.7, 0.4);
uniform float brilho = 1.0;
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 6; i++) { s += a * ruido(p); p = p * 2.02 + vec2(17.3, 5.1); a *= 0.5; } return s; }
vec4 nuvens(vec3 d) {
	if (d.y < 0.02) return vec4(0.0);
	vec2 p = d.xz / (d.y + 0.12) * 1.15 + vento_dir * TIME * 0.006;
	float w = fbm(p * 0.7 + 3.0), c = fbm(p + w * 0.8);
	float lim = mix(0.66, 0.20, nublado), q = smoothstep(lim, lim + 0.22, c);
	vec2 sd = normalize(sol_dir.xz + 1e-3) * 0.09;
	float dens = fbm(p + sd + w * 0.8);
	float luz = clamp(0.62 + (c - dens) * 4.5, 0.0, 1.0);
	float perto = pow(max(dot(d, sol_dir), 0.0), 9.0);
	vec3 sombra = mix(horizonte, zenite, 0.35) * mix(0.72, 0.42, nublado);
	vec3 cl = mix(sombra, sol_cor * mix(1.05, 0.62, nublado) + clarao * perto * 0.7, luz) * mix(1.0, 0.75, nublado * q);
	return vec4(cl, q * smoothstep(0.02, 0.16, d.y));
}
void sky() {
	vec3 d = EYEDIR;
	
	if (AT_HALF_RES_PASS) { vec4 n = nuvens(d); COLOR = n.rgb; ALPHA = n.a; }
	else {
		float y = max(d.y, 0.0), mu = dot(d, sol_dir);
		vec3 c = mix(horizonte, zenite, pow(clamp(y, 0.0, 1.0), 0.48));
		float baixo = 1.0 - smoothstep(0.0, 0.45, abs(sol_dir.y));
		c += clarao * pow(max(mu, 0.0), 6.0) * exp(-y * 5.0) * (0.25 + baixo * 0.8) * (1.0 - nublado * 0.8);
		c += sol_cor * pow(max(mu, 0.0), 64.0) * 0.35 * (1.0 - nublado);
		c = mix(c, vec3(dot(c, vec3(0.33))) * vec3(0.92, 0.97, 1.03), nublado * 0.8);
		if (noite > 0.05) {
			vec2 e = vec2(atan(d.z, d.x) * 90.0, asin(clamp(d.y, -1.0, 1.0)) * 110.0), i = floor(e); float s = sorte(i);
			float br = step(0.975, s) * smoothstep(0.35, 0.0, length(fract(e) - 0.5)) * fract(s * 91.0) * step(0.03, d.y);
			c += vec3(0.9, 0.95, 1.0) * br * noite * noite * (1.0 - nublado) * 0.9;
			float l = dot(d, lua_dir); c += vec3(0.95, 0.95, 0.88) * (smoothstep(0.99985, 0.99992, l) * 1.6 + pow(max(l, 0.0), 700.0) * 0.12) * noite;
		}
		if (!AT_CUBEMAP_PASS) c += sol_cor * smoothstep(0.99990, 0.99996, mu) * 22.0 * step(0.0, sol_dir.y);
		vec4 n = AT_CUBEMAP_PASS ? nuvens(d) : HALF_RES_COLOR;
		c = mix(c, n.rgb, n.a);
		if (d.y < 0.0) c = mix(c, horizonte * 0.55, smoothstep(0.0, -0.15, d.y));
		COLOR = c * brilho;
	}
}
