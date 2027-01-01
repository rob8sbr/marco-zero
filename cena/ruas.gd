class_name Ruas
## Pisos, meios-fios, ponte, cais, deque e mobiliário. y = 0 é a calçada; a rua fica 15 cm abaixo.
const RUA := -0.15
const FERRO := Color("#1f2326")

static func piso(m: Malha, mat: String, x0: float, z0: float, x1: float, z1: float, y: float, c := Color.WHITE) -> void:
	m.quad(mat, Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0), c, x0, -z1)

## Quadra com cantos redondos: miolo, meio-fio de pedra e borda
static func quadra(m: Malha, mat: String, fio: String, x0: float, z0: float, x1: float, z1: float, r: float) -> void:
	var p := []; var N := 8
	# contorno: leste, norte, oeste, sul
	for q in [[x1 - r, z1 - r, 90.0], [x1 - r, z0 + r, 0.0], [x0 + r, z0 + r, -90.0], [x0 + r, z1 - r, -180.0]]:
		for k in N + 1: var a := deg_to_rad(q[2] - 90.0 * k / N); p.append(Vector3(q[0] + cos(a) * r, 0, q[1] + sin(a) * r))
	var c := Vector3((x0 + x1) / 2, 0, (z0 + z1) / 2); var pedra := Color("#cfc8bb")
	for k in p.size():
		var a: Vector3 = p[k]; var b: Vector3 = p[(k + 1) % p.size()]; m.tri(mat, c, a, b, Vector3.UP)
		var na := (b - a).cross(Vector3.UP).normalized(); if na.dot(a - c) < 0: na = -na
		if (b - a).cross(Vector3.UP).dot(na) > 0: m.quad(fio, a + Vector3(0, RUA - 0.02, 0), b + Vector3(0, RUA - 0.02, 0), b + Vector3(0, 0.015, 0), a + Vector3(0, 0.015, 0), pedra)
		else: m.quad(fio, b + Vector3(0, RUA - 0.02, 0), a + Vector3(0, RUA - 0.02, 0), a + Vector3(0, 0.015, 0), b + Vector3(0, 0.015, 0), pedra)
		var ia := a - na * 0.18; var ib := b - na * 0.18
		if a.distance_to(b) > 0.01: m.tri(fio, a + Vector3(0, 0.015, 0), b + Vector3(0, 0.015, 0), ib + Vector3(0, 0.015, 0), Vector3.UP, pedra); m.tri(fio, a + Vector3(0, 0.015, 0), ib + Vector3(0, 0.015, 0), ia + Vector3(0, 0.015, 0), Vector3.UP, pedra)

static func passeio(m: Malha, mat: String, x0: float, z0: float, x1: float, z1: float) -> void: # faixa de calçada na beira do verde
	m.caixa(mat, Vector3((x0 + x1) / 2, -0.3, (z0 + z1) / 2), Vector3(x1 - x0, 0.315, z1 - z0), Color.WHITE, "fdetc")

