class_name Comum
## Receita genérica: casas populares, rurais, de bairro, modernas, lojas, galpões, prédios públicos e fortes.
## Corpo retangular com aberturas, cobertura variável e peças próprias de cada família.
const TINTAS := ["#f1e8d4", "#e6c58e", "#c9d8dc", "#e7c3a0", "#a9c0cc", "#d9a58a", "#c3cda6", "#e9dcb4", "#d8a49a", "#f4efe2", "#b8c4b0"]
const FORTES := ["#c96f4a", "#4f9a94", "#d9a83f", "#7f77a8", "#6f9a68", "#b8574a", "#5b86a8"]

static func constroi(m: Malha, d: Dictionary) -> void:
	var w: float = d.w; var p: float = d.d; var H: float = d.pav * d.hp; var lg: bool = d.get("longe", false); var r := RandomNumberGenerator.new(); r.seed = d.semente; var c := Color(d.cor, d.conserva); var t0 := m.T
	var e := {esq = d.esq, mold = d.mold, base = "cal", folhas = false, conserva = d.conserva, longe = lg}
	for l in 4:
		var L: float = w if l % 2 == 0 else p; m.T = t0 * Transform3D(Basis(Vector3.UP, l * PI / 2), [Vector3(0, 0, 0), Vector3(w / 2, 0, -p / 2), Vector3(0, 0, -p), Vector3(-w / 2, 0, -p / 2)][l]); var v := []
		var n := maxi(1, roundi((L - 0.6) / d.passo)); var ps := (L - 0.6) / n; var porta: int = r.randi() % n if d.porta < 0 else mini(d.porta, n - 1)
		if not (l % 2 and d.colada):
			for a in int(d.pav): for i in n:
				var x := -L / 2 + 0.3 + ps * (i + 0.5); var y: float = a * d.hp
				if a == 0 and l == 0 and (d.loja or i == porta): v.append({x = x, y = y + 0.08, w = minf(ps * 0.82, 3.2) if d.loja and i != porta else d.lporta, h = minf(d.hp - 0.5, 2.6 if d.loja or d.lporta > 1.6 else 2.25), arco = d.arco * 0.8, tipo = "porta", p = 0, vit = d.loja and i != porta})
				elif r.randf() < d.jan * (1.0 if l == 0 else 0.6): v.append({x = x, y = y + d.hp * 0.32, w = d.ljan, h = minf(d.hp * 0.46, 1.7), arco = d.arco, tipo = "janela", p = a})
		m.parede(d.par, -L / 2, 0, L / 2, H, v, c); if not lg: m.quina(d.par, -L / 2, 0, H, c)
		for q in v:
			if d.antiga and not q.get("vit", false): Casario.vao(m, q, e, r)
			else: moderna(m, q, d, c, r)
		if d.base != "": m.caixa(d.base, Vector3(0, 0, 0), Vector3(L, 0.5, 0.1), Color.WHITE, "fc") if v.filter(func(q): return q.tipo == "porta").is_empty() else null
		if l == 0: frente(m, d, L, H, c, r, lg, v)
	m.T = t0; cobertura(m, d, w, p, H, c, lg, r); extras(m, d, w, p, H, c, lg, r); m.T = t0

static func moderna(m: Malha, q: Dictionary, d: Dictionary, c: Color, r: RandomNumberGenerator) -> void:
	var x0: float = q.x - q.w / 2; var x1: float = q.x + q.w / 2; var y0: float = q.y; var y1: float = q.y + q.h; var f := -0.16; var cx := Color("#26292c") if d.escuro else Color("#e4e4df")
	m.quad("parede", Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, y0, f), Vector3(x0, y0, f), c); m.quad("parede", Vector3(x0, y1, f), Vector3(x1, y1, f), Vector3(x1, y1, 0), Vector3(x0, y1, 0), c); m.quad("parede", Vector3(x0, y0, 0), Vector3(x0, y0, f), Vector3(x0, y1, f), Vector3(x0, y1, 0), c); m.quad("parede", Vector3(x1, y0, f), Vector3(x1, y0, 0), Vector3(x1, y1, 0), Vector3(x1, y1, f), c)
	if q.tipo == "porta" and not q.get("vit", false):
		if q.w > 1.6: m.pano("metal", x0, y0, x1, y1, f, Color("#9aa0a4")); for k in 7: m.caixa("aluminio", Vector3(q.x, y0 + q.h * k / 7.0, f + 0.02), Vector3(q.w, 0.04, 0.04), Color("#7d8387"), "fc")
		else: m.pano("pintada", x0, y0, x1, y1, f + 0.03, d.esq)
	else: Predio.esquadria(m, x0, y0, x1, y1, f, 1 if d.get("longe", false) else maxi(1, roundi(q.w / 0.9)), cx, "vidro_loja" if q.get("vit", false) else "vidro", Color(r.randf(), 0.55, 0.5))

