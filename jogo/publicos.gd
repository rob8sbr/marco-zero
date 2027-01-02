class_name Publicos
## Prédios públicos, um desenho para cada construção: câmaras, escolas, hospitais, teatros, quartéis, centros modernos.
## Este arquivo tem as peças comuns e os prédios de governo, ensino, saúde, segurança e cultura. Os outros estão em obras.gd.
## O lote vai de z = 0 (frente, para a rua) a z = -p (fundo), com largura w e centro em x = 0.
const PEDRA := Color("#e2d8c6")
const BRANCO := Color("#f4efe3")
const FERRO := Color("#24292b")
const ALTURA := {"galpaolog": 20.0, "patiocg": 10.0, "tvtorre": 92.0, "eolico": 62.0, "torre": 14.0, "edificio": 80.0, "estadio": 24.0, "catedral": 30.0, "prefeitura": 24.0, "camara": 20.0, "igreja": 18.0, "convento": 18.0, "colegio": 18.0, "usina": 28.0, "silo": 24.0, "porto": 24.0, "conjunto": 26.0, "centro": 40.0, "regional": 28.0, "polotec": 24.0, "palacio": 22.0, "universidade": 26.0, "barra": 20.0, "fossa": 1.6, "sumidouro": 1.6, "acude": 2.5, "campo": 6.0, "solar": 4.0, "curral": 5.0, "bici": 3.5, "viaduto": 10.0, "subest": 10.0}

static func constroi(m: Malha, d: Dictionary) -> void:
	var t0 := m.T; var r := RandomNumberGenerator.new(); r.seed = int(d.semente) + 5
	var x := {m = m, d = d, r = r, W = float(d.w), P = float(d.d), lg = bool(d.get("longe", false)), cx = bool(d.get("caixao", false)), c = Color(d.cor, d.conserva), ano = int(d.ano), nv = int(d.nv), esp = r.randf() < 0.5, n = 1, h = 4.0, w = float(d.w), p = float(d.d)}
	var k: String = d.k; var a := Callable(Publicos, "_" + k)
	if d.get("moderna", false) and k in ["prefeitura", "museu", "biblioteca", "escola", "liceu", "hospital", "correio", "teatro", "bombeiros", "delegacia", "clinica", "maternidade", "universidade", "pesquisa", "forum", "asilo", "secretaria", "faculdade"]: moderno(x, k)
	elif k in NOMES: a.call(x)
	else: Obras.constroi(x, k)
	if d.get("av", 0) and not x.cx: Obras.avaria(x, k, int(d.av))
	m.T = t0
const NOMES := ["camara", "cartorio", "tesouro", "correio", "alfandega", "donatario", "fundicao", "secretaria", "escola", "liceu", "botica", "hospital", "asilo", "forum", "palacio", "prefeitura", "minind", "mincom", "museu", "biblioteca", "teatro", "faculdade", "universidade", "clinica", "maternidade", "pesquisa", "cinema", "telefone", "delegacia", "prisao", "bombeiros", "quartel", "posto", "centro", "regional", "polotec", "shopping", "edificio", "conjunto", "defesac", "convento", "colegio", "palacete", "antigao"]

# ================================================================ peças
static func junta(m: Malha, o: Malha, t: Transform3D) -> void: # copia uma malha pronta para dentro desta
	var T := m.T * t
	for k in o.sup:
		var a: Malha.Sup = o.sup[k]; var s := m._s(k); var b := s.v.size()
		for i in a.v.size(): s.v.append(T * a.v[i]); s.n.append((T.basis * a.n[i]).normalized()); var g := T.basis * Vector3(a.t[i * 4], a.t[i * 4 + 1], a.t[i * 4 + 2]); s.t.append_array([g.x, g.y, g.z, a.t[i * 4 + 3]])
		s.c.append_array(a.c); s.uv.append_array(a.uv)
		for i in a.i: s.i.append(i + b)
static func veic(x: Dictionary, t: String, o: Vector3, giro := 0.0, c := Color.WHITE) -> void:
	if x.cx: return
	if x.lg: x.m.caixa("cal", o + Vector3(0, 0.3, 0), Vector3(4.0, 1.2, 1.7) if absf(sin(giro)) < 0.5 else Vector3(1.7, 1.2, 4.0), c if c != Color.WHITE else Color("#8d9396"), "fdetc"); return
	var v := Veiculos.faz(t)
	if c != Color.WHITE and v.sup.has("lataria"): for i in v.sup["lataria"].c.size(): v.sup["lataria"].c[i] = c.srgb_to_linear()
	junta(x.m, v, Transform3D(Basis(Vector3.UP, giro), o))
static func piso(x: Dictionary, mat: String, o: Vector3, w: float, p: float, c := Color.WHITE, y := 0.05) -> void: x.m.quad(mat, o + Vector3(-w / 2, y, 0), o + Vector3(w / 2, y, 0), o + Vector3(w / 2, y, -p), o + Vector3(-w / 2, y, -p), c)

## Corpo de um andar. f = [frente, direita, fundo, esquerda], uma letra por vão:
## p porta, P porta grande, g portão, j janela, J janela larga, m janelinha alta, A arco aberto, f janela em fita, V pano de vidro, v vitrine, c cobogó, x janela com grade
static func bl(x: Dictionary, o: Vector3, w: float, p: float, h: float, f: Array, op := {}) -> void:
	var m: Malha = x.m; var d: Dictionary = x.d; var t0 := m.T; var par: String = op.get("par", d.par); var c: Color = op.get("c", x.c); var ant: bool = op.get("antiga", d.antiga)
	if par not in Casas.PINTAVEL: c = Color(Color.WHITE.lerp(c, 0.10), c.a) if not op.has("c") else c
	if x.cx:
		var cf := c if par in Casas.PINTAVEL else Color({"tijolo": "#b8694c", "tijolo_velho": "#9c7a62", "pedra": "#a39478", "cantaria": "#cdbfa8", "tabua": "#7d5f45", "taipa": "#c8a262", "concreto": "#b9b6ae", "vidro_alto": "#7f97a0", "pedra_cinza": "#8f8d88"}.get(par, "#c9c2b4")); cf.a = 0.3 if ant else 0.7; m.caixa("fachada", o + Vector3(0, 0, -p / 2), Vector3(w, h, p), cf, "fdet"); return
	for l in 4:
		var L := w if l % 2 == 0 else p; var fr: String = f[l] if l < f.size() else "."; if fr == "-": continue
		m.T = t0 * Transform3D(Basis(Vector3.UP, l * PI / 2), o + [Vector3(0, 0, 0), Vector3(w / 2, 0, -p / 2), Vector3(0, 0, -p), Vector3(-w / 2, 0, -p / 2)][l]); var v := []; var s := (L - 0.3) / fr.length(); var arc: float = op.get("arco", d.arco)
		for i in fr.length():
			var k := fr[i]; if k == "." or k == " ": continue
			var t: Array = {"p": [1.4, h * 0.70, 0.04], "P": [2.3, h * 0.78, 0.04], "g": [3.3, h * 0.80, 0.02], "j": [1.2, h * 0.50, h * 0.26], "J": [2.0, h * 0.50, h * 0.26], "x": [1.2, h * 0.46, h * 0.30], "m": [0.8, h * 0.2, h * 0.62], "A": [s * 0.76, h * 0.84, 0.02], "f": [s * 0.97, h * 0.38, h * 0.36], "V": [s * 0.98, h * 0.88, h * 0.05], "v": [s * 0.84, h * 0.72, 0.2], "c": [s * 0.9, h * 0.72, h * 0.12], "b": [1.4, h * 0.74, 0.06]}[k]
			var lw := minf(t[0], s * (0.98 if k in "fV" else 0.82)); v.append({x = -L / 2 + 0.15 + s * (i + 0.5), y = t[2], w = lw, h = t[1], arco = (lw / 2 if k == "A" and op.get("volta", true) else (minf(arc, lw / 2) if ant and k in "pPgjJbx" else 0.0)), tipo = "porta" if k in "pPg" else "janela", p = 0 if o.y < 0.8 else 1, k = k})
		m.parede(par, -L / 2, 0, L / 2, h, v, c); if not x.lg: m.quina(par, -L / 2, 0, h, c, 0.18)
		var tem_a := false
		for q in v:
			match q.k:
				"A": tem_a = true; _arco(x, q, c, par)
				"g": _portao(x, q, c, op)
				"x":
					if ant: Casario.vao(m, q, {esq = d.esq, mold = d.mold, base = "cal", folhas = false, conserva = d.conserva, longe = x.lg}, x.r)
					else: q.k = "j"; Casas.vao(x, q, c, op)
					if not x.lg: for i in range(1, 6): m.caixa("ferro", Vector3(q.x - q.w / 2 + q.w * i / 6.0, q.y, 0.05), Vector3(0.04, q.h, 0.04), FERRO, "fde")
				"p", "P", "j", "J", "m", "b" when ant: Casario.vao(m, q, {esq = d.esq, mold = op.get("mold", d.mold), base = "cal", folhas = op.get("folhas", false) and q.k == "j", conserva = d.conserva, longe = x.lg}, x.r)
				_: Casas.vao(x, q, c, op)
		if tem_a: m.pano(par, -L / 2, 0, L / 2, h, -float(op.get("fundo", 2.4)), c.darkened(0.35)); m.quad("cal", Vector3(-L / 2, h - 0.03, -2.4), Vector3(L / 2, h - 0.03, -2.4), Vector3(L / 2, h - 0.03, 0), Vector3(-L / 2, h - 0.03, 0), c.darkened(0.3))
	m.T = t0
static func _arco(x: Dictionary, q: Dictionary, c: Color, par: String) -> void: # vão aberto, com espessura
	var m: Malha = x.m; var N := 6 if x.lg else 12; var f := -0.5; var yr: float = q.y + q.h - q.arco; var x0: float = q.x - q.w / 2; var x1: float = q.x + q.w / 2; m.quad(par, Vector3(x0, q.y, 0), Vector3(x0, q.y, f), Vector3(x0, yr, f), Vector3(x0, yr, 0), c); m.quad(par, Vector3(x1, q.y, f), Vector3(x1, q.y, 0), Vector3(x1, yr, 0), Vector3(x1, yr, f), c)
	for k in N: var a := Malha._arco(q, float(k) / N) if q.arco > 0 else Vector2(lerpf(x0, x1, float(k) / N), yr); var b := Malha._arco(q, float(k + 1) / N) if q.arco > 0 else Vector2(lerpf(x0, x1, float(k + 1) / N), yr); m.quad(par, Vector3(a.x, a.y, f), Vector3(b.x, b.y, f), Vector3(b.x, b.y, 0), Vector3(a.x, a.y, 0), c.darkened(0.15)); if not x.lg and q.arco > 0: m.barra("cantaria", Vector3(a.x, a.y, 0.02), Vector3(b.x, b.y, 0.02), 0.16, PEDRA)
	if not x.lg: for s in [-1, 1]: m.caixa("cantaria", Vector3(q.x + s * (q.w / 2 + 0.02), yr - 0.1, 0.02), Vector3(0.34, 0.2, 0.2), PEDRA)
static func _portao(x: Dictionary, q: Dictionary, c: Color, op := {}) -> void:
	var m: Malha = x.m; var x0: float = q.x - q.w / 2; var x1: float = q.x + q.w / 2; var cp: Color = op.get("portao", x.d.esq); var f := -0.25; m.pano("tabua_pintada" if x.d.antiga else "aluminio", x0, q.y, x1, q.y + q.h, f, cp)
	for s in [[x0, 1], [x1, -1]]: m.quad("cal", Vector3(s[0], q.y, 0 if s[1] > 0 else f), Vector3(s[0], q.y, f if s[1] > 0 else 0), Vector3(s[0], q.y + q.h, f if s[1] > 0 else 0), Vector3(s[0], q.y + q.h, 0 if s[1] > 0 else f), c)
	m.quad("cal", Vector3(x0, q.y + q.h, f), Vector3(x1, q.y + q.h, f), Vector3(x1, q.y + q.h, 0), Vector3(x0, q.y + q.h, 0), c)
	if x.lg: return
	m.caixa("pintada", Vector3(q.x, q.y, f + 0.03), Vector3(0.06, q.h - q.arco * 0.3, 0.04), cp.darkened(0.4), "fde"); for s in [-1, 1]: for y in [0.12, 0.5, 0.84]: m.caixa("pintada", Vector3(q.x + s * q.w / 4, q.y + q.h * y, f + 0.03), Vector3(q.w / 2 - 0.12, 0.14, 0.04), cp.darkened(0.25), "fcb")
## Vários andares iguais, com friso entre eles. fs = lista de faces por andar (a última se repete)
static func torre(x: Dictionary, o: Vector3, w: float, p: float, n: int, h: float, fs: Array, op := {}) -> float:
	if x.cx: bl(x, o, w, p, n * h, fs[0], op); return o.y + n * h
	for a in n: bl(x, o + Vector3(0, a * h, 0), w, p, h, fs[mini(a, fs.size() - 1)], op); if op.get("friso", true) and not x.cx: friso(x, o + Vector3(0, (a + 1) * h, 0), w, p, 0.22 if a < n - 1 else 0.42, op.get("cf", x.d.mold))
	return o.y + n * h
static func friso(x: Dictionary, o: Vector3, w: float, p: float, e := 0.3, c := PEDRA, mat := "cal") -> void: # cornija em volta; o.y = topo da parede
	var m: Malha = x.m; for q in ([[0.0, 1.0]] if x.lg else [[-e * 0.75, 0.45], [-e * 0.35, 1.0]]): m.caixa(mat, o + Vector3(0, q[0], -p / 2), Vector3(w + e * 2 * q[1], e * 0.45, p + e * 2 * q[1]), c)
static func base(x: Dictionary, o: Vector3, w: float, p: float, h := 0.6, mat := "pedra") -> void: x.m.caixa(mat, o + Vector3(0, -0.2, -p / 2), Vector3(w + 0.16, h + 0.2, p + 0.16), Color.WHITE if mat == "pedra" else PEDRA, "fdet")
static func tel(x: Dictionary, o: Vector3, w: float, p: float, tipo: String, op := {}) -> void: # telhado com a base em o.y
	if x.cx: op = op.duplicate(); op.cob = op.get("cob", x.d.cob)
	Casas.teto(x, Vector3(o.x, 0, o.z), w, p, o.y, tipo, op)
static func plat(x: Dictionary, o: Vector3, w: float, p: float, h := 1.0, c := PEDRA, balaustre := true) -> void: # platibanda, com balaústres na frente
	var m: Malha = x.m; m.quad("concreto", o + Vector3(-w / 2, 0.05, 0), o + Vector3(w / 2, 0.05, 0), o + Vector3(w / 2, 0.05, -p), o + Vector3(-w / 2, 0.05, -p), Color(0.8, 0.78, 0.74))
	for l in 4:
		var L := w if l % 2 == 0 else p; var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, l * PI / 2), o + [Vector3(0, 0, 0), Vector3(w / 2, 0, -p / 2), Vector3(0, 0, -p), Vector3(-w / 2, 0, -p / 2)][l])
		if not balaustre or x.lg: m.caixa("cal", Vector3(0, 0, -0.12), Vector3(L, h, 0.24), c, "ftdec")
		else:
			m.caixa("cal", Vector3(0, 0, -0.14), Vector3(L, h * 0.2, 0.28), c, "ftc"); m.caixa("cal", Vector3(0, h * 0.82, -0.14), Vector3(L, h * 0.18, 0.3), c); var n := int(L / (0.42 if l == 0 else 0.9)); var pi := maxi(1, int(L / 4.0))
			for i in n: m.torno("cal", Vector3(-L / 2 + L * (i + 0.5) / n, h * 0.2, -0.14), [Vector2(0.05, 0), Vector2(0.1, h * 0.2), Vector2(0.05, h * 0.42), Vector2(0.08, h * 0.62)], 5, c)
			for i in pi + 1: m.caixa("cal", Vector3(-L / 2 + L * i / pi, 0, -0.14), Vector3(0.42, h + 0.08, 0.36), c)
		m.T = t0
static func col(x: Dictionary, o: Vector3, h: float, R := 0.36, c := PEDRA, mat := "cantaria") -> void: x.m.torno(mat, o, [Vector2(R * 1.35, 0), Vector2(R * 1.35, R * 0.4), Vector2(R, R * 0.8), Vector2(R * 0.86, h - R * 1.5), Vector2(R * 1.25, h - R), Vector2(R * 1.35, h)], 7 if x.lg else 14, c)
static func frontao(x: Dictionary, o: Vector3, w: float, h: float, c := PEDRA, mat := "cantaria", fundo := 0.5) -> void: # triângulo com moldura
	var m: Malha = x.m; m.tri(mat, o + Vector3(-w / 2, 0, 0), o + Vector3(w / 2, 0, 0), o + Vector3(0, h, 0), Vector3.BACK, c); var a := h / (w / 2)
	for s in [-1, 1]: m.quad(mat, o + Vector3(s * w / 2, 0, 0.18 if s > 0 else -fundo), o + Vector3(s * w / 2, 0, -fundo if s > 0 else 0.18), o + Vector3(0, h, -fundo if s > 0 else 0.18), o + Vector3(0, h, 0.18 if s > 0 else -fundo), c); m.barra(mat, o + Vector3(s * (w / 2 + 0.1), 0.02, 0.1), o + Vector3(0, h + 0.1, 0.1), 0.26, c)
	m.caixa(mat, o + Vector3(0, -0.24, -fundo / 2 + 0.1), Vector3(w + 0.4, 0.28, fundo + 0.2), c); if fundo > 1.0: m.tri(mat, o + Vector3(-w / 2, 0, -fundo), o + Vector3(w / 2, 0, -fundo), o + Vector3(0, h, -fundo), Vector3.FORWARD, c)
	if a > 0 and not x.lg: m.torno(mat, o + Vector3(0, h * 0.18, 0.02), [Vector2(h * 0.24, 0), Vector2(h * 0.24, 0.02)], 4, c) if false else null