static func tudo(m: Malha) -> void:
	# ruas antigas em pedra, novas em asfalto
	piso(m, "paralelo", -170, 24, -8, 34, RUA); piso(m, "paralelo", -170, -42, -8, -32, RUA); piso(m, "paralelo", -80, -32, -70, 24, RUA)
	piso(m, "asfalto", -8, -170, 8, 42, RUA); piso(m, "asfalto", 8, 24, 170, 34, RUA); piso(m, "asfalto", 8, -42, 170, -32, RUA); piso(m, "asfalto", 70, -32, 80, 24, RUA); piso(m, "asfalto", -8, 92, 8, 170, RUA)
	for q in [[-70.0, -32.0, "paralelo"], [-12.0, -32.0, "paralelo"], [-70.0, 20.0, "paralelo"], [-12.0, 20.0, "paralelo"], [8.0, -32.0, "asfalto"], [66.0, -32.0, "asfalto"], [8.0, 20.0, "asfalto"], [66.0, 20.0, "asfalto"]]: piso(m, q[2], q[0], q[1], q[0] + 4.0, q[1] + 4.0, RUA)
	quadra(m, "cais", "cantaria", -70, -32, -8, 24, 3.0); quadra(m, "calcada", "concreto", 8, -32, 70, 24, 3.5)
	for q in [["cais", -170.0, 34.0, -8.0, 38.0], ["calcada", 8.0, 34.0, 170.0, 38.0], ["cais", -170.0, 22.0, -80.0, 24.0], ["calcada", 80.0, 22.0, 170.0, 24.0], ["cais", -82.0, -32.0, -80.0, 24.0], ["calcada", 80.0, -32.0, 82.0, 24.0], ["cais", -170.0, -32.0, -80.0, -30.0], ["calcada", 80.0, -32.0, 170.0, -30.0], ["cais", -170.0, -44.0, -8.0, -42.0], ["calcada", 8.0, -44.0, 170.0, -42.0], ["concreto", -10.0, -170.0, -8.0, -44.0], ["concreto", 8.0, -170.0, 10.0, -44.0], ["concreto", -10.0, 92.0, -8.0, 170.0], ["concreto", 8.0, 92.0, 10.0, 170.0], ["cais", -10.0, 38.0, -6.8, 42.0], ["cais", 6.8, 38.0, 10.0, 42.0]]: passeio(m, q[0], q[1], q[2], q[3], q[4])
	# pintura: eixo, bordas e faixas de travessia
	var t := Color(0.93, 0.92, 0.88, 0.55); var am := Color(0.90, 0.68, 0.16, 0.6); var y := RUA + 0.012; var z := -168.0
	while z < 160.0:
		if z < -45 or z > -29 and z < 20 or z > 94: piso(m, "cal", -0.07, z, 0.07, z + 2.2, y, am)
		z += 4.4
	for q in [[29.0, 12.0, 166.0], [-37.0, 12.0, 166.0]]:
		var x: float = q[1]
		while x < q[2]:
			if x < 64 or x > 84: piso(m, "cal", x, q[0] - 0.07, x + 2.2, q[0] + 0.07, y, am)
			x += 4.4
	for q in [[-7.4, 21.0], [-7.4, -30.6], [-7.4, 34.8], [-7.4, -45.2]]: for k in 12: piso(m, "cal", q[0] + k * 1.27, q[1], q[0] + k * 1.27 + 0.62, q[1] + 2.4, y, t)
	for x in [9.6, 66.0, 81.0]: for k in 8: for zz in [24.5, -41.5]: piso(m, "cal", x, zz + k * 1.2, x + 2.4, zz + k * 1.2 + 0.6, y, t)

## Ponte de pedra com três arcos
static func alto_ponte(z: float) -> float: return RUA + 1.95 * pow(maxf(0.0, 1.0 - pow((z - 67.0) / 25.0, 2.0)), 1.35)

