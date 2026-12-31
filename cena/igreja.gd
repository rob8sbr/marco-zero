class_name Igreja
## Igrejas por receita: uma ou duas torres, frontão recortado, cúpulas de formas diferentes.

static func receita(s: int, fixo := {}) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = s * 3571 + 3; var um := func(a: Array): return a[r.randi() % a.size()]
	var d := {semente = s, torres = um.call([1, 2, 2]), larg = r.randf_range(7.0, 8.4), torre = r.randf_range(3.3, 4.0), fundo = r.randf_range(20, 26), h = r.randf_range(9.4, 11.0), cor = Color(um.call(["#f3ead8", "#f0ddb0", "#e9e4da", "#dfe6e6"])), trim = um.call(["cantaria", "cantaria", "cal"]), mold = Color(um.call(["#ded3bf", "#d9a93f", "#3a6594"])),
		esq = Color(um.call(["#1f4d3a", "#6b1f22", "#1d3f66", "#4a2e1c"])), cupula = um.call(["bulbo", "meia", "agulha"]), capa = um.call(["azulejo", "cal", "ardosia"]), conserva = r.randf_range(0.6, 0.95)}
	d.merge(fixo, true); if d.trim == "cantaria": d.mold = Color("#e2d8c8")
	return d

static func constroi(m: Malha, d: Dictionary) -> void:
	var r := RandomNumberGenerator.new(); r.seed = d.semente; var L: float = d.larg / 2; var H: float = d.h; var tw: float = d.torre; var c := Color(d.cor, d.conserva); var cm := Color(d.mold, 0.9); var T: String = d.trim
	var e := {esq = d.esq, mold = d.mold, base = "pedra" if T == "cantaria" else "cal", folhas = false, conserva = 0.9}; if T == "cantaria": e.mold = Color(Casario.MOLDURAS[1])
	# frente: porta grande, três janelas do coro e óculo
	var v := [{x = 0.0, y = 0.45, w = 2.1, h = 4.0, arco = 0.5, tipo = "porta", p = 0}]
	for i in 3: v.append({x = (i - 1) * L * 0.62, y = 5.7, w = 1.15, h = 2.5, arco = 0.3, tipo = "janela", p = 1})
	m.parede("reboco", -L, 0, L, H, v, c); for q in v: Casario.vao(m, q, e, r)
	for x in [-1.0, 1.0]: # pilastras e ombreiras de pedra em volta da porta
		m.caixa(T, Vector3(x * 1.45, 0.45, 0.12), Vector3(0.34, 4.1, 0.26), cm, "fdec"); m.torno(T, Vector3(x * 1.45, 4.55, 0.16), [Vector2(0.17, 0), Vector2(0.2, 0.1), Vector2(0.06, 0.2), Vector2(0.17, 0.42), Vector2(0.05, 0.6), Vector2(0, 0.7)], 10, cm)
	m.perfil(T, [Vector2(0, 4.45), Vector2(0.3, 4.5), Vector2(0.36, 4.62), Vector2(0, 4.72)], -1.8, 1.8, cm)
	for k in 7: # cartela sobre a porta
		var a := PI * k / 7; var b := PI * (k + 1) / 7; m.barra(T, Vector3(cos(a) * 1.1, 4.72 + sin(a) * 0.62, 0.12), Vector3(cos(b) * 1.1, 4.72 + sin(b) * 0.62, 0.12), 0.16, cm)
	# entablamento
	var cor := func(x0: float, x1: float, y: float, z: float): m.perfil(T, [Vector2(z, y - 0.55), Vector2(z + 0.08, y - 0.5), Vector2(z + 0.08, y - 0.38), Vector2(z + 0.18, y - 0.3), Vector2(z + 0.24, y - 0.14), Vector2(z + 0.42, y - 0.05), Vector2(z + 0.42, y + 0.06), Vector2(z, y + 0.1)], x0, x1, cm)
	cor.call(-L, L, H, 0.0); m.perfil(T, [Vector2(0, 5.1), Vector2(0.1, 5.16), Vector2(0.1, 5.3), Vector2(0, 5.36)], -L, L, cm)
	frontao(m, d, L, H, c, cm, T)
	# torres
	for s in ([-1, 1] if d.torres == 2 else [1]): torre(m, d, Vector3(s * (L + tw / 2), 0, 0), tw, H, c, cm, T, e, r)
	var W: float = L * 2 + tw * d.torres; var cx: float = 0.0 if d.torres == 2 else tw / 2
	# degraus da entrada
	for k in 3: m.caixa("cantaria", Vector3(cx, 0.0, 0.9 - k * 0.0), Vector3(W + 0.6 - k * 0.1 if k == 0 else 5.4 - k * 0.7, 0.15 * (k + 1), 3.0 - k * 0.75), Color("#cfc6b6"), "fdec")
	# nave, com janelas altas e telhado
	var nw: float = d.larg + tw * (1.1 if d.torres == 2 else 0.0); var fx: float = 0.0; var z0 := -0.45; var p: float = d.fundo + tw * 0.6 + z0; # o corpo encosta na fachada: sem torre de um lado, não sobra vão
	m.caixa("reboco", Vector3(0, 0, -0.25), Vector3(L * 2, H, 0.5), c, "detc"); m.caixa("pedra", Vector3(0, 0, -0.25), Vector3(L * 2 + 0.16, 0.7, 0.5), Color.WHITE, "de")
	var hn := H - 1.2; var t0 := m.T
	for l in [[Vector3(nw / 2 + fx, 0, z0 - p / 2), PI / 2, p], [Vector3(-nw / 2 + fx, 0, z0 - p / 2), -PI / 2, p], [Vector3(fx, 0, z0 - p), PI, nw]]:
		m.T = t0 * Transform3D(Basis(Vector3.UP, l[1]), l[0]); var lv := []; var n := 5 if l[2] > 15 else 0
		for i in n: lv.append({x = -l[2] / 2 + l[2] * (i + 0.5) / n, y = hn * 0.52, w = 1.2, h = 2.3, arco = 0.6, tipo = "janela", p = 1})
		if n: lv.append({x = l[2] * 0.2 * (1 if l[1] > 0 else -1) - 0.0, y = 0.15, w = 1.3, h = 2.7, arco = 0.0, tipo = "porta", p = 0})
		m.parede("reboco", -l[2] / 2, 0, l[2] / 2, hn, lv, c); for q in lv: Casario.vao(m, q, e, r)
		m.perfil(T, [Vector2(0, hn - 0.4), Vector2(0.1, hn - 0.3), Vector2(0.3, hn - 0.1), Vector2(0.3, hn), Vector2(0, hn + 0.02)], -l[2] / 2, l[2] / 2, cm); m.caixa("pedra", Vector3(0, 0, 0), Vector3(l[2], 0.7, 0.16), Color.WHITE, "fdec")
		for i in n + 1: if n: m.caixa(T, Vector3(-l[2] / 2 + l[2] * i / n, 0, 0.05), Vector3(0.5, hn - 0.4, 0.24), cm, "fde")
	m.T = t0; var hc := nw / 2 * 0.62; var zf := z0 - p; var b := 0.35
	for s in [-1, 1]:
		var o := Vector3(s * (nw / 2 + b), hn - b * 0.62 + 0.08, z0 if s > 0 else zf - 0.3); agua(m, o, Vector3.FORWARD if s > 0 else Vector3.BACK, Vector3(-s * (nw / 2 + b), hc + b * 0.62, 0), p + 0.3, d)
	for q in [[zf, Vector3.FORWARD], [z0 + 0.02, Vector3.BACK]]: m.tri("reboco", Vector3(-nw / 2, hn, q[0]), Vector3(nw / 2, hn, q[0]), Vector3(0, hn + hc, q[0]), q[1], c)
	var k := 0.0
	while k < p: Casario.calha(m, Vector3(0, hn + hc + 0.1, z0 - k), Vector3(0, 0.012, -0.42), 0.15, Color(Color("#a5664a"), d.conserva)); k += 0.39
	# capela-mor, mais baixa, aos fundos
	m.T = t0 * Transform3D(Basis(), Vector3(0, 0, zf)); var mw := nw * 0.62; var mp := 5.0; var mh := hn * 0.72
	m.caixa("reboco", Vector3(0, 0, -mp / 2), Vector3(mw, mh, mp), c, "tde"); m.tri("reboco", Vector3(-mw / 2, mh, -mp), Vector3(mw / 2, mh, -mp), Vector3(0, mh + mw * 0.31, -mp), Vector3.FORWARD, c)
	for s in [-1, 1]: agua(m, Vector3(s * (mw / 2 + b), mh - b * 0.62 + 0.08, 0.0 if s > 0 else -mp - 0.3), Vector3.FORWARD if s > 0 else Vector3.BACK, Vector3(-s * (mw / 2 + b), (mw / 2 + b) * 0.62, 0), mp + 0.3, d)
	m.T = t0