static func portico(x: Dictionary, o: Vector3, w: float, h: float, n: int, prof := 2.6, c := PEDRA) -> void: # colunas, entablamento, frontão e degraus; o = na parede
	var m: Malha = x.m; var y := 0.75; for i in n: col(x, o + Vector3(-w / 2 + w * i / (n - 1), y, prof - 0.5), h - y - 0.9, 0.38, c)
	m.caixa("cantaria", o + Vector3(0, h - 0.9, prof / 2 - 0.2), Vector3(w + 1.2, 0.95, prof + 0.4), c); frontao(x, o + Vector3(0, h + 0.18, prof), w + 1.4, w * 0.17, c, "cantaria", prof)
	escada(x, o + Vector3(0, 0, prof), w + 1.4, y); m.caixa("cantaria", o + Vector3(0, 0, prof / 2), Vector3(w + 1.4, y, prof), Color("#d8cfc0"), "fdec")
static func escada(x: Dictionary, o: Vector3, w: float, h: float, mat := "cantaria") -> void: var n := maxi(2, roundi(h / 0.17)); for i in n: x.m.caixa(mat, o + Vector3(0, -0.3, 0.16 + i * 0.32), Vector3(w, 0.3 + h * (n - i) / (n + 1.0), 0.32), Color("#d8cfc0"), "fdec")
static func cupula(x: Dictionary, o: Vector3, R: float, mat := "metal", c := Color("#7fa394"), tambor := 1.8, lanterna := true) -> void:
	if mat == "metal": mat = "cal"
	var m: Malha = x.m; var N := 10 if x.lg else 24; var P := []; for k in 8: var a := k * PI / 14; P.append(Vector2(cos(a) * R, tambor + sin(a) * R * 1.05))
	m.torno("cal", o, [Vector2(R * 1.02, 0), Vector2(R * 1.02, tambor - 0.3), Vector2(R * 1.14, tambor - 0.15), Vector2(R * 1.14, tambor), Vector2(R, tambor)], N, BRANCO); P.append(Vector2(0, tambor + R * 1.05)); m.torno(mat, o, P, N, c)
	if not x.lg:
		for k in 12: var a := TAU * k / 12; m.barra(mat, o + Vector3(cos(a) * R * 1.01, tambor + 0.05, sin(a) * R * 1.01), o + Vector3(cos(a) * R * 0.72, tambor + R * 0.76, sin(a) * R * 0.72), 0.14, c.darkened(0.15)); m.caixa("vidro_antigo", o + Vector3(cos(a + 0.26) * R, tambor * 0.2, sin(a + 0.26) * R), Vector3(0.5, tambor * 0.5, 0.5), Color(0.3, 0.55, 0.5), "fdet") if tambor > 1.2 else null
	if lanterna: m.torno("cal", o + Vector3(0, tambor + R * 1.0, 0), [Vector2(R * 0.2, 0), Vector2(R * 0.18, R * 0.35), Vector2(R * 0.26, R * 0.38), Vector2(R * 0.05, R * 0.62), Vector2(0, R * 0.95)], 8, BRANCO)
static func relogio(x: Dictionary, o: Vector3, R := 0.8, giro := 0.0) -> void: # mostrador de frente para +z
	var m: Malha = x.m; if x.cx: return
	var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, giro) * Basis(Vector3.RIGHT, PI / 2), o); m.torno("cal", Vector3.ZERO, [Vector2(R * 1.14, 0), Vector2(R * 1.14, 0.1), Vector2(R, 0.12), Vector2(R, 0.08), Vector2(0, 0.08)], 12 if x.lg else 28, Color("#f7f3e8")); m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o)
	if not x.lg:
		for k in 12: var a := TAU * k / 12; m.barra("ferro", Vector3(cos(a), sin(a), 0) * R * 0.8 + Vector3(0, 0, 0.1), Vector3(cos(a), sin(a), 0) * R * 0.94 + Vector3(0, 0, 0.1), 0.05, FERRO)
	m.barra("ferro", Vector3(0, 0, 0.12), Vector3(R * 0.42, R * 0.3, 0.12), 0.08, FERRO); m.barra("ferro", Vector3(0, 0, 0.12), Vector3(-R * 0.1, R * 0.74, 0.12), 0.06, FERRO); m.T = t0
static func bandeira(x: Dictionary, o: Vector3, h := 8.0, c := Color("#3f7a5a")) -> void: x.m.torno("cal", o, [Vector2(0.07, 0), Vector2(0.04, h), Vector2(0, h)], 6, Color("#e9e9e4")); Navios.vela(x.m, o + Vector3(1.9, h - 1.35, 0.1), o + Vector3(0.05, h - 1.3, 0), o + Vector3(0.05, h - 0.1, 0), o + Vector3(1.9, h - 0.2, 0.1), Vector3(0, 0, 0.2), c, 5, 1)
static func chamine(x: Dictionary, o: Vector3, h: float, R := 1.0, mat := "tijolo_velho", c := Color.WHITE) -> void: x.m.torno(mat, o, [Vector2(R * 1.35, 0), Vector2(R * 1.35, 1.4), Vector2(R, 1.7), Vector2(R * 0.62, h * 0.95), Vector2(R * 0.82, h * 0.96), Vector2(R * 0.82, h), Vector2(R * 0.5, h), Vector2(R * 0.5, h - 0.6)], 8 if x.lg else 16, c)
static func muro(x: Dictionary, a: Vector3, b: Vector3, h := 2.4, mat := "reboco", c := BRANCO, e := 0.3) -> void:
	var m: Malha = x.m; var L := a.distance_to(b); if L < 0.2: return
	var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, atan2(-(b - a).z, (b - a).x)), (a + b) / 2); m.caixa(mat, Vector3(0, -0.6, 0), Vector3(L, h + 0.6, e), c, "fdet"); m.caixa("cantaria" if mat != "concreto" else "concreto", Vector3(0, h, 0), Vector3(L + 0.1, 0.14, e + 0.16), PEDRA); m.T = t0
static func cercado(x: Dictionary, w: float, p: float, h := 2.4, mat := "reboco", c := BRANCO, vao := 4.0) -> void: # muro em volta do lote, com entrada na frente
	var z := -0.2; var X := w / 2 - 0.2; muro(x, Vector3(-X, 0, z), Vector3(-vao / 2, 0, z), h, mat, c); muro(x, Vector3(vao / 2, 0, z), Vector3(X, 0, z), h, mat, c); muro(x, Vector3(X, 0, z), Vector3(X, 0, -p + 0.2), h, mat, c); muro(x, Vector3(X, 0, -p + 0.2), Vector3(-X, 0, -p + 0.2), h, mat, c); muro(x, Vector3(-X, 0, -p + 0.2), Vector3(-X, 0, z), h, mat, c)
static func grade(x: Dictionary, a: Vector3, b: Vector3, h := 1.8, c := FERRO) -> void:
	var m: Malha = x.m; if x.cx: return
	var L := a.distance_to(b); var u := (b - a) / L; for y in [0.2, h - 0.15]: m.barra("ferro", a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.05, c)
	for i in int(L / (1.2 if x.lg else 0.22)) + 1: var o := a + u * minf(i * (1.2 if x.lg else 0.22), L); m.barra("ferro", o, o + Vector3(0, h, 0), 0.03, c)
	for i in int(L / 4.0) + 1: m.caixa("cantaria", a + u * minf(i * 4.0, L) - Vector3(0, 0.3, 0), Vector3(0.36, h + 0.5, 0.36), PEDRA, "fdetc")
static func arvo(x: Dictionary, o: Vector3, t := 2.6, e := 0) -> void: # árvore pequena de jardim, dentro da própria malha
	var m: Malha = x.m; if x.cx: return
	if e == 1: # palmeira
		m.tubo("tronco", [o, o + Vector3(0.1, t * 0.6, 0), o + Vector3(0, t, 0)], [0.17, 0.12, 0.1], 6, [Color(0, 0, 1), Color(0.02, 0, 1), Color(0.05, 0, 1)]); var s := m._s("planta"); for k in (7 if x.lg else 13): var a := k * 2.4; var i0 := s.v.size(); Lavouras.folha(s, o + Vector3(0, t, 0), Vector3(cos(a), 0, sin(a)), 2.3, 0.5, 0.9 - 0.05 * k, 0.9, 4, Color("#4f7a34").srgb_to_linear(), 0.3, 0.8); _para(m, s, i0, t)
		return
	m.tubo("tronco", [o, o + Vector3(0, t * 0.5, 0)], [0.16, 0.1], 6, [Color(0, 0, 1), Color(0, 0, 1)]); var s := m._s("planta")
	for k in 4: var i0 := s.v.size(); var a := k * 2.1; Lavouras.bola(s, o + Vector3(cos(a) * t * 0.16, t * (0.6 + 0.12 * (k % 3)), sin(a) * t * 0.16), Vector3(t * 0.3, t * 0.25, t * 0.3), Color("#3f6a2c").lerp(Color("#5d8a38"), k * 0.25).srgb_to_linear(), k * 0.2, 4 if x.lg else 6, 6 if x.lg else 10, 0.12, k * 7); _para(m, s, i0, t)
	if x.lg: return
	for k in 34: var u := Vector3(cos(k * 2.4), 0.25 + 0.75 * sin(k * 1.7), sin(k * 2.4)).normalized(); var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, k * 1.3) * Basis(Vector3.RIGHT, -0.5 + 0.3 * sin(k)), o + Vector3(0, t * 0.62, 0) + u * t * Vector3(0.38, 0.27, 0.38)); Casario.folha_quad(m, "folha_mangueira", t * 0.36, Color(0.03, fmod(k * 0.37, 1.0), 0.75, 0.4)); m.T = t0
static func _para(m: Malha, s: Malha.Sup, i0: int, _t: float) -> void: for i in range(i0, s.v.size()): s.v[i] = m.T * s.v[i]; s.n[i] = m.T.basis * s.n[i]; s.uv[i] = Vector2(s.uv[i].x, minf(s.uv[i].y * 0.3, 1.0))
static func cruzv(x: Dictionary, o: Vector3, t: float, c := Color("#c0392b")) -> void: x.m.caixa("pintada", o + Vector3(0, -t / 2, 0), Vector3(t * 0.32, t, 0.12), c); x.m.caixa("pintada", o + Vector3(0, -t * 0.16, 0), Vector3(t, t * 0.32, 0.12), c)
static func letreiro(x: Dictionary, o: Vector3, w: float, h := 0.6, c := Color("#1f3a4d")) -> void: if not x.cx: Casas.placa(x, o, w, h, c)
static func lados(L: float, passo: float, k := "j", meio := "") -> String: # linha de vãos iguais, com um diferente no centro
	var n := maxi(1, int(L / passo)); if meio != "" and n % 2 == 0: n = maxi(1, n - 1)
	var s := k.repeat(n); if meio != "": s[n / 2] = meio
	return s
static func sino(x: Dictionary, o: Vector3, t := 0.4) -> void: x.m.torno("aluminio", o, [Vector2(t, 0), Vector2(t * 0.8, t * 0.35), Vector2(t * 0.5, t * 0.9), Vector2(t * 0.2, t * 1.15), Vector2(0, t * 1.2)], 10, Color("#a07a3a"))
## Torre quadrada com relógio e cúpula ou telhado em bico; o = base, no centro
static func torrao(x: Dictionary, o: Vector3, w: float, h: float, fim := "bico", op := {}) -> void:
	var par: String = op.get("par", x.d.par); var c: Color = op.get("c", x.c); bl(x, o + Vector3(0, 0, w / 2), w, w, h * 0.62, ["j", "j", "j", "j"] if op.get("jan", true) else [".", ".", ".", "."], {par = par, c = c}); friso(x, o + Vector3(0, h * 0.62, w / 2), w, w, 0.25, x.d.mold); x.m.caixa(par if not x.cx else "cal", o + Vector3(0, h * 0.62, 0), Vector3(w * 0.94, h * 0.38, w * 0.94), c, "fdet"); friso(x, o + Vector3(0, h, w * 0.47), w * 0.94, w * 0.94, 0.34, x.d.mold)
	if op.get("relogio", true): for g in 4: relogio(x, o + Basis(Vector3.UP, g * PI / 2) * Vector3(0, h * 0.81, w * 0.47), minf(w * 0.3, h * 0.14), g * PI / 2)
	if fim == "bico": var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, PI / 4), o + Vector3(0, h, 0)); x.m.torno(op.get("cob", "ardosia"), Vector3.ZERO, [Vector2(w * 0.8, 0), Vector2(w * 0.34, w * 0.75), Vector2(0.06, w * 1.5), Vector2(0, w * 1.5)], 4, op.get("cc", Color.WHITE)); x.m.T = t0; x.m.barra("ferro", o + Vector3(0, h + w * 1.4, 0), o + Vector3(0, h + w * 1.4 + 1.2, 0), 0.06, FERRO)
	elif fim == "cupula": cupula(x, o + Vector3(0, h, 0), w * 0.42, "metal", op.get("cc", Color("#7fa394")), 0.5)
	elif fim == "sineira":
		for s in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: x.m.caixa("cantaria", o + Vector3(s[0] * w * 0.36, h, s[1] * w * 0.36), Vector3(w * 0.18, w * 0.7, w * 0.18), PEDRA, "fdet")
		sino(x, o + Vector3(0, h + w * 0.2, 0), w * 0.16); tel(x, o + Vector3(0, h + w * 0.7, w * 0.5), w, w, "quatro", {inc = 0.9, cob = "telha"})

# ================================================================ governo
static func _camara(x: Dictionary) -> void:
	var w: float = minf(x.W - 1.0, 19.0); var p: float = minf(x.P - 5.0, 11.0); var o := Vector3(0, 0, -2.6); piso(x, "paralelo", Vector3.ZERO, x.W, x.P, Color(0.95, 0.92, 0.88))
	if x.nv == 0: # casa de câmara e cadeia: pedra embaixo, salão em cima, escada dupla e torre do sino
		base(x, o, w, p, 0.7); bl(x, o, w, p, 3.6, ["xx.p.xx" if w > 12 else "x.p.x", "xx", "xxxx", "xx"], {par = "pedra", arco = 0.0}); friso(x, o + Vector3(0, 3.7, 0), w, p, 0.2); bl(x, o + Vector3(0, 3.7, 0), w, p, 4.3, [lados(w, 2.7, "j", "b"), "jjj", lados(w, 2.9), "jjj"], {folhas = true}); friso(x, o + Vector3(0, 8.0, 0), w, p, 0.4); tel(x, o + Vector3(0, 8.0, 0), w, p, "quatro"); torrao(x, o + Vector3(0, 7.6, -2.2), 3.4, 4.6, "sineira")
		for s in [-1, 1]: for k in 10: x.m.caixa("cantaria", o + Vector3(s * (1.5 + (9 - k) * 0.34), -0.2, 0.9), Vector3(0.36, 0.2 + 3.7 * (k + 1) / 10.0, 1.5), Color("#d8cfc0"), "fdec")
		x.m.caixa("cantaria", o + Vector3(0, 3.45, 0.9), Vector3(2.9, 0.25, 1.7), PEDRA); Casas.guarda(x, o + Vector3(0, 3.7, 1.7), 2.8)
	else: # paço municipal: arcada, salão nobre, relógio
		w = minf(x.W - 0.6, 22.0); base(x, o, w, p, 0.5); bl(x, o, w, p, 4.4, [lados(w, 3.0, "A"), "jjj", lados(w, 3.0), "jjj"]); friso(x, o + Vector3(0, 4.4, 0), w, p, 0.3); bl(x, o + Vector3(0, 4.4, 0), w, p, 4.8, [lados(w, 3.0, "b"), "jjj", lados(w, 3.0), "jjj"], {arco = 0.55}); friso(x, o + Vector3(0, 9.2, 0), w, p, 0.5); plat(x, o + Vector3(0, 9.3, 0), w, p, 1.1)
		frontao(x, o + Vector3(0, 9.7, 0.15), w * 0.36, 1.9, PEDRA, "cal"); torrao(x, o + Vector3(0, 9.3, -3.0), 4.0, 6.4, "cupula"); Casas.guarda(x, o + Vector3(0, 4.45, 0.75), w * 0.55); x.m.caixa("cantaria", o + Vector3(0, 4.2, 0.4), Vector3(w * 0.56, 0.2, 0.9), PEDRA)
	bandeira(x, Vector3(-x.W * 0.4, 0, -0.8), 7.5)
static func _cartorio(x: Dictionary) -> void:
	var w: float = minf(x.W - 6.0, 15.0); var p: float = x.P - 1.6; var o := Vector3(-x.W / 2 + w / 2 + 0.4, 0, -0.6); base(x, o, w, p, 0.5); torre(x, o, w, p, 2, 3.8, [["j.P.j", "jj", "jjj", "jj"], [lados(w, 2.6), "jj", "jjj", "jj"]], {folhas = true}); tel(x, o + Vector3(0, 7.6, 0), w, p, "quatro"); x.m.caixa("cantaria", o + Vector3(0, 3.0, 0.14), Vector3(3.2, 0.9, 0.2), PEDRA); letreiro(x, o + Vector3(0, 3.1, 0.3), 2.7, 0.6, Color("#4a2e1c"))
	piso(x, "cais", Vector3(x.W / 2 - 2.6, 0, 0), 5.2, x.P); arvo(x, Vector3(x.W / 2 - 2.6, 0, -x.P * 0.55), 4.6); muro(x, Vector3(o.x + w / 2, 0, -0.5), Vector3(x.W / 2 - 0.3, 0, -0.5), 1.5); if not x.lg: x.m.caixa("cantaria", Vector3(x.W / 2 - 2.6, 0.05, -2.0), Vector3(1.8, 0.45, 0.5), PEDRA)