static func ponte(m: Malha) -> void:
	var W := 6.4; var vaos := [[48.5, 59.5], [61.5, 72.5], [74.5, 85.5]]; var c := Color("#ffffff"); var dz := 0.5; var z := 42.0
	var baixo := func(q: float) -> float:
		for v in vaos: if q > v[0] and q < v[1]: var t: float = (q - (v[0] + v[1]) / 2) / ((v[1] - v[0]) / 2); var top: float = alto_ponte((v[0] + v[1]) / 2) - 0.6; return -1.75 + (top + 1.75) * sqrt(maxf(0.0, 1.0 - t * t))
		return -4.6
	while z < 92.0:
		var a := z; var b := z + dz; var ya := alto_ponte(a); var yb := alto_ponte(b); var m2 := (a + b) / 2; var dentro: bool = baixo.call(m2) > -4.5
		var ba: float = baixo.call(a + 0.001) if dentro else -4.6; var bb: float = baixo.call(b - 0.001) if dentro else -4.6; var par := 1.0
		m.quad("paralelo", Vector3(-4.6, yb, b), Vector3(4.6, yb, b), Vector3(4.6, ya, a), Vector3(-4.6, ya, a), c, -4.6, -b)
		for s in [-1, 1]:
			var x := s * W as float; var xi := s * (W - 0.45) as float
			var P := [Vector3(x, ba, a), Vector3(x, bb, b), Vector3(x, yb + par, b), Vector3(x, ya + par, a)]; if s > 0: P = [P[1], P[0], P[3], P[2]]
			parede_livre(m, "pedra", P, s, a, b)
			m.quad("cantaria", Vector3(minf(x, xi) - 0.06, yb + par, b), Vector3(maxf(x, xi) + 0.06, yb + par, b), Vector3(maxf(x, xi) + 0.06, ya + par, a), Vector3(minf(x, xi) - 0.06, ya + par, a), Color("#ddd4c5"), 0, -b)
			for l in [[x + s * 0.06, s], [xi - s * 0.06, -s]]: # borda da guarda
				var q := [Vector3(l[0], ya + par - 0.16, a), Vector3(l[0], yb + par - 0.16, b), Vector3(l[0], yb + par, b), Vector3(l[0], ya + par, a)]; if l[1] > 0: q = [q[1], q[0], q[3], q[2]]
				m.quad("cantaria", q[0], q[1], q[2], q[3], Color("#ddd4c5"), a, 0)
			var I := [Vector3(xi, ya, a), Vector3(xi, yb, b), Vector3(xi, yb + par, b), Vector3(xi, ya + par, a)]; if s < 0: I = [I[1], I[0], I[3], I[2]]
			parede_livre(m, "pedra", I, -s, a, b)
			var x0 := minf(xi, s * 4.6); var x1 := maxf(xi, s * 4.6); m.quad("cais", Vector3(x0, yb + 0.15, b), Vector3(x1, yb + 0.15, b), Vector3(x1, ya + 0.15, a), Vector3(x0, ya + 0.15, a), c, x0, -b)
			var F := [Vector3(s * 4.6, ya, a), Vector3(s * 4.6, yb, b), Vector3(s * 4.6, yb + 0.15, b), Vector3(s * 4.6, ya + 0.15, a)]; if s < 0: F = [F[1], F[0], F[3], F[2]]
			F = [F[1], F[0], F[3], F[2]]; m.quad("cantaria", F[0], F[1], F[2], F[3], Color("#cfc8bb"), a, 0)
			if dentro: # aduelas na boca do arco
				m.barra("cantaria", Vector3(x + s * 0.05, ba, a), Vector3(x + s * 0.05, bb, b), 0.42, Color("#d6ccbb"), 0.2)
		if dentro: m.quad("pedra", Vector3(-W, ba, a), Vector3(W, ba, a), Vector3(W, bb, b), Vector3(-W, bb, b), Color(0.8, 0.8, 0.8), 0, a)
		z += dz
	for v in [48.5, 60.5, 73.5, 85.5]: # talha-mares e pés dos arcos
		for s in [-1, 1]: m.torno("pedra", Vector3(s * W, -4.6, v), [Vector2(1.15, 0), Vector2(1.15, 3.7), Vector2(0.9, 4.0), Vector2(0.0, 4.9)], 14, c)
	for z2 in [42.4, 91.6]: for s in [-1, 1]: m.caixa("cantaria", Vector3(s * (W - 0.2), RUA, z2), Vector3(0.9, 1.9, 0.9), Color("#ddd4c5")); m.torno("cantaria", Vector3(s * (W - 0.2), RUA + 1.9, z2), [Vector2(0.5, 0), Vector2(0.5, 0.1), Vector2(0.12, 0.2), Vector2(0.34, 0.45), Vector2(0.3, 0.7), Vector2(0, 0.95)], 16, Color("#ddd4c5"))

static func parede_livre(m: Malha, mat: String, P: Array, lado: float, a: float, _b: float) -> void: # quatro cantos em alturas livres, UV presa ao mundo
	m.quad(mat, P[0], P[1], P[2], P[3], Color.WHITE, (P[0] as Vector3).z * -lado, (P[0] as Vector3).y)

