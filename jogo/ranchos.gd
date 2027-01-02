class_name Ranchos
## Moradia antes da casa de verdade: 0 barraca, 1 cabana de madeira, 2 casebre de barro. A etapa vem das regras (campo "et").
## O lote vai de z = 0 (rua) a z = -P (fundo), centrado em x.
const TERRA := Color(0.72, 0.60, 0.48)
static func de(b: Dictionary, tam: Vector2) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = int(b.id) * 97 + 13; var et := int(b.et); var d := {et = et, sem = r.randi() % 100000, v = r.randi() % 4, venda = b.k != "casa"}
	if b.has("pal") and et == 2: d.v = d.v % 2 # povoado dos primeiros tempos: só palha
	d.w = r.randf_range([3.4, 4.6, 5.4][et], [4.4, 6.2, 7.6][et]); d.p = r.randf_range([3.0, 3.8, 4.4][et], [3.8, 4.8, 5.8][et]); d.h = r.randf_range([1.95, 2.0, 2.3][et], [2.5, 2.3, 2.7][et]); d.w = minf(d.w, tam.x); d.p = minf(d.p, tam.y); d.x = r.randf_range(-1.2, 1.2) if et < 2 else 0.0; d.giro = r.randf_range(-0.5, 0.5) if et == 0 else r.randf_range(-0.10, 0.10)
	return {classe = Ranchos, d = d, w = d.w, p = d.p, h = d.h * 1.8}

