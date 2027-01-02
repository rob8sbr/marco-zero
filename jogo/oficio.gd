class_name Oficio
## O que mostra de que vive cada casa: rede e canoa do pescador, colheita do lavrador, forja do ferreiro, fardos da venda.
## Casa com a frente em z = 0 e o fundo em z = -p, largura w. Os objetos ficam do lado (x maior que w / 2) e junto à porta.
const PAU := Color(0.78, 0.64, 0.50)
const TABUA := Color(0.86, 0.74, 0.60)
static func _cor(r: RandomNumberGenerator, l: Array) -> Color: return Color(l[r.randi() % l.size()])
static func _em(m: Malha, T: Transform3D, x: float, z: float, g := 0.0, y := 0.0) -> void: m.T = T * Transform3D(Basis(Vector3.UP, g), Vector3(x, y, z))

static func coisas(m: Malha, tipo: String, w: float, p: float, r: RandomNumberGenerator, lg: bool, lado := 0.0) -> void:
	var T := m.T; var s: float = lado if lado != 0.0 else (1.0 if r.randf() < 0.5 else -1.0); var X: float = w / 2 * s
	match tipo:
		"pesca":
			_em(m, T, X + 1.5 * s, -p * 0.45, PI / 2 + 0.12); Ruas.canoa(m, Vector3(0, 0.16, 0), 0.0, 4.4, _cor(r, ["#7a5a3c", "#6b4f38", "#8a6a48"]))
			_em(m, T, X * 0.9 + 1.7 * s, 1.3, -0.25 * s); _rede(m, 2.6, lg)
			_em(m, T, -X * 0.72, 0.9); _jirau(m, r, lg)
			for k in 2: _em(m, T, X * (0.45 + 0.24 * k), 0.55); _cesto(m, _cor(r, ["#a9bcc0", "#93a9b0"]), lg)
			if not lg: m.T = T; for k in 2: m.barra("tabua", Vector3(X * 0.96 - k * 0.22 * s, 0.0, 0.55), Vector3(X * 0.92 - k * 0.22 * s, 2.3, 0.14), 0.05, TABUA); m.caixa("tabua", Vector3(X * 0.92 - k * 0.22 * s, 1.9, 0.14), Vector3(0.18, 0.6, 0.04), TABUA)
		"roca":
			_em(m, T, X + 1.3 * s, -p * 0.7); m.torno("palha", Vector3.ZERO, [Vector2(1.0, 0), Vector2(0.95, 0.5), Vector2(0.62, 1.2), Vector2(0.2, 1.75), Vector2(0, 1.8)], 7 if lg else 12, Color(0.98, 0.90, 0.66)); m.barra("tronco", Vector3(0, 1.5, 0), Vector3(0, 2.3, 0), 0.07, PAU) # meda de palha
			for k in 3: _em(m, T, X * 0.5 + k * 0.62 * s, 0.6 + 0.1 * (k % 2)); _cesto(m, _cor(r, ["#d9a62c", "#c9742c", "#7d9a3c", "#8a4a2a"]), lg)
			_em(m, T, X + 1.2 * s, -p * 0.18, 0.3); _carrinho(m, lg)
			if not lg: m.T = T; for k in 3: var x := -X * (0.95 - 0.1 * k); m.barra("tabua", Vector3(x, 0, 0.5), Vector3(x + 0.05, 1.7, 0.12), 0.045, TABUA); m.caixa("ferro", Vector3(x + 0.05, 1.62, 0.2), Vector3(0.24, 0.05, 0.18), Color("#4a4a48")) # enxadas encostadas
		"Ferreiro", "Ferraria":
			_em(m, T, X + 1.6 * s, -p * 0.35); _telheiro(m, 2.7, 3.2, lg); m.caixa("pedra", Vector3(0, 0, -0.9), Vector3(1.3, 0.9, 0.9)); m.caixa("ferro", Vector3(0, 0.9, -0.9), Vector3(0.8, 0.08, 0.6), Color("#d2481c")); m.caixa("pedra", Vector3(0, 0.9, -1.35), Vector3(0.7, 2.4, 0.4))
			m.torno("tabua", Vector3(0.1, 0, 0.5), [Vector2(0.26, 0), Vector2(0.26, 0.55), Vector2(0, 0.55)], 8, Color(0.7, 0.6, 0.5)); m.caixa("ferro", Vector3(0.1, 0.55, 0.5), Vector3(0.62, 0.22, 0.22), Color("#2b2e30")); if not lg: Veiculos.roda(m, Vector3(-0.9, 0.55, 1.5), 0.55)
			_em(m, T, -X * 0.7, 0.5); if not lg: for k in 4: m.barra("ferro", Vector3(-0.3 + k * 0.2, 0, 0.1), Vector3(-0.3 + k * 0.2, 1.5, -0.36), 0.04, Color("#3a3d3f"))
		"Carpintaria", "Marcenaria":
			_em(m, T, X + 1.5 * s, -p * 0.5, PI / 2); for k in (3 if lg else 7): m.caixa("tabua", Vector3(0.1 * (k % 2), k * 0.13 * (2.3 if lg else 1.0), 0), Vector3(3.6, 0.11 * (2.3 if lg else 1.0), 1.0 - 0.06 * k), Color(1.5, 1.25, 0.98))
			_em(m, T, X * 0.5, 1.2, 0.15); for q in [-0.8, 0.8]: for z in [-0.28, 0.28]: m.barra("tabua", Vector3(q, 0, z), Vector3(q, 0.75, 0), 0.07, TABUA)
			m.caixa("tabua", Vector3(0, 0.75, 0), Vector3(2.4, 0.09, 0.34), Color(1.6, 1.35, 1.05)); m.torno("areia", Vector3(0.3, 0, 0.1), [Vector2(0.5, 0), Vector2(0.2, 0.14), Vector2(0, 0.16)], 8, Color(1.2, 1.0, 0.7))
			if not lg: m.T = T; for k in 4: m.barra("tabua", Vector3(-X * 0.9 + k * 0.2 * s, 0, 0.6), Vector3(-X * 0.86 + k * 0.2 * s, 2.5, 0.12), 0.16, Color(1.4, 1.18, 0.92), 0.04)
			if tipo == "Marcenaria": _em(m, T, -X * 0.45, 1.1); m.caixa("tabua", Vector3(0, 0.42, 0), Vector3(0.5, 0.06, 0.5), TABUA); m.caixa("tabua", Vector3(0, 0.48, -0.22), Vector3(0.5, 0.6, 0.06), TABUA); for q in [-0.2, 0.2]: for z in [-0.2, 0.2]: m.caixa("tabua", Vector3(q, 0, z), Vector3(0.06, 0.42, 0.06), TABUA)
		"Sapataria", "Selaria":
			for k in 2: _em(m, T, X + (0.9 + 1.5 * k) * s, -p * 0.3 - k * 0.5, 0.5 * s); _couro(m, r, lg)
			_em(m, T, -X * 0.55, 0.9); m.caixa("tabua", Vector3(0, 0.45, 0), Vector3(1.3, 0.08, 0.4), TABUA); for q in [-0.55, 0.55]: m.caixa("tabua", Vector3(q, 0, 0), Vector3(0.08, 0.45, 0.36), TABUA)
			if tipo == "Selaria": _em(m, T, X * 0.5, 1.0); m.barra("tronco", Vector3(-0.7, 0.9, 0), Vector3(0.7, 0.9, 0), 0.16, PAU); for q in [-0.6, 0.6]: for z in [-0.3, 0.3]: m.barra("tronco", Vector3(q, 0, z), Vector3(q, 0.9, 0), 0.07, PAU)
			if tipo == "Selaria": m.torno("cal", Vector3(0, 0.86, 0), [Vector2(0.36, 0), Vector2(0.34, 0.14), Vector2(0.16, 0.24), Vector2(0, 0.25)], 8, Color("#5a3420"))
			elif not lg: for k in 3: m.caixa("cal", Vector3(-0.4 + k * 0.4, 0.53, 0), Vector3(0.12, 0.1, 0.3), Color("#4a2c1c")); m.caixa("cal", Vector3(-0.4 + k * 0.4, 0.53, -0.08), Vector3(0.12, 0.3, 0.13), Color("#4a2c1c"))
		"Oleiro", "Olaria pequena":
			_em(m, T, X + 1.6 * s, -p * 0.6); m.torno("taipa", Vector3.ZERO, [Vector2(1.1, 0), Vector2(1.1, 0.8), Vector2(0.9, 1.4), Vector2(0.4, 1.9), Vector2(0.3, 2.2), Vector2(0, 2.2)], 8 if lg else 14, Color(0.92, 0.80, 0.70)); m.caixa("cal", Vector3(0, 0, 1.02), Vector3(0.55, 0.6, 0.14), Color(0.07, 0.04, 0.03), "fc")
			for k in (6 if lg else 11): _em(m, T, X * 0.3 + (k % 4) * 0.58 * s, 0.6 + (k / 4) * 0.55); m.torno("telha_solta", Vector3.ZERO, [Vector2(0.12, 0), Vector2(0.24, 0.24), Vector2(0.12, 0.46), Vector2(0.16, 0.52), Vector2(0, 0.46)] if k % 3 else [Vector2(0.14, 0), Vector2(0.26, 0.2), Vector2(0.28, 0.24), Vector2(0, 0.16)], 6 if lg else 9, _cor(r, ["#c9764a", "#b5623c", "#d08a5c"]))
		"Tecelão":
			_em(m, T, X + 1.2 * s, -p * 0.25, PI / 2); for q in [-1.3, 1.3]: m.barra("tronco", Vector3(q, 0, 0), Vector3(q, 2.1, 0), 0.08, PAU)
			m.barra("tronco", Vector3(-1.4, 2.0, 0), Vector3(1.4, 2.0, 0), 0.06, PAU); for k in 3: var c := _cor(r, ["#b4553c", "#3f6f9a", "#d9b04a", "#efe6d0", "#5f8a5a"]); for l in [1.0, -1.0]: m.quad("vela", Vector3((-0.85 + k * 0.85) - 0.38 * l, 0.5, 0.02 * l), Vector3((-0.85 + k * 0.85) + 0.38 * l, 0.5, 0.02 * l), Vector3((-0.85 + k * 0.85) + 0.38 * l, 1.98, 0.02 * l), Vector3((-0.85 + k * 0.85) - 0.38 * l, 1.98, 0.02 * l), c)
			_em(m, T, -X * 0.55, 1.0); for q in [-0.6, 0.6]: for z in [-0.4, 0.4]: m.barra("tabua", Vector3(q, 0, z), Vector3(q, 1.3, z), 0.08, TABUA)
			for z in [-0.4, 0.4]: m.barra("tabua", Vector3(-0.65, 1.25, z), Vector3(0.65, 1.25, z), 0.07, TABUA)
			m.quad("vela", Vector3(-0.5, 0.7, 0.4), Vector3(0.5, 0.7, 0.4), Vector3(0.5, 1.2, -0.38), Vector3(-0.5, 1.2, -0.38), _cor(r, ["#b4553c", "#3f6f9a", "#d9b04a"]))
		"Tanoaria":
			for k in (4 if lg else 7): _em(m, T, X + (0.8 + 0.72 * (k % 3)) * s, -p * 0.2 - 0.74 * (k / 3)); Ruas.barril(m, Vector3.ZERO)
			_em(m, T, -X * 0.6, 0.7); Ruas.barril(m, Vector3.ZERO); if not lg: for k in 3: m.torno("ferro", Vector3(0.9, 0.02 + k * 0.05, 0.1), [Vector2(0.34, 0), Vector2(0.37, 0.02), Vector2(0.34, 0.04)], 12, Color("#3a3d3f"))
		"venda":
			for k in 3: _em(m, T, X * 0.35 + k * 0.66 * s, 0.75); _saco(m, _cor(r, ["#d8c9a2", "#cdb98c", "#e0d4b4"]), lg)
			_em(m, T, -X * 0.75, 0.7); Ruas.barril(m, Vector3.ZERO); if not lg: Ruas.caixote(m, Vector3(-0.1 * s, 0, 0.95))
			if not lg: m.T = T; m.barra("tronco", Vector3(-X * 0.95, 2.2, 0.1), Vector3(-X * 0.95, 2.2, 1.0), 0.06, PAU); m.caixa("tabua", Vector3(-X * 0.95, 1.55, 0.6), Vector3(0.06, 0.5, 0.75), TABUA)
	m.T = T