static func cais(m: Malha) -> void:
	var x0 := -64.0; var x1 := -24.0; var z := 47.0; piso(m, "paralelo", x0, 38, x1, z - 0.5, 0.01, Color(1, 0.98, 0.94)); m.caixa("cantaria", Vector3((x0 + x1) / 2, -0.42, z - 0.1), Vector3(x1 - x0 + 0.5, 0.5, 0.95), Color("#d8cfc0"))
	m.pano("pedra", x0, -5.0, x1, -0.4, z, Color(0.95, 0.95, 0.95))
	for q in [[x0, -1.0], [x1, 1.0]]: m.caixa("pedra", Vector3(q[0], -5.0, (38.0 + z) / 2), Vector3(0.7, 5.0, z - 38.0), Color.WHITE, "fdec")
	for k in 9: m.caixa("cantaria", Vector3(-44.0 + 2.0 + k * 0.42, -5.0, z + 0.9), Vector3(0.42, 4.86 - k * 0.19, 1.8), Color("#cfc6b6"), "fdec") # escada até a água
	for k in 7: m.torno("ferro", Vector3(-61 + k * 5.6 + (1.8 if k == 3 else 0.0), 0.08, z - 0.35), [Vector2(0.16, 0), Vector2(0.13, 0.08), Vector2(0.12, 0.38), Vector2(0.2, 0.46), Vector2(0.17, 0.56), Vector2(0, 0.6)], 14, FERRO)
	for p in [Vector3(-58, 0, 42), Vector3(-57.2, 0, 42.6), Vector3(-57.7, 0.85, 42.2), Vector3(-29, 0, 41.5)]: caixote(m, p)
	for p in [Vector3(-55.6, 0, 42.4), Vector3(-30.4, 0, 41.8), Vector3(-30.0, 0, 42.8)]: barril(m, p)

static func caixote(m: Malha, p: Vector3) -> void:
	m.caixa("tabua", p, Vector3(0.8, 0.8, 0.8)); for s in [-1, 1]: for h in [0.0, 0.7]: m.caixa("tabua", p + Vector3(0, h, s * 0.41), Vector3(0.86, 0.1, 0.03), Color(0.7, 0.65, 0.6)); m.caixa("tabua", p + Vector3(s * 0.41, h, 0), Vector3(0.03, 0.1, 0.86), Color(0.7, 0.65, 0.6))
static func barril(m: Malha, p: Vector3) -> void:
	m.torno("tabua", p, [Vector2(0.27, 0), Vector2(0.34, 0.3), Vector2(0.35, 0.45), Vector2(0.34, 0.6), Vector2(0.27, 0.9), Vector2(0.24, 0.9), Vector2(0, 0.88)], 16); for h in [0.18, 0.72]: m.torno("ferro", p, [Vector2(0.325, h), Vector2(0.335, h + 0.06)], 16, FERRO)

static func deque(m: Malha) -> void:
	var x := 48.0; var y := -0.62; var z := 41.6; var i := 0
	while z < 58.0:
		var f := 0.0 if z > 45.0 else (45.0 - z) * 0.16; m.caixa("tabua", Vector3(x, y - 0.05 + f, z), Vector3(2.7, 0.05, 0.17), Color(0.85, 0.8, 0.74).lerp(Color.WHITE, fmod(i * 0.37, 1.0))); z += 0.19; i += 1
	for k in 6: for s in [-1, 1]: var q := Vector3(x + s * 1.2, -5, 43.6 + k * 2.8); m.caixa("tabua", q, Vector3(0.2, 5.1, 0.2), Color(0.6, 0.55, 0.5))
	for s in [-1, 1]: m.caixa("tabua", Vector3(x + s * 1.2, y - 0.24, 51.5), Vector3(0.1, 0.18, 13.0), Color(0.6, 0.55, 0.5))
	for k in 4: m.caixa("tabua", Vector3(x + 1.25, y, 46.5 + k * 3.7), Vector3(0.14, 0.9, 0.14), Color(0.7, 0.65, 0.6))
	for k in 3: m.barra("tabua", Vector3(x + 1.25, y + 0.82, 46.5 + k * 3.7), Vector3(x + 1.25, y + 0.82, 50.2 + k * 3.7), 0.05, Color(0.8, 0.72, 0.6))