static func _tesouro(x: Dictionary) -> void: # casa dos contos: cofre de pedra, janelas gradeadas, pátio com arcos
	var w: float = x.W - 1.2; var p: float = minf(9.5, x.P * 0.5); var o := Vector3(0, 0, -0.8); base(x, o, w, p, 0.9); bl(x, o, w, p, 4.4, [lados(w, 3.0, "x", "P"), "xx", "...", "xx"], {par = "pedra", arco = 0.3}); friso(x, o + Vector3(0, 4.5, 0), w, p, 0.28); bl(x, o + Vector3(0, 4.5, 0), w, p, 4.4, [lados(w, 3.0, "j", "b"), "jj", lados(w, 3.0), "jj"], {folhas = true}); friso(x, o + Vector3(0, 8.9, 0), w, p, 0.4); tel(x, o + Vector3(0, 8.9, 0), w, p, "quatro")
	for s in [-1, 1]: x.m.caixa("cantaria", o + Vector3(s * (w / 2 - 0.3), 0, 0.1), Vector3(0.8, 8.8, 0.5), PEDRA, "fde"); x.m.caixa("cantaria", o + Vector3(s * 1.7, 0.4, 0.15), Vector3(0.4, 4.0, 0.4), PEDRA, "fde")
	x.m.caixa("cantaria", o + Vector3(0, 4.35, 0.5), Vector3(4.2, 0.22, 1.0), PEDRA); Casas.guarda(x, o + Vector3(0, 4.55, 0.95), 4.0); frontao(x, o + Vector3(0, 9.0, 0.3), 5.0, 1.7, BRANCO, "cal", 1.6)
	var z := -p - 0.8; var pp: float = x.P + z - 0.4; if pp > 5.0: piso(x, "paralelo", Vector3(0, 0, z), w, pp); for s in [-1, 1]: bl(x, Vector3(s * (w / 2 - 1.8), 0, z), 3.6, pp, 3.4, [".", "AAA" if s < 0 else ".", ".", "AAA" if s > 0 else "."]); tel(x, Vector3(s * (w / 2 - 1.8), 3.4, z), 3.6, pp, "frente", {inc = 0.4})
static func _correio(x: Dictionary) -> void:
	var w: float = x.W - 0.8; var p: float = x.P - 1.4; var o := Vector3(0, 0, -0.6)
	if x.ano < 1922:
		base(x, o, w, p, 0.6); torre(x, o, w, p, 2, 4.2, [[lados(w, 3.0, "j", "P"), "jj", "jjjj", "jj"], [lados(w, 3.0), "jj", "jjjj", "jj"]]); plat(x, o + Vector3(0, 8.4, 0), w, p, 0.9); x.m.caixa("cal", o + Vector3(0, 8.4, -0.4), Vector3(5.2, 2.6, 0.9), x.c, "fdetc"); frontao(x, o + Vector3(0, 11.0, 0.05), 5.4, 1.3, BRANCO, "cal"); relogio(x, o + Vector3(0, 9.7, 0.06), 0.85)
	else: deco(x, o, w, p, 3, "CORREIO")
	x.m.caixa("pintada", o + Vector3(-3.0, 0.1, 1.0), Vector3(0.6, 1.4, 0.5), Color("#c9a227")); letreiro(x, o + Vector3(0, 3.7, 0.14), 4.4, 0.6, Color("#1f3a4d"))
static func _alfandega(x: Dictionary) -> void: # arcada comprida junto ao cais, torre baixa no meio, sacas e barris
	var w: float = x.W - 1.4; var p: float = x.P * 0.55; var o := Vector3(0, 0, -3.4); piso(x, "cais", Vector3.ZERO, x.W, x.P); bl(x, o, w, p, 4.6, [lados(w, 3.6, "A"), "AAA", lados(w, 3.6, "g"), "AAA"], {fundo = 3.4}); friso(x, o + Vector3(0, 4.6, 0), w, p, 0.3); bl(x, o + Vector3(0, 4.6, 0), w, p, 3.9, [lados(w, 2.9), "jjj", lados(w, 3.4), "jjj"]); friso(x, o + Vector3(0, 8.5, 0), w, p, 0.4); tel(x, o + Vector3(0, 8.5, 0), w, p, "quatro"); torrao(x, o + Vector3(0, 8.4, -p / 2), 4.8, 5.0, "bico", {cob = "telha"})
	carga(x, Vector3(-w * 0.34, 0, -1.6), 8); carga(x, Vector3(w * 0.3, 0, -1.4), 6); bandeira(x, Vector3(w * 0.47, 0, -1.0), 8.5)
static func carga(x: Dictionary, o: Vector3, n: int) -> void: # barris, sacas e caixotes
	if x.cx: return
	var m: Malha = x.m; var r: RandomNumberGenerator = x.r
	for i in n:
		var q := o + Vector3((i % 4) * 0.95 - 1.4, 0.05, (i / 4) * 0.95 - 0.4 + r.randf_range(-0.1, 0.1))
		match r.randi() % 3:
			0: m.torno("tabua", q, [Vector2(0.3, 0), Vector2(0.38, 0.42), Vector2(0.3, 0.86), Vector2(0, 0.86)], 7 if x.lg else 12, Color(1.3, 1.05, 0.8))
			1: m.caixa("tabua", q, Vector3(0.8, 0.72, 0.8), Color(1.5, 1.3, 1.0))
			_: for k in (1 if x.lg else 3): m.torno("palha", q + Vector3(0.1 * (k % 2), k * 0.26, 0.05 * k), [Vector2(0.2, 0), Vector2(0.42, 0.1), Vector2(0.38, 0.24), Vector2(0, 0.28)], 8, Color("#e8d8b0"))
static func _donatario(x: Dictionary) -> void: # solar com torre de vigia, alpendre e muro de pedra
	piso(x, "terra", Vector3.ZERO, x.W, x.P); cercado(x, x.W, x.P, 1.6, "pedra", Color.WHITE, 5.0); var w: float = x.W * 0.58; var p := 9.0; var o := Vector3(-x.W * 0.10, 0, -x.P * 0.42); base(x, o, w, p, 1.0); bl(x, o + Vector3(0, 0.6, 0), w, p, 3.6, [lados(w, 3.2, "x", "p"), "jj", "jjj", "jj"], {}); bl(x, o + Vector3(0, 4.2, 0), w, p, 3.4, [lados(w, 3.2, "b"), "jj", "jjj", "jj"], {folhas = true}); tel(x, o + Vector3(0, 7.6, 0), w, p, "quatro"); Casas.varanda(x, o + Vector3(0, 0.4, 0), w * 0.7, 2.4, 3.2, 6)
	var t := o + Vector3(w / 2 + 2.4, 0, -3.0); bl(x, t + Vector3(0, 0, 2.6), 5.0, 5.2, 11.0, ["x", "x", "x", "x"], {par = "pedra"}); friso(x, t + Vector3(0, 11.0, 2.6), 5.0, 5.2, 0.3); tel(x, t + Vector3(0, 11.0, 2.6), 5.0, 5.2, "quatro", {inc = 0.8}); arvo(x, Vector3(-x.W * 0.42, 0, -4), 5.5); bandeira(x, Vector3(x.W * 0.36, 0, -2.2), 7.0, Color("#a63a2a"))
static func _fundicao(x: Dictionary) -> void: # casa do ouro: pedra, grades e forno com chaminé
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.0; var p: float = x.P * 0.46; var o := Vector3(0, 0, -0.8); base(x, o, w, p, 0.8); bl(x, o, w, p, 4.2, [lados(w, 2.9, "x", "P"), "xx", "g..g", "xx"], {arco = 0.25}); friso(x, o + Vector3(0, 4.2, 0), w, p, 0.35); tel(x, o + Vector3(0, 4.2, 0), w, p, "quatro"); x.m.caixa("cantaria", o + Vector3(0, 3.6, 0.2), Vector3(1.6, 1.8, 0.3), PEDRA); x.m.torno("cantaria", o + Vector3(0, 5.4, 0.2), [Vector2(0.5, 0), Vector2(0.2, 0.5), Vector2(0, 0.9)], 4, PEDRA)
	var z: float = -x.P * 0.62
	bl(x, Vector3(-w * 0.2, 0, z), w * 0.55, x.P * 0.34, 3.6, ["AA", "j", ".", "j"], {par = "pedra", volta = false})
	tel(x, Vector3(-w * 0.2, 3.6, z), w * 0.55, x.P * 0.34, "duas")
	chamine(x, Vector3(w * 0.22, 0, z - 3.0), 11.0, 1.1)
	x.m.torno("tijolo_velho", Vector3(w * 0.36, 0, z - 2.6), [Vector2(1.7, 0), Vector2(1.7, 1.6), Vector2(1.1, 2.6), Vector2(0.4, 3.0), Vector2(0, 3.0)], 12)
	for s in [-1, 1]:
		muro(x, Vector3(s * (x.W / 2 - 0.2), 0, -p), Vector3(s * (x.W / 2 - 0.2), 0, -x.P + 0.3), 2.8, "pedra", Color.WHITE)
	muro(x, Vector3(-x.W / 2, 0, -x.P + 0.2), Vector3(x.W / 2, 0, -x.P + 0.2), 2.8, "pedra", Color.WHITE)
static func _secretaria(x: Dictionary) -> void: # tijolo e pedra, corpo central saliente, pátio com material de obra
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.4; var p: float = x.P * 0.5; var o := Vector3(0, 0, -2.4); var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.4}; base(x, o, w, p, 0.7); torre(x, o, w, p, 2, 4.2, [[lados(w, 2.6), "jjj", "jjjj", "jjj"]], op); tel(x, o + Vector3(0, 8.4, 0), w, p, "quatro", {cob = "ardosia", inc = 0.7})
	var q := o + Vector3(0, 0, 1.3); torre(x, q, 6.0, 2.2, 2, 4.4, [["P", ".", "-", "."], ["jbj", ".", "-", "."]], {c = x.c, par = "reboco"}); frontao(x, q + Vector3(0, 8.9, 0), 6.2, 1.8, PEDRA, "cal", 2.0); escada(x, q, 4.0, 0.5); for s in [-1, 1]: for y in [0, 1]: x.m.caixa("cantaria", q + Vector3(s * 2.8, y * 4.4 + 0.3, 0.06), Vector3(0.5, 3.8, 0.3), PEDRA, "fde")
	var z: float = o.z - p - 1.5; if x.P + z > 4: carga(x, Vector3(-w * 0.25, 0, z - 1.5), 8); x.m.torno("areia", Vector3(w * 0.2, 0, z - 2.0), [Vector2(2.0, 0), Vector2(0.7, 1.1), Vector2(0, 1.4)], 12); pilha(x, Vector3(w * 0.36, 0, z - 2.0), 4.0, 3)
static func pilha(x: Dictionary, o: Vector3, L: float, n: int, giro := 0.0) -> void: # toras empilhadas
	var m: Malha = x.m; var t0 := m.T; m.T = t0 * Transform3D(Basis(Vector3.UP, giro), o); var R := 0.24
	for j in n: for i in n - j: var y := R + j * R * 1.75; var z := (i - (n - j - 1) / 2.0) * R * 2.05; var a: float = -L / 2 + x.r.randf_range(-0.2, 0.2); m.tubo("casca", [Vector3(a, y, z), Vector3(a + L, y, z)], [R, R * 0.9], 5 if x.lg else 8, [Color(0.75, 0.6, 0.46), Color(0.75, 0.6, 0.46)]); for s in [0, 1]: m.quad("tabua", Vector3(a + L * s, y - R * 0.7, z + (R * 0.7 if s else -R * 0.7)), Vector3(a + L * s, y - R * 0.7, z - (R * 0.7 if s else -R * 0.7)), Vector3(a + L * s, y + R * 0.7, z - (R * 0.7 if s else -R * 0.7)), Vector3(a + L * s, y + R * 0.7, z + (R * 0.7 if s else -R * 0.7)), Color(2.2, 1.8, 1.3))
	m.T = t0
static func _forum(x: Dictionary) -> void: # templo da justiça
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 2.0; var p: float = x.P - 6.5; var o := Vector3(0, 0, -5.2); base(x, o, w, p, 0.8, "cantaria"); torre(x, o, w, p, 2, 4.4, [[lados(w, 3.0, "j", "P"), "jjjj", "jjjjjj", "jjjj"]], {par = "cantaria", c = Color.WHITE}); plat(x, o + Vector3(0, 8.8, 0), w, p, 1.0); portico(x, o, w * 0.42, 8.8, 6, 3.0); cupula(x, o + Vector3(0, 8.9, -p * 0.5), minf(4.0, p * 0.3), "metal", Color("#8a9a94"), 1.6)
	for s in [-1, 1]: x.m.caixa("cantaria", Vector3(s * w * 0.27, 0, -1.2), Vector3(1.4, 1.0, 1.4), PEDRA); figura(x, Vector3(s * w * 0.27, 1.0, -1.2))
static func figura(x: Dictionary, o: Vector3, c := Color("#c9c4b6"), e := 1.0) -> void: # estátua de criação própria: figura de pé, com manto
	if not x.cx: x.m.torno("cantaria", o, [Vector2(0.45, 0), Vector2(0.42, 0.5), Vector2(0.28, 1.3), Vector2(0.36, 1.75), Vector2(0.12, 2.05), Vector2(0.1, 2.12), Vector2(0.17, 2.28), Vector2(0.13, 2.46), Vector2(0, 2.52)].map(func(v): return v * e), 7 if x.lg else 12, c); x.m.barra("cantaria", o + Vector3(0.25, 1.65, 0) * e, o + Vector3(0.6, 2.35, 0.2) * e, 0.13 * e, c)
static func _palacio(x: Dictionary) -> void: # corpo longo, alas, cúpula e jardim com grade
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "saibro" if Materiais.M.has("saibro") else "cais", Vector3.ZERO, 6.0, x.P * 0.4, Color.WHITE, 0.08); var w: float = x.W - 3.0; var p := 12.0; var o := Vector3(0, 0, -x.P * 0.36); var op := {par = "reboco", arco = 0.5}
	base(x, o, w, p, 0.9, "cantaria"); torre(x, o, w, p, 2, 5.0, [[lados(w, 2.9, "j", "P"), "jjjj", lados(w, 3.4), "jjjj"], [lados(w, 2.9, "b"), "jjjj", lados(w, 3.4), "jjjj"]], op); plat(x, o + Vector3(0, 10.0, 0), w, p, 1.2); portico(x, o, 11.0, 10.0, 6, 3.2); cupula(x, o + Vector3(0, 10.1, -p / 2), 4.4, "metal", Color("#7fa394"), 2.4)
	for s in [-1, 1]: var q := Vector3(s * (w / 2 - 3.4), 0, o.z + 1.6); torre(x, q, 6.8, 2.4, 2, 5.0, [["jj", "j", "-", "j"], ["bb", "j", "-", "j"]], op); plat(x, q + Vector3(0, 10.0, 0), 6.8, 2.4, 1.2); frontao(x, q + Vector3(0, 10.5, 0.1), 4.6, 1.5, BRANCO, "cal")
	for s in [-1, 1]:
		grade(x, Vector3(s * 2.6, 0, -0.4), Vector3(s * (x.W / 2 - 0.4), 0, -0.4), 2.2)
		for k in 3:
			arvo(x, Vector3(s * (5.5 + k * (w * 0.14)), 0, -4.4), 5.5 + k % 2, 1)
		bandeira(x, Vector3(s * 4.2, 0, -2.0), 9.0, Color("#3f7a5a") if s < 0 else Color("#3a5a8a"))
	if x.P > 28: bl(x, Vector3(0, 0, o.z - p), w * 0.36, x.P + o.z - p - 1.0, 6.0, [".", "jjj", "jjj", "jjj"], op); tel(x, Vector3(0, 6.0, o.z - p), w * 0.36, x.P + o.z - p - 1.0, "frente")
static func _prefeitura(x: Dictionary) -> void: # eclética, com torre do relógio e escadaria
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.6; var p: float = x.P - 7.0; var o := Vector3(0, 0, -4.6); var op := {arco = 0.5}; base(x, o, w, p, 1.0, "cantaria"); torre(x, o, w, p, 2, 4.8, [[lados(w, 2.9, "j", "P"), "jjjj", "jjjjj", "jjjj"], [lados(w, 2.9, "b"), "jjjj", "jjjjj", "jjjj"]], op); tel(x, o + Vector3(0, 9.6, 0), w, p, "quatro", {cob = "ardosia", inc = 0.8}); plat(x, o + Vector3(0, 9.6, 0.3), w, 0.6, 0.9)
	var q := o + Vector3(0, 0, 1.6); torre(x, q, 5.4, 5.4, 2, 4.8, [["P", "j", "-", "j"], ["bb", "j", "-", "j"]], op); torrao(x, o + Vector3(0, 9.6, -1.1), 5.0, 8.4, "bico"); escada(x, q, 6.6, 0.9); x.m.caixa("cantaria", q + Vector3(0, 4.6, 0.7), Vector3(5.6, 0.25, 1.5), PEDRA); Casas.guarda(x, q + Vector3(0, 4.85, 1.35), 5.4)
	for s in [-1, 1]: var c := Vector3(s * (w / 2 - 2.0), 0, o.z + 0.6); torre(x, c, 4.0, 1.4, 2, 4.8, [["j", ".", "-", "."], ["b", ".", "-", "."]], op); frontao(x, c + Vector3(0, 9.8, 0), 4.2, 1.5, BRANCO, "cal", 1.4); arvo(x, Vector3(s * w * 0.26, 0, -1.6), 4.0); bandeira(x, Vector3(s * 5.0, 0, -1.2), 9.0, Color("#3f7a5a") if s < 0 else Color("#a63a2a"))