static func constroi(m: Malha, d: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = d.sem; var T0 := m.T; var lg: bool = d.get("longe", false); m.T = T0 * Transform3D(Basis(Vector3.UP, d.giro), Vector3(d.x, 0, -d.p / 2)) # origem no centro do lote
	match int(d.et):
		0: _barraca(m, d, r, lg)
		1: _cabana(m, d, r, lg)
		_: _casebre(m, d, r, lg)
	if not lg: m.T = T0; _tralha(m, d, r)
	m.T = T0

# ---------------------------------------------------------------- coberturas
static func palha(m: Malha, w: float, p: float, y: float, h: float, r: RandomNumberGenerator, lg: bool, beira := 0.45) -> void: # duas águas de palha, em camadas, com franja
	var W := w / 2 + beira; var Z := p / 2 + beira * 1.2; var ny := y - beira * h / (p / 2) * 0.8; var n := 1 if lg else 4; var c := Color(0.86, 0.80, 0.66) * r.randf_range(0.8, 1.1)
	for l in [1.0, -1.0]:
		for k in n: # camadas de baixo para cima
			var a := float(k) / n; var b := minf(1.0, float(k + 1) / n + (0.12 if k < n - 1 else 0.0)); var za := Z * (1 - a); var zb := Z * (1 - b); var ya := lerpf(ny, y + h, a) + 0.14; var yb := lerpf(ny, y + h, b) + 0.10; var cc := c * (0.86 + 0.05 * k); cc.a = 1.0
			var x0 := -W - (0.06 * ((k + 1) % 2)); var x1 := W + 0.06 * (k % 2); var P := [Vector3(x0, ya, za * l), Vector3(x1, ya, za * l), Vector3(x1, yb, zb * l), Vector3(x0, yb, zb * l)]; if l < 0: P = [P[1], P[0], P[3], P[2]]
			m.quad("palha", P[0], P[1], P[2], P[3], cc); var f := Vector3(0, -0.17, 0.03 * l); m.quad("palha", P[0] + f, P[1] + f, P[1], P[0], cc * Color(0.72, 0.72, 0.72))
			if not lg and k == 0: # franja irregular
				var q := int(W * 2 / 0.32)
				for i in q: var x := -W + (i + 0.5) * W * 2 / q; var L := r.randf_range(0.12, 0.34); var t0 := Vector3(x - 0.15, ya - 0.12, za * l + 0.02 * l); var t1 := Vector3(x + 0.15, ya - 0.12, za * l + 0.02 * l); var t2 := Vector3(x + r.randf_range(-0.1, 0.1), ya - 0.12 - L, za * l + 0.05 * l); m.tri("palha", t0 if l > 0 else t1, t1 if l > 0 else t0, t2, Vector3(0, 0.3, l).normalized(), cc * Color(0.8, 0.8, 0.8))
	m.barra("palha", Vector3(-W - 0.1, y + h + 0.16, 0), Vector3(W + 0.1, y + h + 0.16, 0), 0.34, c * Color(0.95, 0.95, 0.95), 0.24)
	if not lg: for i in 4: var x := lerpf(-W * 0.85, W * 0.85, i / 3.0); for l in [1.0, -1.0]: m.barra("tabua", Vector3(x, y + h + 0.32, -0.12 * l), Vector3(x + 0.05, y + h * 0.55 + 0.25, Z * 0.42 * l), 0.07, Color(0.7, 0.6, 0.5))
static func empena(m: Malha, mat: String, w: float, p: float, y: float, h: float, c: Color) -> void:
	for l in [1.0, -1.0]: m.tri(mat, Vector3(w / 2 * l, y, p / 2 * l), Vector3(w / 2 * l, y, -p / 2 * l), Vector3(w / 2 * l, y + h, 0), Vector3(l, 0, 0), c)
static func telhado(m: Malha, w: float, p: float, y: float, h: float, r: RandomNumberGenerator) -> void: # telha velha, torta
	var W := w / 2 + 0.35; var Z := p / 2 + 0.5; var ny := y - 0.5 * h / (p / 2); var c := Color(0.52, 0.50, 0.50) * r.randf_range(0.85, 1.05); var s := r.randf_range(-0.10, 0.10)
	for l in [1.0, -1.0]:
		var P := [Vector3(-W, ny, Z * l), Vector3(W, ny + s, Z * l), Vector3(W, y + h + s, 0), Vector3(-W, y + h, 0)]; if l < 0: P = [P[1], P[0], P[3], P[2]]
		m.quad("telha", P[0], P[1], P[2], P[3], c); m.quad("tabua", P[0] - Vector3(0, 0.09, 0), P[1] - Vector3(0, 0.09, 0), P[1], P[0], Color(0.6, 0.5, 0.4))
	m.barra("telha", Vector3(-W, y + h + 0.05, 0), Vector3(W, y + h + s + 0.05, 0), 0.26, c * Color(0.95, 0.95, 0.95), 0.14)

# ---------------------------------------------------------------- 0: barracas
static func _pano(m: Malha, a: Vector3, b: Vector3, c: Vector3, d: Vector3, cor: Color, barriga: float) -> void: # lona com barriga, vista dos dois lados
	var n := 5; var N := (b - a).cross(d - a).normalized()
	var P := func(u: float, v: float) -> Vector3: return a.lerp(b, u).lerp(d.lerp(c, u), v) - N * barriga * sin(PI * u) * sin(PI * v)
	for j in n: for i in n:
		var p: Vector3 = P.call(float(i) / n, float(j) / n); var q: Vector3 = P.call(float(i + 1) / n, float(j) / n); var s: Vector3 = P.call(float(i + 1) / n, float(j + 1) / n); var t: Vector3 = P.call(float(i) / n, float(j + 1) / n); m.quad("vela", p, q, s, t, cor); m.quad("vela", q, p, t, s, cor * Color(0.72, 0.72, 0.72))
static func _barraca(m: Malha, d: Dictionary, r: RandomNumberGenerator, lg: bool) -> void:
	var w: float = d.w; var p: float = d.p; var h: float = d.h; var pau := Color(0.75, 0.62, 0.48); var c: Color = [Color("#cfc09c"), Color("#b9a27a"), Color("#d6cdb4"), Color("#a8906c"), Color("#c4a98a")][r.randi() % 5]
	match int(d.v):
		0: # lona em cumeeira
			for l in [1.0, -1.0]: _pano(m, Vector3(-w / 2 * l, 0.05, p / 2 * l), Vector3(w / 2 * l, 0.05, p / 2 * l), Vector3(w / 2 * l, h, 0), Vector3(-w / 2 * l, h, 0), c, 0.14)
			m.barra("tabua", Vector3(-w / 2 - 0.4, h + 0.02, 0), Vector3(w / 2 + 0.4, h + 0.02, 0), 0.10, pau); m.tri("vela", Vector3(-w / 2, 0.05, -p / 2), Vector3(-w / 2, 0.05, p / 2), Vector3(-w / 2, h, 0), Vector3(-1, 0, 0), c * Color(0.85, 0.85, 0.85))
			m.tri("vela", Vector3(w / 2, 0.05, -p / 2 + 0.05), Vector3(w / 2 + 0.25, 0.05, -p / 5), Vector3(w / 2, h, 0), Vector3(1, 0, 0), c * Color(0.9, 0.9, 0.9)); m.tri("vela", Vector3(w / 2, 0.05, -p / 5), Vector3(w / 2, 0.05, -p / 2 + 0.05), Vector3(w / 2, h, 0), Vector3(-1, 0, 0), c * Color(0.6, 0.6, 0.6))
			for x in [-w / 2 - 0.1, w / 2 + 0.1]: for l in [1.0, -1.0]: m.barra("tabua", Vector3(x, 0, p / 2 * l + 0.1 * l), Vector3(x, h + 0.35, -0.16 * l), 0.09, pau)
			if not lg: for x in [-w / 2, 0.0, w / 2]: for l in [1.0, -1.0]: m.barra("cal", Vector3(x, 0.4, p / 2 * 0.86 * l), Vector3(x, 0.02, (p / 2 + 0.9) * l), 0.025, Color(0.75, 0.68, 0.5)); m.barra("tabua", Vector3(x, 0.0, (p / 2 + 0.9) * l), Vector3(x, 0.25, (p / 2 + 0.98) * l), 0.06, pau)
		1: # meia-água de palha, aberta na frente
			for x in [-w / 2, w / 2]: m.barra("tronco", Vector3(x, 0, p / 2), Vector3(x, h, p / 2), 0.13, pau); m.barra("tronco", Vector3(x, 0, -p / 2), Vector3(x, 0.75, -p / 2), 0.12, pau); m.barra("tronco", Vector3(x, h, p / 2), Vector3(x, 0.75, -p / 2), 0.10, pau)
			m.barra("tronco", Vector3(-w / 2 - 0.2, h, p / 2), Vector3(w / 2 + 0.2, h, p / 2), 0.11, pau); var cp := Color(0.9, 0.86, 0.66) * r.randf_range(0.8, 1.1); var n := 1 if lg else 4
			for k in n: # folhas em camadas
				var a := float(k) / n; var b := minf(1.0, float(k + 1) / n + 0.1); var A := Vector3(0, 0.75 - 0.25, -p / 2 - 0.45).lerp(Vector3(0, h + 0.1, p / 2 + 0.4), a) + Vector3(0, 0.12, 0); var B := Vector3(0, 0.5, -p / 2 - 0.45).lerp(Vector3(0, h + 0.1, p / 2 + 0.4), b) + Vector3(0, 0.08, 0); var x := Vector3(w / 2 + 0.3, 0, 0); var cc := cp * (0.85 + k * 0.06); cc.a = 1.0
				m.quad("palha", A + x, A - x, B - x, B + x, cc); m.quad("palha", A - x - Vector3(0, 0.16, 0), A + x - Vector3(0, 0.16, 0), B + x - Vector3(0, 0.16, 0), B - x - Vector3(0, 0.16, 0), cc * Color(0.6, 0.6, 0.6)); m.quad("palha", A + x - Vector3(0, 0.2, 0), A - x - Vector3(0, 0.2, 0), A - x, A + x, cc * Color(0.8, 0.8, 0.8))
			for l in [1.0, -1.0]: var X: float = w / 2 * l; var P := [Vector3(X, 0, -p / 2), Vector3(X, 0, p / 6), Vector3(X, lerpf(0.75, h, 0.66), p / 6), Vector3(X, 0.75, -p / 2)]; m.quad("palha", P[0], P[1], P[2], P[3], cp * Color(0.8, 0.8, 0.75)); m.quad("palha", P[1], P[0], P[3], P[2], cp * Color(0.6, 0.6, 0.55))
			if not lg: m.quad("vela", Vector3(-w / 2 + 0.3, 0.9, 0.3), Vector3(w / 2 - 0.3, 0.9, 0.3), Vector3(w / 2 - 0.3, 0.85, -0.4), Vector3(-w / 2 + 0.3, 0.85, -0.4), Color("#b5563f")) # rede
		2: # toldo de vela sobre quatro paus
			var hs := [h, h * 0.92, h * 0.72, h * 0.8]; var Q := [Vector3(-w / 2, 0, p / 2), Vector3(w / 2, 0, p / 2), Vector3(w / 2, 0, -p / 2), Vector3(-w / 2, 0, -p / 2)]
			for i in 4: m.barra("tronco", Q[i], Q[i] + Vector3(0, hs[i] + 0.12, 0), 0.10, pau)
			_pano(m, Q[0] + Vector3(0, hs[0], 0), Q[1] + Vector3(0, hs[1], 0), Q[2] + Vector3(0, hs[2], 0), Q[3] + Vector3(0, hs[3], 0), c, 0.32); _pano(m, Q[2], Q[3], Q[3] + Vector3(0, hs[3], 0), Q[2] + Vector3(0, hs[2], 0), c * Color(0.88, 0.86, 0.82), 0.10)
			if not lg: for i in 4: m.barra("cal", Q[i] + Vector3(0, hs[i], 0), Q[i] * 1.5 + Vector3(0, 0.02, 0), 0.025, Color(0.75, 0.68, 0.5))
		_: # choça redonda de palha
			var R := minf(w, p) * 0.52; var cp := Color(0.88, 0.82, 0.64) * r.randf_range(0.8, 1.1); var L := 9 if lg else 16; m.torno("palha", Vector3.ZERO, [Vector2(R, 0.0), Vector2(R * 0.99, 0.75), Vector2(R * 1.16, 0.70), Vector2(R * 0.80, h * 0.62), Vector2(R * 0.84, h * 0.58), Vector2(R * 0.36, h * 1.05), Vector2(0.10, h * 1.36), Vector2(0.0, h * 1.38)], L, cp)
			for k in 3: m.barra("tronco", Vector3(0, h * 1.22, 0), Vector3(cos(k * 2.1) * 0.35, h * 1.62, sin(k * 2.1) * 0.35), 0.07, pau)
			m.quad("tabua", Vector3(-0.5, 0, R + 0.03), Vector3(0.5, 0, R + 0.03), Vector3(0.36, 1.3, R * 0.96), Vector3(-0.36, 1.3, R * 0.96), Color(0.05, 0.04, 0.03)); for l in [1.0, -1.0]: m.barra("tronco", Vector3(0.52 * l, 0, R + 0.06), Vector3(0.38 * l, 1.4, R * 0.98), 0.09, pau)
			m.barra("tronco", Vector3(-0.55, 1.36, R * 0.99), Vector3(0.55, 1.36, R * 0.99), 0.09, pau)

# ---------------------------------------------------------------- portas e janelas de tábua
static func _porta(m: Malha, x: float, z: float, r: RandomNumberGenerator, aberta := false) -> void:
	var c := Color(0.95, 0.78, 0.60) * r.randf_range(0.6, 0.95); m.caixa("tabua", Vector3(x, 0, z), Vector3(1.1, 1.95, 0.10), Color(0.55, 0.45, 0.36))
	if aberta: m.caixa("tabua", Vector3(x, 0.03, z + 0.02), Vector3(0.88, 1.8, 0.10), Color(0.05, 0.04, 0.03)); m.caixa("tabua", Vector3(x - 0.75, 0.03, z + 0.28), Vector3(0.62, 1.78, 0.06), c)
	else: m.caixa("tabua", Vector3(x, 0.03, z + 0.03), Vector3(0.88, 1.8, 0.10), c); for y in [0.4, 1.4]: m.caixa("tabua", Vector3(x, y, z + 0.09), Vector3(0.84, 0.10, 0.04), c * Color(0.7, 0.7, 0.7))
static func _janela(m: Malha, x: float, y: float, z: float, r: RandomNumberGenerator) -> void:
	var c := Color(0.95, 0.78, 0.60) * r.randf_range(0.6, 0.95); m.caixa("tabua", Vector3(x, y, z), Vector3(0.86, 0.78, 0.10), Color(0.55, 0.45, 0.36)); m.caixa("tabua", Vector3(x, y + 0.08, z + 0.02), Vector3(0.66, 0.62, 0.10), Color(0.05, 0.04, 0.03)); m.caixa("tabua", Vector3(x + 0.52, y + 0.06, z + 0.12), Vector3(0.36, 0.64, 0.05), c)

# ---------------------------------------------------------------- 1: cabanas de madeira
static func _cabana(m: Malha, d: Dictionary, r: RandomNumberGenerator, lg: bool) -> void:
	var w: float = d.w; var p: float = d.p; var h: float = d.h; var hc := p * 0.46; var c := Color(0.92, 0.78, 0.62) * r.randf_range(0.72, 1.05); c.a = 1.0; var v := int(d.v)
	if v < 2 and not lg: # toras deitadas, cruzadas nos cantos
		var e := 0.27; var n := int(h / e); m.caixa("tabua", Vector3(0, 0, 0), Vector3(w - 0.2, h, p - 0.2), Color(0.35, 0.28, 0.22), "fdet")
		for k in n:
			var y := (k + 0.5) * e; var ct := c * r.randf_range(0.8, 1.1); ct.a = 1.0
			for l in [1.0, -1.0]: m.tubo("tronco", [Vector3(-w / 2 - 0.28, y, p / 2 * l), Vector3(w / 2 + 0.28, y, p / 2 * l)], [e * 0.53, e * 0.53], 6, [ct, ct]); m.tubo("tronco", [Vector3(w / 2 * l, y + e / 2, -p / 2 - 0.28), Vector3(w / 2 * l, y + e / 2, p / 2 + 0.28)], [e * 0.53, e * 0.53], 6, [ct, ct])
	elif not lg: # paus em pé, um ao lado do outro
		m.caixa("tabua", Vector3(0, 0, 0), Vector3(w - 0.12, h, p - 0.12), Color(0.35, 0.28, 0.22), "fdet"); var e := 0.24
		for l in [1.0, -1.0]:
			for k in int(w / e) + 1: m.barra("tabua", Vector3(-w / 2 + k * e, 0, p / 2 * l), Vector3(-w / 2 + k * e, h + r.randf_range(-0.05, 0.05), p / 2 * l), e * 0.86, c * r.randf_range(0.75, 1.1))
			for k in int(p / e) + 1: m.barra("tabua", Vector3(w / 2 * l, 0, -p / 2 + k * e), Vector3(w / 2 * l, h, -p / 2 + k * e), e * 0.86, c * r.randf_range(0.75, 1.1))
		for l in [1.0, -1.0]: for y in [0.5, h - 0.3]: m.barra("tabua", Vector3(-w / 2 - 0.1, y, (p / 2 + 0.12) * l), Vector3(w / 2 + 0.1, y, (p / 2 + 0.12) * l), 0.09, c * Color(0.7, 0.7, 0.7))
	else: m.caixa("tabua", Vector3.ZERO, Vector3(w, h, p), c, "fdet")
	empena(m, "tabua", w, p, h, hc, c * Color(0.8, 0.8, 0.8)); palha(m, w, p, h, hc, r, lg)
	var x := r.randf_range(-w * 0.2, w * 0.2); _porta(m, x, p / 2 + 0.14, r, d.venda or r.randf() < 0.4); if w > 5.0: _janela(m, x + (1.7 if x < 0 else -1.7), 0.9, p / 2 + 0.14, r)
	if d.venda or v == 3: # puxada de palha na frente
		for l in [1.0, -1.0]: m.barra("tronco", Vector3((w / 2 - 0.2) * l, 0, p / 2 + 1.7), Vector3((w / 2 - 0.2) * l, h - 0.35, p / 2 + 1.7), 0.12, c)
		var a := Vector3(w / 2 + 0.2, h + 0.05, p / 2 + 0.05); var b := Vector3(w / 2 + 0.2, h - 0.30, p / 2 + 1.95); var X := Vector3(-w - 0.4, 0, 0); m.quad("palha", b + X, b, a, a + X, Color(0.8, 0.74, 0.6)); m.quad("palha", a + X - Vector3(0, 0.12, 0), a - Vector3(0, 0.12, 0), b - Vector3(0, 0.12, 0), b + X - Vector3(0, 0.12, 0), Color(0.5, 0.46, 0.38)); m.quad("palha", b + X - Vector3(0, 0.16, 0), b - Vector3(0, 0.16, 0), b, b + X, Color(0.66, 0.6, 0.48))

# ---------------------------------------------------------------- 2: casebres de barro
static func _casebre(m: Malha, d: Dictionary, r: RandomNumberGenerator, lg: bool) -> void:
	var w: float = d.w; var p: float = d.p; var h: float = d.h; var v := int(d.v); var hc := p * (0.44 if v < 2 else 0.30); var c: Color = [Color(0.62, 0.62, 0.64), Color(0.72, 0.76, 0.82), Color(0.54, 0.52, 0.52), Color(0.80, 0.88, 1.0)][r.randi() % 4]; var pau := Color(0.6, 0.48, 0.38)
	m.caixa("pedra", Vector3(0, -0.2, 0), Vector3(w + 0.12, 0.45, p + 0.12), Color(0.8, 0.75, 0.68), "fdetc"); m.caixa("taipa", Vector3(0, 0.2, 0), Vector3(w, h - 0.2, p), c, "fdet"); empena(m, "taipa", w, p, h, hc, c * Color(0.92, 0.92, 0.92))
	if v < 2: palha(m, w, p, h, hc, r, lg, 0.55)
	else: telhado(m, w, p, h, hc, r)
	var x := r.randf_range(-w * 0.12, w * 0.12); _porta(m, x, p / 2, r, d.venda or r.randf() < 0.3); _janela(m, x - 1.9, 0.95, p / 2, r); if w > 6.2: _janela(m, x + 1.95, 0.95, p / 2, r)
	if lg: return
	for a in [Vector3(-w / 2, 0, p / 2), Vector3(w / 2, 0, p / 2), Vector3(w / 2, 0, -p / 2), Vector3(-w / 2, 0, -p / 2)]: m.barra("tabua", a, a + Vector3(0, h, 0), 0.19, pau)
	m.barra("tabua", Vector3(-w / 2, h - 0.08, p / 2 + 0.02), Vector3(w / 2, h - 0.08, p / 2 + 0.02), 0.14, pau)
	for q in 2: # barro caído: aparece a trama de varas
		var px := r.randf_range(-w / 2 + 0.7, w / 2 - 0.7); if absf(px - x) < 1.1: px = signf(px - x) * (w / 2 - 0.55)
		var py := r.randf_range(0.35, 0.8); m.caixa("tabua", Vector3(px, py, p / 2 - 0.04), Vector3(0.8, 0.62, 0.10), Color(0.22, 0.16, 0.12), "f")
		for k in 4: m.barra("tabua", Vector3(px - 0.3 + k * 0.2, py - 0.04, p / 2 + 0.02), Vector3(px - 0.3 + k * 0.2, py + 0.66, p / 2 + 0.02), 0.045, pau); m.barra("tabua", Vector3(px - 0.42, py + 0.08 + k * 0.16, p / 2 + 0.05), Vector3(px + 0.42, py + 0.08 + k * 0.16, p / 2 + 0.05), 0.035, pau * Color(1.2, 1.2, 1.2))
	if v % 2 == 1: m.caixa("taipa", Vector3(w / 2 - 0.8, 0, -p / 2 - 0.45), Vector3(1.3, 1.3, 0.9), c * Color(0.8, 0.75, 0.7)); m.caixa("taipa", Vector3(w / 2 - 0.8, 1.3, -p / 2 - 0.45), Vector3(0.6, h + hc * 0.5 - 1.3, 0.5), c * Color(0.7, 0.66, 0.62)) # fogão com chaminé

# ---------------------------------------------------------------- o que fica no terreiro
static func _tralha(m: Malha, d: Dictionary, r: RandomNumberGenerator) -> void:
	var T0 := m.T; var lados := [1.0, -1.0]; var L: float = lados[r.randi() % 2]; var X: float = (d.w / 2 + 1.5) * L; var pau := Color(0.8, 0.66, 0.5)
	if r.randf() < (0.85 if d.et == 0 else 0.4): # fogueira com panela
		m.T = T0 * Transform3D(Basis(Vector3.UP, r.randf() * 3.0), Vector3(-X * 0.9, 0, r.randf_range(-0.8, 0.5)))
		for k in 8: var a := TAU * k / 8; m.caixa("pedra", Vector3(cos(a) * 0.5, 0, sin(a) * 0.5), Vector3(0.24, 0.18, 0.2), Color(0.7, 0.68, 0.66))
		for k in 4: var a := TAU * k / 4 + 0.4; m.barra("tronco", Vector3(cos(a) * 0.4, 0.05, sin(a) * 0.4), Vector3(-cos(a) * 0.05, 0.34, -sin(a) * 0.05), 0.10, Color(0.32, 0.26, 0.22))
		if r.randf() < 0.6:
			for l in lados: m.barra("tronco", Vector3(0.75 * l, 0, 0), Vector3(0.70 * l, 1.15, 0), 0.06, pau)
			m.barra("tronco", Vector3(-0.8, 1.12, 0), Vector3(0.8, 1.12, 0), 0.05, pau); m.torno("ferro", Vector3(0, 0.5, 0), [Vector2(0.0, 0.0), Vector2(0.2, 0.06), Vector2(0.24, 0.2), Vector2(0.18, 0.34), Vector2(0.2, 0.36)], 9, Color(0.10, 0.10, 0.10)); m.barra("ferro", Vector3(0, 0.84, 0), Vector3(0, 1.12, 0), 0.02, Color(0.1, 0.1, 0.1))
	if r.randf() < 0.7: # lenha empilhada
		m.T = T0 * Transform3D(Basis(Vector3.UP, r.randf_range(-0.2, 0.2)), Vector3(X, 0, -d.p * 0.65))
		for k in 9: var y := 0.11 + (k / 4) * 0.19; var z := (k % 4) * 0.22 - 0.33 + (k / 4) * 0.1; var c := Color(0.85, 0.7, 0.55) * r.randf_range(0.8, 1.1); m.tubo("tronco", [Vector3(-0.6, y, z), Vector3(0.6, y, z)], [0.11, 0.11], 6, [c, c])
	if r.randf() < 0.75 or d.venda: # barris e baús
		for k in 1 + r.randi() % 3 + (2 if d.venda else 0):
			m.T = T0 * Transform3D(Basis(Vector3.UP, r.randf() * 3.0), Vector3(X * r.randf_range(0.75, 1.05), 0, r.randf_range(-0.9, 0.7)))
			if r.randf() < 0.5: m.torno("tabua", Vector3.ZERO, [Vector2(0.24, 0.0), Vector2(0.31, 0.25), Vector2(0.31, 0.45), Vector2(0.25, 0.72), Vector2(0.0, 0.72)], 10, Color(0.75, 0.66, 0.55)); m.torno("ferro", Vector3(0, 0.18, 0), [Vector2(0.315, 0.0), Vector2(0.322, 0.05)], 10, Color(0.2, 0.18, 0.16))
			else: m.caixa("tabua", Vector3.ZERO, Vector3(0.8, 0.45, 0.5), Color(0.75, 0.66, 0.55)); m.caixa("tabua", Vector3(0, 0.45, 0), Vector3(0.84, 0.10, 0.54), Color(0.6, 0.52, 0.44))
	if r.randf() < 0.35: # varal
		m.T = T0 * Transform3D(Basis(), Vector3(X * 1.1, 0, -d.p * 0.2)); for l in lados: m.barra("tronco", Vector3(0, 0, 1.3 * l), Vector3(0, 1.7, 1.3 * l), 0.07, pau)
		m.barra("cal", Vector3(0, 1.62, -1.3), Vector3(0, 1.62, 1.3), 0.02, Color(0.8, 0.75, 0.6)); for k in 3: var z := -0.85 + k * 0.8; var c: Color = [Color("#e8e0cc"), Color("#b4553c"), Color("#7e95a8"), Color("#d2b777")][r.randi() % 4]; for l in lados: m.quad("vela", Vector3(0.01 * l, 0.85, z + 0.27 * l), Vector3(0.01 * l, 0.85, z - 0.27 * l), Vector3(0.01 * l, 1.61, z - 0.27 * l), Vector3(0.01 * l, 1.61, z + 0.27 * l), c)
	m.T = T0