static func frente(m: Malha, d: Dictionary, L: float, H: float, c: Color, r: RandomNumberGenerator, lg: bool, _v: Array) -> void:
	if d.alpendre > 0.0: # varanda coberta
		var a: float = d.alpendre; var hv := minf(d.hp - 0.25, 2.7); var n := maxi(2, roundi(L / 2.6)); m.caixa("tabua" if d.par.begins_with("tabua") else "cantaria", Vector3(0, 0.0, a / 2), Vector3(L, 0.12, a), Color(0.9, 0.85, 0.8), "fdec")
		for i in n + 1: m.caixa("tabua" if d.antiga else "cal", Vector3(lerpf(-L / 2 + 0.12, L / 2 - 0.12, float(i) / n), 0.1, a - 0.15), Vector3(0.16, hv, 0.16), Color("#e8e0d0") if not d.antiga else Color(0.85, 0.78, 0.7), "fdet")
		telha(m, d, Vector3(-L / 2 - 0.2, hv, a + 0.25), Vector3.RIGHT, Vector3(0, 0.75, -a - 0.25), L + 0.4, lg)
	if d.loja:
		if d.toldo: Predio.toldo(m, 0, L * 0.8, minf(d.hp - 0.35, 3.0), Color(FORTES[r.randi() % FORTES.size()]))
		m.caixa("pintada", Vector3(0, d.hp - 0.42, 0.08), Vector3(L * 0.62, 0.5, 0.12), Color(d.esq)); m.caixa("cal", Vector3(0, d.hp - 0.27, 0.13), Vector3(L * 0.42, 0.18, 0.06), Color("#f4ecd8"))
	if d.colunas: # pórtico com frontão
		var cw := minf(L * 0.56, 11.0); var n := 4 if cw < 8 else 6; var hc := H - 0.7
		for i in n: m.torno("cantaria", Vector3(-cw / 2 + cw * i / (n - 1), 0.45, 1.7), [Vector2(0.46, 0), Vector2(0.46, 0.18), Vector2(0.34, 0.3), Vector2(0.29, hc - 0.75), Vector2(0.42, hc - 0.55), Vector2(0.42, hc - 0.45)], 8 if lg else 14, Color("#e8dfd0"))
		m.caixa("cantaria", Vector3(0, H - 0.7, 0.95), Vector3(cw + 1.3, 0.85, 2.2), Color("#e8dfd0")); var yf := H + 0.15; var hf := cw * 0.16
		m.tri("cantaria", Vector3(-cw / 2 - 0.7, yf, 2.0), Vector3(cw / 2 + 0.7, yf, 2.0), Vector3(0, yf + hf, 2.0), Vector3.BACK, Color("#e8dfd0")); for s in [-1, 1]: m.quad("cantaria", Vector3(s * (cw / 2 + 0.8), yf, 2.1 if s > 0 else -0.1), Vector3(s * (cw / 2 + 0.8), yf, -0.1 if s > 0 else 2.1), Vector3(0, yf + hf + 0.1, -0.1 if s > 0 else 2.1), Vector3(0, yf + hf + 0.1, 2.1 if s > 0 else -0.1), Color("#d8cfc0"))
		for k in 3: m.caixa("cantaria", Vector3(0, 0, 1.6), Vector3(cw + 1.6, 0.15 * (3 - k), 2.0 + k * 0.7), Color("#d8cfc0"), "fdec")
	if d.cimalha:
		for a in range(1, int(d.pav) + 1): var y: float = a * d.hp; m.perfil("cal", [Vector2(0, y - 0.22), Vector2(0.1, y - 0.16), Vector2(0.18, y - 0.03), Vector2(0.18, y + 0.04), Vector2(0, y + 0.07)], -L / 2, L / 2, Color(d.mold, 0.9))