static func _minind(x: Dictionary) -> void: # tijolo, mansarda e engrenagem
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.4; var p: float = x.P - 4.0; var o := Vector3(0, 0, -2.4); var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.5}; base(x, o, w, p, 0.9, "cantaria"); torre(x, o, w, p, 3, 4.2, [[lados(w, 2.8, "j", "P"), "jjjj", "jjjjj", "jjjj"], [lados(w, 2.8), "jjjj", "jjjjj", "jjjj"]], op); mansarda(x, o + Vector3(0, 12.6, 0), w, p, 3.4)
	for s in [-1, 0, 1]: var q := o + Vector3(s * (w / 2 - 2.6), 0, 0.5); for k in [-1, 1]: x.m.caixa("cantaria", q + Vector3(k * 2.3, 0, -0.1), Vector3(0.6, 12.6, 0.5), PEDRA, "fde")
	var g := o + Vector3(0, 14.0, 0.7); x.m.caixa("cantaria", g + Vector3(0, -1.6, -0.4), Vector3(4.6, 3.6, 0.6), PEDRA); engrenagem(x, g + Vector3(0, 0.2, 0), 1.2); escada(x, o, 4.2, 0.7)
static func engrenagem(x: Dictionary, o: Vector3, R: float) -> void:
	var m: Malha = x.m; if x.cx: return
	for k in 12: var a := TAU * k / 12; var b := TAU * (k + 1) / 12; m.barra("ferro", o + Vector3(cos(a), sin(a), 0) * R * 0.8, o + Vector3(cos(b), sin(b), 0) * R * 0.8, R * 0.22, Color("#8a6a34")); m.barra("ferro", o + Vector3(cos(a), sin(a), 0) * R * 0.85, o + Vector3(cos(a), sin(a), 0) * R * 1.08, R * 0.2, Color("#8a6a34")); if k % 3 == 0: m.barra("ferro", o, o + Vector3(cos(a), sin(a), 0) * R * 0.8, R * 0.14, Color("#8a6a34"))
static func mansarda(x: Dictionary, o: Vector3, w: float, p: float, h: float) -> void: # telhado íngreme de ardósia com janelas
	var m: Malha = x.m; var e := 0.9; var A := [Vector3(-w / 2, 0, 0), Vector3(w / 2, 0, 0), Vector3(w / 2, 0, -p), Vector3(-w / 2, 0, -p)]; var B := [Vector3(-w / 2 + e, h, -e), Vector3(w / 2 - e, h, -e), Vector3(w / 2 - e, h, -p + e), Vector3(-w / 2 + e, h, -p + e)]
	for k in 4: var j := (k + 1) % 4; m.quad("ardosia", o + A[k], o + A[j], o + B[j], o + B[k])
	m.quad("zinco", o + B[0], o + B[1], o + B[2], o + B[3]); friso(x, o + Vector3(0, h + 0.1, -e), w - 2 * e, p - 2 * e, 0.2, PEDRA); if x.cx: return
	var n := int(w / 3.2); for i in n: var q := o + Vector3(-w / 2 + w * (i + 0.5) / n, 0.4, 0.05); m.caixa("cal", q + Vector3(0, 0, -0.6), Vector3(1.5, 2.0, 1.4), BRANCO, "fdec"); m.pano("vidro_antigo", q.x - 0.45, q.y + 0.35, q.x + 0.45, q.y + 1.6, q.z + 0.12, Color(0.4, 0.55, 0.5)); m.torno("cal", q + Vector3(0, 2.0, 0), [Vector2(0.8, 0), Vector2(0.5, 0.35), Vector2(0, 0.45)], 8, BRANCO)
static func _mincom(x: Dictionary) -> void: # esquina arredondada com cúpula, lojas em arco no térreo
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.4; var p: float = x.P - 3.0; var o := Vector3(0, 0, -1.8); var op := {par = "cantaria", c = Color.WHITE, arco = 0.5}; bl(x, o, w, p, 5.0, [lados(w - 5, 3.2, "A") + ".", "jjjj", "jjjjj", "jjjj"], op); friso(x, o + Vector3(0, 5.0, 0), w, p, 0.4); torre(x, o + Vector3(0, 5.0, 0), w, p, 2, 4.2, [[lados(w, 2.8, "b"), "jjjj", "jjjjj", "jjjj"], [lados(w, 2.8), "jjjj", "jjjjj", "jjjj"]], op); plat(x, o + Vector3(0, 13.4, 0), w, p, 1.1)
	for s in [-1, 1]: var q := o + Vector3(s * (w / 2 - 1.6), 0, -1.4); x.m.torno("cantaria", q, [Vector2(2.9, 0), Vector2(2.9, 13.4), Vector2(3.3, 13.6), Vector2(3.3, 14.0), Vector2(2.9, 14.0)], 10 if x.lg else 24, Color("#efe6d6")); cupula(x, q + Vector3(0, 14.0, 0), 2.8, "metal", Color("#7fa394"), 1.0); if not x.cx: for a in 3: for y in 3: var g: float = (a - 1) * 0.62 + s * 0.3; x.m.caixa("vidro_antigo", q + Vector3(sin(g) * 2.75, 1.2 + y * 4.5, cos(g) * 2.75), Vector3(1.1, 2.5, 0.5), Color(0.35, 0.55, 0.5), "f")
	figura(x, o + Vector3(0, 14.6, 0.1), PEDRA, 1.2); x.m.caixa("cantaria", o + Vector3(0, 13.4, -0.1), Vector3(4.2, 1.4, 0.7), PEDRA)

# ================================================================ ensino e cultura
static func _escola(x: Dictionary) -> void:
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.6; var p: float = minf(x.P - 2.6, 7.6); var o := Vector3(0, 0, -2.2); var h := 4.2
	if x.ano < 1890: # aula régia: uma sala comprida, sino e duas entradas
		base(x, o, w, p, 0.5); bl(x, o, w, p, h, ["jpjjjpj", "jj", "jjjjj", "jj"], {folhas = true}); tel(x, o + Vector3(0, h, 0), w, p, "quatro"); for s in [-1, 1]: x.m.caixa("cantaria", o + Vector3(s * 0.9, h - 0.2, 0.1), Vector3(0.3, 2.4, 0.4), PEDRA)
		x.m.caixa("cantaria", o + Vector3(0, h + 2.1, 0.1), Vector3(2.3, 0.25, 0.5), PEDRA); sino(x, o + Vector3(0, h + 1.2, 0.1), 0.36)
	else: # grupo escolar: porão alto, corpo central e duas alas
		h = 4.6; base(x, o, w, p, 1.0); bl(x, o + Vector3(0, 0.6, 0), w, p, h, [lados(w, 2.2, "j"), "jjj", "jjjjj", "jjj"], {arco = 0.5}); friso(x, o + Vector3(0, h + 0.6, 0), w, p, 0.4); tel(x, o + Vector3(0, h + 0.6, 0), w, p, "quatro"); var q := o + Vector3(0, 0, 0.9); bl(x, q + Vector3(0, 0.6, 0), 5.2, 1.4, h + 1.0, ["P", ".", "-", "."], {}); frontao(x, q + Vector3(0, h + 1.8, 0), 5.6, 1.6, BRANCO, "cal", 1.6); escada(x, q, 3.0, 0.7); letreiro(x, q + Vector3(0, h + 0.7, 0.12), 3.6, 0.5, Color("#5a4420"))
	bandeira(x, Vector3(-x.W * 0.44, 0, -0.8), 6.5); arvo(x, Vector3(x.W * 0.43, 0, -1.2), 3.8); if x.P > 9.5 and not x.lg: for k in 2: x.m.barra("tabua", Vector3(x.W * 0.3 + k * 0.6, 0.45, -0.9), Vector3(x.W * 0.3 + k * 0.6, 0.45, -0.3), 0.3, Color(1.5, 1.3, 1.0), 0.08)
static func _liceu(x: Dictionary) -> void: # planta em U, dois andares, relógio e pátio
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.4; var pa := 7.0; var o := Vector3(0, 0, -x.P + pa + 1.0); var op := {arco = 0.45}; var la: float = x.P - pa - 2.2
	base(x, o, w, pa, 0.7); torre(x, o, w, pa, 2, 4.4, [[lados(w, 2.8, "j", "P"), "jj", "jjjjjj", "jj"], [lados(w, 2.8), "jj", "jjjjjj", "jj"]], op); tel(x, o + Vector3(0, 8.8, 0), w, pa, "duas")
	for s in [-1, 1]: var q := Vector3(s * (w / 2 - 3.4), 0, -1.0); base(x, q, 6.8, la, 0.7); torre(x, q, 6.8, la, 2, 4.4, [["jj", "jjj", "-", "jjj"]], op); tel(x, q + Vector3(0, 8.8, 0), 6.8, la + 1.0, "frente")
	torrao(x, o + Vector3(0, 8.4, -1.4), 3.8, 5.0, "bico"); escada(x, o, 4.4, 0.6); x.m.torno("cantaria", Vector3(0, 0, -5.0), [Vector2(1.6, 0), Vector2(1.6, 0.5), Vector2(1.3, 0.5), Vector2(1.3, 0.3), Vector2(0.3, 0.3), Vector2(0.2, 1.3), Vector2(0.6, 1.5), Vector2(0, 1.55)], 16, PEDRA); for s in [-1, 1]: arvo(x, Vector3(s * 5.0, 0, -4.0), 4.6)
static func _universidade(x: Dictionary) -> void: # campus: reitoria com torre, duas alas e gramado
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "cais", Vector3.ZERO, 5.0, x.P * 0.5, Color.WHITE, 0.08); var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.5}; var o := Vector3(0, 0, -x.P + 13.0); var w: float = x.W - 2.0; base(x, o, w, 11.0, 0.8, "cantaria"); torre(x, o, w, 11.0, 2, 4.6, [[lados(w, 3.0, "j", "P"), "jjj", lados(w, 3.4), "jjj"], [lados(w, 3.0), "jjj", lados(w, 3.4), "jjj"]], op); tel(x, o + Vector3(0, 9.2, 0), w, 11.0, "quatro"); portico(x, o, 8.0, 9.0, 4, 2.6); torrao(x, o + Vector3(0, 9.0, -5.5), 5.4, 11.0, "cupula", {par = "tijolo_velho", c = Color.WHITE})
	var la: float = x.P - 15.0; for s in [-1, 1]: var q := Vector3(s * (w / 2 - 4.0), 0, -1.6); base(x, q, 8.0, la, 0.7); torre(x, q, 8.0, la, 2, 4.4, [["jj", "jjjjj", "jj", "jjjjj"]], op); tel(x, q + Vector3(0, 8.8, 0), 8.0, la, "frente")
	for s in [-1, 1]: for k in 2: arvo(x, Vector3(s * 7.0, 0, -5.0 - k * 7.0), 6.0 + k)
static func _teatro(x: Dictionary) -> void: # foyer em arcos, salão nobre, caixa cênica alta atrás
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W * 0.68; var o := Vector3(0, 0, -3.6); var p: float = x.P - 5.0; var op := {arco = 0.6}
	if x.ano < 1850: # casa da ópera
		w = x.W * 0.5; base(x, o, w, p, 0.5); torre(x, o, w, p, 2, 4.6, [["jPPPj", "jjj", ".", "jjj"], ["jjjjj", "jjj", ".", "jjj"]], {folhas = true, arco = 0.3}); tel(x, o + Vector3(0, 9.2, 0), w, p, "frente", {inc = 0.7}); x.m.torno("cantaria", o + Vector3(0, 10.6, 0.05), [Vector2(0.8, -0.05), Vector2(0.8, 0.05)], 16, PEDRA); piso(x, "paralelo", Vector3(0, 0.02, 0), x.W, 3.4); for s in [-1, 1]: arvo(x, Vector3(s * x.W * 0.38, 0, -x.P * 0.4), 5.6); return
	bl(x, o, w, 7.0, 5.2, ["AAAAA", "jj", "-", "jj"], {fundo = 3.0}); friso(x, o + Vector3(0, 5.2, 0), w, 7.0, 0.36); bl(x, o + Vector3(0, 5.2, 0), w, 7.0, 5.6, ["bbbbb", "jj", "-", "jj"], op); friso(x, o + Vector3(0, 10.8, 0), w, 7.0, 0.5); plat(x, o + Vector3(0, 10.8, 0), w, 7.0, 1.2); escada(x, o, w * 0.8, 0.6)
	for i in 6:
		col(x, o + Vector3(-w / 2 + 0.4 + (w - 0.8) * i / 5, 5.4, 0.35), 5.2, 0.28, BRANCO)
	x.m.caixa("cantaria", o + Vector3(0, 5.15, 0.6), Vector3(w, 0.25, 1.3), PEDRA)
	Casas.guarda(x, o + Vector3(0, 5.4, 1.15), w - 0.3)
	frontao(x, o + Vector3(0, 11.2, 0.35), w * 0.5, 2.3, BRANCO, "cal")
	bl(x, o + Vector3(0, 0, -7.0), w, p - 7.0, 10.0, ["-", "jjj", ".", "jjj"], op); cupula(x, o + Vector3(0, 10.4, -8.0), minf(5.4, w * 0.24), "telha_solta", Color("#c8a24a"), 2.0); x.m.caixa("cal", o + Vector3(0, 9.9, -p + 3.0), Vector3(w * 0.72, 5.0, 6.0), x.c, "fdet"); tel(x, o + Vector3(0, 14.9, -p + 6.0), w * 0.72, 6.0, "duas", {cob = "zinco"}); tel(x, o + Vector3(0, 10.0, -7.0), w, p - 13.0, "duas", {inc = 0.35, cob = "zinco"})
	for s in [-1, 1]: figura(x, o + Vector3(s * w * 0.42, 12.0, -0.2), PEDRA); arvo(x, Vector3(s * x.W * 0.43, 0, -x.P * 0.35), 6.5, 1); arvo(x, Vector3(s * x.W * 0.43, 0, -x.P * 0.7), 6.0, 1)
static func _museu(x: Dictionary) -> void: # palacete com rotunda envidraçada e jardim de esculturas
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "cais", Vector3.ZERO, 7.0, 5.0, Color.WHITE, 0.08); var w: float = x.W - 2.0; var p: float = x.P - 6.6; var o := Vector3(0, 0, -5.2); var op := {arco = 0.6}; base(x, o, w, p, 0.9, "cantaria"); bl(x, o, w, p, 6.4, [lados(w, 3.2, "j", "P"), "jjj", "jjjjj", "jjj"], op); friso(x, o + Vector3(0, 6.4, 0), w, p, 0.5); plat(x, o + Vector3(0, 6.4, 0), w, p, 1.1); portico(x, o, 7.0, 6.6, 4, 2.6); cupula(x, o + Vector3(0, 6.5, -p / 2), minf(4.6, p * 0.38), "vidro_alto", Color(0.4, 0.55, 0.5), 2.0)
	for s in [-1, 1]: x.m.caixa("cantaria", Vector3(s * w * 0.32, 0, -2.4), Vector3(1.2, 0.9, 1.2), PEDRA); arvo(x, Vector3(s * w * 0.44, 0, -2.0), 4.4)
	figura(x, Vector3(-w * 0.32, 0.9, -2.4), Color("#5a6a5a")); if not x.cx: x.m.torno("metal", Vector3(w * 0.32, 0.9, -2.4), [Vector2(0.4, 0), Vector2(0.7, 0.8), Vector2(0.2, 1.5), Vector2(0.5, 2.1), Vector2(0, 2.6)], 14, Color("#8a6a4a"))
static func _biblioteca(x: Dictionary) -> void: # janelões altos entre colunas e claraboia
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.6; var p: float = x.P - 5.0; var o := Vector3(0, 0, -3.8); base(x, o, w, p, 1.0, "cantaria"); bl(x, o + Vector3(0, 0.8, 0), w, p, 8.6, [lados(w, 3.4, "J", "P"), "JJJ", "JJJJ", "JJJ"], {par = "cantaria", c = Color.WHITE, arco = 0.95}); friso(x, o + Vector3(0, 9.4, 0), w, p, 0.6); plat(x, o + Vector3(0, 9.4, 0), w, p, 1.0); var n := maxi(3, int((w - 0.3) / 3.4)); if n % 2 == 0: n -= 1
	for i in n + 1:
		col(x, o + Vector3(-w / 2 + 0.15 + (w - 0.3) * i / n, 0.8, 0.45), 8.4, 0.32)
	x.m.caixa("cantaria", o + Vector3(0, 9.0, 0.45), Vector3(w + 0.8, 0.6, 1.1), PEDRA)
	escada(x, o + Vector3(0, 0, 0.6), 5.0, 0.8)
	x.m.torno("vidro_alto", o + Vector3(0, 9.5, -p / 2), [Vector2(minf(w, p) * 0.3, 0), Vector2(minf(w, p) * 0.3, 0.8), Vector2(0, 3.0)], 4, Color(0.4, 0.55, 0.5))
	for s in [-1, 1]:
		figura(x, Vector3(s * 3.6, 0.6, -1.6))
		x.m.caixa("cantaria", Vector3(s * 3.6, 0, -1.6), Vector3(1.1, 0.6, 1.1), PEDRA)
static func _cinema(x: Dictionary) -> void: # marquise acesa, letreiro vertical e caixa da sala
	var w: float = x.W - 0.8; var p: float = x.P - 1.0; var o := Vector3(0, 0, -0.8); var c := Color(Casas.cor(x.r, ["#e8c9a0", "#c9dcd2", "#e6b8a8", "#d8cfe0", "#ead9a0"]), 0.9); bl(x, o, w, p, 4.2, ["vPPPv", ".", ".", "."], {par = "parede", c = c, antiga = false}); x.m.caixa("parede" if not x.cx else "cal", o + Vector3(0, 4.2, -p / 2), Vector3(w, 6.4, p), c, "fdetc")
	for k in 3:
		x.m.caixa("cal", o + Vector3(0, 10.4 + k * 0.7, -0.6 - k * 0.1), Vector3(w * (0.7 - k * 0.2), 0.75, 1.0), c.lightened(0.15))
	for k in 7:
		x.m.caixa("cal", o + Vector3((k - 3) * w * 0.075, 5.4, 0.12), Vector3(0.36, 5.6 - absf(k - 3) * 0.7, 0.3), BRANCO, "fdec")
	x.m.caixa("cal", o + Vector3(0, 3.9, 1.4), Vector3(w * 0.86, 0.7, 2.8), Color("#a8322a")); if not x.cx: for k in int(w / 0.6): x.m.caixa("luz", o + Vector3(-w * 0.42 + k * 0.58, 3.95, 2.82), Vector3(0.2, 0.16, 0.06), Color.WHITE, "fdc")
	x.m.caixa("cal", o + Vector3(w * 0.36, 4.8, 0.9), Vector3(0.5, 7.4, 1.8), Color("#a8322a")); if not x.lg: for k in 6: x.m.caixa("luz", o + Vector3(w * 0.36, 5.2 + k * 1.15, 0.9), Vector3(0.56, 0.7, 1.1), Color.WHITE, "de")
	for s in [-1, 1]: letreiro(x, o + Vector3(s * w * 0.36 - (0.8 if s > 0 else 0.0), 1.0, 0.1), 1.3, 1.8, Color("#2f6f9a") if s < 0 else Color("#c8a23a"))
