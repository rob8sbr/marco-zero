shader_type spatial;
// Vidro com um cômodo de mentira atrás: UV em metros; COLOR.r = sorteio da janela, COLOR.g = chance de luz, COLOR.b = cortina
#include "comum.gdshaderinc"
uniform vec2 comodo = vec2(3.4, 3.1);
uniform float fundo = 4.5;
uniform vec3 tinta : source_color = vec3(0.72, 0.80, 0.80);
uniform float espelho = 0.10;
varying vec3 olho;
void vertex() {
	vec3 cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX;
	vec3 n = normalize(NORMAL), t = normalize(TANGENT), b = BINORMAL;
	olho = vec3(dot(cam, t), dot(cam, b), dot(cam, n));
}
void fragment() {
	float sj = round(COLOR.r * 255.0) / 255.0; // sem isto o sorteio muda de ponto a ponto
	vec2 m = vec2(UV.x, -UV.y);
	vec2 id = floor(m / comodo);
	float s = sorte(id * 0.37 + sj * 17.3 + 0.11), s2 = sorte(id * 0.71 + sj * 5.1 + 3.3);
	vec3 p = vec3(fract(m / comodo) * comodo, 0.0);
	vec3 d = -normalize(olho);
	vec3 lim = vec3(d.x > 0.0 ? comodo.x : 0.0, d.y > 0.0 ? comodo.y : 0.0, -fundo);
	vec3 t = (lim - p) / (d + vec3(1e-5));
	float k = min(t.x, min(t.y, max(t.z, 0.0)));
	vec3 h = p + d * k;
	vec3 parede = mix(vec3(0.78, 0.72, 0.62), vec3(0.62, 0.70, 0.72), s2);
	vec3 c = parede * 0.8;
	if (k == t.y) c = d.y > 0.0 ? vec3(0.85) : vec3(0.32, 0.21, 0.13);
	else if (k == t.x) c = parede * 0.65;
	else { // parede do fundo: porta, quadro e móvel
		vec2 q = h.xy / comodo;
		if (q.x > 0.12 && q.x < 0.38 && q.y < 0.68) c = vec3(0.30, 0.20, 0.13);
		if (q.x > 0.52 && q.x < 0.86 && q.y > 0.45 && q.y < 0.70) c = mix(vec3(0.5, 0.25, 0.15), vec3(0.2, 0.35, 0.45), s);
		if (q.x > 0.48 && q.x < 0.94 && q.y < 0.28) c = vec3(0.42, 0.34, 0.28);
	}
	c *= mix(1.0, 0.35, clamp(-h.z / fundo, 0.0, 1.0));
	float acesa = step(1.0 - COLOR.g, s) * smoothstep(0.25 + s2 * 0.3, 0.6 + s2 * 0.35, noite);
	vec3 morna = mix(vec3(1.0, 0.66, 0.34), vec3(1.0, 0.86, 0.68), s2);
	float foco = 1.0 / (0.7 + 0.25 * dot(h - vec3(comodo.x * 0.5, comodo.y * 0.92, -1.6), h - vec3(comodo.x * 0.5, comodo.y * 0.92, -1.6)));
	// cortinas
	vec2 uv = p.xy / comodo;
	float abre = 0.10 + 0.40 * fract(s * 7.7);
	float cor = step(1.0 - COLOR.b * (1.0 - espelho * 1.6), s2) * step(min(uv.x, 1.0 - uv.x), abre);
	float prega = 0.75 + 0.25 * sin(p.x * 38.0);
	vec3 pano = mix(vec3(0.80, 0.77, 0.70), vec3(0.62, 0.55, 0.46), s) * prega;
	vec3 dia = mix(c * 0.16, pano * 0.42, cor) * tinta;
	ALBEDO = mix(dia, vec3(0.85) * tinta, espelho);
	EMISSION = acesa * morna * mix(c * foco * 1.5, pano * 0.55, cor) * tinta * 1.6;
	METALLIC = espelho;
	SPECULAR = 0.9;
	ROUGHNESS = 0.035;
	// vidro nunca é perfeitamente plano
	vec3 w = vec3((nuvem(UV * 0.55 + s * 9.0) - 0.5) * 0.02, (nuvem(UV * 0.55 + 31.0) - 0.5) * 0.02, 0.0);
	NORMAL = normalize(NORMAL + TANGENT * w.x + BINORMAL * w.y);
}