static func telha(m: Malha, d: Dictionary, o: Vector3, x: Vector3, s: Vector3, larg: float, lg: bool) -> void:
	if d.cob == "telha" and not lg and larg * s.length() < 90.0: Casario.agua(m, o, x, s, larg, d.semente, d.conserva)
	elif d.cob == "telha": Casario.agua_longe(m, o, x, s, larg, d.conserva, d.has("sombra"))
	else:
		var esp := 0.28 if d.cob == "palha" else 0.05; var n := x.cross(s).normalized() * esp; var c: Color = d.corcob; m.quad(d.cob, o + n, o + x * larg + n, o + x * larg + s + n, o + s + n, c); m.quad(d.cob, o, o + x * larg, o + x * larg + n, o + n, c.darkened(0.25)); m.quad(d.cob, o + x * larg, o, o + s, o + x * larg + s, c.darkened(0.45))
		for q in [[o, -1], [o + x * larg, 1]]: if q[1] < 0: m.quad(d.cob, q[0] + s, q[0], q[0] + n, q[0] + s + n, c.darkened(0.3))
		else: m.quad(d.cob, q[0], q[0] + s, q[0] + s + n, q[0] + n, c.darkened(0.3))

static func cobertura(m: Malha, d: Dictionary, w: float, p: float, H: float, c: Color, lg: bool, r: RandomNumberGenerator) -> void:
	var b := 0.55; var inc: float = d.inc; var g := Color(c.lightened(0.05), c.a)
	match d.teto:
		"laje":
			m.quad("grama" if d.cob == "grama" else "concreto", Vector3(-w / 2, H + 0.12, 0), Vector3(w / 2, H + 0.12, 0), Vector3(w / 2, H + 0.12, -p), Vector3(-w / 2, H + 0.12, -p), Color(0.85, 0.84, 0.82, 0.7)); var hp: float = d.get("plat", 0.7)
			for q in [[Vector3(0, H, -0.08), Vector3(w + 0.1, hp, 0.18)], [Vector3(0, H, -p + 0.08), Vector3(w + 0.1, hp, 0.18)], [Vector3(-w / 2 + 0.05, H, -p / 2), Vector3(0.18, hp, p)], [Vector3(w / 2 - 0.05, H, -p / 2), Vector3(0.18, hp, p)]]: m.caixa(d.par, q[0], q[1], c, "fdetc")
			if d.caixa: m.torno("metal" if r.randf() < 0.5 else "cal", Vector3(w * 0.2, H + 0.1, -p * 0.65), [Vector2(0.62, 0), Vector2(0.7, 1.1), Vector2(0.72, 1.12), Vector2(0.1, 1.35), Vector2(0, 1.36)], 8 if lg else 14, Color("#5f93b8"))
		"meia":
			telha(m, d, Vector3(-w / 2 - 0.2, H - b * inc * 0.5 + 0.02, 0.4), Vector3.RIGHT, Vector3(0, (p + 0.7) * inc * 0.5, -p - 0.7), w + 0.4, lg); var hf := p * inc * 0.5
			for s in [-1, 1]: m.tri(d.par, Vector3(s * w / 2, H, 0), Vector3(s * w / 2, H, -p), Vector3(s * w / 2, H + hf, -p), Vector3(s, 0, 0), g)
			m.quad(d.par, Vector3(w / 2, H, -p), Vector3(-w / 2, H, -p), Vector3(-w / 2, H + hf, -p), Vector3(w / 2, H + hf, -p), g)
		"quatro":
			var hc := minf(w, p) / 2 * inc; var k := minf(w, p) / 2; var A := Vector3(-w / 2 + k, H + hc, -p / 2) if w >= p else Vector3(0, H + hc, -k); var B := Vector3(w / 2 - k, H + hc, -p / 2) if w >= p else Vector3(0, H + hc, -p + k); var y := H - b * inc; var P := [Vector3(-w / 2 - b, y, b), Vector3(w / 2 + b, y, b), Vector3(w / 2 + b, y, -p - b), Vector3(-w / 2 - b, y, -p - b)]; var mt: String = d.cob; var cc: Color = d.corcob if mt != "telha" else Color(0.92, 0.84, 0.8, d.conserva)
			if w >= p: m.quad(mt, P[0], P[1], B, A, cc); m.quad(mt, P[2], P[3], A, B, cc); m.tri(mt, P[1], P[2], B, Vector3(inc, 1, 0).normalized(), cc); m.tri(mt, P[3], P[0], A, Vector3(-inc, 1, 0).normalized(), cc)
			else: m.quad(mt, P[1], P[2], B, A, cc); m.quad(mt, P[3], P[0], A, B, cc); m.tri(mt, P[0], P[1], A, Vector3(0, 1, inc).normalized(), cc); m.tri(mt, P[2], P[3], B, Vector3(0, 1, -inc).normalized(), cc)
			m.quad("tabua", P[3], P[2], P[1], P[0], Color("#a58a6e"))
		_: # duas águas; cumeeira ao longo da rua, ou de frente para ela
			var fr: bool = d.teto == "frente"; var vao := w if fr else p; var comp := p if fr else w; var hc := vao / 2 * inc; var y := H - b * inc + 0.03
			if fr:
				telha(m, d, Vector3(w / 2 + b, y, 0.4), Vector3.FORWARD, Vector3(-w / 2 - b, hc + b * inc, 0), comp + 0.8, lg); telha(m, d, Vector3(-w / 2 - b, y, -p - 0.4), Vector3.BACK, Vector3(w / 2 + b, hc + b * inc, 0), comp + 0.8, lg)
				m.tri(d.par, Vector3(-w / 2, H, 0), Vector3(w / 2, H, 0), Vector3(0, H + hc, 0), Vector3.BACK, g); m.tri(d.par, Vector3(-w / 2, H, -p), Vector3(w / 2, H, -p), Vector3(0, H + hc, -p), Vector3.FORWARD, g)
			else:
				telha(m, d, Vector3(-w / 2 - 0.25, y, b), Vector3.RIGHT, Vector3(0, hc + b * inc, -p / 2 - b), comp + 0.5, lg); telha(m, d, Vector3(w / 2 + 0.25, y, -p - b), Vector3.LEFT, Vector3(0, hc + b * inc, p / 2 + b), comp + 0.5, lg)
				for s in [-1, 1]: m.tri(d.par, Vector3(s * w / 2, H, 0), Vector3(s * w / 2, H, -p), Vector3(s * w / 2, H + hc, -p / 2), Vector3(s, 0, 0), g)