static func agua(m: Malha, o: Vector3, x: Vector3, s: Vector3, larg: float, d: Dictionary) -> void:
	if d.get("longe", false): Casario.agua_longe(m, o, x, s, larg, d.conserva, d.has("sombra"))
	else: Casario.agua(m, o, x, s, larg, d.semente, d.conserva)

static func frontao(m: Malha, d: Dictionary, L: float, H: float, c: Color, cm: Color, T: String) -> void:
	var P := [Vector2(1.0, 0.0), Vector2(0.97, 0.5), Vector2(0.86, 0.85), Vector2(0.70, 1.0), Vector2(0.66, 1.5), Vector2(0.60, 2.0), Vector2(0.44, 2.3), Vector2(0.38, 2.75), Vector2(0.24, 3.15), Vector2(0.0, 3.3)]; var pts := []
	for s in [-1, 1]:
		var q := P.duplicate(); if s > 0: q.reverse(); q.pop_front()
		for a in q: pts.append(Vector2(s * a.x * L, H + 0.1 + a.y))
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]; var b: Vector2 = pts[i + 1]
		if absf(b.x - a.x) > 0.001:
			m.quad("reboco", Vector3(a.x, H, 0), Vector3(b.x, H, 0), Vector3(b.x, b.y, 0), Vector3(a.x, a.y, 0), c, a.x, H); m.quad("reboco", Vector3(b.x, H, -0.5), Vector3(a.x, H, -0.5), Vector3(a.x, a.y, -0.5), Vector3(b.x, b.y, -0.5), c)
		var u := Vector3(a.x, a.y, 0); var w := Vector3(b.x, b.y, 0); m.quad(T, u + Vector3(0, 0, 0.14), w + Vector3(0, 0, 0.14), w + Vector3(0, 0, -0.6), u + Vector3(0, 0, -0.6), cm)
		m.barra(T, u + Vector3(0, -0.08, 0.06), w + Vector3(0, -0.08, 0.06), 0.24, cm)
	# óculo, pináculos e cruz
	var o := Vector3(0, H + 1.5, 0.02); var N := 18
	for k in N: var a := TAU * k / N; var b := TAU * (k + 1) / N; var A := Vector3(cos(a), sin(a), 0); var B := Vector3(cos(b), sin(b), 0); m.barra(T, o + A * 0.62, o + B * 0.62, 0.17, cm); m.tri("vidro_antigo", o, o + A * 0.6, o + B * 0.6, Vector3.BACK, Color(0.3, 0.9, 0.0))
	for k in 4: var a := PI * k / 4; m.barra("ferro", o + Vector3(cos(a), sin(a), 0.03) * 0.58, o - Vector3(cos(a), sin(a), -0.03) * 0.58, 0.035, Color("#26292c"))
	cruz(m, Vector3(0, H + 3.3, -0.2), 1.5, T, cm)
	for s in [-1, 1]: pinaculo(m, Vector3(s * L * 0.88, H + 0.95, -0.2), 0.9, T, cm)