static func deco(x: Dictionary, o: Vector3, w: float, p: float, n: int, _nome := "", c := Color("#e9dcc0")) -> float: # corpo de cantos curvos e faixas
	var h := 3.5; var cc := Color(c, 0.9); for a in n: bl(x, o + Vector3(0, a * h, 0), w, p, h, [("ff.P.ff" if a == 0 else "fffffff"), "fff", "jjjj", "fff"], {par = "parede", c = cc, antiga = false}); if not x.cx: x.m.caixa("cal", o + Vector3(0, a * h + h * 0.8, 0.1), Vector3(w + 0.2, 0.14, 0.4), BRANCO, "fdecb")
	plat(x, o + Vector3(0, n * h, 0), w, p, 0.8, cc, false); for s in [-1, 1]: x.m.torno("parede" if not x.cx else "cal", o + Vector3(s * (w / 2 - 0.1), 0, -0.5), [Vector2(0.7, 0), Vector2(0.7, n * h + 0.8), Vector2(0, n * h + 0.8)], 6 if x.lg else 14, cc)
	for k in 3: x.m.caixa("cal", o + Vector3(0, 0.0 if k else 3.0, 0.15 + 0.0), Vector3(3.4 - k * 0.9, n * h + 1.0 + k * 1.1, 0.5 + k * 0.2), cc.lightened(0.1 * k), "fdec") if k else null
	return n * h

# ================================================================ saúde
static func _botica(x: Dictionary) -> void:
	var w: float = minf(x.W - 0.6, 10.4); var p: float = x.P - 0.8; var o := Vector3(0, 0, -0.4); base(x, o, w, p, 0.4); bl(x, o, w, p, 3.6, ["jPj", "j", "j", "j"], {folhas = true}); friso(x, o + Vector3(0, 3.6, 0), w, p, 0.2); bl(x, o + Vector3(0, 3.6, 0), w, p, 3.3, ["bbb", "j", "jj", "j"], {folhas = true}); tel(x, o + Vector3(0, 6.9, 0), w, p, "duas")
	x.m.barra("ferro", o + Vector3(w * 0.4, 3.9, 0), o + Vector3(w * 0.4, 3.9, 1.3), 0.06, FERRO); x.m.torno("aluminio", o + Vector3(w * 0.4, 3.0, 1.0), [Vector2(0.16, 0), Vector2(0.12, 0.2), Vector2(0.26, 0.4), Vector2(0.34, 0.8), Vector2(0.28, 0.8), Vector2(0, 0.5)], 12, Color("#b08a3a")); x.m.barra("aluminio", o + Vector3(w * 0.4, 3.6, 1.0), o + Vector3(w * 0.4 + 0.3, 4.2, 1.1), 0.07, Color("#b08a3a"))
	if not x.lg: for k in 5: var q := o + Vector3(-w * 0.42 + k * 0.5, 0.05, 0.35); x.m.torno("telha_solta", q, [Vector2(0.12, 0), Vector2(0.17, 0.26), Vector2(0.14, 0.26), Vector2(0, 0.22)], 8, Color("#c9764a")); Casas.planta(x, q + Vector3(0, 0.22, 0), 0.4)
static func _hospital(x: Dictionary) -> void:
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.6; var o := Vector3(0, 0, -4.4); var p: float = x.P - 6.0
	if x.nv == 0: # santa casa: capela no meio, enfermarias dos lados
		var la := (w - 8.0) / 2; for s in [-1, 1]: var q := o + Vector3(s * (4.0 + la / 2), 0, 0); base(x, q, la, p * 0.6, 0.6); torre(x, q, la, p * 0.6, 2, 4.0, [[lados(la, 2.6), "jj", "jjj", "jj"]], {folhas = false}); tel(x, q + Vector3(0, 8.0, 0), la, p * 0.6, "duas")
		var g := Igreja.receita(int(x.d.semente), {torres = 1, larg = 5.6, torre = 2.6, fundo = p - 1.5, h = 8.6, cor = Color(x.c, 1), cupula = "bulbo"}); g.longe = x.lg; if x.lg: g.sombra = true
		var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(), o + Vector3(-1.0, 0, 0.9)); Igreja.constroi(x.m, g); x.m.T = t0
	else: # hospital geral: três pavilhões ligados
		var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.4}; base(x, o, w, 7.0, 0.7); torre(x, o, w, 7.0, 2, 4.2, [[lados(w, 2.6, "j", "P"), "jj", lados(w, 2.8), "jj"], [lados(w, 2.6), "jj", lados(w, 2.8), "jj"]], op); tel(x, o + Vector3(0, 8.4, 0), w, 7.0, "duas"); frontao(x, o + Vector3(0, 8.4, 0.3), 6.0, 2.2, BRANCO, "cal", 2.0); cruzv(x, o + Vector3(0, 9.2, 0.4), 1.2)
		for s in [-1, 0, 1]: var q := o + Vector3(s * (w / 2 - 3.2), 0, -7.0); torre(x, q, 6.0, p - 7.0, 2, 4.2, [["-", "jjj", "jj", "jjj"]], op); tel(x, q + Vector3(0, 8.4, 1.0), 6.0, p - 6.0, "frente")
		x.m.caixa("cantaria", o + Vector3(0, 3.6, 1.6), Vector3(5.0, 0.24, 3.2), PEDRA); for s in [-1, 1]: col(x, o + Vector3(s * 2.1, 0, 2.8), 3.6, 0.2, BRANCO)
	for s in [-1, 1]: arvo(x, Vector3(s * w * 0.4, 0, -1.8), 4.6); arvo(x, Vector3(s * w * 0.22, 0, -1.8), 4.0)
static func _asilo(x: Dictionary) -> void: # casa em L com varanda, horta e banco à sombra
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); var w: float = x.W - 1.6; var o := Vector3(0, 0, -x.P * 0.36); var p := 7.0; base(x, o, w, p, 0.6); bl(x, o + Vector3(0, 0.4, 0), w, p, 3.8, [lados(w, 2.5, "j", "p"), "jj", "jjjj", "jj"], {folhas = true}); tel(x, o + Vector3(0, 4.2, 0), w, p, "quatro"); Casas.varanda(x, o + Vector3(0, 0.2, 0), w * 0.9, 2.2, 3.1, 7, {mat = "cal", c = BRANCO})
	var la: float = x.P + o.z - p - 0.6; if la > 3: bl(x, o + Vector3(-w / 2 + 3.4, 0.2, -p), 6.8, la, 3.6, ["-", "jj", "jj", "jj"]); tel(x, o + Vector3(-w / 2 + 3.4, 3.8, -p + 1.0), 6.8, la + 1.0, "frente")
	muro(x, Vector3(-x.W / 2 + 0.3, 0, -0.3), Vector3(-1.6, 0, -0.3), 1.0); muro(x, Vector3(1.6, 0, -0.3), Vector3(x.W / 2 - 0.3, 0, -0.3), 1.0); arvo(x, Vector3(-w * 0.32, 0, -3.4), 5.4); arvo(x, Vector3(w * 0.36, 0, -3.0), 4.2); x.m.caixa("cal", o + Vector3(0, 5.0, 0.2), Vector3(0.14, 1.5, 0.14), BRANCO); x.m.caixa("cal", o + Vector3(0, 5.9, 0.2), Vector3(0.8, 0.14, 0.14), BRANCO)
static func _faculdade(x: Dictionary) -> void: # medicina: pórtico, alas longas, anfiteatro redondo atrás
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 1.4; var p := 9.0; var o := Vector3(0, 0, -5.0); var op := {arco = 0.5}; base(x, o, w, p, 0.9, "cantaria"); torre(x, o, w, p, 2, 4.6, [[lados(w, 2.8, "j", "P"), "jjj", lados(w, 3.2), "jjj"], [lados(w, 2.8), "jjj", lados(w, 3.2), "jjj"]], op); plat(x, o + Vector3(0, 9.2, 0), w, p, 1.0); portico(x, o, 8.4, 9.2, 4, 2.8)
	var R: float = minf(5.6, (x.P - 15.0) * 0.5 + 2.0); var q := o + Vector3(0, 0, -p - R * 0.5); x.m.torno("reboco" if not x.cx else "cal", q, [Vector2(R, 0), Vector2(R, 9.4), Vector2(R + 0.3, 9.5), Vector2(R + 0.3, 9.9), Vector2(R, 9.9)], 10 if x.lg else 26, x.c); cupula(x, q + Vector3(0, 9.6, 0), R * 0.95, "metal", Color("#8a9a94"), 0.6)
	for s in [-1, 1]: arvo(x, Vector3(s * w * 0.36, 0, -2.2), 6.0, 1); figura(x, Vector3(s * 5.6, 0.7, -1.6)); x.m.caixa("cantaria", Vector3(s * 5.6, 0, -1.6), Vector3(1.1, 0.7, 1.1), PEDRA)
static func _clinica(x: Dictionary) -> void:
	piso(x, "cais", Vector3.ZERO, x.W, x.P); var w: float = x.W - 2.0; var p: float = x.P - 5.4; var o := Vector3(0, 0, -3.4)
	if x.ano < 1920: base(x, o, w, p, 0.7); bl(x, o, w, p, 4.4, [lados(w, 2.6, "j", "P"), "jjj", "jjjj", "jjj"], {arco = 0.4}); friso(x, o + Vector3(0, 4.4, 0), w, p, 0.4); tel(x, o + Vector3(0, 4.4, 0), w, p, "quatro"); frontao(x, o + Vector3(0, 4.7, 0.2), 6.0, 2.0, BRANCO, "cal", 2.4); cruzv(x, o + Vector3(0, 5.5, 0.3), 1.0); escada(x, o, 3.0, 0.5)
	else: deco(x, o, w, p, 2, "", Color("#dfe6e0")); cruzv(x, o + Vector3(0, 7.6, 0.7), 1.4)
	for s in [-1, 1]: arvo(x, Vector3(s * w * 0.38, 0, -1.6), 3.8)
static func _maternidade(x: Dictionary) -> void: # curva, varandas floridas e jardim
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "cais", Vector3.ZERO, 4.0, 5.0, Color.WHITE, 0.08); var w: float = x.W - 2.6; var p: float = x.P - 7.0; var o := Vector3(0, 0, -4.8); var c := Color("#e8c9c4")
	if x.ano < 1925: base(x, o, w, p, 0.7); torre(x, o, w, p, 2, 4.2, [[lados(w, 2.7, "j", "P"), "jjj", "jjjj", "jjj"], [lados(w, 2.7, "b"), "jjj", "jjjj", "jjj"]], {c = Color(c, 0.9), arco = 0.45, par = "reboco"}); plat(x, o + Vector3(0, 8.4, 0), w, p, 0.9); frontao(x, o + Vector3(0, 8.8, 0.2), 5.0, 1.6, BRANCO, "cal"); x.m.caixa("cantaria", o + Vector3(0, 4.05, 0.6), Vector3(w * 0.9, 0.2, 1.2), PEDRA); Casas.guarda(x, o + Vector3(0, 4.25, 1.1), w * 0.9)
	else: deco(x, o, w, p, 3, "", c)
	cruzv(x, o + Vector3(w * 0.4, 7.4, 0.5), 1.0, Color("#c8607a"))
	for s in [-1, 1]:
		arvo(x, Vector3(s * w * 0.32, 0, -2.0), 4.0)
	Praca._moitas(x.m, w, 1.0, 5) if not x.lg else null
static func _pesquisa(x: Dictionary) -> void: # laboratório de tijolo com duas torrinhas e estufa
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "cais", Vector3.ZERO, 4.0, 5.0, Color.WHITE, 0.08); var w: float = x.W * 0.66; var o := Vector3(-x.W * 0.12, 0, -4.8); var p: float = minf(x.P - 6.4, 11.0); var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.5}; base(x, o, w, p, 0.8, "cantaria"); torre(x, o, w, p, 3, 4.0, [[lados(w, 2.6, "j", "P"), "jjj", "jjjj", "jjj"], [lados(w, 2.6), "jjj", "jjjj", "jjj"]], op); plat(x, o + Vector3(0, 12.0, 0), w, p, 0.9)
	for s in [-1, 1]: torrao(x, o + Vector3(s * (w / 2 - 1.6), 0, -1.2), 3.8, 15.0, "bico", {par = "tijolo_velho", c = Color.WHITE, relogio = false, cob = "cal", cc = Color("#7fa394")})
	var q := Vector3(x.W * 0.36, 0, -6.0); estufa(x, q, x.W * 0.22, minf(x.P - 8.0, 12.0)); arvo(x, Vector3(x.W * 0.40, 0, -2.4), 4.0); arvo(x, Vector3(-x.W * 0.42, 0, -2.0), 4.6)
static func estufa(x: Dictionary, o: Vector3, w: float, p: float) -> void: # ferro e vidro
	var m: Malha = x.m; var h := 2.6; var N := 8; m.caixa("tijolo_velho", o + Vector3(0, -0.2, -p / 2), Vector3(w, 0.9, p), Color.WHITE, "fdet"); var P := []; for k in N + 1: var a := PI * k / N; P.append(Vector2(-cos(a) * w / 2, h + sin(a) * w * 0.42))
	P.push_front(Vector2(-w / 2, 0.7)); P.append(Vector2(w / 2, 0.7))
	for k in P.size() - 1: var a: Vector2 = P[k]; var b: Vector2 = P[k + 1]; m.quad("vidro_alto", o + Vector3(a.x, a.y, -p), o + Vector3(a.x, a.y, 0), o + Vector3(b.x, b.y, 0), o + Vector3(b.x, b.y, -p), Color(0.3, 0.55, 0.5)); m.tri("vidro_alto", o + Vector3(a.x, a.y, 0), o + Vector3(0, 0.7, 0), o + Vector3(b.x, b.y, 0), Vector3.BACK, Color(0.3, 0.55, 0.5)); m.tri("vidro_alto", o + Vector3(a.x, a.y, -p), o + Vector3(0, 0.7, -p), o + Vector3(b.x, b.y, -p), Vector3.FORWARD, Color(0.3, 0.55, 0.5))
	if x.lg: return
	var n := int(p / 1.6); for i in n + 1: for k in P.size() - 1: var a: Vector2 = P[k]; var b: Vector2 = P[k + 1]; var z := -p * i / n; m.barra("ferro", o + Vector3(a.x, a.y, z), o + Vector3(b.x, b.y, z), 0.09, BRANCO)
	for k in P: m.barra("ferro", o + Vector3(k.x, k.y, 0.02), o + Vector3(k.x, k.y, -p), 0.06, BRANCO)

# ================================================================ segurança
static func _delegacia(x: Dictionary) -> void:
	var w: float = x.W - 5.6; var p: float = x.P - 2.2; var o := Vector3(-x.W / 2 + w / 2 + 0.5, 0, -1.4); piso(x, "cais", Vector3.ZERO, x.W, x.P); base(x, o, w, p, 0.7); var op := {arco = 0.35}
	if x.ano < 1930: torre(x, o, w, p, 2, 3.9, [["xxPxx", "xx", "xxx", "xx"], ["jjjjj", "jj", "jjj", "jj"]], op); tel(x, o + Vector3(0, 7.8, 0), w, p, "quatro"); frontao(x, o + Vector3(0, 7.9, 0.2), 4.4, 1.5, BRANCO, "cal", 2.0)
	else: deco(x, o, w, p, 2, "", Color("#d8d4c4"))
	for s in [-1, 1]: x.m.barra("ferro", o + Vector3(s * 1.7, 2.6, 0), o + Vector3(s * 1.7, 2.6, 0.7), 0.06, FERRO); x.m.torno("luz", o + Vector3(s * 1.7, 2.7, 0.7), [Vector2(0.08, 0), Vector2(0.2, 0.15), Vector2(0.16, 0.45), Vector2(0, 0.5)], 8)
	letreiro(x, o + Vector3(0, 3.3, 0.16), 4.0, 0.55, Color("#1f3a5c")); bandeira(x, Vector3(x.W / 2 - 4.4, 0, -0.8), 7.0); muro(x, Vector3(o.x + w / 2, 0, -2.0), Vector3(x.W / 2 - 0.3, 0, -2.0), 2.2); if x.ano > 1912: veic(x, "fordinho" if x.ano < 1955 else "carro0", Vector3(x.W / 2 - 2.4, 0.1, -1.0), PI, Color("#23303c"))
