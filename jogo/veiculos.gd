class_name Veiculos
## Gente, bichos e veículos de cada época. Todos olham para +x; rodas tocam y = 0.
const PRETO := Color("#17181a")
const TAB := Color(0.86, 0.76, 0.66)

static func pessoa(m: Malha, moderna: bool, saia: bool, chapeu: bool) -> void:
	var a := 1.0 if moderna else 0.0; var K := func(p: int, g: float, j: float) -> Color: return Color(p / 8.0, g, j / 2.0, a)
	var t0 := m.T
	for s in [-1, 1]: # pernas e braços
		var g := 0.0 if s < 0 else 1.0
		if not saia or moderna: m.torno("gente", Vector3(0, 0, s * 0.095), [Vector2(0.05, 0.08), Vector2(0.062, 0.45), Vector2(0.09, 0.9)], 6, K.call(0 if saia else 2, g, 0.9))
		m.caixa("gente", Vector3(0.05, 0.0, s * 0.095), Vector3(0.24, 0.09, 0.09), K.call(5, g, 0.9))
		m.torno("gente", Vector3(0, 0, s * 0.235), [Vector2(0.028, 0.72), Vector2(0.034, 0.8), Vector2(0.038, 1.1)], 5, K.call(0, 1.0 - g, 1.38)); m.torno("gente", Vector3(0, 0, s * 0.235), [Vector2(0.044, 1.12 if moderna else 0.84), Vector2(0.056, 1.38), Vector2(0.0, 1.42)], 5, K.call(1, 1.0 - g, 1.38))
	m.T = t0 * Transform3D(Basis().scaled(Vector3(0.66, 1, 1)), Vector3.ZERO); m.torno("gente", Vector3.ZERO, [Vector2(0.165, 0.86), Vector2(0.15, 1.04), Vector2(0.2, 1.3), Vector2(0.17, 1.42), Vector2(0.06, 1.47)], 8, K.call(1, 0.5, 0.0))
	if saia: m.torno("gente", Vector3.ZERO, [Vector2(0.27, 0.48), Vector2(0.17, 0.98)] if moderna else [Vector2(0.4, 0.07), Vector2(0.3, 0.5), Vector2(0.165, 0.99)], 9, K.call(2, 0.5, 0.0))
	m.T = t0; m.torno("gente", Vector3(0.01, 0, 0), [Vector2(0.05, 1.44), Vector2(0.055, 1.5), Vector2(0.095, 1.57), Vector2(0.1, 1.64), Vector2(0.07, 1.73), Vector2(0, 1.76)], 8, K.call(0, 0.5, 0.0)); m.torno("gente", Vector3(-0.015, 0, 0), [Vector2(0.1, 1.6), Vector2(0.112, 1.67), Vector2(0.08, 1.76), Vector2(0, 1.785)], 8, K.call(3, 0.5, 0.0))
	if saia: m.torno("gente", Vector3(-0.07, 0, 0), [Vector2(0.05, 1.42), Vector2(0.08, 1.62)], 6, K.call(3, 0.5, 0.0))
	if chapeu: m.torno("gente", Vector3.ZERO, [Vector2(0.24, 1.69), Vector2(0.23, 1.705), Vector2(0.115, 1.71), Vector2(0.1, 1.82), Vector2(0, 1.84)], 10, K.call(4, 0.5, 0.0))