static func _rede(m: Malha, L: float, lg: bool) -> void: # rede estendida em dois paus, com cortiças na borda
	for q in [-L / 2, 0.0, L / 2]: m.barra("tronco", Vector3(q, 0, 0), Vector3(q, 2.0, 0), 0.08, PAU)
	m.barra("tronco", Vector3(-L / 2 - 0.15, 1.92, 0), Vector3(L / 2 + 0.15, 1.92, 0), 0.06, PAU); var c := Color("#cfc4a4"); var n := 5 if lg else 11; var b := 0.035 if lg else 0.02
	for k in n + 1: var x := -L / 2 + L * k / n; m.barra("cal", Vector3(x, 1.9, 0.03), Vector3(x + 0.1, 0.55 + 0.14 * sin(k * 1.3), 0.16), b, c)
	for k in (3 if lg else 6): var y := 1.8 - k * (0.5 if lg else 0.24); m.barra("cal", Vector3(-L / 2, y, 0.04 + k * 0.02), Vector3(L / 2, y - 0.06, 0.04 + k * 0.02), b, c)
	if not lg: for k in 6: m.torno("cal", Vector3(-L / 2 + 0.3 + k * L / 6.6, 0.5 + 0.1 * sin(k * 2.0), 0.17), [Vector2(0, 0), Vector2(0.06, 0.04), Vector2(0.06, 0.09), Vector2(0, 0.12)], 6, Color("#b0703c"))