static func _prisao(x: Dictionary) -> void: # muralha com guaritas e pavilhões em cruz
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var h := 5.2; var mt := "pedra" if x.ano < 1930 else "concreto"; var X: float = x.W / 2 - 1.2; var Z: float = x.P - 1.2; muro(x, Vector3(-X, 0, -1.2), Vector3(-3.4, 0, -1.2), h, mt, Color.WHITE, 0.6); muro(x, Vector3(3.4, 0, -1.2), Vector3(X, 0, -1.2), h, mt, Color.WHITE, 0.6); muro(x, Vector3(X, 0, -1.2), Vector3(X, 0, -Z), h, mt, Color.WHITE, 0.6); muro(x, Vector3(X, 0, -Z), Vector3(-X, 0, -Z), h, mt, Color.WHITE, 0.6); muro(x, Vector3(-X, 0, -Z), Vector3(-X, 0, -1.2), h, mt, Color.WHITE, 0.6)
	bl(x, Vector3(0, 0, -0.4), 7.4, 5.0, 7.0, ["xgx", "x", "g", "x"], {par = mt, c = Color.WHITE}); plat(x, Vector3(0, 7.0, -0.4), 7.4, 5.0, 0.9, PEDRA, false); for s in [-1, 1]: guarita(x, Vector3(s * X, h, -1.2)); guarita(x, Vector3(s * X, h, -Z))
	var c := Vector3(0, 0, -x.P * 0.56); var op := {arco = 0.2}; for g in 4: var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, g * PI / 2 + PI / 4), c); var L: float = minf(x.W, x.P) * 0.34; torre(x, Vector3(0, 0, -2.0), 5.4, L, 2, 3.4, [["-", "xxxx", "x", "xxxx"]], op); tel(x, Vector3(0, 6.8, -2.0), 5.4, L, "frente"); x.m.T = t0
	x.m.torno(mt, c, [Vector2(4.0, 0), Vector2(4.0, 9.0), Vector2(4.4, 9.2), Vector2(4.4, 9.6)], 8, Color.WHITE); x.m.torno("telha", c + Vector3(0, 9.6, 0), [Vector2(4.6, 0), Vector2(0, 2.4)], 8, Color(0.92, 0.84, 0.8))
static func guarita(x: Dictionary, o: Vector3) -> void:
	x.m.torno("cal", o, [Vector2(0.9, -0.8), Vector2(1.05, 0), Vector2(1.05, 1.0), Vector2(0.95, 1.0)], 8, BRANCO)
	for k in 4:
		var a := k * PI / 2 + PI / 4
		x.m.barra("cal", o + Vector3(cos(a) * 0.95, 1.0, sin(a) * 0.95), o + Vector3(cos(a) * 0.95, 2.2, sin(a) * 0.95), 0.16, BRANCO)
	x.m.torno("cal", o + Vector3(0, 2.2, 0), [Vector2(1.25, 0), Vector2(1.25, 0.15), Vector2(0.4, 0.9), Vector2(0, 1.1)], 8, BRANCO)
static func _bombeiros(x: Dictionary) -> void:
	piso(x, "paralelo", Vector3.ZERO, x.W, x.P)
	if x.nv == 0: # brigada de baldes: telheiro, poço e baldes na parede
		var w: float = x.W * 0.55; var o := Vector3(-x.W * 0.18, 0, -1.4); var p: float = x.P - 2.6; bl(x, o, w, p, 3.2, ["AA.", "j", ".", "j"], {volta = false}); tel(x, o + Vector3(0, 3.2, 0), w, p, "duas"); if not x.lg: for k in 6: x.m.torno("tabua", o + Vector3(w * 0.22 + (k % 3) * 0.6, 1.1 + (k / 3) * 0.7, 0.2), [Vector2(0.14, 0), Vector2(0.2, 0.34), Vector2(0.17, 0.34), Vector2(0, 0.1)], 9, Color(1.6, 1.0, 0.7))
		var q := Vector3(x.W * 0.32, 0, -x.P * 0.5)
		x.m.torno("pedra", q, [Vector2(1.2, 0), Vector2(1.2, 0.95), Vector2(0.85, 0.95), Vector2(0.85, 0.3), Vector2(0, 0.3)], 16)
		for s in [-1, 1]:
			x.m.barra("tabua", q + Vector3(s * 1.1, 0, 0), q + Vector3(s * 1.1, 2.6, 0), 0.16, Color(1.3, 1.1, 0.9))
		x.m.barra("tabua", q + Vector3(-1.3, 2.5, 0), q + Vector3(1.3, 2.5, 0), 0.14, Color(1.3, 1.1, 0.9))
		tel(x, q + Vector3(0, 2.6, 0.9), 2.8, 1.8, "duas", {cob = "palha"})
		x.m.torno("aluminio", Vector3(x.W * 0.1, 3.0, -1.0), [Vector2(0.4, 0), Vector2(0.2, 0.5), Vector2(0, 0.55)], 10, Color("#a07a3a"))
		x.m.barra("tabua", Vector3(x.W * 0.1, 0, -1.0), Vector3(x.W * 0.1, 3.6, -1.0), 0.14, Color(1.3, 1.1, 0.9))
	else: # corpo de bombeiros: três portões vermelhos e torre de mangueiras
		var w: float = x.W - 5.0; var o := Vector3(-2.2, 0, -1.8); var p: float = x.P - 2.6; var op := {par = "tijolo_velho", c = Color.WHITE, arco = 0.6, portao = Color("#a8281c")}; bl(x, o, w, p, 4.6, ["ggg", "j", "jjj", "j"], op); friso(x, o + Vector3(0, 4.6, 0), w, p, 0.3); bl(x, o + Vector3(0, 4.6, 0), w, p, 3.6, [lados(w, 2.3), "jj", "jjj", "jj"], op); friso(x, o + Vector3(0, 8.2, 0), w, p, 0.4); plat(x, o + Vector3(0, 8.2, 0), w, p, 0.8, PEDRA, false); torrao(x, Vector3(x.W / 2 - 2.6, 0, -4.2), 3.8, 14.0, "sineira", {par = "tijolo_velho", c = Color.WHITE, relogio = false}); letreiro(x, o + Vector3(0, 4.35, 0.2), 6.0, 0.55, Color("#a8281c"))
		if x.ano > 1912: veic(x, "caminhao_velho" if x.ano < 1957 else "caminhao", Vector3(-2.2, 0.1, 0.4), PI / 2, Color("#b02a1c"))
static func _quartel(x: Dictionary) -> void: # portão com duas torres, pátio e alojamentos
	piso(x, "terra", Vector3.ZERO, x.W, x.P); var X: float = x.W / 2 - 0.6; for s in [-1, 1]: var t := Vector3(s * 3.4, 0, -1.6); bl(x, t + Vector3(0, 0, 1.2), 2.8, 2.8, 7.4, ["x", ".", ".", "."], {}); x.m.caixa("cantaria", t + Vector3(0, 7.4, -0.2), Vector3(3.3, 0.3, 3.3), PEDRA); if not x.cx: for a in 4: for b in 2: x.m.caixa("cal", t + Vector3((a % 2 * 2 - 1) * 1.2, 7.7, (b * 2 - 1) * 1.2 - 0.2), Vector3(0.7, 0.7, 0.7), x.c)
	for s in [-1, 1]: muro(x, Vector3(s * 4.8, 0, -1.4), Vector3(s * X, 0, -1.4), 2.8, "reboco", x.c); muro(x, Vector3(s * X, 0, -1.4), Vector3(s * X, 0, -x.P + 0.5), 2.8, "reboco", x.c)
	bl(x, Vector3(0, 0, -0.8), 4.0, 1.6, 6.0, ["A", ".", "A", "."], {fundo = 9.0}); frontao(x, Vector3(0, 6.1, -0.7), 4.4, 1.3, BRANCO, "cal", 1.6); var w: float = x.W - 2.4; var p := 7.0; var o := Vector3(0, 0, -x.P + p + 0.8); base(x, o, w, p, 0.6); torre(x, o, w, p, 2, 3.7, [[lados(w, 2.7, "j", "P"), "jj", "jjjjj", "jj"], [lados(w, 2.7), "jj", "jjjjj", "jj"]], {}); tel(x, o + Vector3(0, 7.4, 0), w, p, "duas")
	var la: float = x.P - p - 6.0; if la > 3: bl(x, Vector3(-X + 2.8, 0, -4.0), 5.0, la, 3.4, [".", "jpj", ".", "."], {}); tel(x, Vector3(-X + 2.8, 3.4, -4.0), 5.0, la, "frente"); bandeira(x, Vector3(2.0, 0, -x.P * 0.42), 10.0); for s in [0, 1]: Obras.canhao(x, Vector3(4.6 + s * 3.0, 0.1, -x.P * 0.36), -PI / 2)
static func _posto(x: Dictionary) -> void: # guarda de esquina
	var o := Vector3(0, 0, -1.6); piso(x, "cais", Vector3.ZERO, x.W - 2.0, x.P); if x.ano < 1955: base(x, o, 5.6, 4.6, 0.4); bl(x, o, 5.6, 4.6, 3.2, ["jpj", "j", "j", "j"], {folhas = true}); tel(x, o + Vector3(0, 3.2, 0), 5.6, 4.6, "quatro")
	else: bl(x, o, 5.6, 4.6, 3.0, ["VpV", "V", ".", "V"], {par = "parede", c = Color("#eef0ee"), antiga = false}); x.m.caixa("concreto", o + Vector3(0, 3.0, -1.8), Vector3(7.4, 0.3, 6.6), Color(1.1, 1.1, 1.1)); x.m.caixa("pintada", o + Vector3(0, 2.62, 0.05), Vector3(5.7, 0.34, 0.12), Color("#1f4f8a"))
	x.m.torno("luz", o + Vector3(0, 3.3 if x.ano >= 1955 else 5.0, -0.4), [Vector2(0.14, 0), Vector2(0.22, 0.2), Vector2(0, 0.42)], 8); bandeira(x, Vector3(4.2, 0, -1.2), 6.0); if x.ano > 1950: veic(x, "carro0", Vector3(-4.0, 0.1, -3.4), PI / 2, Color("#e9ecee"))
static func _telefone(x: Dictionary) -> void: # central com azulejo, poste de fios no telhado
	var w: float = x.W - 1.4; var p: float = x.P - 1.6; var o := Vector3(0, 0, -0.8); if x.ano < 1930: base(x, o, w, p, 0.6); torre(x, o, w, p, 2, 4.2, [[lados(w, 2.6, "j", "P"), "jj", "jjj", "jj"], [lados(w, 2.6), "jj", "jjj", "jj"]], {par = "azulejo", c = Color.WHITE, arco = 0.4}); plat(x, o + Vector3(0, 8.4, 0), w, p, 0.9)
	else: deco(x, o, w, p, 3, "", Color("#c9d4d8"))
	var y := 8.6 if x.ano < 1930 else 11.0
	for s in [-1, 1]:
		var q := o + Vector3(s * w * 0.28, y, -p * 0.5)
		x.m.barra("tabua" if x.ano < 1930 else "ferro", q, q + Vector3(0, 5.0, 0), 0.2, Color(1.2, 1.0, 0.8))
		for k in 4:
			x.m.barra("tabua" if x.ano < 1930 else "ferro", q + Vector3(0, 2.4 + k * 0.7, -1.1), q + Vector3(0, 2.4 + k * 0.7, 1.1), 0.1, Color(1.2, 1.0, 0.8))
			if not x.lg:
				for j in 5:
					x.m.torno("cal", q + Vector3(0, 2.46 + k * 0.7, -1.0 + j * 0.5), [Vector2(0.05, 0), Vector2(0.06, 0.12), Vector2(0, 0.14)], 5, BRANCO)
				if s < 0:
					x.m.barra("ferro", q + Vector3(0, 2.5 + k * 0.7, 0.5), q + Vector3(w * 0.56, 2.5 + k * 0.7, 0.5), 0.02, FERRO)
	letreiro(x, o + Vector3(0, 3.7, 0.16), 5.0, 0.55, Color("#23404a")); if not x.lg: x.m.caixa("pintada", o + Vector3(-w * 0.44, 0.05, 1.1), Vector3(0.9, 2.3, 0.9), Color("#b8322a"), "fdetc"); x.m.caixa("vidro_antigo", o + Vector3(-w * 0.44, 0.7, 1.1), Vector3(0.94, 1.3, 0.7), Color(0.4, 0.55, 0.5), "de")

# ================================================================ religião e ensino dos padres
static func _convento(x: Dictionary) -> void: _claustro(x, 2, "bulbo")
static func _colegio(x: Dictionary) -> void: _claustro(x, 1, "agulha")
static func _claustro(x: Dictionary, torres: int, cup: String) -> void: # igreja de um lado, claustro com arcos do outro
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "cais", Vector3.ZERO, x.W, 3.4, Color.WHITE, 0.08); var g := Igreja.receita(int(x.d.semente), {torres = torres, larg = 6.4, torre = 2.9, fundo = minf(x.P - 9.0, 20.0), h = 9.4, cor = Color(x.c, 1), cupula = cup, trim = "cantaria"}); g.longe = x.lg; if x.lg: g.sombra = true
	var iw := 6.4 + 2.9 * torres; var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(), Vector3(-x.W / 2 + iw / 2 + 0.6, 0, -3.0)); if not x.cx: Igreja.constroi(x.m, g)
	else: Familias.simples(x.m, {classe = Igreja, d = g, w = iw, p = g.fundo}, false)
	x.m.T = t0; var w: float = x.W - iw - 1.6; var X: float = x.W / 2 - 0.5 - w / 2; var p: float = x.P - 5.0; var o := Vector3(X, 0, -3.6); var e := 4.6; var op := {folhas = true}
	base(x, o, w, e, 0.6); torre(x, o, w, e, 2, 3.6, [[lados(w, 2.7, "x", "p"), "j", lados(w, 3.0, "A"), "j"], [lados(w, 2.7), "j", lados(w, 3.0), "j"]], op); tel(x, o + Vector3(0, 7.2, 0), w, e, "duas")
	var f := o + Vector3(0, 0, -p + e); torre(x, f, w, e, 2, 3.6, [[lados(w, 3.0, "A"), "j", "jjj", "j"], [lados(w, 3.0), "j", "jjj", "j"]], op); tel(x, f + Vector3(0, 7.2, 0), w, e, "duas"); var q := o + Vector3(w / 2 - e / 2, 0, -e); var la := p - 2 * e; torre(x, q, e, la, 2, 3.6, [["-", "jjj", "-", "AAA"], ["-", "jjj", "-", "jjj"]], op); tel(x, q + Vector3(0, 7.2, 0.8), e, la + 1.6, "frente")
	x.m.torno("cantaria", o + Vector3(-e / 2, 0, -p / 2), [Vector2(1.3, 0), Vector2(1.3, 0.9), Vector2(1.0, 0.9), Vector2(1.0, 0.4), Vector2(0, 0.4)], 8, PEDRA); arvo(x, o + Vector3(-w * 0.32, 0, -p * 0.38), 3.6); arvo(x, o + Vector3(-w * 0.3, 0, -p * 0.62), 4.2)