static func bicho(m: Malha, o: Vector3, tipo: String, c: Color) -> void: # cavalo ou boi
	var t0 := m.T; m.T = t0 * Transform3D(Basis(), o); var boi := tipo == "boi"; var h := 1.0; var g := 0.33 if boi else 0.27; m.tubo("cal", [Vector3(-0.85, h, 0), Vector3(-0.55, h + 0.03, 0), Vector3(0.1, h, 0), Vector3(0.6, h + 0.04, 0), Vector3(0.82, h + 0.08, 0)], [0.12, g, g * 1.05, g, 0.16], 8, [c, c, c, c, c].map(func(q): return q.srgb_to_linear()))
	var pe := [Vector3(0.72, h + 0.14, 0), Vector3(1.0, h + (0.18 if boi else 0.55), 0), Vector3(1.12, h + (0.16 if boi else 0.68), 0), Vector3(1.42, h + (0.0 if boi else 0.45), 0)]; m.tubo("cal", pe, [0.2, 0.15, 0.14, 0.075], 7, [c, c, c, c.darkened(0.3)].map(func(q): return q.srgb_to_linear()))
	for x in [-0.6, 0.58]: for z in [-0.17, 0.17]: # pernas em material próprio, que anda no shader: UV guarda a altura do quadril
		var k: float = 0.05 * signf(x); var sp := m._s("pata"); var i0 := sp.v.size(); var quadril: Vector3 = m.T * Vector3(x, h, z); var lado := 1.0 if signf(x) == signf(z) else 0.0; m.tubo("pata", [Vector3(x, h, z), Vector3(x + k, 0.5, z), Vector3(x + k * 0.6, 0.02, z)], [0.11, 0.06, 0.055], 5, [c, c, c.darkened(0.5)].map(func(q): return q.srgb_to_linear()))
		for i in range(i0, sp.v.size()): sp.c[i].a = lado; sp.uv[i] = Vector2(quadril.y, quadril.x)
	m.tubo("cal", [Vector3(-0.85, h + 0.12, 0), Vector3(-1.0, h - 0.1, 0), Vector3(-1.02, h - 0.55, 0)], [0.03, 0.05 if not boi else 0.02, 0.05], 4, [c.darkened(0.6), c.darkened(0.6), c.darkened(0.6)])
	for z in [-1, 1]: if boi: m.barra("cal", Vector3(1.08, h + 0.28, z * 0.1), Vector3(1.16, h + 0.46, z * 0.34), 0.05, Color("#e8dfc8"))
	else: m.barra("cal", Vector3(1.02, h + 0.78, z * 0.06), Vector3(1.02, h + 0.92, z * 0.07), 0.05, c)
	if not boi: m.barra("cal", Vector3(0.7, h + 0.36, 0), Vector3(1.02, h + 0.84, 0), 0.05, c.darkened(0.6), 0.16)
	m.T = t0
static func roda(m: Malha, p: Vector3, R: float, mat := "tabua", c := TAB, raios := 8) -> void:
	for s in [1, -1]: var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.RIGHT, s * PI / 2), p); m.torno(mat, Vector3.ZERO, [Vector2(R, 0.0), Vector2(R, 0.05), Vector2(R * 0.88, 0.05), Vector2(R * 0.88, 0.0)], 18, c); m.torno(mat, Vector3.ZERO, [Vector2(R * 0.14, 0.0), Vector2(R * 0.12, 0.1), Vector2(0, 0.1)], 8, c); m.T = t0
	for k in raios: var a := TAU * k / raios; m.barra(mat, p, p + Vector3(cos(a), sin(a), 0) * R * 0.92, 0.045, c)
static func pneu(m: Malha, p: Vector3, R := 0.36, larg := 0.2) -> void:
	for s in [1, -1]: var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.RIGHT, s * PI / 2), p); m.torno("borracha", Vector3.ZERO, [Vector2(R, 0), Vector2(R, larg * 0.4), Vector2(R * 0.9, larg * 0.5), Vector2(R * 0.62, larg * 0.5)], 16, PRETO); m.torno("aluminio", Vector3(0, larg * 0.46, 0), [Vector2(R * 0.63, 0), Vector2(R * 0.2, 0.0), Vector2(0, 0.03)], 12, Color("#b9bec2")); m.T = t0