static func extras(m: Malha, d: Dictionary, w: float, p: float, H: float, c: Color, lg: bool, r: RandomNumberGenerator) -> void:
	for x in d.extras:
		match x:
			"chamine": for k in (2 if w > 14 else 1): m.torno("tijolo_velho", Vector3(-w * 0.3 + k * 4.0, 0, -p * 0.75), [Vector2(1.0, 0), Vector2(0.75, H * 2.3), Vector2(0.9, H * 2.32), Vector2(0.9, H * 2.42), Vector2(0.6, H * 2.42)], 8 if lg else 14, Color.WHITE)
			"torre": # torre com relógio
				m.caixa(d.par, Vector3(0, H, -2.2), Vector3(3.4, H * 0.75, 3.4), c, "fdetc"); m.torno("ardosia", Vector3(0, H * 1.75, -2.2), [Vector2(2.6, 0), Vector2(0.2, 3.4), Vector2(0, 4.4)], 4, Color.WHITE); m.torno("cal", Vector3(0, H * 1.45, -0.48), [Vector2(0.0, 0)], 4); m.caixa("cal", Vector3(0, H * 1.35, -0.47), Vector3(1.3, 1.3, 0.05), Color("#f4efe2"))
			"cerca": for s in [-1, 1]: for z in 4: m.caixa("tabua", Vector3(s * (w / 2 + 1.0), 0, 2.5 - z * 3.0), Vector3(0.12, 1.1, 0.12), Color(0.8, 0.72, 0.62)); m.barra("tabua", Vector3(s * (w / 2 + 1.0), 0.85, 2.5), Vector3(s * (w / 2 + 1.0), 0.85, -6.5), 0.07, Color(0.8, 0.72, 0.62))
			"garagem": m.caixa(d.par, Vector3(w / 2 - 1.7, 0, 0.9), Vector3(3.2, 2.6, 1.8), c, "fdec"); m.pano("metal", w / 2 - 3.05, 0.05, w / 2 - 0.35, 2.2, 1.82, Color("#b4b9bc"))
			"muralha": # forte: cortinas, guaritas e canhões
				var h := 5.2; for l in 4: var L: float = w if l % 2 == 0 else p; var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, l * PI / 2), [Vector3(0, 0, 0), Vector3(w / 2, 0, -p / 2), Vector3(0, 0, -p), Vector3(-w / 2, 0, -p / 2)][l]); _cortina(m, L, h, l == 0); m.T = t0
				for q in [[-1, 0.0], [1, 0.0], [1, -p], [-1, -p]]: var o := Vector3(q[0] * w / 2, 0, q[1]); m.torno("pedra_cinza", o, [Vector2(2.2, -1.0), Vector2(1.9, h + 0.4), Vector2(1.3, h + 0.4)], 6 if lg else 10, Color.WHITE); m.torno("cal", o + Vector3(0, h + 0.3, 0), [Vector2(0.75, 0), Vector2(0.75, 2.0), Vector2(0.95, 2.05), Vector2(0.5, 2.7), Vector2(0, 3.0)], 8, Color("#e9e2d2"))
			"silo": for k in 3: m.torno("metal", Vector3(-w * 0.3 + k * w * 0.3, 0, -p * 0.5), [Vector2(1.7, 0), Vector2(1.7, 7.5), Vector2(0.2, 9.0), Vector2(0, 9.0)], 10 if lg else 18, Color("#c9ced0"))
			"antena": var h := H + 26.0; for s in [-1, 1]: for z in [-1, 1]: m.barra("ferro", Vector3(s * 1.6, H, -p / 2 + z * 1.6), Vector3(s * 0.2, h, -p / 2 + z * 0.2), 0.16, Color("#c0392b"))
			"tanque": m.torno("concreto", Vector3(0, 0, -p / 2), [Vector2(minf(w, p) * 0.42, 0), Vector2(minf(w, p) * 0.42, 1.6), Vector2(minf(w, p) * 0.38, 1.6), Vector2(minf(w, p) * 0.38, 0.9), Vector2(0, 0.9)], 12 if lg else 28, Color(0.9, 0.95, 1.0))