# ================================================================ do século XX em diante
static func moderno(x: Dictionary, k: String) -> void: # versão moderna dos serviços: lâmina sobre pilotis, bloco baixo e marca própria de cada um
	var W: float = x.W; var P: float = x.P; var m: Malha = x.m; var r: RandomNumberGenerator = x.r; var n: int = {"prefeitura": 5, "hospital": 5, "universidade": 4, "faculdade": 4, "forum": 4, "secretaria": 4, "maternidade": 4, "pesquisa": 3, "liceu": 3, "clinica": 2, "biblioteca": 2, "museu": 2, "teatro": 2, "correio": 2}.get(k, 2); if P < 12: n = mini(n, 2)
	var cor := Color(Casas.cor(r, ["#f2f1ec", "#e6e2d6", "#dfe6e6", "#efe6d6"]), 0.92); var viva := Color({"escola": "#d9a83f", "liceu": "#c96f4a", "hospital": "#c0392b", "clinica": "#3f8a7a", "maternidade": "#c8607a", "bombeiros": "#b02a1c", "delegacia": "#1f4f8a", "correio": "#d9b23f"}.get(k, "#3f6f8a")); var op := {par = "parede" if k not in ["museu", "teatro", "forum"] else "concreto", c = cor, antiga = false, friso = false}
	piso(x, "concreto", Vector3.ZERO, W, P, Color(1.05, 1.05, 1.03)); piso(x, "grama", Vector3(W * 0.36, 0, -0.6), W * 0.24, P * 0.4, Color(0.85, 0.95, 0.75), 0.1)
	match k:
		"museu", "teatro": # volume cego que paira sobre o térreo de vidro
			var w := W * 0.8; var o := Vector3(-W * 0.04, 0, -P * 0.24); var p := P * 0.62; bl(x, o + Vector3(0, 0, -1.4), w * 0.76, p - 2.8, 3.8, ["VVVV", "VV", "VVV", "VV"], op); m.caixa("concreto", o + Vector3(0, 3.8, -p / 2), Vector3(w, 5.4, p), Color(1.15, 1.14, 1.1), "fdetb"); piso(x, "concreto", o + Vector3(0, 9.15, 0), w, p, Color(1.0, 1.0, 1.0), 0.05); m.quad("vidro_alto", o + Vector3(-w * 0.42, 5.0, 0.04), o + Vector3(-w * 0.1, 5.0, 0.04), o + Vector3(-w * 0.1, 8.2, 0.04), o + Vector3(-w * 0.42, 8.2, 0.04), Color(0.4, 0.55, 0.5))
			if k == "teatro": m.caixa("concreto", o + Vector3(w * 0.12, 9.2, -p * 0.62), Vector3(w * 0.5, 5.0, p * 0.4), Color(1.1, 1.08, 1.04), "fdetc")
			else: for i in 4: m.quad("vidro_alto", o + Vector3(-w * 0.4 + i * w * 0.21, 9.2, -p * 0.2), o + Vector3(-w * 0.26 + i * w * 0.21, 9.2, -p * 0.2), o + Vector3(-w * 0.26 + i * w * 0.21, 10.8, -p * 0.8), o + Vector3(-w * 0.4 + i * w * 0.21, 10.8, -p * 0.8), Color(0.4, 0.55, 0.5))
			for s in [-1, 1]: m.quad("concreto", o + Vector3(s * w * 0.46 - 0.4, 0, -0.8), o + Vector3(s * w * 0.46 + 0.4, 0, -0.8), o + Vector3(s * w * 0.5, 3.9, 0), o + Vector3(s * w * 0.4, 3.9, 0), Color(1.1, 1.1, 1.08))
			Praca._escultura(m) if not x.lg else null
		"biblioteca": # brises verticais e laje solta
			var w := W * 0.84; var o := Vector3(0, 0, -P * 0.2); var p := P * 0.7; for a in 3: bl(x, o + Vector3(0, a * 3.6, 0), w, p, 3.6, ["VVVV", "VVV", "VVV", "VVV"], op)
			m.caixa("concreto", o + Vector3(0, 10.8, -p / 2), Vector3(w + 4.0, 0.5, p + 4.0), Color(1.15, 1.15, 1.12)); if not x.cx: for i in int(w / (2.4 if x.lg else 0.9)): m.caixa("madeira", o + Vector3(-w / 2 + (i + 0.5) * (2.4 if x.lg else 0.9), 0.4, 0.7), Vector3(0.1, 10.0, 0.6), Color(1.3, 1.1, 0.9), "fdet")
		"bombeiros": veic(x, "caminhao", Vector3(-W * 0.2, 0.1, 0.2), -PI / 2, viva); bl(x, Vector3(-W * 0.1, 0, -2.0), W * 0.74, P - 2.8, 5.0, ["ggg", ".", "ff", "."], op.merged({portao = viva}, true)); plat(x, Vector3(-W * 0.1, 5.0, -2.0), W * 0.74, P - 2.8, 0.6, viva, false); m.caixa("concreto", Vector3(W * 0.36, 0, -4.0), Vector3(2.6, 13.0, 2.6), Color(1.1, 1.1, 1.1), "fdetc"); letreiro(x, Vector3(-W * 0.1, 4.9, -1.85), 6.0, 0.6, viva)
		_:
			var h := 3.4; var w := W * (0.92 if P < 12 else 0.86); var p := minf(P * 0.42, 11.0) if P > 14 else P - 3.0; var o := Vector3(0, 0, -P * 0.42 if P > 14 else -2.0); var pil := P > 14 and n > 3
			if pil: bl(x, o + Vector3(-w * 0.16, 0, -1.6), w * 0.5, p - 3.2, h + 0.6, ["VVVV", "V", "VVVV", "V"], op); for i in 6: for z in 2: m.torno("concreto", o + Vector3(-w / 2 + 0.8 + (w - 1.6) * i / 5, 0, -0.9 - z * (p - 1.8)), [Vector2(0.34, 0), Vector2(0.34, h + 0.6)], 6 if x.lg else 12, Color(1.15, 1.15, 1.12))
			for a in range(1 if pil else 0, n):
				var y := a * h + (0.6 if pil else 0.0); bl(x, o + Vector3(0, y, 0), w, p, h, ["fffPfff" if a == 0 else ("cccccc" if k in ["escola", "liceu", "universidade"] and a % 2 else "ffffff"), "." if n > 2 else "ff", "ffffff", "." if n > 2 else "ff"], op); m.caixa("concreto", o + Vector3(0, y - 0.1, -p / 2), Vector3(w + 0.7, 0.24, p + 0.9), Color(1.15, 1.15, 1.12), "fdetcb")
			var tp := n * h + (0.6 if pil else 0.0); plat(x, o + Vector3(0, tp, 0), w, p, 0.8, viva if k in ["delegacia", "correio", "asilo"] else cor, false); if P <= 14: letreiro(x, o + Vector3(0, h - 0.5, 0.6), w * 0.3, 0.7, viva); m.caixa("concreto", o + Vector3(0, h - 0.6, 0.9), Vector3(w * 0.36, 0.2, 1.8), Color(1.15, 1.15, 1.12)); m.caixa("concreto", o + Vector3(w * 0.3, tp, -p * 0.5), Vector3(w * 0.16, 2.6, p * 0.5), Color(1.1, 1.1, 1.08), "fdetc")
			for s in [-1, 1]: m.caixa("parede" if not x.cx else "cal", o + Vector3(s * (w / 2 + 0.2), 0 if not pil else h + 0.4, -p / 2), Vector3(0.5, tp + 0.9 - (0 if not pil else h + 0.4), p + 0.8), viva if s > 0 and k in ["escola", "liceu", "clinica", "hospital", "maternidade"] else cor, "fdetc")
			if P > 14: # bloco baixo na frente, com marquise
				var q := Vector3(-W * 0.18, 0, -P * 0.10); bl(x, q, W * 0.46, P * 0.26, 3.6, ["VVPVV", "V", ".", "V"], op); m.caixa("concreto", q + Vector3(0, 3.6, -P * 0.13 + 0.8), Vector3(W * 0.5, 0.35, P * 0.26 + 2.4), Color(1.15, 1.15, 1.12)); letreiro(x, q + Vector3(0, 3.95, 1.5), W * 0.2, 0.8, viva)
			if k in ["hospital", "clinica", "maternidade"]: cruzv(x, o + Vector3(w * 0.40, tp - 0.4, 0.3), 1.9, viva)
			if k == "prefeitura": m.torno("cal", Vector3(W * 0.33, 0, -P * 0.2), [Vector2(P * 0.17, 0), Vector2(P * 0.21, 4.2), Vector2(P * 0.2, 4.4), Vector2(0, 4.6)], 12 if x.lg else 30, BRANCO); bandeira(x, Vector3(W * 0.12, 0, -1.4), 11.0)
			if k == "escola": m.quad("asfalto", Vector3(W * 0.1, 0.12, -0.5), Vector3(W * 0.46, 0.12, -0.5), Vector3(W * 0.46, 0.12, -1.8), Vector3(W * 0.1, 0.12, -1.8), viva)
	arvo(x, Vector3(W * 0.40, 0, -1.6), 4.6); arvo(x, Vector3(-W * 0.44, 0, -1.4), 3.8); if x.ano > 1955 and P > 14: for i in 3: veic(x, "carro" + str(i), Vector3(W * 0.12 + i * 2.6, 0.1, -2.6), PI / 2, Casas.cor(r, ["#d9dcdd", "#a33a30", "#3d5a78", "#2b2f33"]))
static func _pred(x: Dictionary, o: Vector3, w: float, p: float, n: int, fx: Dictionary) -> void: # prédio de apartamentos ou de escritórios, com a receita de predio.gd
	var c := maxi(3, int((w - 0.4) / 3.8)); var cols: Array = fx.get("cols", ["janela", "varanda", "janela"]); var c2 := []; for i in c: c2.append(cols[i % cols.size()])
	var d := {pav = n, mod = (w - 0.6) / c, cols = c2, d = p, forma = "caixa", desalinho = false, prof = 1.0}; d.merge(fx, true); d.cols = c2; var q := Predio.receita(int(x.d.semente) + int(o.x) * 3 + int(o.z), d); if x.lg: q.longe = true; q.sombra = true
	var t0 = x.m.T; x.m.T = t0 * Transform3D(Basis(Vector3.UP, fx.get("giro", 0.0)), o); if x.cx: Familias.simples(x.m, {classe = Predio, d = q, w = w, p = p}, true)
	else: Predio.constroi(x.m, q)
	x.m.T = t0
static func _centro(x: Dictionary) -> void: # duas lâminas, praça elevada e rampa
	piso(x, "concreto", Vector3.ZERO, x.W, x.P, Color(1.08, 1.08, 1.05)); _pred(x, Vector3(-x.W * 0.2, 0, -x.P * 0.42), x.W * 0.5, 11.0, 10, {cols = ["janela"], rev = "parede", cor = Color("#eceae2"), terreo = "saguao"}); _pred(x, Vector3(x.W * 0.30, 0, -x.P * 0.30), x.W * 0.28, 12.0, 6, {cols = ["janela"], rev = "concreto", terreo = "saguao"})
	x.m.caixa("concreto", Vector3(-x.W * 0.12, 0, -x.P * 0.14), Vector3(x.W * 0.44, 0.9, x.P * 0.16), Color(1.15, 1.15, 1.12))
	x.m.caixa("espelho", Vector3(-x.W * 0.12, 0.9, -x.P * 0.14), Vector3(x.W * 0.40, 0.04, x.P * 0.12), Color.WHITE, "c")
	for k in 3:
		bandeira(x, Vector3(x.W * 0.16 + k * 1.6, 0, -1.2), 10.0, [Color("#3f7a5a"), Color("#3a5a8a"), Color("#c8a23a")][k])
	for s in [-1, 1]:
		arvo(x, Vector3(s * x.W * 0.44, 0, -3.0), 6.0, 1)
static func _regional(x: Dictionary) -> void: # torre de leitos, bloco de emergência e heliponto
	piso(x, "asfalto", Vector3.ZERO, x.W, x.P); piso(x, "grama", Vector3(-x.W * 0.38, 0, -0.6), x.W * 0.2, x.P * 0.3, Color(0.85, 0.95, 0.75), 0.1); var op := {par = "parede", c = Color("#f0f2f0"), antiga = false, friso = false}; var o := Vector3(-x.W * 0.06, 0, -x.P * 0.46); for a in 7: bl(x, o + Vector3(0, a * 3.4, 0), x.W * 0.72, 12.0, 3.4, ["ffffffff", "ff", "ffffffff", "ff"], op); if not x.cx: x.m.caixa("cal", o + Vector3(0, a * 3.4 - 0.05, -6.0), Vector3(x.W * 0.72 + 0.5, 0.2, 12.5), Color("#9fc4c8") if a % 3 == 0 else BRANCO)
	plat(x, o + Vector3(0, 23.8, 0), x.W * 0.72, 12.0, 0.7, BRANCO, false); x.m.torno("asfalto", o + Vector3(-x.W * 0.2, 24.6, -6.0), [Vector2(5.4, 0), Vector2(5.4, 0.3), Vector2(0, 0.3)], 24); for q in [[-1.2, 0, 0.6, 4.0], [1.2, 0, 0.6, 4.0], [0, 0, 2.4, 0.6]]: x.m.caixa("cal", o + Vector3(-x.W * 0.2 + q[0], 24.92, -6.0 + q[1]), Vector3(q[2], 0.03, q[3]), BRANCO, "c")
	var e := Vector3(x.W * 0.16, 0, -x.P * 0.16)
	bl(x, e, x.W * 0.56, x.P * 0.3, 4.6, ["VVVgVV", "f", ".", "f"], op.merged({portao = Color("#c0392b")}, true))
	plat(x, e + Vector3(0, 4.6, 0), x.W * 0.56, x.P * 0.3, 0.6, Color("#c0392b"), false)
	x.m.caixa("concreto", e + Vector3(x.W * 0.05, 4.2, 2.4), Vector3(9.0, 0.35, 4.8), Color(1.15, 1.15, 1.12))
	for s in [-1, 1]:
		x.m.barra("ferro", e + Vector3(x.W * 0.05 + s * 4.0, 0, 4.4), e + Vector3(x.W * 0.05 + s * 4.0, 4.2, 4.4), 0.2, BRANCO)
	cruzv(x, o + Vector3(x.W * 0.3, 21.5, 0.3), 2.8)
	veic(x, "caminhao", e + Vector3(x.W * 0.05, 0.1, 2.6), 0.0, Color("#f4f4f0"))
	for i in 4:
		veic(x, "carro%d" % (i % 3), Vector3(-x.W * 0.2 + i * 3.0, 0.1, -3.2), PI / 2, Casas.cor(x.r, ["#d9dcdd", "#a33a30", "#3d5a78", "#2b2f33"]))
static func _polotec(x: Dictionary) -> void: # pavilhões curvos de vidro com telhado verde em volta de um lago
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "concreto", Vector3.ZERO, 5.0, x.P * 0.9, Color(1.1, 1.1, 1.08), 0.09)
	for q in [[-x.W * 0.27, -x.P * 0.16, x.W * 0.42, 11.0, 3], [x.W * 0.27, -x.P * 0.10, x.W * 0.38, 10.0, 4], [0.0, -x.P * 0.62, x.W * 0.8, 11.0, 5]]:
		var o := Vector3(q[0], 0, q[1]); for a in int(q[4]): bl(x, o + Vector3(0, a * 3.8, 0), q[2], q[3], 3.8, ["VVVVV", "VV", "VVVVV", "VV"], {par = "concreto", c = Color(1.1, 1.1, 1.08), antiga = false}); x.m.caixa("cal", o + Vector3(0, a * 3.8 - 0.12, -q[3] / 2), Vector3(q[2] + 1.4, 0.28, q[3] + 1.6), BRANCO)
		var y: float = q[4] * 3.8; x.m.caixa("cal", o + Vector3(0, y, -q[3] / 2), Vector3(q[2] + 1.6, 0.5, q[3] + 1.8), BRANCO, "fdetb"); piso(x, "grama", o + Vector3(0, y + 0.42, 0.7), q[2] + 1.4, q[3] + 1.4, Color(0.8, 1.0, 0.7)); if not x.lg: for i in 4: x.m.quad("vidro_carro", o + Vector3(-q[2] * 0.4 + i * 2.4, y + 0.6, -2.0), o + Vector3(-q[2] * 0.4 + i * 2.4 + 2.0, y + 0.6, -2.0), o + Vector3(-q[2] * 0.4 + i * 2.4 + 2.0, y + 1.2, -4.0), o + Vector3(-q[2] * 0.4 + i * 2.4, y + 1.2, -4.0))
	x.m.torno("espelho", Vector3(0, 0.14, -x.P * 0.47), [Vector2(x.P * 0.10, 0), Vector2(0, 0.01)], 24); for k in 6: arvo(x, Vector3(-x.W * 0.44 + k * x.W * 0.176, 0, -x.P * 0.53 - (k % 2) * 1.2), 4.6 + k % 3)
static func _shopping(x: Dictionary) -> void: # caixa grande, entrada de vidro em curva e estacionamento
	piso(x, "asfalto", Vector3.ZERO, x.W, x.P); var c := Color(Casas.cor(x.r, ["#e6dcc8", "#d8d4cc", "#e0cfc0"]), 0.95); var o := Vector3(0, 0, -x.P * 0.34); var w: float = x.W - 1.6; var p: float = x.P * 0.64; var op := {par = "parede", c = c, antiga = false}; bl(x, o, w, p, 11.0, [".........", "..", "g.g", ".."], op); plat(x, o + Vector3(0, 11.0, 0), w, p, 1.2, c, false); for k in 4: x.m.caixa("aluminio", o + Vector3(-w * 0.36 + k * w * 0.22, 11.0, -p * 0.6), Vector3(4.0, 2.0, 3.0), Color("#c4c8ca"), "fdetc")
	var N := 10 if x.lg else 22; x.m.torno("vidro_alto", o + Vector3(0, 0, -1.0), [Vector2(8.0, 0), Vector2(8.0, 10.0), Vector2(6.0, 13.4), Vector2(0, 15.0)], N, Color(0.4, 0.55, 0.5)); x.m.torno("cal", o + Vector3(0, 4.0, -1.0), [Vector2(8.3, 0), Vector2(8.3, 0.5), Vector2(7.9, 0.5)], N, BRANCO); x.m.torno("cal", o + Vector3(0, 10.0, -1.0), [Vector2(8.3, 0), Vector2(8.3, 0.4), Vector2(7.9, 0.4)], N, BRANCO)
	for s in [-1, 1]:
		for k in 3:
			letreiro(x, o + Vector3(s * (12.0 + k * 5.0), 7.4, 0.1), 3.8, 1.5, [Color("#b8322a"), Color("#2f6f9a"), Color("#d9a83f"), Color("#3f8a5a"), Color("#6a3d8f"), Color("#23262a")][k + (3 if s > 0 else 0)])
		x.m.caixa("cal", o + Vector3(s * w * 0.32, 5.8, 0.06), Vector3(w * 0.34, 0.5, 0.2), Color("#b8322a"))
	if not x.cx: for i in int(w / 2.7): var X := -w / 2 + 1.4 + i * 2.7; x.m.caixa("cal", Vector3(X - 1.3, 0.055, -x.P * 0.11), Vector3(0.12, 0.01, 4.6), BRANCO, "c"); if x.r.randf() < 0.55: veic(x, "carro%d" % (i % 3), Vector3(X, 0.08, -x.P * 0.11), PI / 2, Casas.cor(x.r, Vida.CARROS))
	x.m.barra("ferro", Vector3(-w * 0.46, 0, -1.4), Vector3(-w * 0.46, 11.0, -1.4), 0.5, Color("#b9bec2")); letreiro(x, Vector3(-w * 0.46, 9.0, -1.2), 4.4, 2.4, Color("#b8322a"))
static func _edificio(x: Dictionary) -> void: # torre de escritórios com praça
	piso(x, "granito", Vector3.ZERO, x.W, x.P, Color(1.2, 1.2, 1.18)); var t: int = x.r.randi() % 3; if x.ano < 1980: t = 0
	_pred(x, Vector3(0, 0, -3.4), minf(x.W - 3.0, 20.0), minf(x.P - 5.0, 17.0), [15, 20, 24][t], [{cols = ["janela"], rev = "concreto", terreo = "saguao"}, {cols = ["pele"], rev = "granito", terreo = "saguao"}, {cols = ["pele", "pele", "cego"], rev = "granito", terreo = "saguao"}][t]); for s in [-1, 1]: arvo(x, Vector3(s * x.W * 0.42, 0, -1.6), 4.6); x.m.caixa("concreto", Vector3(s * x.W * 0.3, 0, -1.4), Vector3(3.0, 0.5, 0.7), Color(1.2, 1.2, 1.18))
static func _conjunto(x: Dictionary) -> void: # cinco lâminas iguais em cores alternadas, com quadra no meio
	piso(x, "grama", Vector3.ZERO, x.W, x.P, Color(0.85, 0.95, 0.75)); piso(x, "asfalto", Vector3(0, 0, -x.P * 0.44), x.W, 4.0, Color.WHITE, 0.08); var C := ["#e6d2a8", "#d8a58a", "#c3d0c0", "#d9dcdd", "#e0c0a0"]
	for k in 5: var a := k < 3; var o := Vector3(-x.W * 0.32 + (k if a else k - 3) * x.W * 0.32, 0, -1.6 if a else -x.P * 0.62); _pred(x, o, x.W * 0.27, 9.0, 6, {cols = ["janela", "janela", "cego"], rev = "parede", cor = Color(C[k]), terreo = "saguao"})
	piso(x, "concreto", Vector3(x.W * 0.32, 0, -x.P * 0.62), x.W * 0.26, 10.0, Color("#7f9a74"), 0.1); if not x.lg: for s in [-1, 1]: x.m.barra("ferro", Vector3(x.W * 0.32 + s * x.W * 0.12, 0, -x.P * 0.62 - 5.0), Vector3(x.W * 0.32 + s * x.W * 0.12, 3.0, -x.P * 0.62 - 5.0), 0.12, BRANCO)
	for k in 5: arvo(x, Vector3(-x.W * 0.46 + k * x.W * 0.22, 0, -x.P * 0.55), 4.0 + k % 2); veic(x, "carro%d" % (k % 3), Vector3(-x.W * 0.4 + k * x.W * 0.18, 0.1, -x.P * 0.47), 0.0, Casas.cor(x.r, Vida.CARROS))