static func sentado(m: Malha, p: Vector3, c: Color, chapeu := true) -> void: # quem conduz, visto de longe
	var t0 := m.T; m.T = t0 * Transform3D(Basis(), p); var pele := Color("#8a5a3e"); m.torno("cal", Vector3.ZERO, [Vector2(0.17, 0), Vector2(0.15, 0.2), Vector2(0.2, 0.44), Vector2(0.06, 0.58)], 7, c); m.torno("cal", Vector3.ZERO, [Vector2(0.05, 0.56), Vector2(0.1, 0.68), Vector2(0.09, 0.8), Vector2(0, 0.86)], 7, pele)
	for s in [-1, 1]: m.barra("cal", Vector3(0, 0.42, s * 0.2), Vector3(0.34, 0.2, s * 0.12), 0.08, c); m.barra("cal", Vector3(0, 0.03, s * 0.12), Vector3(0.36, 0.0, s * 0.16), 0.13, Color("#4a3a2c")); m.barra("cal", Vector3(0.36, 0.0, s * 0.16), Vector3(0.38, -0.42, s * 0.16), 0.1, Color("#4a3a2c"))
	if chapeu: m.torno("cal", Vector3.ZERO, [Vector2(0.24, 0.78), Vector2(0.11, 0.8), Vector2(0.1, 0.92), Vector2(0, 0.93)], 8, Color("#b79a62"))
	m.T = t0