static func canoa(m: Malha, p: Vector3, giro: float, L := 5.4, cor := Color("#7a5a3c")) -> void:
	var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, giro), p); var S := []; var N := 14
	for k in N + 1: var t := float(k) / N * 2 - 1; var w := 0.52 * pow(maxf(0.0, 1 - absf(t) ** 2.6), 0.8) + 0.02; S.append([t * L / 2, w, 0.34 + 0.24 * pow(absf(t), 3.0), -0.12 + 0.16 * pow(absf(t), 4.0)])
	for k in N:
		var a: Array = S[k]; var b: Array = S[k + 1]
		for s in [-1, 1]:
			var A := Vector3(a[0], a[2], s * a[1]); var B := Vector3(b[0], b[2], s * b[1]); var C := Vector3(b[0], b[3], s * b[1] * 0.45); var D := Vector3(a[0], a[3], s * a[1] * 0.45); var C2 := Vector3(b[0], b[3], 0); var D2 := Vector3(a[0], a[3], 0); var c2 := cor.lightened(0.18)
			if s > 0: m.quad("tabua_pintada", D, C, B, A, cor); m.quad("tabua_pintada", C, D, A, B, c2); m.quad("tabua_pintada", C, D, D2, C2, c2); m.quad("tabua_pintada", D, C, C2, D2, cor)
			else: m.quad("tabua_pintada", C, D, A, B, cor); m.quad("tabua_pintada", D, C, B, A, c2); m.quad("tabua_pintada", D, C, C2, D2, c2); m.quad("tabua_pintada", C, D, D2, C2, cor)
			m.barra("tabua", A, B, 0.06, Color(0.9, 0.8, 0.7))
	for x in [-1.3, 0.2, 1.5]: m.caixa("tabua", Vector3(x, 0.22, 0), Vector3(0.24, 0.04, 0.92), Color(0.9, 0.82, 0.74))
	m.barra("tabua", Vector3(-1.6, 0.34, 0.2), Vector3(0.9, 0.3, -0.1), 0.05, Color(0.95, 0.85, 0.7)); m.T = t0

# ---------------------------------------------------------------- mobiliário
static func poste_antigo(m: Malha, p: Vector3) -> void:
	var c := Color("#1d3029"); m.torno("ferro", p, [Vector2(0.24, 0), Vector2(0.24, 0.12), Vector2(0.15, 0.2), Vector2(0.15, 0.65), Vector2(0.09, 0.8), Vector2(0.065, 1.0), Vector2(0.05, 3.1), Vector2(0.1, 3.16), Vector2(0.05, 3.24), Vector2(0.05, 3.4)], 12, c)
	m.torno("luz", p + Vector3(0, 3.42, 0), [Vector2(0.12, 0), Vector2(0.21, 0.5)], 6, Color.WHITE); m.torno("ferro", p + Vector3(0, 3.9, 0), [Vector2(0.27, 0), Vector2(0.25, 0.06), Vector2(0.1, 0.24), Vector2(0.04, 0.34), Vector2(0, 0.42)], 6, c)
	for k in 6: var a := TAU * k / 6; m.barra("ferro", p + Vector3(cos(a) * 0.125, 3.42, sin(a) * 0.125), p + Vector3(cos(a) * 0.215, 3.92, sin(a) * 0.215), 0.02, c)

static func poste_oleo(m: Malha, p: Vector3) -> void: # lampião a óleo: esteio de madeira, mão de ferro e lanterna quadrada pendurada
	var t := Color(0.62, 0.48, 0.36); var c := Color("#26211c"); m.barra("tora", p - Vector3(0, 0.3, 0), p + Vector3(0, 3.5, 0), 0.19, t); m.barra("ferro", p + Vector3(0, 3.3, 0), p + Vector3(0.85, 3.3, 0), 0.05, c); m.barra("ferro", p + Vector3(0.06, 2.8, 0), p + Vector3(0.55, 3.28, 0), 0.035, c); m.barra("ferro", p + Vector3(0.75, 3.3, 0), p + Vector3(0.75, 3.08, 0), 0.025, c)
	m.torno("ferro", p + Vector3(0.75, 2.9, 0), [Vector2(0.24, 0), Vector2(0.06, 0.16), Vector2(0, 0.2)], 4, c); m.torno("luz", p + Vector3(0.75, 2.52, 0), [Vector2(0.13, 0), Vector2(0.19, 0.38)], 4, Color.WHITE); m.torno("ferro", p + Vector3(0.75, 2.46, 0), [Vector2(0, 0), Vector2(0.15, 0), Vector2(0.15, 0.06)], 4, c)