static func _defesac(x: Dictionary) -> void: # sala de comando, antena, sirene e viaturas laranja
	piso(x, "asfalto", Vector3.ZERO, x.W, x.P); var op := {par = "parede", c = Color("#f0ece2"), antiga = false}; var o := Vector3(-x.W * 0.14, 0, -x.P * 0.34); bl(x, o, x.W * 0.64, x.P * 0.5, 4.2, ["ffPff", "ff", "fff", "ff"], op); plat(x, o + Vector3(0, 4.2, 0), x.W * 0.64, x.P * 0.5, 0.8, Color("#e07a2a"), false); bl(x, o + Vector3(0, 4.2, -2.0), x.W * 0.3, 6.0, 3.0, ["VVV", "VV", "VV", "VV"], op); x.m.caixa("concreto", o + Vector3(0, 7.2, -5.0), Vector3(x.W * 0.34, 0.3, 7.2), Color(1.1, 1.1, 1.1))
	mastro_ferro(x, Vector3(x.W * 0.36, 0, -x.P * 0.6), 20.0, 1.0, Color("#c0392b"))
	for g in 4:
		var a := g * PI / 2
		x.m.torno("pintada", Vector3(x.W * 0.12 + cos(a) * 0.5, 7.0, -x.P * 0.2 + sin(a) * 0.5), [Vector2(0.1, 0), Vector2(0.4, 0.5), Vector2(0.3, 0.5)], 8, Color("#e07a2a"))
	x.m.barra("ferro", Vector3(x.W * 0.12, 0, -x.P * 0.2), Vector3(x.W * 0.12, 7.4, -x.P * 0.2), 0.2, Color("#8d9396"))
	veic(x, "caminhao_velho" if x.ano < 1957 else "caminhao", Vector3(-x.W * 0.2, 0.1, -3.4), 0.0, Color("#e07a2a"))
	veic(x, "fordinho" if x.ano < 1957 else "carro2", Vector3(x.W * 0.22, 0.1, -3.4), 0.0, Color("#e07a2a"))
static func mastro_ferro(x: Dictionary, o: Vector3, h: float, w: float, c := Color("#c0392b"), pontas := true) -> void: # torre treliçada
	var m: Malha = x.m; var n := maxi(3, int(h / (6.0 if x.lg else 2.6))); var q := [[-1, -1], [1, -1], [1, 1], [-1, 1]]
	for k in n:
		var a := float(k) / n; var b := float(k + 1) / n; var ra := w * lerpf(1.0, 0.16, a); var rb := w * lerpf(1.0, 0.16, b); var cc := c if (k / maxi(1, n / 7)) % 2 == 0 else BRANCO
		for j in 4: var u := Vector3(q[j][0], 0, q[j][1]); var v := Vector3(q[(j + 1) % 4][0], 0, q[(j + 1) % 4][1]); m.barra("ferro", o + u * ra + Vector3(0, h * a, 0), o + u * rb + Vector3(0, h * b, 0), 0.05 * w + 0.07, cc); if not x.cx: m.barra("ferro", o + u * ra + Vector3(0, h * a, 0), o + v * rb + Vector3(0, h * b, 0), 0.03 * w + 0.04, cc); m.barra("ferro", o + u * rb + Vector3(0, h * b, 0), o + v * rb + Vector3(0, h * b, 0), 0.03 * w + 0.04, cc)
	if pontas: m.barra("ferro", o + Vector3(0, h, 0), o + Vector3(0, h * 1.14, 0), 0.1, BRANCO)

# ================================================================ palacetes e prédios de antes do elevador
static func _palacete(x: Dictionary) -> void:
	var w: float = minf(x.W - 0.3, 11.5); var rec: float = 1.7 if x.P > 8.5 else 0.9; var p: float = x.P - rec - 0.5; var o := Vector3(0, 0, -rec); var h := 4.0; var n: String = x.d.mod; var op := {arco = 0.45}; var dir: float = -1.0 if x.esp else 1.0
	piso(x, "cais", Vector3.ZERO, w + 0.2, rec + 0.1, Color.WHITE, 0.04); for s in [-1, 1]: grade(x, Vector3(s * 0.9, 0, -0.1), Vector3(s * w / 2, 0, -0.1), 1.6)
	match n:
		"Palacete eclético": # corpo saliente com frontão, varanda de um lado, balaústres
			base(x, o, w, p, 0.9, "cantaria"); torre(x, o, w, p, 2, h, [["j.Pj" if dir > 0 else "jP.j", "jj", "jjj", "jj"], ["jbbj", "jj", "jjj", "jj"]], op); plat(x, o + Vector3(0, 2 * h, 0), w, p, 0.9); var q := o + Vector3(dir * w * -0.26, 0, 0.8); torre(x, q, 4.0, 1.0, 2, h, [["j", ".", "-", "."], ["b", ".", "-", "."]], op); frontao(x, q + Vector3(0, 2 * h + 0.3, 0), 4.3, 1.4, BRANCO, "cal", 1.0); x.m.caixa("cantaria", o + Vector3(dir * w * 0.2, h - 0.15, 0.6), Vector3(w * 0.42, 0.2, 1.2), PEDRA); Casas.guarda(x, o + Vector3(dir * w * 0.2, h + 0.05, 1.15), w * 0.42)
			for s in [-1, 1]: col(x, o + Vector3(dir * w * 0.2 + s * w * 0.18, 0.1, 0.95), h - 0.3, 0.15, BRANCO)
			escada(x, o + Vector3(dir * w * 0.1, 0, 0), 1.8, 0.7)
		"Palacete de mansarda":
			base(x, o, w, p, 0.9, "cantaria"); torre(x, o, w, p, 2, h, [["jPjj", "jj", "jjj", "jj"], ["jbjj", "jj", "jjj", "jj"]], {par = "cantaria", c = Color.WHITE, arco = 0.5}); mansarda(x, o + Vector3(0, 2 * h, 0), w, p, 2.8); torrao(x, o + Vector3(dir * (w / 2 - 1.7), 0, -1.2), 3.5, 11.0, "bico", {par = "cantaria", c = Color.WHITE, relogio = false}); escada(x, o + Vector3(-w * 0.12, 0, 0), 1.8, 0.7)
		"Casarão neocolonial": # arcos, painel de azulejo e telhado de beiral largo
			base(x, o, w, p, 0.5); bl(x, o, w, p, h, ["AAp.", "jj", "jjj", "jj"], {fundo = 2.0}); bl(x, o + Vector3(0, h, 0), w, p, 3.4, ["jb.j", "jj", "jjj", "jj"], {folhas = true}); tel(x, o + Vector3(0, h + 3.4, 0), w, p, "quatro"); x.m.caixa("azulejo", o + Vector3(w * 0.36, 1.2, 0.05), Vector3(1.5, 2.0, 0.08)); var q := o + Vector3(-w * 0.10, h + 3.3, 0.4); x.m.caixa("cal", q + Vector3(0, 0, -0.4), Vector3(3.4, 1.2, 0.5), x.c, "fdetc"); x.m.torno("cal", q + Vector3(0, 1.2, -0.4), [Vector2(1.2, 0), Vector2(0.9, 0.7), Vector2(0.3, 1.1), Vector2(0, 1.5)], 14, x.c); x.m.caixa("tabua", o + Vector3(-w * 0.12, h - 0.1, 0.5), Vector3(2.6, 0.16, 1.0), Color(1.3, 1.1, 0.9))
		"Casarão de enxaimel": # pedra embaixo, madeira aparente em cima, telhado íngreme
			base(x, o, w, p, 0.8); bl(x, o, w, p, 3.6, ["jPj", "jj", "jj", "jj"], {par = "tijolo_velho", c = Color.WHITE}); var q := o + Vector3(0, 3.6, 0.4); bl(x, q, w + 0.3, p + 0.7, 3.4, ["jjjj", "jj", "jj", "jj"], {par = "reboco", c = Color("#f2ead6")}); tel(x, q + Vector3(0, 3.4, 0), w + 0.3, p + 0.7, "frente", {inc = 0.95, cob = "ardosia" if x.ano > 1890 else "telha"})
			if not x.cx: for i in 9: var X := -w / 2 - 0.1 + (w + 0.2) * i / 8.0; x.m.barra("tabua", q + Vector3(X, 0, 0.04), q + Vector3(X, 3.4 + (w / 2 - absf(X)) * 0.9, 0.04), 0.2, Color(0.75, 0.62, 0.5)); if i % 2 == 0 and i < 8: x.m.barra("tabua", q + Vector3(X, 0.1, 0.05), q + Vector3(X + w / 8, 1.0, 0.05), 0.16, Color(0.75, 0.62, 0.5))
			for y in [0.05, 1.0, 3.35]: x.m.barra("tabua", q + Vector3(-w / 2 - 0.1, y, 0.05), q + Vector3(w / 2 + 0.1, y, 0.05), 0.2, Color(0.75, 0.62, 0.5))
			chamine(x, o + Vector3(w * 0.36, 0, -p * 0.7), 12.0, 0.45)
		_: # mansão de colunas
			var q := o + Vector3(0, 0, -1.1)
			p -= 1.1
			base(x, q, w, p, 0.7, "cantaria")
			torre(x, q, w, p, 2, h, [["jjPjj", "jj", "jjj", "jj"], ["jjbjj", "jj", "jjj", "jj"]], {arco = 0.0, c = Color("#f4f1ea")})
			tel(x, q + Vector3(0, 2 * h, 0), w, p, "quatro")
			for i in 4:
				col(x, q + Vector3(-2.7 + i * 1.8, 0.4, 1.7), 2 * h - 0.7, 0.28, BRANCO)
			x.m.caixa("cal", q + Vector3(0, 2 * h - 0.4, 1.0), Vector3(6.6, 0.6, 2.2), BRANCO)
			frontao(x, q + Vector3(0, 2 * h + 0.3, 2.0), 6.8, 1.4, BRANCO, "cal", 2.0)
			x.m.caixa("cantaria", q + Vector3(0, 0, 1.0), Vector3(6.6, 0.45, 2.2), PEDRA)
			x.m.caixa("cantaria", q + Vector3(0, h - 0.1, 0.9), Vector3(4.0, 0.16, 1.6), PEDRA)
			Casas.guarda(x, q + Vector3(0, h + 0.06, 1.6), 3.9)
	if rec > 1.0: for s in [-1, 1]: Casas.planta(x, Vector3(s * w * 0.38, 0.05, -0.8), 1.2); Casas.planta(x, Vector3(s * w * 0.24, 0.05, -0.8), 0.9)
static func _antigao(x: Dictionary) -> void: # prédios de renda, escritórios e magazines
	var w: float = minf(x.W, 11.8); var p: float = x.P - 0.5; var o := Vector3(0, 0, -0.3); var n: int = maxi(2, int(x.d.pav)); var h := 3.5; var h0 := 4.8; var nome: String = x.d.mod; var op := {arco = 0.35}; var r: RandomNumberGenerator = x.r; var H := h0 + (n - 1) * h; var loja: bool = nome in ["Magazine", "Edifício de escritórios antigo", "Edifício comercial déco"] or r.randf() < 0.5
	match nome:
		"Edifício art déco", "Edifício comercial déco":
			var c := Color(Casas.cor(r, ["#e9dcc0", "#d8cfc0", "#dcc8b0", "#cfd6d0", "#e6d0c0"]), 0.92); var o2 := {par = "parede", c = c, antiga = false, friso = false}; bl(x, o, w, p, h0, ["vPv" if loja else "JPJ", ".", "jj", "."], o2); torre(x, o + Vector3(0, h0, 0), w, p, n - 1, h, [["JjjJ", "j", "jjj", "j"]], o2); plat(x, o + Vector3(0, H, 0), w, p, 0.9, c, false)
			for k in 3: x.m.caixa("cal", o + Vector3(0, H - 0.4, 0.1 - k * 0.05), Vector3(w * (0.62 - k * 0.18), 1.7 + k * 0.9, 0.8), c.lightened(0.06 * k), "fdetc")
			for s in [-1.0, -0.33, 0.33, 1.0]: x.m.caixa("cal", o + Vector3(s * w * 0.235, h0, 0.12), Vector3(0.28, H - h0 + 1.0, 0.36), BRANCO, "fdec")
			x.m.caixa("cal", o + Vector3(0, h0 - 0.4, 0.7), Vector3(w * 0.96, 0.24, 1.5), BRANCO)
			if not x.lg: for k in n - 1: x.m.torno("cal", o + Vector3(0, h0 + k * h - 0.02, 0.1), [Vector2(1.5, 0), Vector2(1.5, 0.14), Vector2(0, 0.14)], 20, c); x.m.torno("cal", o + Vector3(0, h0 + k * h + 0.1, 0.1), [Vector2(1.5, 0), Vector2(1.5, 0.75), Vector2(1.4, 0.75), Vector2(1.4, 0.0)], 20, c)
		"Magazine":
			var c := {par = "cantaria", c = Color.WHITE, antiga = false}; bl(x, o, w, p, h0, ["vPv", "v", "jj", "v"], c); torre(x, o + Vector3(0, h0, 0), w, p, n - 1, h, [["VVV", ".", "jjj", "."]], c); plat(x, o + Vector3(0, H, 0), w, p, 1.0)
			for i in 4: x.m.caixa("cantaria", o + Vector3(-w / 2 + 0.3 + (w - 0.6) * i / 3, 0, 0.14), Vector3(0.6, H + 0.4, 0.4), PEDRA, "fdec")
			x.m.caixa("ferro", o + Vector3(0, h0 - 0.5, 1.0), Vector3(w * 0.9, 0.2, 2.0), Color("#2f3a34")); letreiro(x, o + Vector3(0, H + 0.2, 0.42), w * 0.7, 0.9, Color("#7a2a20")); cupula(x, o + Vector3(0, H + 0.1, -2.4), 1.8, "metal", Color("#7fa394"), 0.8)
		"Predinho sem elevador":
			var c := Color(Casas.cor(r, Comum.TINTAS), 0.8); var o2 := {par = x.d.par, c = c, antiga = x.ano < 1940, friso = false, arco = 0.0}; h = 3.1; n = mini(n, 5); torre(x, o, w, p, n, h, [["JPJ", "j", "jjj", "j"], ["JmJ", "j", "jjj", "j"]], o2); plat(x, o + Vector3(0, n * h, 0), w, p, 0.7, c, false); Casas.caixa_dagua(x.m, o + Vector3(w * 0.24, n * h + 0.1, -p * 0.6), x.lg)
			for k in range(1, n): for s in [-1, 1]: if (k + int(x.d.semente)) % 2 or s > 0: x.m.caixa("concreto", o + Vector3(s * w * 0.32, k * h, 0.45), Vector3(w * 0.28, 0.14, 0.9), Color(1.1, 1.1, 1.08)); Casas.guarda(x, o + Vector3(s * w * 0.32, k * h + 0.12, 0.85), w * 0.27)
		_: # prédio de rendimento, esquina com cúpula, escritórios
			var pedra := nome != "Prédio de rendimento"; if pedra: op.par = "cantaria"; op.c = Color.WHITE
			bl(x, o, w, p, h0, ["AAA" if not loja else "vPv", ".", "jj", "."], op.merged({fundo = 1.4}, true)); friso(x, o + Vector3(0, h0, 0), w, p, 0.3); torre(x, o + Vector3(0, h0, 0), w, p, n - 1, h, [["bbb" if not pedra else "jbj", "j", "jjj", "j"], ["jbj", "j", "jjj", "j"]], op)
			for k in n - 1: x.m.caixa("cantaria", o + Vector3(0, h0 + k * h - 0.04, 0.4), Vector3(w * (0.86 if k == 0 else 0.3), 0.16, 0.85), PEDRA); Casas.guarda(x, o + Vector3(0, h0 + k * h + 0.1, 0.76), w * (0.85 if k == 0 else 0.29))
			for s in [-1, 1]: x.m.caixa("cantaria", o + Vector3(s * (w / 2 - 0.25), h0, 0.06), Vector3(0.5, H - h0, 0.26), PEDRA, "fde")
			if nome == "Edifício de esquina com cúpula":
				plat(x, o + Vector3(0, H, 0), w, p, 1.0); var q := o + Vector3((1 if x.esp else -1) * (w / 2 - 1.5), 0, -1.2); x.m.torno("cantaria", q, [Vector2(1.9, 0), Vector2(1.9, H + 0.6), Vector2(2.2, H + 0.8), Vector2(2.2, H + 1.1), Vector2(1.9, H + 1.1)], 9 if x.lg else 22, Color("#efe6d6")); cupula(x, q + Vector3(0, H + 1.1, 0), 1.85, "metal", Color("#7fa394"), 1.5); if not x.cx: for k in n: x.m.caixa("vidro_antigo", q + Vector3(0, (1.2 if k == 0 else h0 + (k - 1) * h + 0.8), 1.62), Vector3(1.1, 1.9, 0.6), Color(0.35, 0.55, 0.5), "f")
			elif pedra: mansarda(x, o + Vector3(0, H, 0), w, p, 2.8)
			else: plat(x, o + Vector3(0, H, 0), w, p, 1.0); frontao(x, o + Vector3(0, H + 0.6, 0.1), w * 0.4, 1.1, BRANCO, "cal", 0.4)