static func cruz(m: Malha, o: Vector3, h: float, T: String, c: Color) -> void:
	m.caixa(T, o, Vector3(0.44, 0.3, 0.44), c); m.caixa(T, o + Vector3(0, 0.3, 0), Vector3(0.15, h, 0.15), c); m.caixa(T, o + Vector3(0, 0.3 + h * 0.6, 0), Vector3(h * 0.62, 0.15, 0.15), c)

static func pinaculo(m: Malha, o: Vector3, h: float, T: String, c: Color) -> void:
	m.torno(T, o, [Vector2(0.2, 0) * h, Vector2(0.2, 0.15) * h, Vector2(0.08, 0.22) * h, Vector2(0.1, 0.3) * h, Vector2(0.22, 0.5) * h, Vector2(0.2, 0.62) * h, Vector2(0.07, 0.95) * h, Vector2(0.09, 1.03) * h, Vector2(0.0, 1.15) * h], 12, c)

static func torre(m: Malha, d: Dictionary, o: Vector3, w: float, H: float, c: Color, cm: Color, T: String, e: Dictionary, r: RandomNumberGenerator) -> void:
	var t0 := m.T; var a := w / 2; var hs := H + 0.5; var hb := hs + 4.0; var z := 0.18 # corpo, campanário e cúpula
	for l in 4:
		m.T = t0 * Transform3D(Basis(Vector3.UP, l * PI / 2), o + Vector3(0, 0, z - a) + Basis(Vector3.UP, l * PI / 2) * Vector3(0, 0, a)); var v := []
		if l == 0: v = [{x = 0.0, y = 2.0, w = 0.9, h = 1.9, arco = 0.2, tipo = "janela", p = 0}, {x = 0.0, y = 6.1, w = 0.9, h = 2.0, arco = 0.2, tipo = "janela", p = 1}]
		m.parede("reboco", -a, 0, a, hs, v, c); for q in v: Casario.vao(m, q, e, r)
		m.parede("reboco", -a, hs, a, hb, [{x = 0.0, y = hs + 0.7, w = w * 0.40, h = 2.6, arco = w * 0.2}], c); m.parede("reboco", -a, hs, a, hb, [{x = 0.0, y = hs + 0.7, w = w * 0.40, h = 2.6, arco = w * 0.2}], c.darkened(0.3), -0.4)
		var sino := {x = 0.0, y = hs + 0.7, w = w * 0.40, h = 2.6, arco = w * 0.2}
		for k in 10: # espessura e moldura do arco do sino
			var A := Malha._arco(sino, k / 10.0); var B := Malha._arco(sino, (k + 1) / 10.0); m.quad("reboco", Vector3(A.x, A.y, -0.4), Vector3(B.x, B.y, -0.4), Vector3(B.x, B.y, 0), Vector3(A.x, A.y, 0), c); m.barra(T, Vector3(A.x, A.y, 0.03), Vector3(B.x, B.y, 0.03), 0.16, cm)
		for s in [-1, 1]: var x := s * w * 0.2 as float; var yt := hs + 3.3 - w * 0.2; m.barra(T, Vector3(x, hs + 0.7, 0.03), Vector3(x, yt, 0.03), 0.16, cm); m.quad("reboco", Vector3(x, hs + 0.7, 0 if s < 0 else -0.4), Vector3(x, hs + 0.7, -0.4 if s < 0 else 0.0), Vector3(x, yt, -0.4 if s < 0 else 0.0), Vector3(x, yt, 0 if s < 0 else -0.4), c)
		m.quad(T, Vector3(-w * 0.2, hs + 0.7, 0.05), Vector3(w * 0.2, hs + 0.7, 0.05), Vector3(w * 0.2, hs + 0.7, -0.5), Vector3(-w * 0.2, hs + 0.7, -0.5), cm)
		for s in [-1, 1]: m.caixa(T, Vector3(s * (a - 0.2), 0, 0.02), Vector3(0.46, hb, 0.12), cm, "fde") # cunhais
		m.caixa("pedra", Vector3(0, 0, 0.0), Vector3(w + 0.16, 0.75, 0.2), Color.WHITE, "fdec")
		for y in [H, hb]: m.perfil(T, [Vector2(0, y - 0.5), Vector2(0.09, y - 0.44), Vector2(0.09, y - 0.32), Vector2(0.22, y - 0.18), Vector2(0.4, y - 0.05), Vector2(0.4, y + 0.06), Vector2(0, y + 0.1)], -a - 0.4, a + 0.4, cm)
		m.perfil(T, [Vector2(0, 5.1), Vector2(0.1, 5.16), Vector2(0.1, 5.3), Vector2(0, 5.36)], -a, a, cm)
	m.T = t0; var q := o + Vector3(0, hb, z - a); m.caixa(T, q, Vector3(w + 0.2, 0.12, w + 0.2), cm)
	m.torno("metal", q + Vector3(0, -2.2, 0), [Vector2(0.5, 0), Vector2(0.42, 0.1), Vector2(0.32, 0.45), Vector2(0.22, 0.72), Vector2(0.0, 0.8)], 16, Color("#b08a4a")); m.caixa("tabua", q + Vector3(0, -1.4, 0), Vector3(w - 0.6, 0.16, 0.16), Color("#8a6a50"))
	var capa: String = d.capa; var cc := Color(1, 1, 1, d.conserva) if capa != "cal" else Color(d.cor, d.conserva); var R := w * 0.46; var P := []
	match d.cupula:
		"bulbo": P = [[1.0, 0.0], [1.0, 0.12], [0.88, 0.2], [0.92, 0.45], [0.88, 0.75], [0.72, 1.05], [0.48, 1.3], [0.28, 1.5], [0.2, 1.7], [0.2, 1.95], [0.26, 2.0], [0.1, 2.12], [0.0, 2.3]]
		"meia": P = [[1.0, 0.0], [1.0, 0.14]]; for k in 9: P.append([0.95 * cos(PI / 2 * k / 9.0), 0.14 + 0.92 * sin(PI / 2 * k / 9.0)]); P.append_array([[0.16, 1.05], [0.16, 1.3], [0.05, 1.42], [0.0, 1.6]])
		_: P = [[1.0, 0.0], [1.0, 0.12], [0.9, 0.2], [0.55, 1.1], [0.28, 2.0], [0.1, 2.8], [0.12, 2.86], [0.0, 3.0]]
	var pts := []; var alto := 0.0
	for x in P: pts.append(Vector2(x[0] * R, 0.12 + x[1] * R)); alto = 0.12 + x[1] * R
	m.torno(capa, q, pts, 24, cc)
	for s in [-1, 1]: for s2 in [-1, 1]: pinaculo(m, q + Vector3(s * (a - 0.12), 0.1, s2 * (a - 0.12)), 1.25, T, cm)
	m.barra("ferro", q + Vector3(0, alto - 0.1, 0), q + Vector3(0, alto + 1.1, 0), 0.05, Color("#26292c")); m.barra("ferro", q + Vector3(-0.3, alto + 0.75, 0), q + Vector3(0.3, alto + 0.75, 0), 0.05, Color("#26292c")); m.torno("metal", q + Vector3(0, alto, 0), [Vector2(0, 0), Vector2(0.13, 0.13), Vector2(0, 0.26)], 10, Color("#c9a24a"))