static func poste_gas(m: Malha, p: Vector3) -> void: # iluminação a gás: coluna de ferro trabalhada, travessa para a escada do acendedor e lanterna de vidro com chaminé
	var c := Color("#1d3029"); m.torno("ferro", p, [Vector2(0.28, 0), Vector2(0.28, 0.16), Vector2(0.19, 0.24), Vector2(0.17, 0.85), Vector2(0.22, 0.92), Vector2(0.10, 1.05), Vector2(0.07, 1.5), Vector2(0.06, 3.3), Vector2(0.13, 3.38), Vector2(0.06, 3.48), Vector2(0.06, 3.72)], 12, c)
	m.barra("ferro", p + Vector3(-0.5, 3.18, 0), p + Vector3(0.5, 3.18, 0), 0.045, c); for s in [-1, 1]: m.torno("ferro", p + Vector3(s * 0.52, 3.12, 0), [Vector2(0, 0), Vector2(0.055, 0.06), Vector2(0, 0.12)], 7, c); m.barra("ferro", p + Vector3(s * 0.34, 3.2, 0), p + Vector3(s * 0.06, 3.62, 0), 0.03, c)
	m.torno("luz_gas", p + Vector3(0, 3.76, 0), [Vector2(0.14, 0), Vector2(0.28, 0.62)], 6, Color.WHITE); m.torno("ferro", p + Vector3(0, 4.36, 0), [Vector2(0.34, 0), Vector2(0.31, 0.07), Vector2(0.12, 0.27), Vector2(0.09, 0.42), Vector2(0.14, 0.46), Vector2(0, 0.6)], 6, c)
	for k in 6: var a := TAU * k / 6; m.barra("ferro", p + Vector3(cos(a) * 0.145, 3.76, sin(a) * 0.145), p + Vector3(cos(a) * 0.285, 4.38, sin(a) * 0.285), 0.022, c)

static func poste_novo(m: Malha, p: Vector3, d: Vector3) -> void:
	var c := Color("#4a4f54"); m.torno("ferro", p, [Vector2(0.14, 0), Vector2(0.14, 0.5), Vector2(0.09, 0.55), Vector2(0.06, 7.4), Vector2(0, 7.42)], 10, c); m.barra("ferro", p + Vector3(0, 7.2, 0), p + Vector3(0, 7.7, 0) + d * 2.0, 0.08, c); m.barra("ferro", p + Vector3(0, 7.7, 0) + d * 1.9, p + Vector3(0, 7.75, 0) + d * 2.8, 0.26, c, 0.08); m.barra("luz", p + Vector3(0, 7.64, 0) + d * 2.0, p + Vector3(0, 7.69, 0) + d * 2.7, 0.2, Color.WHITE, 0.04)

static func banco(m: Malha, p: Vector3, giro: float) -> void:
	var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, giro), p)
	for k in 4: m.caixa("madeira", Vector3(0, 0.44, -0.18 + k * 0.125), Vector3(1.8, 0.035, 0.1), Color(1, 0.92, 0.82))
	for k in 3: m.caixa("madeira", Vector3(0, 0.58 + k * 0.13, -0.29 - k * 0.03), Vector3(1.8, 0.1, 0.035), Color(1, 0.92, 0.82))
	for s in [-1, 1]: m.caixa("ferro", Vector3(s * 0.7, 0, 0.12), Vector3(0.05, 0.44, 0.05), FERRO); m.caixa("ferro", Vector3(s * 0.7, 0, -0.26), Vector3(0.05, 0.96, 0.05), FERRO); m.caixa("ferro", Vector3(s * 0.7, 0.4, -0.06), Vector3(0.05, 0.05, 0.42), FERRO); m.caixa("ferro", Vector3(s * 0.88, 0.62, -0.05), Vector3(0.05, 0.05, 0.44), FERRO); m.caixa("ferro", Vector3(s * 0.88, 0.44, 0.14), Vector3(0.04, 0.2, 0.04), FERRO)
	m.T = t0

