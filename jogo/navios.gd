class_name Navios
## Embarcações com casco de verdade. Proa para +x, linha d'água em y = 0.
const TAB := Color("#7a5638")
static func _liso(a: float, b: float, x: float) -> float: var t := clampf((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

## Casco feito de seções. d: L comprimento, B boca, fundo, meio, popa e proa (alturas da borda), chata (largura da popa), mat, cor, faixa, sob (cor abaixo da água)
static func casco(m: Malha, d: Dictionary) -> void:
	var L: float = d.L; var N := 26; var M := 8; var P := []; var mat: String = d.get("mat", "tabua"); var forma: float = d.get("cheio", 2.4)
	for i in N + 1:
		var t := -1.0 + 2.0 * i / N; var l := []; var larg: float
		if t < 0: larg = lerpf(1.0, d.chata, pow(-t, 2.2))
		else: larg = pow(maxf(0.0, 1.0 - pow(t, forma)), 0.72)
		var borda: float = _borda(d, t); var quilha: float = -d.fundo * (1.0 - 0.55 * _liso(0.72, 1.0, t) - 0.45 * _liso(-0.6, -1.0, t))
		for j in M + 1:
			var v := float(j) / M; var y := lerpf(quilha, borda, v); var w: float = d.B / 2 * larg * pow(clampf(v * 1.25, 0.0, 1.0), 0.42 + 0.5 * _liso(0.4, 1.0, absf(t))) * (1.0 - 0.10 * _liso(0.75, 1.0, v) * float(d.get("entra", 1.0))); var x := t * L / 2 + float(d.get("lanca", 1.6)) * v * v * _liso(0.55, 1.0, t) - float(d.get("cai", 0.8)) * v * _liso(-0.7, -1.0, t); l.append(Vector3(x, y, w))
		P.append(l)
	for i in N: for j in M:
		var a: Vector3 = P[i][j]; var b: Vector3 = P[i + 1][j]; var c: Vector3 = P[i + 1][j + 1]; var e: Vector3 = P[i][j + 1]; var ym := (a.y + e.y) / 2; var cor: Color = d.cor
		if ym < 0.15: cor = d.get("sob", d.cor.darkened(0.45))
		elif d.has("faixa") and j == M - 2: cor = d.faixa
		elif mat != "ferro" and mat != "lataria" and j % 2: cor = cor.darkened(0.12)
		var S := func(v: Vector3) -> Vector3: return Vector3(v.x, v.y, -v.z)
		m.quad(mat, a, b, c, e, cor); m.quad(mat, S.call(b), S.call(a), S.call(e), S.call(c), cor)
		if j == M - 1: # borda e lado de dentro
			var k := Vector3(0, 0, 0.16); m.quad(mat, e, c, c - k, e - k, cor.lightened(0.25)); m.quad(mat, S.call(c), S.call(e), S.call(e) + k, S.call(c) + k, cor.lightened(0.25)); var bx := Vector3(0, minf(float(d.get("amurada", 0.9)), 1.4), 0)
			m.quad(mat, c - k - bx, e - k - bx, e - k, c - k, cor.darkened(0.1)); m.quad(mat, S.call(e) + k - bx, S.call(c) + k - bx, S.call(c) + k, S.call(e) + k, cor.darkened(0.1))
			var cv: Color = d.get("conves", Color(1.7, 1.45, 1.15)); m.quad(d.get("mconves", "tabua"), e - k - bx, c - k - bx, S.call(c) + k - bx, S.call(e) + k - bx, cv)
	for j in M: var a: Vector3 = P[0][j]; var b: Vector3 = P[0][j + 1]; m.quad(mat, Vector3(a.x, a.y, -a.z), a, b, Vector3(b.x, b.y, -b.z), d.cor if a.y > 0.1 else d.get("sob", d.cor.darkened(0.45))) # painel de popa
static func _borda(d: Dictionary, t: float) -> float: # castelos em degraus nos veleiros, curva suave nos outros
	if d.get("degrau", false): return d.meio + (d.popa - d.meio) * (0.62 * _liso(-0.40, -0.44, t) + 0.38 * _liso(-0.70, -0.74, t)) + (d.proa - d.meio) * _liso(0.50, 0.55, t) + 0.5 * t * t
	return d.meio + (d.popa - d.meio) * pow(maxf(-t, 0), 2.4) + (d.proa - d.meio) * pow(maxf(t, 0), 2.4)

static func emblema(m: Malha, A: Vector3, B: Vector3, C: Vector3, D: Vector3, bojo: Vector3, nome: String) -> void: # brasão pintado no meio do pano, dos dois lados
	var larg := (A.distance_to(B) + C.distance_to(D)) / 2; var alt := A.distance_to(D); var q := minf(larg, alt) * 0.84; var du := q / larg / 2; var dv := q / alt / 2; var s := m._s("brasao_" + nome)
	var P := func(u: float, v: float) -> Vector3: return A.lerp(B, u).lerp(D.lerp(C, u), v) + bojo * (sin(PI * u) * 0.75 + 0.25) * sin(PI * (0.10 + v * 0.86))
	for lado in [1.0, -1.0]:
		var k := s.v.size(); var nn: Vector3 = bojo.normalized() * lado
		for j in 7: for i in 7:
			var u := 0.5 + (i / 6.0 - 0.5) * 2.0 * du; var v := 0.5 + (j / 6.0 - 0.5) * 2.0 * dv; var p: Vector3 = P.call(u, v) + nn * 0.07; s.v.append(m.T * p); s.n.append((m.T.basis * nn).normalized()); s.c.append(Color.WHITE); s.t.append_array([0.0, 0.0, 1.0, 1.0]); s.uv.append(Vector2(i / 6.0 if lado > 0 else 1.0 - i / 6.0, 1.0 - j / 6.0))
		for j in 6: for i in 6: var a := k + j * 7 + i; s.i.append_array([a, a + 1, a + 8, a, a + 8, a + 7])
static func vela(m: Malha, A: Vector3, B: Vector3, C: Vector3, D: Vector3, bojo: Vector3, cor := Color("#efe6d0"), nu := 7, nv := 5) -> void: # pano cheio de vento entre quatro cantos (baixo A B, alto C D)
	var P := func(u: float, v: float) -> Vector3: return A.lerp(B, u).lerp(D.lerp(C, u), v) + bojo * (sin(PI * u) * 0.75 + 0.25) * sin(PI * (0.10 + v * 0.86))
	for i in nu: for j in nv:
		var a: Vector3 = P.call(float(i) / nu, float(j) / nv); var b: Vector3 = P.call(float(i + 1) / nu, float(j) / nv); var c: Vector3 = P.call(float(i + 1) / nu, float(j + 1) / nv); var e: Vector3 = P.call(float(i) / nu, float(j + 1) / nv); var k := cor.darkened(0.05 * (i % 2) + 0.04 * float(nv - j) / nv)
		m.quad("vela", a, b, c, e, k); m.quad("vela", b, a, e, c, k.darkened(0.06))
static func mastro(m: Malha, x: float, y: float, h: float, r := 0.2) -> void: m.torno("tabua", Vector3(x, y, 0), [Vector2(r, 0), Vector2(r * 0.85, h * 0.6), Vector2(r * 0.4, h), Vector2(0, h)], 8, Color(1.7, 1.4, 1.05))
static func cabos(m: Malha, x: float, y0: float, z: float, topo: float, n := 5) -> void: # enxárcias com degraus
	for s in [-1, 1]:
		var pe := []
		for k in n: var a := Vector3(x - 0.9 + 1.9 * k / (n - 1) - 0.6, y0, s * z); pe.append(a); m.barra("tabua", a, Vector3(x, topo, s * 0.12), 0.045, Color("#4a3a2a"))
		for q in range(1, 7): var t := q / 8.0; m.barra("tabua", pe[0].lerp(Vector3(x, topo, s * 0.12), t), pe[n - 1].lerp(Vector3(x, topo, s * 0.12), t), 0.03, Color("#4a3a2a"))
static func bandeira(m: Malha, p: Vector3, c: Color) -> void: vela(m, p, p + Vector3(-1.9, -0.1, 0.25), p + Vector3(-1.9, 0.9, 0.25), p + Vector3(0, 1.0, 0), Vector3(0, 0, 0.22), c, 5, 1)

static func veleiro(m: Malha, d: Dictionary) -> void:
	casco(m, d); var L: float = d.L; var e: float = L / 25.0; var pano: Color = d.get("pano", Color("#cfc3a6") if BR == "corsario" else Color("#efe6d0")); var redondas: Array = d.redondas
	for q in redondas: # mastro com velas quadradas: [x, altura, largura, quantas]
		var x: float = q[0] * L; var h: float = q[1] * e; var w: float = q[2] * e; var y0: float = _borda(d, q[0] * 2) - 0.8; mastro(m, x, y0, h, 0.24 * e); var n: int = q[3]; var y := y0 + h * 0.2; var alt := h * 0.74 / n
		for k in n:
			var a := w * (1.0 - 0.2 * k); var b := w * (1.0 - 0.2 * (k + 1)); var ho := alt * (0.95 if k == 0 else 0.86); var x1 := x + 0.32 * e; m.barra("tabua", Vector3(x1, y + ho, -b / 2 - 0.5), Vector3(x1, y + ho, b / 2 + 0.5), 0.2 * e, Color(1.5, 1.2, 0.9)); vela(m, Vector3(x1 + 0.3 * e, y, a / 2), Vector3(x1 + 0.3 * e, y, -a / 2), Vector3(x1, y + ho, -b / 2), Vector3(x1, y + ho, b / 2), Vector3(1.5 * e, 0, 0), pano); if BR != "" and k < 2: emblema(m, Vector3(x1 + 0.3 * e, y, a / 2), Vector3(x1 + 0.3 * e, y, -a / 2), Vector3(x1, y + ho, -b / 2), Vector3(x1, y + ho, b / 2), Vector3(1.5 * e, 0, 0), BR)
			y += alt
		cabos(m, x, _borda(d, q[0] * 2) - 0.2, d.B * 0.47, y0 + h * 0.62); if q == redondas[0]: m.torno("tabua", Vector3(x, y0 + h * 0.60, 0), [Vector2(0.5, 0), Vector2(0.8, 0.8), Vector2(0.75, 0.8), Vector2(0.45, 0.05)], 10, Color("#8a6844"))
		bandeira(m, Vector3(x, y0 + h - 0.9, 0), {"reino": Color("#f3ecd9"), "corsario": Color("#17140f"), "norte": Color("#d9691f"), "sul": Color("#c8301c"), "ilhas": Color("#1f4590"), "planicie": Color("#24407c"), "oriente": Color("#c9921f")}.get(BR, d.get("flamula", Color("#a63a2a"))))
	for q in d.get("latinas", []): # vela triangular: [x, altura, tamanho]
		var x: float = q[0] * L; var h: float = q[1] * e; var s: float = q[2] * e; var y0: float = _borda(d, q[0] * 2) - 0.8; mastro(m, x, y0, h, 0.18 * e); var A := Vector3(x + s * 0.45, y0 + h * 0.18, 0.25); var C := Vector3(x - s * 0.5, y0 + h * 1.12, 0.25); m.barra("tabua", A, C, 0.16 * e, Color(1.5, 1.2, 0.9)); vela(m, A, Vector3(x - s * 0.62, y0 + h * 0.2, 0.25), C + Vector3(-0.05, -0.05, 0), C, Vector3(0, 0, 0.9 * e), pano); cabos(m, x, _borda(d, q[0] * 2) - 0.2, d.B * 0.38, y0 + h * 0.7, 4)
	var pr := Vector3(L * 0.5 + 0.9, _borda(d, 1.0) - 0.4, 0); var gu := pr + Vector3(L * 0.17, L * 0.075, 0); m.barra("tabua", pr - Vector3(2.2, 1.0, 0), gu, 0.26 * e, Color(1.5, 1.2, 0.9)); var q0: Array = redondas[redondas.size() - 1]; m.barra("tabua", gu, Vector3(q0[0] * L, q0[1] * e * 0.85, 0), 0.05, Color("#4a3a2a")); m.barra("tabua", gu, Vector3(q0[0] * L, q0[1] * e * 0.55, 0), 0.05, Color("#4a3a2a"))
	if d.get("proa_vela", true): vela(m, gu - Vector3(0.6, 0, 0), Vector3(q0[0] * L + 1.4 * e, gu.y + 0.3, 0.1), Vector3(q0[0] * L + 0.9 * e, q0[1] * e * 0.66, 0), Vector3(q0[0] * L + 1.0 * e, q0[1] * e * 0.66, 0), Vector3(0, 0, 0.8 * e), pano, 5, 5)
	# castelo de popa: janelas, corrimão e leme; escotilha e botes no convés
	var xp: float = -L / 2 - float(d.get("cai", 0.8)) * 0.8; var hp: float = _borda(d, -1.0)
	if d.get("degrau", false):
		for k in 3: m.caixa("vidro_antigo", Vector3(xp - 0.06, hp - 2.3, (k - 1) * d.B * d.chata * 0.26), Vector3(0.1, 0.9, 0.6), Color(0.4, 0, 0.3), "e"); m.caixa("tabua_pintada", Vector3(xp - 0.03, hp - 2.42, (k - 1) * d.B * d.chata * 0.26), Vector3(0.1, 1.14, 0.84), Color("#caa24a"), "e")
		for s in [-1, 1]: for k in 9: var t := -0.98 + 0.55 * k / 8.0; var y := _borda(d, t); var w: float = d.B / 2 * lerpf(1.0, d.chata, pow(-t, 2.2)) * 0.88; m.barra("tabua", Vector3(t * L / 2 - 0.5, y - 0.05, s * w), Vector3(t * L / 2 - 0.5, y + 0.75, s * w), 0.09, Color("#caa24a"))
		for s in [-1, 1]: for k in 5: var t := -0.32 + 0.2 * k; m.caixa("tabua", Vector3(t * L / 2, 1.0 * e, s * d.B * 0.475), Vector3(0.75, 0.62, 0.12), Color("#3a281c")); m.torno("ferro", Vector3(t * L / 2, 1.3 * e, s * d.B * 0.5), [Vector2(0.14, -0.1), Vector2(0.14, 0.1), Vector2(0, 0.1)], 7, Color("#1c1a18"))
	m.caixa("tabua", Vector3(0, _borda(d, 0) - 0.85, 0), Vector3(2.4 * e, 0.45, 1.8 * e), Color("#6a4a30"), "fdetc"); m.barra("tabua", Vector3(xp - 0.2, -d.fundo * 0.6, 0), Vector3(xp - 0.1, hp * 0.6, 0), 0.7 * e, TAB.darkened(0.3), 0.14)

static var BR := "" # emblema das velas do navio que está sendo feito
static func faz(t: String, brasao := "") -> Malha:
	BR = brasao
	var m := Malha.new()
	match t:
		"nau": veleiro(m, {L = 27.0, B = 8.4, fundo = 2.2, meio = 2.3, popa = 6.6, proa = 4.6, chata = 0.62, degrau = true, amurada = 1.0, cheio = 2.6, lanca = 2.4, cai = 1.2, cor = Color(1.55, 1.25, 0.95), faixa = Color(2.2, 1.7, 0.9), sob = Color(0.75, 0.62, 0.5), redondas = [[-0.02, 19.0, 10.5, 2], [0.29, 15.5, 8.4, 2]], latinas = [[-0.33, 12.0, 9.5]]})
		"caravela": veleiro(m, {L = 20.0, B = 6.2, fundo = 1.7, meio = 1.7, popa = 4.2, proa = 2.6, chata = 0.6, degrau = true, amurada = 0.8, cheio = 2.6, lanca = 1.9, cai = 0.9, cor = Color(1.75, 1.35, 0.95), faixa = Color(0.8, 0.62, 0.45), sob = Color(0.75, 0.62, 0.5), redondas = [[0.26, 15.0, 8.6, 2]], latinas = [[-0.04, 16.0, 13.0], [-0.33, 12.0, 9.0]], flamula = Color("#c8a23a")})
		"escuna": veleiro(m, {L = 24.0, B = 5.8, fundo = 1.8, meio = 1.6, popa = 2.3, proa = 2.7, chata = 0.6, amurada = 0.7, cheio = 2.0, lanca = 2.6, cai = 1.4, mat = "tabua_pintada", cor = Color("#3a3a3a"), faixa = Color("#e6dcc4"), sob = Color("#7a3a28"), redondas = [[0.2, 17.0, 6.4, 3], [-0.14, 17.5, 6.8, 3]], latinas = []})
		"encouracado": _encouracado(m)
		"saveiro": # barco de carga de rio e de baía
			var d := {L = 10.5, B = 3.2, fundo = 0.8, meio = 0.75, popa = 1.15, proa = 1.7, chata = 0.7, amurada = 0.45, cheio = 2.2, lanca = 1.0, cai = 0.4, mat = "tabua_pintada", cor = Color("#4f9ab8"), faixa = Color("#e8d9a8"), sob = Color("#8a3a2a")}; casco(m, d); mastro(m, 0.9, 0.2, 9.4, 0.12); var A := Vector3(1.0, 1.7, 0.05); var C := Vector3(-3.4, 9.9, 0.05); m.barra("tabua", Vector3(1.05, 6.4, 0.08), C, 0.1, Color(1.5, 1.2, 0.9)); m.barra("tabua", A, Vector3(-4.6, 2.0, 0.05), 0.1, Color(1.5, 1.2, 0.9)); vela(m, A, Vector3(-4.6, 2.0, 0.05), C, Vector3(1.0, 6.4, 0.08), Vector3(0, 0, 0.7), Color("#e9dcc0")); for k in 3: m.torno("tabua", Vector3(-1.4 - k * 0.9, 0.35, 0.3 * (k % 2)), [Vector2(0.3, 0), Vector2(0.36, 0.35), Vector2(0.3, 0.7), Vector2(0, 0.7)], 10, Color("#9a7448"))
		"canoa": Ruas.canoa(m, Vector3(0, 0.30, 0), 0.0, 6.4, Color("#6b4a30")); Veiculos.sentado(m, Vector3(-1.4, 0.66, 0), Color("#d8c9a4")); m.barra("tabua", Vector3(-1.0, 1.35, 0.1), Vector3(-1.2, -0.15, 0.95), 0.05, Color("#c49a68"))
		"pesqueiro":
			casco(m, {L = 11.5, B = 3.7, fundo = 1.0, meio = 0.95, popa = 1.15, proa = 2.3, chata = 0.78, amurada = 0.55, cheio = 2.2, lanca = 1.3, cai = 0.2, mat = "tabua_pintada", cor = Color("#e9e6dc"), faixa = Color("#2a6a8a"), sob = Color("#a03a28"), conves = Color("#9ab0b0")}); m.caixa("tabua_pintada", Vector3(-1.5, 0.5, 0), Vector3(3.0, 2.0, 2.2), Color("#f2efe6"), "fdet"); m.caixa("tabua_pintada", Vector3(-1.45, 2.5, 0), Vector3(3.5, 0.14, 2.6), Color("#2a6a8a")); m.caixa("vidro_antigo", Vector3(-1.5, 1.45, 0), Vector3(3.04, 0.7, 1.8), Color(0.4, 0, 0.3), "de"); m.caixa("vidro_antigo", Vector3(-1.5, 1.45, 0), Vector3(2.2, 0.7, 2.24), Color(0.4, 0, 0.3), "ft"); mastro(m, 1.2, 0.5, 4.6, 0.07); m.barra("tabua", Vector3(1.2, 1.6, 0), Vector3(4.4, 4.2, 0), 0.07, Color(1.5, 1.2, 0.9)); for s in [-1, 1]: for k in 3: m.torno("borracha", Vector3(-3.0 + k * 2.4, 0.5, s * 1.86), [Vector2(0.3, -0.08), Vector2(0.34, 0), Vector2(0.3, 0.08), Vector2(0.14, 0.08)], 10, Color("#1c1c1c"))
		"vapor":
			casco(m, {L = 44.0, B = 9.0, fundo = 2.6, meio = 2.8, popa = 3.6, proa = 4.8, chata = 0.45, amurada = 0.9, cheio = 2.6, lanca = 0.8, cai = 1.2, mat = "ferro", cor = Color("#23262a"), faixa = Color("#e9e2d0"), sob = Color("#8a3226")}); _casa(m, -3.0, 2.0, 17.0, 6.2, 2.6); _casa(m, -1.5, 4.6, 11.0, 5.2, 2.4); m.caixa("tabua", Vector3(4.6, 7.0, 0), Vector3(3.0, 2.0, 6.6), Color("#a87a4c"), "fdetc"); m.caixa("vidro_antigo", Vector3(4.62, 7.9, 0), Vector3(3.04, 0.8, 5.8), Color(0.4, 0, 0.3), "de")
			m.torno("ferro", Vector3(-3.5, 6.9, 0), [Vector2(1.05, 0), Vector2(1.0, 6.2), Vector2(1.12, 6.2), Vector2(1.1, 6.6), Vector2(0.8, 6.6)], 16, Color("#1e1c1a")); m.torno("ferro", Vector3(-3.5, 10.4, 0), [Vector2(1.06, 0), Vector2(1.05, 1.1)], 16, Color("#b8452e"))
			for x in [-15.0, 13.5]: mastro(m, x, 2.2, 13.0, 0.2); for z in [-3.6, 3.6]: for k in 3: m.barra("ferro", Vector3(x - 0.8 + k * 0.8, 2.9, z), Vector3(x, 12.8, 0), 0.05, Color("#2a2a2a"))
			for s in [-1, 1]: for k in 2: var t0 := m.T; Ruas.canoa(m, Vector3(-6.6 + k * 6.4, 7.5, s * 3.3), 0.0, 4.6, Color("#e8e2d2")); m.T = t0
		"cargueiro":
			casco(m, {L = 66.0, B = 12.0, fundo = 3.2, meio = 4.2, popa = 4.6, proa = 6.6, chata = 0.86, amurada = 0.7, cheio = 4.6, lanca = 1.6, cai = 0.3, mat = "ferro", cor = Color("#2a5470"), faixa = Color("#e6e6e2"), sob = Color("#8a3226"), conves = Color("#7a4a3c"), mconves = "ferro"})
			for k in 3: _casa(m, -24.0, 3.8 + k * 2.7, 8.0 - k * 0.7, 10.0 - k * 0.6, 2.7)
			_casa(m, -23.5, 11.9, 5.4, 11.6, 2.3); m.torno("ferro", Vector3(-29.4, 4.0, 0), [Vector2(1.3, 0), Vector2(1.2, 11.0), Vector2(0.9, 11.0)], 14, Color("#d9803a")); var r := RandomNumberGenerator.new(); r.seed = 4; var C := ["#a83a2c", "#2f6f9a", "#d8a23a", "#4a7a4a", "#8a8f92", "#c8602c", "#e2e0d8"]
			for i in 7: for j in 4: for h in r.randi_range(1, 3): m.caixa("zinco", Vector3(-15.5 + i * 6.35, 3.6 + h * 2.5, (j - 1.5) * 2.55), Vector3(6.05, 2.44, 2.42), Color(C[r.randi() % C.size()]) * 1.3, "fdetc")
		"lancha":
			casco(m, {L = 8.5, B = 2.7, fundo = 0.6, meio = 0.85, popa = 0.85, proa = 1.35, chata = 0.88, amurada = 0.35, cheio = 2.4, lanca = 0.9, cai = 0.0, mat = "lataria", cor = Color("#f0f0ec"), faixa = Color("#1f3f5c"), sob = Color("#1f3f5c"), conves = Color("#d8cdb8")}); m.caixa("lataria", Vector3(0.6, 0.5, 0), Vector3(2.4, 0.8, 1.9), Color("#f4f4f0"), "fdetc"); m.quad("vidro_carro", Vector3(1.9, 1.3, 0.95), Vector3(1.9, 1.3, -0.95), Vector3(1.1, 1.95, -0.85), Vector3(1.1, 1.95, 0.85)); m.quad("vidro_carro", Vector3(1.9, 1.3, -0.95), Vector3(1.9, 1.3, 0.95), Vector3(1.1, 1.95, 0.85), Vector3(1.1, 1.95, -0.85)); Veiculos.sentado(m, Vector3(-0.4, 1.0, 0.3), Color("#3a6a8a"), false)
	return m
# Peças de cada costado: [x da popa, x da proa, quantas, altura, meia boca]
const CANHAO := {"nau": [-7.6, 7.2, 6, 1.25, 4.0], "caravela": [-5.4, 4.2, 4, 0.95, 2.95], "escuna": [-6.8, 6.0, 5, 0.85, 2.75], "vapor": [-12.0, 11.0, 4, 1.7, 4.2]}
static func canhoes(m: Malha, t: String) -> void: # portinholas e canos para fora do casco
	if not CANHAO.has(t): return
	var c: Array = CANHAO[t]; var f := Color("#24282a").srgb_to_linear()
	for i in c[2]: for s in [-1, 1]:
		var x: float = lerpf(c[0], c[1], i / float(c[2] - 1)); var z: float = s * (c[4] - 0.10 - 0.25 * pow(absf(x) / 13.0, 2.0)); m.caixa("cal", Vector3(x, c[3] - 0.38, z), Vector3(0.9, 0.76, 0.34), Color(0.04, 0.035, 0.03)); m.caixa("tabua", Vector3(x, c[3] + 0.44, z + s * 0.3), Vector3(0.95, 0.07, 0.7), Color("#8a3226"))
		m.tubo("ferro", [Vector3(x, c[3], z), Vector3(x, c[3] + 0.04, z + s * 0.9), Vector3(x, c[3] + 0.05, z + s * 1.0)], [0.17, 0.12, 0.16], 7, [f, f, f])
const TORRES := [13.0, -14.0]
static func torre() -> Malha: # torre de canhões, que gira no convés; canos para +x
	var m := Malha.new(); var A := Color("#8b9296"); var f := Color("#4a5054").srgb_to_linear(); m.torno("metal", Vector3.ZERO, [Vector2(2.9, 0), Vector2(2.9, 1.3), Vector2(2.6, 1.3), Vector2(2.5, 3.2), Vector2(0, 3.5)], 16, A)
	for z in [-0.6, 0.6]: m.tubo("ferro", [Vector3(2.0, 2.5, z), Vector3(5.0, 2.7, z), Vector3(7.6, 2.9, z)], [0.26, 0.2, 0.15], 8, [f, f, f])
	return m
static func _encouracado(m: Malha) -> void: # navio de guerra a vapor: casco cinza, duas torres de canhões, ponte e chaminés
	var A := Color("#8b9296"); casco(m, {L = 52.0, B = 9.6, fundo = 2.8, meio = 2.9, popa = 3.1, proa = 4.6, chata = 0.5, amurada = 0.5, cheio = 2.2, lanca = -1.6, cai = 0.4, mat = "ferro", cor = A, faixa = Color("#a9b0b3"), sob = Color("#7a2e24"), conves = Color("#8a7a62")})
	m.caixa("metal", Vector3(0.5, 2.4, 0), Vector3(17.0, 2.5, 6.0), A); m.caixa("metal", Vector3(5.4, 4.9, 0), Vector3(4.6, 2.6, 4.8), A.lightened(0.08)); m.caixa("vidro_antigo", Vector3(7.72, 6.2, 0), Vector3(0.05, 0.6, 4.2), Color(0.2, 0.3, 0.35)); m.caixa("metal", Vector3(5.4, 7.5, 0), Vector3(5.2, 0.2, 7.4), A)
	for x in [-1.0, -5.0]: m.torno("ferro", Vector3(x, 4.9, 0), [Vector2(1.05, 0), Vector2(0.95, 5.8), Vector2(1.05, 5.8), Vector2(0.75, 5.8)], 14, A.darkened(0.15)); m.torno("ferro", Vector3(x, 9.7, 0), [Vector2(1.0, 0), Vector2(1.0, 1.0)], 14, Color("#1e1f21"))
	for x in [4.6, -9.6]: m.barra("ferro", Vector3(x, 4.0, 0), Vector3(x, 17.0, 0), 0.24, A.darkened(0.2)); m.caixa("metal", Vector3(x, 11.6, 0), Vector3(1.7, 0.9, 1.7), A)
	var f := Color("#4a5054").srgb_to_linear()
	for s in [-1, 1]: for x in [-6.0, 0.0, 6.0]: m.caixa("metal", Vector3(x, 2.9, s * 3.5), Vector3(1.9, 1.5, 1.1), A.lightened(0.1)); m.tubo("ferro", [Vector3(x, 3.6, s * 4.0), Vector3(x, 3.7, s * 6.3)], [0.13, 0.09], 7, [f, f])
	bandeira(m, Vector3(-9.6, 15.6, 0), Color("#8a2f24"))
static func _casa(m: Malha, x: float, y: float, l: float, w: float, h: float) -> void: # convés com janelas
	m.caixa("cal", Vector3(x, y, 0), Vector3(l, h, w), Color("#f0ece2"), "fdet"); m.caixa("tabua", Vector3(x, y + h, 0), Vector3(l + 1.2, 0.14, w + 1.0), Color("#c9a67c")); var n := int(l / 1.7)
	for s in [-1, 1]: for k in n: m.caixa("vidro_antigo", Vector3(x - l / 2 + (k + 0.5) * l / n, y + h * 0.45, s * (w / 2 + 0.01)), Vector3(0.8, h * 0.32, 0.03), Color(0.4, 0, 0.3), "ft")
	for s in [-1, 1]: for k in n + 1: m.barra("cal", Vector3(x - l / 2 + k * l / n, y + h, s * (w / 2 + 0.4)), Vector3(x - l / 2 + k * l / n, y + h + 0.95, s * (w / 2 + 0.4)), 0.06, Color("#f0ece2"))
	for s in [-1, 1]: m.barra("cal", Vector3(x - l / 2, y + h + 0.95, s * (w / 2 + 0.4)), Vector3(x + l / 2, y + h + 0.95, s * (w / 2 + 0.4)), 0.07, Color("#f0ece2"))
