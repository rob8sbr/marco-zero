global uniform float vento_forca;
global uniform vec2 vento_dir;
global uniform float noite;
global uniform float molhado;
global uniform float nivel_agua;

float sorte(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
float ruido(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(sorte(i), sorte(i + vec2(1, 0)), f.x), mix(sorte(i + vec2(0, 1)), sorte(i + vec2(1, 1)), f.x), f.y);
}
float nuvem(vec2 p) { return ruido(p) * 0.55 + ruido(p * 2.03 + 7.1) * 0.28 + ruido(p * 4.1 + 3.7) * 0.17; }

// Rajadas que atravessam o bairro na direção do vento
vec2 rajada(vec2 xz, float t) {
	float r = ruido(xz * 0.045 - vento_dir * t * (0.35 + vento_forca * 0.9));
	float s = sin(t * (1.1 + vento_forca) + dot(xz, vento_dir) * 0.35) * 0.5 + 0.5;
	return vento_dir * vento_forca * (0.35 + 0.85 * r + 0.3 * s);
}