static func lixeira(m: Malha, p: Vector3) -> void: m.torno("ferro", p, [Vector2(0.2, 0), Vector2(0.24, 0.1), Vector2(0.24, 0.8), Vector2(0.27, 0.82), Vector2(0.27, 0.88), Vector2(0.2, 0.9), Vector2(0.18, 0.6)], 14, Color("#2f4a3c"))

static func canteiro(m: Malha, p: Vector3, R: float, alt := 0.42, mat := "granito") -> void:
	m.torno(mat, p, [Vector2(R, 0), Vector2(R, alt), Vector2(R - 0.28, alt), Vector2(R - 0.28, alt - 0.08)], 40, Color.WHITE); m.torno("terra", p, [Vector2(R - 0.28, alt - 0.09), Vector2(0, alt - 0.05)], 40)

static func muro(m: Malha, x0: float, x1: float, z: float, h: float, c: Color) -> void: # muro de quintal com capa de telha
	var t0 := m.T; m.caixa("reboco_rustico", Vector3((x0 + x1) / 2, 0, z), Vector3(x1 - x0, h, 0.32), c, "fdet")
	Casario.agua(m, Vector3(x0, h - 0.02, z + 0.36), Vector3.RIGHT, Vector3(0, 0.2, -0.36), x1 - x0, int(x0), c.a); Casario.agua(m, Vector3(x1, h - 0.02, z - 0.36), Vector3.LEFT, Vector3(0, 0.2, 0.36), x1 - x0, int(x0) + 1, c.a); m.T = t0

# ---------------------------------------------------------------- carros: seções ao longo do comprimento
static func carro(m: Malha, tipo: int, cor: Color) -> void:
	var alt: float = [1.45, 1.68, 1.42][tipo % 3]; var L: float = [4.1, 4.45, 4.6][tipo % 3]; var W := 0.89; var cap: float = [0.86, 1.0, 0.82][tipo % 3]
	var teto: Array = [[[-2.05, 0.0], [-1.75, 0.55], [-1.3, 0.95], [-0.3, 1.0], [0.35, 0.93], [1.15, 0.0]], [[-2.15, 0.1], [-1.95, 0.9], [-1.3, 1.0], [-0.1, 1.0], [0.5, 0.9], [1.15, 0.0]], [[-1.75, 0.0], [-1.0, 0.88], [-0.4, 1.0], [0.2, 0.95], [1.1, 0.0]]][tipo % 3]
	var perfis := []; var N := 22
	for k in N + 1: # carroceria
		var x := -L / 2 + L * k / N; var u := absf(x) / (L / 2); var w := W * (1.0 - 0.16 * pow(u, 7.0)); var y1 := cap * (1.0 - 0.10 * smoothstep(0.35, 1.0, u) - 0.22 * pow(u, 14.0)); var y0 := 0.24 + 0.10 * pow(u, 9.0)
		perfis.append([Vector3(x, y0, w * 0.86), Vector3(x, y0 + 0.08, w * 0.97), Vector3(x, 0.52, w), Vector3(x, y1 - 0.12, w * 0.98), Vector3(x, y1 - 0.03, w * 0.92), Vector3(x, y1, w * 0.80), Vector3(x, y1 + 0.02, 0.0)])
	casca(m, "lataria", perfis, cor); for e in [0, N]: tampa(m, "lataria", perfis[e], -1.0 if e == 0 else 1.0, cor)
	var vid := []; var tet := []
	for k in teto.size() - 1: for q in 3 if k < teto.size() - 2 else 4:
		var t := q / 3.0; var x: float = lerpf(teto[k][0], teto[k + 1][0], t); var h: float = lerpf(teto[k][1], teto[k + 1][1], t); var y := cap - 0.03 + (alt - cap) * h; var w := W * lerpf(0.86, 0.70, h)
		vid.append([Vector3(x, cap - 0.06, W * 0.88), Vector3(x, lerpf(cap, y, 0.55), lerpf(W * 0.88, w, 0.55)), Vector3(x, y - 0.03, w), Vector3(x, y, w * 0.9), Vector3(x, y + 0.015, 0.0)])
		if h > 0.86: tet.append([Vector3(x, y - 0.05, w + 0.012), Vector3(x, y + 0.012, w * 0.93), Vector3(x, y + 0.03, w * 0.5), Vector3(x, y + 0.034, 0.0)])
	casca(m, "vidro_carro", vid, Color.WHITE); casca(m, "lataria", tet, cor)
	for x in [-L * 0.31, L * 0.315]: for s in [-1, 1]:
		var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.RIGHT, s * PI / 2), Vector3(x, 0.325, s * (W - 0.2)))
		m.torno("borracha", Vector3.ZERO, [Vector2(0.0, -0.02), Vector2(0.325, -0.02), Vector2(0.325, 0.17), Vector2(0.30, 0.205), Vector2(0.225, 0.21), Vector2(0.21, 0.17)], 22, Color("#17181a")); m.torno("aluminio", Vector3(0, 0.17, 0), [Vector2(0.215, 0.0), Vector2(0.19, 0.01), Vector2(0.17, -0.03), Vector2(0.06, 0.0), Vector2(0.05, 0.025), Vector2(0, 0.03)], 22, Color("#c4c8cc"))
		m.torno("borracha", Vector3(0, 0.10, 0), [Vector2(0.39, 0.0), Vector2(0.39, 0.102), Vector2(0.33, 0.102)], 22, Color("#0c0d0e")); m.T = t0
	for s in [-1, 1]:
		m.caixa("farol", Vector3(L / 2 - 0.13, 0.60, s * 0.62), Vector3(0.12, 0.13, 0.30), Color(1, 1, 0.95)); m.caixa("lanterna", Vector3(-L / 2 + 0.11, 0.66, s * 0.66), Vector3(0.12, 0.15, 0.24), Color("#b01712")); m.caixa("lataria", Vector3(0.95, cap + 0.02, s * (W + 0.05)), Vector3(0.12, 0.13, 0.2), cor)
	m.caixa("borracha", Vector3(L / 2 - 0.05, 0.34, 0), Vector3(0.08, 0.17, 1.05), Color("#141516")); m.caixa("borracha", Vector3(0, 0.22, 0), Vector3(L * 0.9, 0.1, 1.5), Color("#0c0d0e")); m.caixa("cal", Vector3(-L / 2 + 0.02, 0.5, 0), Vector3(0.03, 0.12, 0.4), Color("#d9dcdc"))