static func _jirau(m: Malha, _r: RandomNumberGenerator, lg: bool) -> void: # peixe secando
	for q in [-0.9, 0.9]: for z in [-0.35, 0.35]: m.barra("tronco", Vector3(q, 0, z), Vector3(q, 1.05, z), 0.07, PAU)
	for z in [-0.35, 0.0, 0.35]: m.barra("tronco", Vector3(-1.0, 1.05, z), Vector3(1.0, 1.05, z), 0.05, PAU)
	if not lg: for k in 8: for z in [-0.18, 0.18]: m.caixa("cal", Vector3(-0.8 + k * 0.23, 1.08, z), Vector3(0.09, 0.03, 0.30), Color("#c3cdd0"))
	else: m.caixa("cal", Vector3(0, 1.08, 0), Vector3(1.8, 0.03, 0.6), Color("#b9bfba"))
static func _cesto(m: Malha, c: Color, lg: bool) -> void: m.torno("palha", Vector3.ZERO, [Vector2(0.2, 0), Vector2(0.3, 0.32), Vector2(0.27, 0.32)], 6 if lg else 10, Color(0.80, 0.66, 0.44)); m.torno("cal", Vector3(0, 0.26, 0), [Vector2(0.27, 0), Vector2(0.17, 0.13), Vector2(0, 0.16)], 6 if lg else 9, c)
static func _saco(m: Malha, c: Color, lg: bool) -> void: m.torno("vela", Vector3.ZERO, [Vector2(0.26, 0), Vector2(0.33, 0.2), Vector2(0.29, 0.5), Vector2(0.12, 0.62), Vector2(0.17, 0.72), Vector2(0, 0.66)], 6 if lg else 10, c)
static func _couro(m: Malha, r: RandomNumberGenerator, _lg: bool) -> void: # couro esticado no varal de paus
	for q in [-0.75, 0.75]: m.barra("tronco", Vector3(q, 0, 0), Vector3(q, 2.0, 0), 0.08, PAU)
	for y in [0.35, 1.9]: m.barra("tronco", Vector3(-0.85, y, 0), Vector3(0.85, y, 0), 0.06, PAU)
	var c := _cor(r, ["#a8754a", "#8a5a34", "#c29a6a"]); var P := [Vector2(-0.55, 0.5), Vector2(-0.2, 0.62), Vector2(0.2, 0.62), Vector2(0.55, 0.5), Vector2(0.42, 1.1), Vector2(0.58, 1.72), Vector2(0.15, 1.62), Vector2(0, 1.82), Vector2(-0.15, 1.62), Vector2(-0.58, 1.72), Vector2(-0.42, 1.1)]
	for k in P.size(): var a: Vector2 = P[k]; var b: Vector2 = P[(k + 1) % P.size()]; m.tri("cal", Vector3(0, 1.12, 0.02), Vector3(a.x, a.y, 0.02), Vector3(b.x, b.y, 0.02), Vector3.BACK, c); m.tri("cal", Vector3(0, 1.12, -0.02), Vector3(b.x, b.y, -0.02), Vector3(a.x, a.y, -0.02), Vector3.FORWARD, c.darkened(0.2))
static func _carrinho(m: Malha, lg: bool) -> void: # carro de mão de tábua
	m.caixa("tabua", Vector3(0, 0.42, 0), Vector3(0.9, 0.34, 1.2), TABUA, "fdetcb"); for q in [-0.36, 0.36]: m.barra("tabua", Vector3(q, 0.45, -0.5), Vector3(q, 0.62, 1.35), 0.07, TABUA); m.barra("tabua", Vector3(q, 0, 0.45), Vector3(q, 0.42, 0.45), 0.07, TABUA)
	if not lg: Veiculos.roda(m, Vector3(0, 0.34, -0.75), 0.34)
static func _telheiro(m: Malha, w: float, p: float, lg: bool) -> void: # coberta de palha sobre quatro paus
	for q in [-w / 2 + 0.1, w / 2 - 0.1]: for z in [-p / 2 + 0.1, p / 2 - 0.1]: m.barra("tronco", Vector3(q, 0, z), Vector3(q, 2.3, z), 0.12, PAU)
	var r := RandomNumberGenerator.new(); r.seed = int(w * 100); Ranchos.palha(m, w, p, 2.3, 0.9, r, lg, 0.3)