static func _cortina(m: Malha, L: float, h: float, porta: bool) -> void:
	m.quad("pedra", Vector3(-L / 2, -1.5, 1.0), Vector3(L / 2, -1.5, 1.0), Vector3(L / 2, h, 0), Vector3(-L / 2, h, 0), Color.WHITE); m.caixa("cantaria", Vector3(0, h, -0.6), Vector3(L, 0.25, 1.4), Color("#d8cfc0"))
	var n := int(L / 2.2); for i in n: m.caixa("pedra", Vector3(-L / 2 + L * (i + 0.5) / n, h + 0.25, -0.2), Vector3(1.2, 0.8, 0.6), Color.WHITE)
	if porta: m.caixa("cantaria", Vector3(0, 0, 0.7), Vector3(3.6, 4.2, 1.0), Color("#d8cfc0")); m.caixa("pintada", Vector3(0, 0, 1.18), Vector3(2.4, 3.2, 0.1), Color("#4a2e1c"))

## Lavoura: canteiros em fileiras. tipo: ali, caf, acu
static func lavoura(m: Malha, tipo: String, sem: int, lg: bool) -> void:
	m.caixa("terra", Vector3(0, -0.5, 0), Vector3(11.4, 0.56, 11.4), Color(0.85, 0.78, 0.7), "c"); var n := 5 if lg else 9; var h: float = {"caf": 1.3, "acu": 1.9}.get(tipo, 0.62); var r := RandomNumberGenerator.new(); r.seed = sem
	for i in n:
		var x := -5.0 + 10.0 * i / (n - 1); var c := Color(0.02 + h * 0.03, r.randf(), 0.95, 0.5); var q := 3 if lg else 9
		for k in q: var t0 := m.T; var L := 10.6 / q; m.T = m.T * Transform3D(Basis(Vector3.UP, PI / 2 + r.randf_range(-0.25, 0.25)), Vector3(x, -0.05, -5.3 + L * (k + 0.5))); Casario.folha_quad(m, "folha_miuda" if tipo != "caf" else "folha_mangueira", 1.0, c, Vector2(L * 1.25, h * r.randf_range(0.85, 1.15))); m.T = t0

static func obra(m: Malha, w: float, p: float, h: float, sem: int) -> void: # terreno em obras
	m.caixa("terra", Vector3(0, -0.4, -p / 2), Vector3(w, 0.5, p), Color(0.9, 0.82, 0.74), "c"); var c := Color(0.95, 0.85, 0.7); var r := RandomNumberGenerator.new(); r.seed = sem
	m.caixa("tijolo_velho", Vector3(0, 0, -p / 2), Vector3(w * 0.86, h * 0.4, p * 0.86), Color.WHITE, "fdetc")
	for x in 4: for z in [0.1, -p - 0.1]: m.barra("tabua", Vector3(lerpf(-w / 2, w / 2, x / 3.0), 0, z), Vector3(lerpf(-w / 2, w / 2, x / 3.0), h, z), 0.12, c)
	for y in [0.45, 0.85]: for z in [0.1, -p - 0.1]: m.barra("tabua", Vector3(-w / 2, h * y, z), Vector3(w / 2, h * y, z), 0.1, c)
	m.caixa("tabua", Vector3(0, h * 0.46, 0.45), Vector3(w, 0.06, 0.8), c); m.torno("areia", Vector3(w * 0.3, 0, 1.6), [Vector2(1.1, 0), Vector2(0.3, 0.6), Vector2(0, 0.7)], 9)