static func casca(m: Malha, mat: String, S: Array, cor: Color) -> void: # liga seções com normais suaves, dos dois lados
	if S.size() < 2: return
	var s := m._s(mat); var cc := cor.srgb_to_linear(); var n: int = S[0].size()
	for l in [1.0, -1.0]:
		var k0 := s.v.size()
		for i in S.size(): for j in n:
			var a: Vector3 = S[maxi(i - 1, 0)][j]; var b: Vector3 = S[mini(i + 1, S.size() - 1)][j]; var c: Vector3 = S[i][maxi(j - 1, 0)]; var d: Vector3 = S[i][mini(j + 1, n - 1)]; if j == n - 1: d = S[i][j] - Vector3(0, 0, 0.1)
			var N := (d - c).cross(b - a).normalized(); if N.dot(Vector3(0, 0.3, 1)) < 0: N = -N
			var f := Vector3(1, 1, l); s.v.append(m.T * ((S[i][j] as Vector3) * f)); s.n.append(m.T.basis * (N * f)); s.c.append(cc); var tg := m.T.basis * Vector3.RIGHT; s.t.append_array([tg.x, tg.y, tg.z, 1.0]); s.uv.append(Vector2(S[i][j].x, -S[i][j].y))
		for i in S.size() - 1: for j in n - 1:
			var a := k0 + i * n + j; var b := a + n; if l > 0: s.i.append_array([a, a + 1, b + 1, a, b + 1, b])
			else: s.i.append_array([a, b + 1, a + 1, a, b, b + 1])

static func tampa(m: Malha, mat: String, P: Array, lado: float, cor: Color) -> void:
	for j in P.size() - 1: for l in [1.0, -1.0]: var a: Vector3 = P[j] * Vector3(1, 1, l); var b: Vector3 = P[j + 1] * Vector3(1, 1, l); m.tri(mat, Vector3(a.x, 0.3, 0), a, b, Vector3(lado, 0, 0), cor)