static func faz(tipo: String) -> Malha:
	var m := Malha.new()
	match tipo:
		"cavaleiro": bicho(m, Vector3.ZERO, "cavalo", Color("#6a4630")); m.caixa("cal", Vector3(0, 1.24, 0), Vector3(0.55, 0.08, 0.5), Color("#3a2416")); sentado(m, Vector3(-0.02, 1.32, 0), Color("#d9d0bc"))
		"tropa_mulas": for k in 3: bicho(m, Vector3(2.8 - k * 2.8, -0.06, 0), "cavalo", [Color("#4a3a30"), Color("#7a6a5a"), Color("#5a4030")][k]); for s in [-1, 1]: m.caixa("palha", Vector3(2.8 - k * 2.8, 0.72, s * 0.42), Vector3(0.7, 0.55, 0.32), Color(0.8, 0.7, 0.56))
		"carro_boi":
			for s in [-1, 1]: bicho(m, Vector3(2.6, 0, s * 0.55), "boi", [Color("#c9b391"), Color("#8a5a3a")][(s + 1) / 2])
			m.barra("tabua", Vector3(3.35, 1.42, -0.95), Vector3(3.35, 1.42, 0.95), 0.12, TAB); m.barra("tabua", Vector3(-1.4, 0.95, 0), Vector3(3.35, 1.36, 0), 0.12, TAB); m.caixa("tabua", Vector3(-0.6, 0.95, 0), Vector3(2.6, 0.1, 1.3), TAB)
			for s in [-1, 1]: roda(m, Vector3(-0.6, 0.62, s * 0.72), 0.62, "tabua", TAB, 0); var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.RIGHT, s * PI / 2), Vector3(-0.6, 0.62, s * 0.74)); m.torno("tabua", Vector3.ZERO, [Vector2(0.56, 0), Vector2(0.56, 0.03), Vector2(0, 0.03)], 16, TAB); m.T = t0; for k in 5: m.barra("tabua", Vector3(-1.8 + k * 0.6, 1.0, s * 0.62), Vector3(-1.8 + k * 0.6, 1.75, s * 0.7), 0.05, TAB)
			m.caixa("palha", Vector3(-0.6, 1.05, 0), Vector3(2.3, 0.6, 1.15), Color(0.9, 0.85, 0.7))
		"carroca", "charrete":
			var ch := tipo == "charrete"; bicho(m, Vector3(2.0, 0, 0), "cavalo", Color("#3a2a22") if ch else Color("#7a5236")); for s in [-1, 1]: m.barra("tabua", Vector3(-0.5, 0.95, s * 0.42), Vector3(2.6, 1.0, s * 0.4), 0.07, TAB); roda(m, Vector3(-0.4, 0.6, s * 0.75), 0.6, "pintada" if ch else "tabua", Color("#7a2a22") if ch else TAB, 10)
			if ch: m.caixa("pintada", Vector3(-0.45, 0.85, 0), Vector3(1.0, 0.42, 1.15), Color("#1f2a26")); m.caixa("pintada", Vector3(-0.85, 1.27, 0), Vector3(0.14, 0.6, 1.1), Color("#4a1f1c")); for x in [-0.95, 0.0]: for s in [-1, 1]: m.barra("ferro", Vector3(x, 1.2, s * 0.55), Vector3(x, 2.2, s * 0.55), 0.03, PRETO)
			if ch: m.caixa("pintada", Vector3(-0.45, 2.2, 0), Vector3(1.4, 0.06, 1.3), PRETO); sentado(m, Vector3(-0.55, 1.28, -0.26), Color("#23262c")); sentado(m, Vector3(-0.55, 1.28, 0.26), Color("#d9cfc0"))
			else: m.caixa("tabua", Vector3(-0.5, 0.95, 0), Vector3(1.9, 0.08, 1.2), TAB); for s in [-1, 1]: m.caixa("tabua", Vector3(-0.5, 1.03, s * 0.58), Vector3(1.9, 0.42, 0.05), TAB)
			if not ch: for k in 3: Ruas.barril(m, Vector3(-1.1 + k * 0.5, 1.03, 0.1 * (k - 1))); sentado(m, Vector3(0.4, 1.4, 0), Color("#8a6a4a"))
		"fordinho", "caminhao_velho":
			var cam := tipo == "caminhao_velho"; var L := 4.8 if cam else 3.4; for x in [-L * 0.33, L * 0.33]: for s in [-1, 1]: pneu(m, Vector3(x, 0.38, s * 0.72), 0.38, 0.13)
			m.caixa("lataria", Vector3(L * 0.3, 0.55, 0), Vector3(L * 0.28, 0.55, 0.85), Color.WHITE); m.caixa("aluminio", Vector3(L * 0.445, 0.56, 0), Vector3(0.05, 0.56, 0.7), Color("#c9ced0")); m.caixa("borracha", Vector3(0, 0.42, 0), Vector3(L * 0.95, 0.12, 0.8), PRETO)
			for s in [-1, 1]: m.caixa("lataria", Vector3(0, 0.5, s * 0.78), Vector3(L * 0.36, 0.05, 0.3), Color(0.3, 0.3, 0.3)); m.torno("farol", Vector3(L * 0.44, 0.85, s * 0.42), [Vector2(0, -0.08), Vector2(0.11, -0.03), Vector2(0.11, 0.05), Vector2(0, 0.1)], 8, Color.WHITE); for x in [-L * 0.33, L * 0.33]: m.caixa("lataria", Vector3(x, 0.76, s * 0.76), Vector3(0.8, 0.05, 0.28), Color(0.3, 0.3, 0.3))
			var x0 := 0.1 if cam else -0.62; var cl := 1.1 if cam else 1.75; m.caixa("lataria", Vector3(x0, 0.55, 0), Vector3(cl, 0.62, 1.25), Color.WHITE); m.caixa("vidro_carro", Vector3(x0, 1.17, 0), Vector3(cl - 0.08, 0.5, 1.18), Color.WHITE); m.caixa("lataria", Vector3(x0, 1.66, 0), Vector3(cl + 0.14, 0.09, 1.32), Color(0.35, 0.35, 0.35)); for x in [-cl / 2 + 0.04, 0.0, cl / 2 - 0.04]: for s in [-1, 1]: m.caixa("lataria", Vector3(x0 + x, 1.17, s * 0.59), Vector3(0.07, 0.5, 0.05), Color.WHITE)
			if cam: m.caixa("tabua", Vector3(-1.45, 0.78, 0), Vector3(1.95, 0.08, 1.5), TAB); for s in [-1, 1]: m.caixa("tabua", Vector3(-1.45, 0.86, s * 0.73), Vector3(1.95, 0.5, 0.05), TAB)
			if cam: for k in 3: m.caixa("palha", Vector3(-2.05 + k * 0.6, 0.86, 0), Vector3(0.55, 0.55 + 0.12 * (k % 2), 1.2), Color(0.85, 0.75, 0.6))
		"carro0", "carro1", "carro2": Ruas.carro(m, int(tipo.right(1)), Color.WHITE)
		"onibus":
			var L := 10.5; for x in [-3.1, 3.4]: for s in [-1, 1]: pneu(m, Vector3(x, 0.48, s * 1.08), 0.48, 0.28)
			m.caixa("lataria", Vector3(0, 0.38, 0), Vector3(L, 0.95, 2.45), Color.WHITE); m.caixa("vidro_carro", Vector3(0, 1.33, 0), Vector3(L - 0.06, 1.0, 2.4), Color.WHITE); m.caixa("lataria", Vector3(0, 2.33, 0), Vector3(L, 0.62, 2.45), Color(0.96, 0.96, 0.94)); for k in 9: for s in [-1, 1]: m.caixa("lataria", Vector3(-L / 2 + 0.1 + k * (L - 0.2) / 8.0, 1.33, s * 1.2), Vector3(0.12, 1.0, 0.05), Color.WHITE)
			m.caixa("cal", Vector3(L / 2 + 0.01, 2.38, 0), Vector3(0.05, 0.36, 1.5), Color("#1a1c1e")); m.caixa("luz", Vector3(L / 2 + 0.03, 2.46, 0), Vector3(0.04, 0.2, 1.1), Color.WHITE); for s in [-1, 1]: m.caixa("farol", Vector3(L / 2, 0.62, s * 0.9), Vector3(0.05, 0.2, 0.35), Color.WHITE); m.caixa("lanterna", Vector3(-L / 2, 0.8, s * 1.0), Vector3(0.05, 0.3, 0.2), Color("#b01712"))
		"caminhao":
			for x in [-2.9, -1.8, 2.4]: for s in [-1, 1]: pneu(m, Vector3(x, 0.48, s * 0.98), 0.48, 0.3)
			m.caixa("borracha", Vector3(-0.3, 0.6, 0), Vector3(7.2, 0.22, 0.9), PRETO); m.caixa("lataria", Vector3(2.75, 0.55, 0), Vector3(1.7, 1.15, 2.2), Color.WHITE); m.caixa("vidro_carro", Vector3(2.78, 1.7, 0), Vector3(1.68, 0.7, 2.1), Color.WHITE); m.caixa("lataria", Vector3(2.65, 2.4, 0), Vector3(1.5, 0.14, 2.2), Color.WHITE); m.caixa("metal", Vector3(-1.1, 0.85, 0), Vector3(5.6, 2.4, 2.35), Color(1.1, 1.1, 1.08)); for s in [-1, 1]: m.caixa("farol", Vector3(3.6, 0.75, s * 0.8), Vector3(0.05, 0.2, 0.32), Color.WHITE); m.caixa("lanterna", Vector3(-3.92, 0.85, s * 0.9), Vector3(0.05, 0.2, 0.25), Color("#b01712"))
		"vlt": # bonde moderno, três carros articulados
			for k in 3:
				var x := (k - 1) * 6.3; m.caixa("lataria", Vector3(x, 0.32, 0), Vector3(6.0, 0.95, 2.35), Color("#eef0ef")); m.caixa("vidro_carro", Vector3(x, 1.27, 0), Vector3(5.96, 1.15, 2.3), Color.WHITE); m.caixa("lataria", Vector3(x, 2.42, 0), Vector3(6.0, 0.5, 2.35), Color("#eef0ef")); m.caixa("lataria", Vector3(x, 0.62, 0), Vector3(6.02, 0.2, 2.38), Color("#1f8a7a")); if k: m.caixa("borracha", Vector3(x - 3.15, 0.35, 0), Vector3(0.36, 2.5, 2.1), PRETO)
				for s in [-1, 1]: for q in 3: m.caixa("lataria", Vector3(x - 2.0 + q * 2.0, 1.27, s * 1.16), Vector3(0.14, 1.15, 0.05), Color("#eef0ef"))
			for e in [-1, 1]: m.quad("vidro_carro", Vector3(9.35 * e, 1.25, 1.1 * e), Vector3(9.35 * e, 1.25, -1.1 * e), Vector3(9.2 * e, 2.5, -1.05 * e), Vector3(9.2 * e, 2.5, 1.05 * e)); for s in [-1, 1]: m.caixa("farol", Vector3(9.32 * e, 0.7, s * 0.8), Vector3(0.05, 0.16, 0.36), Color.WHITE)
			m.barra("ferro", Vector3(0, 2.95, 0), Vector3(-1.2, 4.2, 0), 0.06, PRETO); m.barra("ferro", Vector3(-1.2, 4.2, 0), Vector3(0, 5.45, 0), 0.06, PRETO); m.barra("ferro", Vector3(0, 5.5, -0.7), Vector3(0, 5.5, 0.7), 0.07, PRETO)
		"bonde":
			for x in [-2.0, 2.0]: for s in [-1, 1]: roda(m, Vector3(x, 0.36, s * 0.72), 0.36, "ferro", PRETO, 6)
			m.caixa("pintada", Vector3(0, 0.55, 0), Vector3(8.0, 0.22, 2.1), Color("#7a5a2a")); for k in 9: m.caixa("madeira", Vector3(-3.6 + k * 0.9, 0.77, 0), Vector3(0.3, 0.45, 2.0), Color(1.2, 1.1, 1.0)); for s in [-1, 1]: m.barra("pintada", Vector3(-3.6 + k * 0.9, 0.77, s * 0.98), Vector3(-3.6 + k * 0.9, 2.6, s * 0.98), 0.07, Color("#2f5a3c"))
			m.caixa("pintada", Vector3(0, 2.6, 0), Vector3(8.4, 0.16, 2.4), Color("#e8dcc0")); for x in [-4.0, 4.0]: m.caixa("pintada", Vector3(x, 0.55, 0), Vector3(0.12, 1.0, 1.7), Color("#c9a23f")); m.barra("ferro", Vector3(0, 2.75, 0), Vector3(-2.6, 5.0, 0), 0.05, PRETO); for k in 5: sentado(m, Vector3(-2.7 + k * 1.3, 1.25, [-0.5, 0.4, 0.0, 0.6, -0.3][k]), [Color("#d9cfc0"), Color("#2f3640"), Color("#8a4a3a"), Color("#e6e0d2"), Color("#4a5a4a")][k])
		"vapor":
			for x in [-2.2, -0.9, 0.4]: for s in [-1, 1]: roda(m, Vector3(x, 0.72, s * 0.72), 0.62, "ferro", Color("#6a1f1a"), 10)
			for x in [1.9, 2.8]: for s in [-1, 1]: roda(m, Vector3(x, 0.45, s * 0.72), 0.35, "ferro", Color("#6a1f1a"), 8)
			var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.BACK, -PI / 2), Vector3(-1.4, 1.85, 0)); m.torno("ferro", Vector3.ZERO, [Vector2(0.72, 0), Vector2(0.72, 4.5), Vector2(0.6, 4.6), Vector2(0, 4.65)], 16, Color("#1d2226")); for q in [0.6, 1.8, 3.0, 4.3]: m.torno("metal", Vector3(0, q, 0), [Vector2(0.735, 0), Vector2(0.735, 0.08)], 16, Color("#c9a24a"))
			m.T = t0; m.caixa("ferro", Vector3(0.2, 0.95, 0), Vector3(6.6, 0.25, 1.5), Color("#1d2226")); m.torno("ferro", Vector3(2.6, 2.4, 0), [Vector2(0.2, 0), Vector2(0.2, 0.7), Vector2(0.42, 1.15), Vector2(0.38, 1.2)], 14, Color("#1d2226")); m.torno("metal", Vector3(0.9, 2.5, 0), [Vector2(0.3, 0), Vector2(0.3, 0.3), Vector2(0, 0.55)], 12, Color("#c9a24a")); m.caixa("pintada", Vector3(-2.2, 1.1, 0), Vector3(1.8, 1.1, 2.0), Color("#23402f")); for x in [-3.0, -1.4]: for s in [-1, 1]: m.caixa("pintada", Vector3(x, 2.2, s * 0.94), Vector3(0.12, 0.9, 0.12), Color("#23402f"))
			m.caixa("pintada", Vector3(-2.2, 3.05, 0), Vector3(2.2, 0.12, 2.3), Color("#1d2226")); m.caixa("farol", Vector3(3.35, 2.6, 0), Vector3(0.2, 0.34, 0.34), Color.WHITE); for k in 5: m.barra("ferro", Vector3(3.2, 1.0, -0.8 + k * 0.4), Vector3(4.1, 0.25, (-0.8 + k * 0.4) * 0.5), 0.07, Color("#6a1f1a"))
			m.caixa("pintada", Vector3(-5.0, 0.95, 0), Vector3(3.0, 1.35, 2.0), Color("#23402f")); m.caixa("rocha", Vector3(-5.0, 2.2, 0), Vector3(2.7, 0.35, 1.7), Color(0.15, 0.15, 0.16)); for x in [-6.0, -4.0]: for s in [-1, 1]: roda(m, Vector3(x, 0.45, s * 0.72), 0.45, "ferro", Color("#6a1f1a"), 8)
		"diesel":
			for x in [-4.2, -3.0, 3.0, 4.2]: for s in [-1, 1]: roda(m, Vector3(x, 0.5, s * 0.72), 0.5, "ferro", PRETO, 0)
			m.caixa("borracha", Vector3(0, 0.55, 0), Vector3(12.0, 0.45, 2.4), PRETO); m.caixa("lataria", Vector3(-1.2, 1.0, 0), Vector3(9.4, 1.9, 2.1), Color("#b8402e")); m.caixa("lataria", Vector3(4.6, 1.0, 0), Vector3(2.2, 1.2, 2.6), Color("#e0b23a")); m.caixa("vidro_carro", Vector3(4.6, 2.2, 0), Vector3(2.15, 0.75, 2.5), Color.WHITE); m.caixa("lataria", Vector3(4.6, 2.95, 0), Vector3(2.3, 0.2, 2.65), Color("#b8402e")); for s in [-1, 1]: m.caixa("farol", Vector3(5.75, 1.5, s * 0.8), Vector3(0.08, 0.25, 0.35), Color.WHITE)
		"vagao":
			for x in [-3.4, -2.4, 2.4, 3.4]: for s in [-1, 1]: roda(m, Vector3(x, 0.45, s * 0.72), 0.45, "ferro", PRETO, 0)
			m.caixa("borracha", Vector3(0, 0.6, 0), Vector3(9.6, 0.3, 2.3), PRETO); m.caixa("madeira", Vector3(0, 0.9, 0), Vector3(9.4, 1.0, 2.4), Color(1.1, 0.7, 0.55)); m.caixa("vidro_carro", Vector3(0, 1.9, 0), Vector3(9.3, 0.8, 2.34), Color.WHITE); for k in 9: for s in [-1, 1]: m.caixa("madeira", Vector3(-4.6 + k * 1.15, 1.9, s * 1.18), Vector3(0.2, 0.8, 0.05), Color(1.1, 0.7, 0.55))
			m.caixa("madeira", Vector3(0, 2.7, 0), Vector3(9.4, 0.25, 2.4), Color(1.1, 0.7, 0.55)); m.caixa("pintada", Vector3(0, 2.95, 0), Vector3(9.7, 0.18, 2.6), Color("#5a5f60"))
		"vagao_novo":
			for x in [-3.8, -2.8, 2.8, 3.8]: for s in [-1, 1]: roda(m, Vector3(x, 0.45, s * 0.72), 0.45, "ferro", PRETO, 0)
			m.caixa("borracha", Vector3(0, 0.6, 0), Vector3(11.6, 0.3, 2.3), PRETO); m.caixa("zinco", Vector3(0, 0.9, 0), Vector3(11.0, 2.5, 2.4), Color("#4a6f86"))
	return m
