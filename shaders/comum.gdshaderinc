global uniform float vento_forca;
global uniform vec2 vento_dir;
global uniform float noite;
global uniform float molhado;
global uniform float nivel_agua;

float sorte(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
// Ruído lido de uma textura pronta: calcular na hora custava caro em cada ponto da tela
global uniform sampler2D ruido_tex : filter_linear_mipmap, repeat_enable;
float ruido(vec2 p) { return textureLod(ruido_tex, p / 32.0, 0.0).g; }
float nuvem(vec2 p) { return texture(ruido_tex, p / 32.0).r; }

// Rajadas que atravessam o bairro na direção do vento
vec2 rajada(vec2 xz, float t) {
	float r = ruido(xz * 0.045 - vento_dir * t * (0.35 + vento_forca * 0.9));
	float s = sin(t * (1.1 + vento_forca) + dot(xz, vento_dir) * 0.35) * 0.5 + 0.5;
	return vento_dir * vento_forca * (0.35 + 0.85 * r + 0.3 * s);
}
